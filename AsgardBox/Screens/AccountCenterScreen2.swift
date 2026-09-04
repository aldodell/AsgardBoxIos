//
//  AccountCenterScreen2.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 1/9/26.
//

import AuthenticationServices
import CryptoKit
import FirebaseAuth
import SwiftUI

struct AccountCenterScreen2: View {

    @Environment(\.colorScheme) private var colorScheme

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var currentNonce: String? = nil
    @State private var isSigningIn: Bool = false
    @State private var signInError: String? = nil
    @State private var inviteToRecordProfile: Bool = false
    @State private var goToProfile: Bool = false

    @MainActor
    private func signOut() {
        signInError = nil
        do {
            try Auth.auth().signOut()
            // Limpia estados locales de la pantalla
            email = ""
            password = ""
            currentNonce = nil
            isSigningIn = false
            signInError = String(localized: "You have successfully logged out.")
        } catch {
            signInError =
                String(
                    localized:
                        "Could not log out: \(error.localizedDescription)"
                )
        }
    }

    @MainActor
    private func sendPasswordReset() async {
        signInError = nil
        guard !email.isEmpty else {
            signInError =
                String(
                    localized:
                        "Please enter your email to reset your password."
                )
            return
        }
        guard isValidEmail(email) else {
            signInError = String(
                localized:"The email does not have a valid format.")
            return
        }
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            signInError =
            String(
                localized:"We have sent you an email to reset your password.")
        } catch {
            signInError = error.localizedDescription
        }
    }

    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset: [Character] = Array(
            "0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._"
        )
        var result = ""
        var remainingLength = length
        while remainingLength > 0 {
            var randoms: [UInt8] = (0..<16).map { _ in
                var random: UInt8 = 0
                let errorCode = SecRandomCopyBytes(
                    kSecRandomDefault,
                    1,
                    &random
                )
                if errorCode != errSecSuccess {
                    fatalError(
                        "Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)"
                    )
                }
                return random
            }
            randoms.forEach { random in
                if remainingLength == 0 { return }
                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }
        return result
    }

    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashed = SHA256.hash(data: inputData)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }

    private func isValidEmail(_ email: String) -> Bool {
        let pattern = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return email.range(of: pattern, options: .regularExpression) != nil
    }

    private func configureRequest(_ request: ASAuthorizationAppleIDRequest) {
        request.requestedScopes = [.fullName, .email]
        let rawNonce = randomNonceString()
        currentNonce = rawNonce
        let hashed = sha256(rawNonce)
        request.nonce = hashed
    }

    private func handleAuthentication(_ result: Result<ASAuthorization, Error>)
    {
        switch result {
        case .success(let auth):
            if let credential = auth.credential
                as? ASAuthorizationAppleIDCredential
            {
                let userID = credential.user
                let email = credential.email  // Only present on first authorization
                let fullName = credential.fullName
                let rawNonce = currentNonce  // Keep for backend validation if needed

                guard
                    let identityTokenData = credential.identityToken,
                    let idTokenString = String(
                        data: identityTokenData,
                        encoding: .utf8
                    )
                else {
                    print("No se pudo obtener identityToken de Apple.")
                    return
                }

                guard let rawNonce = currentNonce else {
                    print("No existe rawNonce para validar con Firebase.")
                    return
                }

                let firebaseCredential = OAuthProvider.appleCredential(
                    withIDToken: idTokenString,
                    rawNonce: rawNonce,
                    fullName: credential.fullName
                )

                Task { @MainActor in
                    do {
                        let result = try await Auth.auth().signIn(
                            with: firebaseCredential
                        )

                        print(
                            "Firebase Apple sign-in OK. uid: \(result.user.uid)"
                        )

                        successIdentification(
                            email: email,
                            fullName: fullName?.givenName
                        )

                    } catch {
                        print(
                            "Firebase Apple sign-in error: \(error.localizedDescription)"
                        )
                    }
                }

            } else {
                print("Unexpected credential: \(type(of: auth.credential))")
            }
        case .failure(let error):
            print("Sign in with Apple failed: \(error.localizedDescription)")
        }
    }

    @MainActor
    private func signInWithEmailPassword() async {
        signInError = nil
        guard !email.isEmpty, !password.isEmpty else {
            signInError = String(
                localized:"Please enter your email and password.")
            return
        }
        guard isValidEmail(email) else {
            signInError = String(
                localized:"The email does not have a valid format.")
            return
        }
        isSigningIn = true
        defer { isSigningIn = false }
        do {
            let result = try await Auth.auth().signIn(
                withEmail: email,
                password: password
            )
            print("Firebase email sign-in OK. uid: \(result.user.uid)")
            signInError = String(
                localized:"You are now logged in.")
            successIdentification(email: email)
        } catch {
            signInError = error.localizedDescription
        }
    }

    @MainActor
    private func registerWithEmailPassword() async {
        signInError = nil
        guard !email.isEmpty, !password.isEmpty else {
            signInError = String(
                localized: "Please enter your email and password."
            )
            return
        }
        guard isValidEmail(email) else {
            signInError = String(
                localized: "The email does not have a valid format."
            )
            return
        }
        isSigningIn = true
        defer { isSigningIn = false }
        do {
            let result = try await Auth.auth().createUser(
                withEmail: email,
                password: password
            )
            print("Registro exitoso. uid: \(result.user.uid)")
            signInError = String(
                localized: "Registration successful. You are now logged in."
            )
            successIdentification(email: email)
        } catch {
            signInError = error.localizedDescription
        }
    }

    func successIdentification(
        email: String? = nil,
        fullName: String? = nil
    ) {

        if let userId = Auth.auth().currentUser?.uid {
            Task {

                let exists = await User.exists(id: userId)

                if exists {
                    User.loadUser(id: userId) {
                        user in
                        theUser = user
                    }

                } else {
                    theUser = User()

                    if let email = email {
                        theUser?.email = email
                    }

                    if let fullName = fullName {
                        theUser?.name = fullName
                    }

                    theUser?.save(id: userId)
                    inviteToRecordProfile = true

                }
                
                signInError = String(
                    localized: "You are now logged in."
                )
            }

        }

    }

    var body: some View {

        VStack {
            Text("Account center")
                .font(.title)

            Divider()

            SignInWithAppleButton(
                .signIn,  // Options: .signIn, .signUp, or .continue
                onRequest: configureRequest,
                onCompletion: handleAuthentication
            )
            // 3. Customize appearance
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            .frame(height: 50)
            .padding(.horizontal)

            Divider()

            Text("Access with email:")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()

            if let signInError {
                Text(signInError)
                    .foregroundStyle(.red)
                    .font(.footnote)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
            }

            TextField("Email", text: $email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .padding()

            SecureField("Password", text: $password)
                .textContentType(.password)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .padding()

            Button("Sign in") {
                Task { await signInWithEmailPassword() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSigningIn)
            .padding()

            if isSigningIn {
                ProgressView("Checking...")
                    .padding(.bottom)
            }

            Button("Don't have an account? Register now!") {
                Task { await registerWithEmailPassword() }
            }
            .padding()

            Button("Forgot your password?") {
                Task { await sendPasswordReset() }
            }
            .padding()

            Button("Sign out") {
                signOut()
                theUser = nil
            }
            .buttonStyle(.bordered)
            .tint(.red)
            .disabled(Auth.auth().currentUser == nil)
            .padding(.bottom)

            Divider()
        }
        .alert(
            "We recommend completing your profile information to personalize your experience in this application.",
            isPresented: $inviteToRecordProfile
        ) {
            Button("Go to profile's editor") {
                goToProfile = true
                inviteToRecordProfile = false
            }
        }

        .navigationDestination(isPresented: $goToProfile) {
            ProfileScreen()

        }

    }
}

#Preview {
    AccountCenterScreen2()
}
