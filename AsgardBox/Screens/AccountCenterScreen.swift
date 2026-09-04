//
//  LoginScreen.swift
//  Gaudentibus horae
//
//  Created by Aldo Dell Uomini on 25/3/26.
//

import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import GoogleSignInSwift
import SwiftUI
import _AuthenticationServices_SwiftUI

struct AccountCenterScreen: View {

    @Environment(\.dismiss) private var dismiss

    @State var textMessage = ""
    @State var textMessage2 = ""
    @State var deleteAccountDialogShow = false

    @State var name = ""
    @State var surname = ""
    @State var showEditor = false
    @State var userId: String = ""
    @State var email: String = ""
    @State var cellPhone: String = ""
    @State var chronicDiseases: String = ""
    @State var gender: String = ""
    @State var goals: String = ""
    @State var medicalRestrictions: String = ""
    @State var medicaments: String = ""
    @State var objectives: String = ""
    @State var physicalCondition: String = ""
    @State var specialNeeds: String = ""
    @State var birthDateString: String = ""
    @State var birthDate: Date = Date.now
    @State var isMale = true
    @State var presentsWelcomeMessage = false
    
    var testPeriod = ISO8601DateFormatter().date(from: "2026-09-02T00:00:00Z")! > Date.now
    
    
    /**
     let formato = ISO8601DateFormatter()
     let fechaDesdeTexto = formato.date(from: "2026-06-15T10:30:00Z")
     */

    let myAuth2 = MyAuth2()

    private func loadByID() {
        if let id = Auth.auth().currentUser?.uid {

            //Vericamos que exista el usuario en firestore
            User.loadUser(
                id: id,
                result: { user in
                    if let user = user {
                        theUser = user
                        updateUI()
                        textMessage = ""

                    }
                }
            )
        }
    }

    func updateUI() {
        if theUser != nil {
            name = theUser!.name
            surname = theUser!.surname
            cellPhone = theUser!.cellPhone
            chronicDiseases = theUser!.chronicDiseases
            gender = theUser!.gender
            goals = theUser!.goals
            physicalCondition = theUser!.physicalCondition
            medicaments = theUser!.medicaments
            medicalRestrictions = theUser!.medicalRestrictions
            objectives = theUser!.objectives
            specialNeeds = theUser!.specialNeeds
            birthDateString = theUser!.birthDate
            isMale = gender == "Male"
            email = theUser!.email

            if let bd = birthDateString.toISO8601Date {
                birthDate = bd
            }

        } else {
            name = ""
            surname = ""
            cellPhone = ""
            chronicDiseases = ""
            gender = ""
            goals = ""
            physicalCondition = ""
            medicaments = ""
            medicalRestrictions = ""
            objectives = ""
            specialNeeds = ""
            birthDateString = ""
            isMale = gender == "Male"
            email = ""

        }
    }

    init() {
        updateUI()
    }

