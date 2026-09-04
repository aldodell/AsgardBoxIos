//
//  ProfileScreen.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 1/9/26.
//

import FirebaseAuth
import SwiftUI

struct ProfileScreen: View {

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

    @State var isAdministrator = false
    @State var isTeacher = false
    @State var isStudent = true
    @State var teachers: [String] = []

    @State var showRegistrationDialog = false
    @State var goToAccountCenter = false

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
            isStudent = theUser!.isStudent
            isTeacher = theUser!.isTeacher
            isAdministrator = theUser!.isAdministrator
            teachers = theUser!.teachers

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
            isStudent = true
            isTeacher = false
            isAdministrator = false

        }
    }

    func saveUser() {

        let user = User(
            id: Auth.auth().currentUser?.uid ?? "X",
            name: $name.wrappedValue,
            surname: $surname.wrappedValue,
            chronicDiseases: $chronicDiseases.wrappedValue,
            email: $email.wrappedValue,
            cellPhone: $cellPhone.wrappedValue,
            gender: $gender.wrappedValue,
            goals: $goals.wrappedValue,
            isAdministrator: isAdministrator,
            isStudent: isStudent,
            isTeacher: isTeacher,
            medicalRestrictions: $medicalRestrictions.wrappedValue,
            medicaments: $medicaments.wrappedValue,
            objectives: $objectives.wrappedValue,
            physicalCondition: $physicalCondition.wrappedValue,
            specialNeeds: $specialNeeds.wrappedValue,
            birthDate: $birthDate.wrappedValue.toISO8601String,
            teachers: teachers
        )

        theUser = user
        user.save(id: user.id)
    }

    init() {

    }

    var body: some View {

        VStack {
            Text("Profile")
                .font(.title)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()

            Form {
                Section("Personal information") {

                    TextField("Name", text: $name)
                    TextField("Surname", text: $surname)
                    TextField("Email", text: $email)
                    TextField("Cell phone", text: $cellPhone)
                        .keyboardType(.phonePad)
                    GenderPickerBox(gender: $gender)
                        .frame(height: 60)
                }

                Section("About you") {
                    TextField("Goals", text: $goals, axis: .vertical)
                        .lineLimit(2...4)
                    TextField(
                        "Medical restrictions",
                        text: $medicalRestrictions,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    TextField(
                        "Medicaments",
                        text: $medicaments,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    TextField("Objectives", text: $objectives, axis: .vertical)
                        .lineLimit(2...4)
                    TextField(
                        "Physical condition",
                        text: $physicalCondition,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    TextField(
                        "Special needs",
                        text: $specialNeeds,
                        axis: .vertical
                    )
                    .lineLimit(2...4)

                    DatePicker(
                        "Birth day",
                        selection: $birthDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)

                }

                Button("Save") {

                    if Auth.auth().currentUser == nil {
                        showRegistrationDialog = true
                        return
                    } else {
                        saveUser()
                    }

                }
                Spacer(minLength: 200)

            }
            .navigationDestination(isPresented: $goToAccountCenter) {
                AccountCenterScreen2()
            }

            .alert(
                "Registration required: To take advantage of this application's potential, you need to register. It is very simple and takes very little time. We invite you to please consider registering now. Registration is free.",
                isPresented: $showRegistrationDialog
            ) {
                Button("Go to accounts center") {
                    goToAccountCenter = true
                }
            }
            .onAppear {
                updateUI()
            }

        }

    }
}

#Preview {
    ProfileScreen()
}
