//
//  User.swift
//  Gaudentibus horae
//
//  Created by Aldo Dell Uomini on 26/3/26.
//

import FirebaseAuth
import FirebaseFirestore
import Foundation

/// Custom user for this application (no Firebase user)
nonisolated public struct User: Codable, Sendable, Hashable, Identifiable {

    public var id = UUID().uuidString
    var name: String = ""
    var surname: String = ""
    var chronicDiseases: String = ""
    var email: String = ""
    var cellPhone: String = ""
    var gender: String = ""
    var goals: String = ""
    var isAdministrator: Bool = false
    var isStudent: Bool = true
    var isTeacher: Bool = false
    var medicalRestrictions: String = ""
    var medicaments: String = ""
    var objectives: String = ""
    var physicalCondition: String = ""
    var specialNeeds: String = ""
    var birthDate: String = ""
    var teachers: [String] = []

    static var userId: String? {
        Auth.auth().currentUser?.uid ?? nil
    }

    static let anonymous: User = User(
        id: "1",
        name: "Anonymous",
        surname: "Anonymous",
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
        teachers: [],
    )

    /**
     @param id Firebase user id
     @param result Custom user object. Nil means is not at firestore
     */
    @MainActor
    static func loadUser(id: String, result: @escaping (User?) -> Void) {

        Firestore.firestore()
            .collection(Paths.Firestore.users)
            .document(id)
            .getDocument {
                doc,
                error in

                guard let doc = doc else {
                    return
                }

                if !doc.exists {
                    result(nil)
                    return
                }

                if error == nil {

                    let user = try! doc.data(as: User.self)
                    result(user)

                }

            }
    }

    @MainActor
    func save(id: String) {
        do {
            try Firestore.firestore()
                .collection(Paths.Firestore.users)
                .document(id)
                .setData(from: self)

        } catch let error {
            print(error)
        }

    }

    @MainActor
    func delete() {

        Firestore.firestore()
            .collection(Paths.Firestore.users)
            .document(id)
            .delete()

    }

    static func exists(id: String) async -> Bool {
        var r = false
        do {
            r = try await Firestore.firestore()
                .collection(Paths.Firestore.users)
                .document(id)
                .getDocument()
                .exists

        } catch let error {
            print(error)
        }

        return r
    }
}
