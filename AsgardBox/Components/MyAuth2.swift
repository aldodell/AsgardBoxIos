
//
//  MyAuth2.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 23/6/26.
//
import FirebaseAuth
import GoogleSignIn
import AuthenticationServices
import CryptoKit

class MyAuth2 {

    // MARK: - Funciones auxiliares de Criptografía (Requeridas por Apple)
    func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let result = SecRandomCopyBytes(
            kSecRandomDefault,
            randomBytes.count,
            &randomBytes
        )
        if result != errSecSuccess {
            fatalError("No se pudo generar un nonce seguro.")
        }
        let charset: [Character] = Array(
            "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
        )
        return String(randomBytes.map { charset[Int($0) % charset.count] })
    }

    func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        return hashedData.compactMap { String(format: "%02x", $0) }.joined()
    }

    //Singleton nonce
    private var _nonce: String = ""
    var nonce: String {
        if _nonce.isEmpty {
            _nonce = randomNonceString()
        }
        return _nonce
    }

    /**
     Signout
     */

    func signOut(
        result: @escaping (_ isError: Bool, _ message: String) -> (Void)
    ) {
        do {
            try Auth.auth().signOut()
            result(false, "OK")
        } catch {
            result(true, error.localizedDescription)
        }
    }

    /***
     Deleting an account
     */
    func deleteAccount(result: @escaping (Error?) -> Void) {
        Auth.auth().currentUser?.delete {
            error in
            result(error)
        }

    }

    /**
     Anonymous login in Firebase
     */
    func signInAnonymously(
        result: @escaping (_ isError: Bool, _ message: String) -> (Void)
    ) {
        Auth.auth().signInAnonymously { authResult, error in
            // 1. Verificar si ocurrió un error
            if let error = error {
                print(
                    "Error al iniciar sesión anónima: \(error.localizedDescription)"
                )
                result(true, error.localizedDescription)
            }

            // 2. Éxito: El usuario anónimo se creó correctamente
            if let user = authResult?.user {
                print(
                    "Sesión anónima iniciada con éxito. UID temporal: \(user.uid)"
                )
                result(false, user.uid)

                // 3. Redirigir al usuario a la pantalla principal
                // DispatchQueue.main.async { ... }
            }
        }
    }

    /**
     Create user with email and password in Firebase
     */
    func createUser(
        withEmail: String,
        password: String,
        result: @escaping (_ isError: Bool, _ message: String) -> (Void)
    ) {
        Auth.auth().createUser(withEmail: withEmail, password: password) {
            authResult,
            error in

            if let error = error {
                // Handle error (e.g., weak password, invalid email)
                print("Error creating user: \(error.localizedDescription)")
                result(true, error.localizedDescription)
            }

            // User successfully created and signed in
            if let user = authResult?.user {
                print("Successfully created user with UID: \(user.uid)")
                result(false, user.uid)
            }

        }
    }

    /**
     Sign in with email and password in Firebase
     */
    func signIn(
        withEmail: String,
        password: String,
        result: @escaping (_ isError: Bool, _ message: String) -> (Void)
    ) {
        Auth.auth().signIn(withEmail: withEmail, password: password) {

            authResult,
            error in

            // 1. Verificar si ocurrió un error durante el inicio de sesión
            if let error = error {
                print("Error al iniciar sesión: \(error.localizedDescription)")
                // Aquí puedes mostrar una alerta al usuario (ej. "Contraseña incorrecta")
                result(true, error.localizedDescription)
            }

            // 2. Éxito: El usuario se autenticó correctamente
            if let user = authResult?.user {
                print("Usuario inició sesión con éxito. UID: \(user.uid)")

                // 3. Redirigir al usuario a la pantalla principal de tu app
                // Ejemplo: self.performSegue(withIdentifier: "toHomeScreen", sender: nil)
                result(false, user.uid)
            }

        }
    }

    //TODO: Falta por desarrollar
    func forgotPassword(email: String) {

        Auth.auth().sendPasswordReset(withEmail: email) {_ in 

        }
    }

    /** Sign in with credentrial in Firebase */
    func signIn(
        withCredential: FirebaseAuth.AuthCredential,
        result:
            @escaping (
                _ isError: Bool, _ message: String

            ) -> (Void)
    ) {

        Auth.auth().signIn(with: withCredential) { authResult, error in
            // 1. Verificar si ocurrió un error durante el inicio de sesión
            if let error = error {
                print("Error al iniciar sesión: \(error.localizedDescription)")
                // Aquí puedes mostrar una alerta al usuario (ej. "Contraseña incorrecta")
                result(true, error.localizedDescription)
            }

            // 2. Éxito: El usuario se autenticó correctamente
            if let user = authResult?.user {
                print("Usuario inició sesión con éxito. UID: \(user.uid)")

                // 3. Redirigir al usuario a la pantalla principal de tu app
                // Ejemplo: self.performSegue(withIdentifier: "toHomeScreen", sender: nil)
                result(false, user.uid)
            }

        }

    }

    /**
     MARK: - Autenticación con Firebase
     */
    func handleAppleSignInSuccess(
        authorization: ASAuthorization,
        nonce: String,
        result:
            @escaping (
                _ isError: Bool, _ message: String,
                _ credential: AuthCredential?
            ) -> (Void)
    ) {
        guard
            let appleIDCredential = authorization.credential
                as? ASAuthorizationAppleIDCredential,
            let appleIDToken = appleIDCredential.identityToken,
            let idTokenString = String(data: appleIDToken, encoding: .utf8)

        else {

            print("No se pudieron obtener las credenciales de Apple.")
            result(
                true,
                "No se pudieron obtener las credenciales de Apple.",
                nil
            )

            return
        }

        // 4. Crear la credencial compatible con Firebase Auth
        let credential =
            OAuthProvider
            .credential(
                providerID: AuthProviderID.apple,
                idToken: idTokenString,
                rawNonce: nonce
            )

        result(false, "OK", credential)

    }

    func handleGoogleSignIn(
        result: @escaping (_ isError: Bool, _ message: String) -> (Void)
    ) {
        guard
            let windowScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }),
            let rootViewController = windowScene.keyWindow?.rootViewController
        else {
            result(
                true,
                "No hay una ventana activa para presentar Google Sign-In."
            )
            return
        }

        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) {
            signInResult,
            error in
            if let error = error {
                print(
                    "Error al iniciar sesión con Google: \(error.localizedDescription)"
                )
                result(true, error.localizedDescription)
                return
            }

            guard let user = signInResult?.user,
                let idToken = user.idToken?.tokenString
            else {
                result(true, "No se pudieron recuperar los tokens de Google.")
                return
            }

            let accessToken = user.accessToken.tokenString
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: accessToken
            )

            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
                    print(
                        "Error al autenticar en Firebase: \(error.localizedDescription)"
                    )
                    result(true, error.localizedDescription)
                    return
                }
                print(
                    "Sesión iniciada con éxito en Firebase. UID: \(authResult?.user.uid ?? "")"
                )
                result(false, "OK")
            }
        }
    }

}
