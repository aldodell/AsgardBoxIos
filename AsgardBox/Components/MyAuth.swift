//
//  MyAuth.swift
//  Gaudentibus horae
//
//  Created by Aldo Dell Uomini on 25/3/26.
//

import AuthenticationServices
import CryptoKit
import FirebaseAuth
import GoogleSignIn
import GoogleSignInSwift
import SwiftUI

class MyAuth: NSObject {

    // Unhashed nonce.
    fileprivate var currentNonce: String?
    private var success: () -> Void = {}

    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(
            kSecRandomDefault,
            randomBytes.count,
            &randomBytes
        )
        if errorCode != errSecSuccess {
            fatalError(
                "Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)"
            )
        }

        let charset: [Character] =
            Array(
                "0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._"
            )

        let nonce = randomBytes.map { byte in
            // Pick a random character from the set, wrapping around if needed.
            charset[Int(byte) % charset.count]
        }

        return String(nonce)
    }

    @available(iOS 13, *)
    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap {
            String(format: "%02x", $0)
        }.joined()

        return hashString
    }

    @available(iOS 13, *)
    func startSignInWithAppleFlow(_ success: @escaping () -> Void) {
        self.success = success
        let nonce = randomNonceString()
        currentNonce = nonce
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)

        let authorizationController = ASAuthorizationController(
            authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }

    func startSignInWithGoogleFlow(_ success: @escaping () -> Void) {
        self.success = success
        // Find the root view controller to present the sign-in UI (iOS 13+ scene-based)
        guard
            let windowScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }),
            let rootViewController = windowScene.windows.first(where: {
                $0.isKeyWindow
            })?.rootViewController
        else {
            print(
                "Unable to find rootViewController for Google Sign-In presentation."
            )
            return
        }

        // Start Google Sign-In flow
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) {
            signInResult,
            error in
            if let error = error {
                print("Google sign-in error: \(error.localizedDescription)")
                return
            }
            guard let result = signInResult else {
                print("Google sign-in returned no result.")
                return
            }

            // Retrieve tokens for Firebase credential
            guard let idToken = result.user.idToken?.tokenString else {
                print("Missing Google ID token.")
                return
            }
            let accessToken = result.user.accessToken.tokenString

            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: accessToken
            )

            Auth.auth().signIn(with: credential) { authResult, firebaseError in
                if let firebaseError = firebaseError {
                    print(
                        "Firebase sign-in error: \(firebaseError.localizedDescription)"
                    )
                } else {
                    print(
                        "Firebase sign-in successful: \(authResult?.user.uid ?? "")"

                    )
                    
                    
                    self.success()
                }
            }
        }

    }

    func deleteCurrentUser() {
        let user = Auth.auth().currentUser

        user?.delete { error in
            if let error = error {
                // An error happened.
            } else {
                // Account deleted.
            }
        }
    }

    func signOut(action: ((String) -> Void)? = nil) {
        let firebaseAuth = Auth.auth()
        do {
            try firebaseAuth.signOut()
            action?.self("Signed out successfully")

        } catch let signOutError as NSError {
            let m = "Error signing out: \(signOutError)"
            print(m)
            action?.self(m)
        }
    }

}

extension MyAuth: ASAuthorizationControllerDelegate,
    ASAuthorizationControllerPresentationContextProviding
{
    // MARK: - ASAuthorizationControllerPresentationContextProviding
    func presentationAnchor(for controller: ASAuthorizationController)
        -> ASPresentationAnchor
    {
        #if canImport(UIKit)
            // Prefer the foreground active scene
            if let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })
            {
                // Try to return an existing key window or any window from this scene
                if let window = scene.windows.first(where: { $0.isKeyWindow })
                    ?? scene.windows.first
                {
                    return window
                }
                // As a fallback, create a temporary window tied to this scene
                return UIWindow(windowScene: scene)
            }
            // As a secondary fallback, pick any window scene available
            if let anyScene = UIApplication.shared.connectedScenes.compactMap({
                $0 as? UIWindowScene
            }).first {
                if let window = anyScene.windows.first(where: { $0.isKeyWindow }
                ) ?? anyScene.windows.first {
                    return window
                }
                return UIWindow(windowScene: anyScene)
            }
            // Final fallback if no scenes are available
            if #available(iOS 26.0, *) {
                // On iOS 26 and later, avoid deprecated UIWindow init without a scene.
                // Return an empty presentation anchor as a safe fallback.
                return ASPresentationAnchor()
            } else {
                // On older iOS versions, create a temporary window using the legacy initializer.
                // This avoids the deprecation on newer systems while maintaining compatibility.
                return UIWindow(frame: UIScreen.main.bounds)
            }
        #elseif canImport(AppKit)
            return NSApplication.shared.keyWindow ?? NSApplication.shared
                .windows.first
                ?? NSWindow(
                    contentRect: .zero,
                    styleMask: [],
                    backing: .buffered,
                    defer: true
                )
        #else
            // As a last resort, return a new presentation anchor
            return ASPresentationAnchor()
        #endif
    }

    // MARK: - ASAuthorizationControllerDelegate
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {

        if let appleIDCredential = authorization.credential
            as? ASAuthorizationAppleIDCredential
        {
            guard let nonce = currentNonce else {
                fatalError(
                    "Invalid state: A login callback was received, but no login request was sent."
                )
            }
            guard let appleIDToken = appleIDCredential.identityToken else {
                print("Unable to fetch identity token")
                return
            }
            guard
                let idTokenString = String(data: appleIDToken, encoding: .utf8)
            else {
                print(
                    "Unable to serialize token string from data: \(appleIDToken.debugDescription)"
                )
                return
            }
            // Initialize a Firebase credential, including the user's full name.
            let credential = OAuthProvider.appleCredential(
                withIDToken: idTokenString,
                rawNonce: nonce,
                fullName: appleIDCredential.fullName
            )
            // Sign in with Firebase.
            Auth.auth().signIn(with: credential) { (authResult, error) in
                if error != nil {
                    // Error. If error.code == .MissingOrInvalidNonce, make sure
                    // you're sending the SHA256-hashed nonce as a hex string with
                    // your request to Apple.
                    print(error?.localizedDescription ?? "Error")
                    return
                } else {

                    // User is signed in to Firebase with Apple.
                    // ...
                    self.success()
                }
            }
        }

    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        // Handle error
        // Consider logging or surfacing this error to the caller.
        print("Sign in with Apple failed with error: \(error)")
    }
}

extension MyAuth {
    struct GoogleSignInButton: View {

        var text: String = "Sign in with Google"
        var succes: () -> Void = {}

        var body: some View {

            Button {
                MyAuth().startSignInWithGoogleFlow(succes)
            } label: {
                Label("Continuar con Google", image: "ios_neutral_rd_na")
                    .font(.headline)
                    .foregroundColor(.black)
                    .padding()
                    .frame(maxWidth: .infinity)

            }

            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10))  // Redondea la base
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(Color.black, lineWidth: 2)  // El borde sigue la curva perfectamente
            )
            .padding()

        }
    }

    struct AppleSignInButton: View {

        var text: String = "Sign in with Apple"
        var succes: () -> Void = {}

        var body: some View {
            Button {
                MyAuth().startSignInWithAppleFlow(succes)
            } label: {
                Label("Continuar con Apple", systemImage: "apple.logo")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.black)
                    .cornerRadius(10)
            }
            .padding()

        }
    }

}

#Preview {
    VStack {
        MyAuth.AppleSignInButton()
        MyAuth.GoogleSignInButton()

    }
}

