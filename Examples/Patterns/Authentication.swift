import SwiftUI
import LubaUI

/// A local form demo. Pass only test data. Replace the success state with your auth service.
struct AuthenticationPattern: View {
    @LubaEnvironment private var luba
    @State private var registering = false
    @State private var email = ""
    @State private var password = ""
    @State private var submitted = false
    @State private var accepted = false

    private var emailError: String? {
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts.contains(""), !email.contains(where: \.isWhitespace)
        else { return "Enter an address like reader@example.com." }
        return nil
    }

    private var passwordError: String? {
        if password.isEmpty { return "Enter a password." }
        if registering && password.count < 8 { return "Use at least eight characters." }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                Label("Field journal", systemImage: "book.closed")
                    .font(luba.fonts.headline).foregroundStyle(luba.colors.accent)
                Text(registering ? "Create your account" : "Welcome back")
                    .font(luba.fonts.largeTitle).accessibilityAddTraits(.isHeader)
                if accepted {
                    LubaAlert("Form validated locally. No credentials were sent.", style: .success)
                    LubaButton("Try another address", style: .secondary) {
                        accepted = false
                        email = ""
                    }
                } else {
                    Text("Demo only. Use a sample email and a made-up password.")
                        .font(luba.fonts.bodySmall).foregroundStyle(luba.colors.textSecondary)
                    LubaTextField("Email", text: $email, placeholder: "reader@example.com",
                                  error: submitted ? emailError : nil)
                    LubaTextField("Password", text: $password,
                                  helperText: registering ? "At least eight characters" : nil,
                                  error: submitted ? passwordError : nil, isSecure: true,
                                  showClearButton: false)
                    LubaButton(registering ? "Create account" : "Sign in", fullWidth: true) {
                        submitted = true
                        guard emailError == nil && passwordError == nil else { return }
                        password = ""
                        submitted = false
                        accepted = true
                    }
                    LubaButton(registering ? "Sign in instead" : "Create an account",
                               style: .ghost, fullWidth: true) {
                        registering.toggle()
                        password = ""
                        submitted = false
                    }
                }
            }
            .padding(luba.spacing.xl)
        }
    }
}

private struct AuthenticationPreview: PreviewProvider {
    static var previews: some View { AuthenticationPattern() }
}
