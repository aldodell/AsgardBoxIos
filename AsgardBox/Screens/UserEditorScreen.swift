//  UserEditorView.swift
//  Gaudentibus horae
//
//  Created by Assistant on 24/4/26.
//

import SwiftUI

struct UserEditorScreen: View {
    @State var id: String = ""
    @State var name: String = ""
    @State var surname: String = ""
    @State var chronicDiseases: String = ""
    @State var email: String = ""
    @State var gender: String = "Male"
    @State var goals: String = ""
    @State var isAdministrator: Bool = false
    @State var isStudent: Bool = true
    @State var isTeacher: Bool = false
    @State var medicalRestrictions: String = ""
    @State var medicaments: String = ""
    @State var objectives: String = ""
    @State var physicalCondition: String = ""
    @State var specialNeeds: String = ""
    @State var birthDate: String
    @State var cellPhone: String
    @State var teachers: [String]

    @State var snackBarMessage = ""

    // Optional initializer from existing User
    init(userId: String, user: User? = nil) {
        if let u = user {
            _id = State(initialValue: userId)
            _name = State(initialValue: u.name)
            _surname = State(initialValue: u.surname)
            _cellPhone = State(initialValue: u.cellPhone)
            _email = State(initialValue: u.email)
            _gender = State(initialValue: u.gender)
            _goals = State(initialValue: u.goals)
            _isAdministrator = State(initialValue: u.isAdministrator)
            _isStudent = State(initialValue: u.isStudent)
            _isTeacher = State(initialValue: u.isTeacher)
            _chronicDiseases = State(initialValue: u.chronicDiseases)
            _medicalRestrictions = State(initialValue: u.medicalRestrictions)
            _medicaments = State(initialValue: u.medicaments)
            _objectives = State(initialValue: u.objectives)
            _physicalCondition = State(initialValue: u.physicalCondition)
            _specialNeeds = State(initialValue: u.specialNeeds)
            _birthDate = State(initialValue: u.birthDate)
            _teachers = State(initialValue: u.teachers)
        } else {
            _id = State(initialValue: userId)
            _name = State(initialValue: "")
            _surname = State(initialValue: "")
            _cellPhone = State(initialValue: "")
            _email = State(initialValue: "")
            _gender = State(initialValue: "Male")
            _goals = State(initialValue: "")
            _isAdministrator = State(initialValue: false)
            _isStudent = State(initialValue: true)
            _isTeacher = State(initialValue: false)
            _chronicDiseases = State(initialValue: "")
            _medicalRestrictions = State(initialValue: "")
            _medicaments = State(initialValue: "")
            _objectives = State(initialValue: "")
            _physicalCondition = State(initialValue: "")
            _specialNeeds = State(initialValue: "")
            _birthDate = State(initialValue: Date.now.toISO8601String)
            _teachers = State(initialValue: [])
        }
    }

    var body: some View {
        ZStack {
            Form {
                Section(header: Text("Basic information")) {
                    //TextField("ID", text: $id)
                    LabeledContent("Name:") {
                        TextField("Name", text: $name)
                    }
                    LabeledContent("Surname:") {
                        TextField("Surname", text: $surname)
                    }

                    LabeledContent("Email:") {
                        TextField("Email", text: $email)
                    }

                    LabeledContent("Cell phone:") {
                        TextField("Cell phone", text: $cellPhone)
                    }

                    Picker("Gender", selection: $gender) {
                        Text("Male").tag("Male")
                        Text("Female").tag("Female")
                    }

                }
                Section(header: Text("Medical status")) {
                    LabeledContent("Chronic Diseases:") {
                        TextField("Chronic Diseases", text: $chronicDiseases)
                    }
                    LabeledContent("Medical restrictions:") {
                        TextField(
                            "Medical restrictions",
                            text: $medicalRestrictions
                        )
                    }
                    LabeledContent("Medicaments:") {
                        TextField("Medicaments", text: $medicaments)
                    }

                    LabeledContent("Special needs:") {
                        TextField("Special needs", text: $specialNeeds)
                    }
                }
                Section(header: Text("Objectives and goals")) {
                    LabeledContent("Objectives:") {
                        TextField("Objectives", text: $objectives)
                    }

                    LabeledContent("Goals:") {
                        TextField("Goals", text: $goals)
                    }

                    LabeledContent("Physical condition:") {
                        TextField(
                            "Physical condition",
                            text: $physicalCondition
                        )
                    }

                }

                Button("Save") {
                    let user = User(
                        id: id,
                        name: name,
                        surname: surname,
                        chronicDiseases: chronicDiseases,
                        email: email,
                        cellPhone: cellPhone,
                        gender: gender,
                        goals: goals,
                        isAdministrator: isAdministrator,
                        isStudent: isStudent,
                        isTeacher: isTeacher,
                        medicalRestrictions: medicalRestrictions,
                        medicaments: medicaments,
                        objectives: objectives,
                        physicalCondition: physicalCondition,
                        specialNeeds: specialNeeds,
                        birthDate: birthDate,
                        teachers: teachers
                    )
                    user.save(id: id)
                    snackBarMessage = "User saved"

                }
                .frame(maxWidth: .infinity)
            }
            SnackBar(message: $snackBarMessage)
        }
    }
}

#Preview {
    UserEditorScreen(userId: "")
}
