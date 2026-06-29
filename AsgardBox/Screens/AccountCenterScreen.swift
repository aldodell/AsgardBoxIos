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

    @State var textMessage = ""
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

    let myAuth2 = MyAuth2()

    private func loadByID() {
        if let id = Auth.auth().currentUser?.uid {

            //Vericamos que exista el usuario en firestore
            User.loadUser(
                id: id,
                result: { user in
                    if let user = user {
                        theUser = user

                    } else {
                        myAuth2.signInAnonymously {
                            isError,
                            message in

                            print("error \(message)")

                        }
                        theUser = User.anonymous
                    }
                    name = theUser!.name
                    surname = theUser!.surname
                }
            )
        }
    }

    init() {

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

        }
    }

    var body: some View {

        VStack {

            Text("Account center")
                .font(.title)
                .onAppear {
                    print(name)
                }

            if !name.isEmpty {
                Text("Welcome" + " \(name) " + "\(surname)")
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
                    textMessage = "Es error: \(isError). Message: \(message)"
                    print(textMessage)

                    if !isError {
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
                        }

                    } label: {
                        Text("Logout")
                    }

                    Button {
                        myAuth2.deleteAccount {
                            error in
                        }
                    } label: {
                        Text("Delete account")
                    }

                    Button("Delete account") {

                    }
                   
                        
                        
                        
                        //"Are you sure?",
                        //isPresented: $deleteAccountDialogShow
                    
                        
                    

                }

                Section("My profile") {
                    TextField("Name", text: $name)
                    TextField("Surname", text: $surname)
                    TextField("email", text: $email)
                    TextField("Cell phone", text: $cellPhone)
                    TextField(
                        "medicalRestrictions",
                        text: $medicalRestrictions
                    )
                    TextField("medicaments", text: $medicaments)
                    TextField("objectives", text: $objectives)
                    TextField(
                        "medicalRestrictions",
                        text: $medicalRestrictions
                    )
                    TextField("physicalCondition", text: $physicalCondition)
                    TextField("specialNeeds", text: $specialNeeds)
                    Toggle("Gender male/female", isOn: $isMale)
                        .onChange(of: isMale) { newValue, oldValue in
                            gender = newValue ? "Female" : "Male"
                        }
                    DatePicker(
                        "Fecha",
                        selection: $birthDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    Button("Save") {

                        birthDateString = birthDate.toISO8601String

                        let user = User(
                            name: $name.wrappedValue,
                            surname: $surname.wrappedValue,
                            chronicDiseases: $chronicDiseases.wrappedValue,
                            email: $email.wrappedValue,
                            cellPhone: $cellPhone.wrappedValue,
                            gender: $gender.wrappedValue,
                            goals: $goals.wrappedValue,
                            isAdministrator: false,
                            isStudent: true,
                            isTeacher: false,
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

                        let userId = Auth.auth().currentUser?.uid ?? "x"
                        user.save(id: userId)

                        theUser = user

                    }

                }
            }
        }
        .task {
            if theUser != nil {
                loadByID()
            }
        }

    }

}

#Preview {
    AccountCenterScreen()
}
