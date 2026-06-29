//
//  UserScreen.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 17/6/26.
//

import FirebaseFirestore
import SwiftUI

struct UserScreen: View {

    @State var students: [User] = []
    @State var selectedStudent: User = User.anonymous

    var body: some View {
        Picker("Students", selection: $selectedStudent) {
            ForEach(students, id: \.self) { student in
                Text("\(student.name) \(student.surname)").tag(student.id)
            }
        }

        ScrollView {
            VStack(alignment: .leading) {

                Text("\(selectedStudent.name) \(selectedStudent.surname)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .border(.red)
                    .textFieldStyle(.roundedBorder)

                Text("Objectives: \(selectedStudent.objectives)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textFieldStyle(.roundedBorder)
                    .border(.red)

                Text("Goals: \(selectedStudent.goals)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textFieldStyle(.roundedBorder)
                    .border(.red)

                Text("Physical condition: \(selectedStudent.physicalCondition)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textFieldStyle(.roundedBorder)
                    .border(.red)

                Text("Chronic diseases: \(selectedStudent.chronicDiseases)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textFieldStyle(.roundedBorder)
                    .border(.red)

                Text(
                    "Medical restrictions: \(selectedStudent.medicalRestrictions)"
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .textFieldStyle(.roundedBorder)
                .border(.red)

                Text("Medicaments: \(selectedStudent.medicaments)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textFieldStyle(.roundedBorder)
                    .border(.red)

                Text("Special needs: \(selectedStudent.specialNeeds)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textFieldStyle(.roundedBorder)
                    .border(.red)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            Task {
                do {

                    let id = theUser!.id

                    let filter = Filter.whereField(
                        "teachers",
                        arrayContains: id
                    )

                    students = try await MyContent.load(
                        path: Paths.Firestore.users,
                        filter: filter
                    )

                    if !students.isEmpty {
                        selectedStudent = students.first!
                    }

                } catch {
                    print(error)
                }

            }

        }
    }
}

#Preview {
    //UserScreen()
}
