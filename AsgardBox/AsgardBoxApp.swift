//
//  AsgardBoxApp.swift
//  AsgardBox para iOS
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import GoogleSignInSwift
import SwiftUI

//Reference to current user
var theUser: User? = nil

//Units settings by default
var units = Units(type: .metric)

class AppDelegate: NSObject, UIApplicationDelegate {

    var handle: AuthStateDidChangeListenerHandle?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication
            .LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()

        return true
    }

    deinit {
        if let handle = handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

}

@main
struct AsgardBoxApp: App {

    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            MainScreen()
                .onOpenURL { url in
                    _ = GIDSignIn.sharedInstance.handle(url)
                }.task {
                    if Auth.auth().currentUser != nil {
                        User.loadUser(id: Auth.auth().currentUser!.uid) {
                            theUser = $0
                            print(theUser?.name ?? "Sin usuario")
                        }
                    } else {
                        MyAuth2().signInAnonymously {
                            isError,
                            message in
                            theUser = User.anonymous
                            if !isError {
                                print("Usuario anonimo")
                            }
                        }
                    }

                }
        }
    }
}