    var body: some View {

        VStack {

            Text("Account center")
                .font(.title)
                .onAppear {
                    print(name)
                }

            if !name.isEmpty {
                let welcome = String(localized: "Welcome \(name) \(surname)")
                Text(welcome)
            }

            Text(textMessage)
                .font(.title3)
                .foregroundStyle(.red)

            SignInWithAppleButton(
                .continue,
                onRequest: { request in
                    request.requestedScopes = [.fullName, .email]
                    request.nonce = myAuth2.sha256(myAuth2.nonce)
                },
                onCompletion: { result in

                    switch result {
                    case .success(let authorization):

                        // 3. Procesar la credencial exitosa de Apple
                        myAuth2.handleAppleSignInSuccess(
                            authorization: authorization,
                            nonce: myAuth2.nonce
                        ) {
                            isError,
                            message,
                            credential in

                            if !isError {
                                myAuth2.signIn(
                                    withCredential: credential!
                                ) {
                                    isError,
                                    message
                                    in

                                    if !isError {
                                        loadByID()
                                        textMessage2 = String(
                                            localized:
                                                "To improve your experience using this application, we invite you to complete your profile details. Thank you!"
                                        )

                                        /*
                                         Por favor, para mejorar su experiencia en el uso de esta aplicación, le invitamos a completar los datos de su perfil. ¡Gracias!
                                         */

                                    }

                                }
                            }

                        }
                    case .failure(let error):
                        textMessage =
                            "Error en autenticación de Apple: \(error.localizedDescription)"
                        print(textMessage)

                    }
                }
            )
            .frame(height: 50)
            .padding()

            // Botón oficial de Google
            GoogleSignInButton(action: {
                myAuth2.handleGoogleSignIn {
                    isError,
                    message in
                    if isError {
                        textMessage =
                            "Es error: \(isError). Message: \(message)"
                        print(textMessage)
                    } else {
                        loadByID()
                    }

                }
            })
            .frame(height: 50)
            .padding()

            Divider()

            Form {

                Section {
                    Button {
                        myAuth2.signOut { _, _ in
                            theUser = nil
                            loadByID()
                            textMessage = String(localized: "Session closed")
                            updateUI()
                        }

                    } label: {
                        Text("Logout")
                    }

                    Button {
                        deleteAccountDialogShow = true
                    } label: {
                        Text("Delete account")
                    }

                }

                Section("My profile") {
                    Text(textMessage2)
                    TextField("Name", text: $name)
                    TextField("Surname", text: $surname)
                    TextField("email", text: $email)
                    TextField("Cell phone", text: $cellPhone)
                    TextField(
                        "Medical restrictions",
                        text: $medicalRestrictions
                    )
                    TextField("Medicaments", text: $medicaments)
                    TextField("Objectives", text: $objectives)
                    TextField("Physical condition", text: $physicalCondition)
                    TextField("Special needs", text: $specialNeeds)

                    GenderPickerBox(gender: $gender)
                        .frame(height: 80)

                    DatePicker(
                        "Birth day",
                        selection: $birthDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    Button("Save") {

                        birthDateString = birthDate.toISO8601String

                        let userId = Auth.auth().currentUser?.uid ?? "x"
                        let user = User(
                            id: userId,
                            name: $name.wrappedValue,
                            surname: $surname.wrappedValue,
                            chronicDiseases: $chronicDiseases.wrappedValue,
                            email: $email.wrappedValue,
                            cellPhone: $cellPhone.wrappedValue,
                            gender: $gender.wrappedValue,
                            goals: $goals.wrappedValue,
                            isAdministrator: testPeriod,
                            isStudent: true,
                            isTeacher: testPeriod,
                            medicalRestrictions: $medicalRestrictions
                                .wrappedValue,
                            medicaments: $medicaments.wrappedValue,
                            objectives: $objectives.wrappedValue,
                            physicalCondition: $physicalCondition
                                .wrappedValue,
                            specialNeeds: $specialNeeds.wrappedValue,
                            birthDate: $birthDateString.wrappedValue,
                            teachers: []
                        )

                        user.save(id: userId)
                        theUser = user

                        textMessage = String(localized: "User saved")

                    }

                }
            }
        }
        .task {
            if theUser != nil {
                loadByID()
            }
        }
        .confirmationDialog(
            "Are you sure?",
            isPresented: $deleteAccountDialogShow,
            titleVisibility: .visible
        ) {
            // 4. Botones de acción dentro del bloque
            Button("Yes, delete it!", role: .destructive) {
                myAuth2.deleteAccount { _ in
                    print("deleting account...")
                    textMessage = "Account deleted"
                    myAuth2.signOut { _, _ in
                        theUser = nil
                        updateUI()
                    }
                }
            }

            Button("Cancel", role: .cancel) {
                deleteAccountDialogShow = false
            }
        } message: {
            Text("This action can't be undone!")
        }

    }

}

#Preview {
    AccountCenterScreen()
}
