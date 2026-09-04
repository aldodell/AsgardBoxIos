//
//  AuthViewModel.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 30/8/26.
//

import Foundation
import FirebaseAuth
import AuthenticationServices
import GoogleSignIn
import Combine
import CryptoKit


@MainActor
class AuthViewModel: ObservableObject {
    
    @Published var email = ""
    @Published var password = ""
    @Published var isSignUp = false
    @Published var errorMessage = ""
    @Published var showError = false
    @Published var isLoading = false
    @Published var verificationEmailSent = false
    
    // Variable temporal para el flujo seguro de Apple
    private var currentNonce: String?
    
    // MARK: - Autenticación por Correo
    func handleEmailAction() {
        guard !email.isEmpty, !password.isEmpty else {
            show(error: "Por favor, rellena todos los campos.")
            return
        }
        
        isLoading = true
        if isSignUp {
            // Registro de usuario
            Auth.auth().createUser(withEmail: email, password: password) { result, error in
                self.isLoading = false
                if let error = error {
                    self.show(error: error.localizedDescription)
                    return
                }
                // Enviar verificación de correo tras registrarse
                self.sendVerificationEmail()
            }
        } else {
            // Inicio de sesión convencional
            Auth.auth().signIn(withEmail: email, password: password) { result, error in
                self.isLoading = false
                if let error = error {
                    self.show(error: error.localizedDescription)
                }
            }
        }
    }
    
    func sendVerificationEmail() {
        guard let user = Auth.auth().currentUser else { return }
        user.sendEmailVerification { error in
            if let error = error {
                self.show(error: error.localizedDescription)
            } else {
                self.verificationEmailSent = true
            }
        }
    }
    
    // MARK: - Sign in with Apple
    func prepareAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = randomNonceString()
        currentNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
    }
    
    func handleAppleResult(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let appleIDToken = appleIDCredential.identityToken,
                  let idTokenString = String(data: appleIDToken, encoding: .utf8),
                  let nonce = currentNonce else {
                show(error: "Error al recuperar las credenciales de Apple.")
                return
            }
            
            
            let credential = OAuthProvider.appleCredential(
                withIDToken: idTokenString,
                rawNonce: nonce,
                fullName: appleIDCredential.fullName
            )
            
            isLoading = true
            Auth.auth().signIn(with: credential) { _, error in
                self.isLoading = false
                if let error = error { self.show(error: error.localizedDescription) }
            }
        case .failure(let error):
            show(error: error.localizedDescription)
        }
    }
    
    // MARK: - Google Sign-In
    func signInWithGoogle() {
        guard
            let windowScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }),
            let rootViewController = windowScene.windows.first(where: { $0.isKeyWindow })?.rootViewController
        else { return }
        
        Task { @MainActor in self.isLoading = true }
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { result, error in
            if let error = error {
                Task { @MainActor in
                    self.isLoading = false
                    self.show(error: error.localizedDescription)
                }
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                Task { @MainActor in
                    self.isLoading = false
                }
                return
            }
            
            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: user.accessToken.tokenString)
            
            Auth.auth().signIn(with: credential) { _, error in
                Task { @MainActor in
                    self.isLoading = false
                    if let error = error { self.show(error: error.localizedDescription) }
                }
            }
        }
    }
    
    // MARK: - Helpers
    private func show(error: String) {
        self.errorMessage = error
        self.showError = true
    }
    
    // Funciones criptográficas estándar obligatorias por Apple para mitigar ataques de repetición (Replay attacks)
    private func randomNonceString(length: Int = 32) -> String {
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyzb")
        var result = ""
        var remainingLength = length
        while remainingLength > 0 {
            let randoms: [UInt8] = (0 ..< 16).map { _ in UInt8.random(in: 0...255) }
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
        let hashedData = SHA256.hash(data: inputData)
        return hashedData.compactMap { String(format: "%02x", $0) }.joined()
    }
}

