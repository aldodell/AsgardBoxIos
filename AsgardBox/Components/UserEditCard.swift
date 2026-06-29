//
//  UserCard.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 8/6/26.
//

import SwiftUI

struct UserEditCard: View {

    @Binding var users: [User]
    @State var selectedUser: User
    @State private var snackBarMessage = ""

    init(_ users: Binding<[User]>, selectedUser: User) {
        self._users = users
        self.selectedUser = selectedUser

    }

    var body: some View {
        SnackBar2($snackBarMessage) {
            Card {

                Text("\(selectedUser.surname) \(selectedUser.name)")
                Toggle("Is student", isOn: $selectedUser.isStudent)
                Toggle("Is teacher", isOn: $selectedUser.isTeacher)
                Toggle("Is administrator", isOn: $selectedUser.isAdministrator)

                Divider()
                Text("Teachers")
                    .font(.title3)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(users, id: \.self) { teacher in
                    Toggle(
                        "\(teacher.surname) \(teacher.name)",
                        isOn: Binding<Bool>(
                            get: {
                                selectedUser.teachers.contains(teacher.id)
                            },
                            set: { newValue in
                                if newValue {
                                    if !selectedUser.teachers.contains(
                                        teacher.id
                                    ) {
                                        selectedUser.teachers.append(teacher.id)
                                    }
                                } else {
                                    selectedUser.teachers.removeAll {
                                        $0 == teacher.id
                                    }
                                }
                            }
                        )
                    )
                    .padding(.leading, 20)
                }

                Divider()

                Button("Update") {
                    Task {
                        do {
                            try await MyContent.save(
                                path: Paths.Firestore.users,
                                data: selectedUser
                            )

                            snackBarMessage = "Saved!"
                        } catch {
                            let m =
                                "Error \(error) intentando actualizar el usuario"
                            print(m)
                            snackBarMessage = m

                        }
                    }
                }
                .buttonStyle(.borderedProminent)

            }
           
        }
    }
}

#Preview {

    @Previewable @State var users = [
        User(
            id: "1",
            name: "Anonymous 1",
            surname: "Anonymous 1",
            chronicDiseases: "",
            email: "",
            cellPhone: "",
            gender: "Male",
            goals: "",
            isAdministrator: true,
            isStudent: true,
            isTeacher: true,
            medicalRestrictions: "",
            medicaments: "",
            objectives: "",
            physicalCondition: "",
            specialNeeds: "",
            birthDate: "",
            teachers: ["2", "3"],
        ),

        User(
            id: "2",
            name: "Anonymous 2",
            surname: "Anonymous 2",
            chronicDiseases: "",
            email: "",
            cellPhone: "",
            gender: "Male",
            goals: "",
            isAdministrator: true,
            isStudent: true,
            isTeacher: true,
            medicalRestrictions: "",
            medicaments: "",
            objectives: "",
            physicalCondition: "",
            specialNeeds: "",
            birthDate: "",
            teachers: [""],
        ),

        User(
            id: "3",
            name: "Anonymous 3",
            surname: "Anonymous 3",
            chronicDiseases: "",
            email: "",
            cellPhone: "",
            gender: "Male",
            goals: "",
            isAdministrator: true,
            isStudent: true,
            isTeacher: true,
            medicalRestrictions: "",
            medicaments: "",
            objectives: "",
            physicalCondition: "",
            specialNeeds: "",
            birthDate: "",
            teachers: [""],
        ),
    ]

    UserEditCard($users, selectedUser: users.first!)
}
