// Compare rendered pixels, independent of the PNG encoder and file metadata.
import AppKit
import Foundation

let args = CommandLine.arguments
guard args.count == 4 else { fatalError("Run Scripts/check-visuals.sh") }
let current = URL(fileURLWithPath: args[1])
let reference = URL(fileURLWithPath: args[2])
let mode = args[3]

struct Report: Decodable {
    struct Attachment: Decodable {
        let suggestedHumanReadableName, exportedFileName: String
    }
    let attachments: [Attachment]
}

struct Raster {
    let width: Int
    let height: Int
    let data: [UInt8]

    init(file: URL) throws {
        let source = try Data(contentsOf: file)
        guard let image = NSBitmapImageRep(data: source)?.cgImage else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let w = image.width, h = image.height
        var rgba = [UInt8](repeating: 0, count: w * h * 4)
        try rgba.withUnsafeMutableBytes { pixels in
            guard let context = CGContext(data: pixels.baseAddress, width: w, height: h,
                    bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        }
        width = w
        height = h
        data = rgba
    }

    func difference(from reference: Raster) -> Double {
        guard width == reference.width && height == reference.height else { return 1 }
        var changed = 0
        for i in stride(from: 0, to: data.count, by: 4) {
            if (0..<4).contains(where: { abs(Int(data[i + $0]) - Int(reference.data[i + $0])) > 8 }) {
                changed += 1
            }
        }
        return Double(changed) / Double(width * height)
    }
}

let report = try JSONDecoder().decode([Report].self, from: Data(contentsOf: current.appendingPathComponent("manifest.json")))
let files = report.flatMap(\.attachments)
let names = ["clay", "meadow"].flatMap { theme in
    ["dark", "light"].flatMap { scheme in ["body", "ax3"].map { "\(theme)-\(scheme)-\($0)" } }
}

var images = [String: Raster]()
var failures = [String]()
for name in names {
    let matches = files.filter { $0.suggestedHumanReadableName.contains(name) }
    guard matches.count == 1, let file = matches.first else {
        failures.append("Expected one attachment for \(name), found \(matches.count)")
        continue
    }
    let source = current.appendingPathComponent(file.exportedFileName)
    let target = reference.appendingPathComponent(name + ".png")
    let actual = try Raster(file: source)
    images[name] = actual
    print("\(name) \(actual.width)x\(actual.height)")
    if mode == "--check" {
        let expected = try Raster(file: target)
        let fraction = actual.difference(from: expected)
        if fraction > 0.002 {
            failures.append("\(name) changed \(String(format: "%.2f", fraction * 100))% of pixels or changed size")
        }
    }
}
for theme in ["meadow", "clay"] {
    for scheme in ["light", "dark"] {
        guard let normal = images["\(theme)-\(scheme)-body"], let ax = images["\(theme)-\(scheme)-ax3"],
              ax.height > normal.height, normal.width == ax.width else {
            failures.append("Text size did not increase the height of \(theme) \(scheme)")
            continue
        }
    }
    if let light = images["\(theme)-light-body"], let dark = images["\(theme)-dark-body"],
       light.difference(from: dark) < 0.5 {
        failures.append("Expected distinct dark and light surfaces for \(theme)")
    }
}
if !failures.isEmpty {
    for failure in failures { print("error: \(failure)") }
    exit(1)
}
if mode == "--record" {
    try FileManager.default.createDirectory(at: reference, withIntermediateDirectories: true)
    for name in names {
        let file = files.first { $0.suggestedHumanReadableName.contains(name) }!
        let source = current.appendingPathComponent(file.exportedFileName)
        let png = try Data(contentsOf: source)
        guard png.starts(with: [137, 80, 78, 71]) else { throw CocoaError(.fileReadUnknown) }
        try png.write(to: reference.appendingPathComponent(name + ".png"), options: .atomic)
    }
}
