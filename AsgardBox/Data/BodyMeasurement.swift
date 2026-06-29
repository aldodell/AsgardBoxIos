//
//  Measurement.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 26/4/26.
//

import FirebaseFirestore
import Foundation

struct BodyMeasurement: Codable, Sendable, Identifiable {

    var id: String
    var userId: String
    var weight: Double
    var height: Double
    var bodyFatIndex: Double
    var bodyMassIndex: Double
    var timestamp: Double

    /*
     ["timestamp": 1769456650263, "bodyFatIndex": 10.94954109191895, "userId": Jm4loLovcQg34UVvH69jbH76Osg1, "weight": 45, "bodyMassIndex": 16.52892684936523, "height": 165]
     */

    init(
        id: String,
        userId: String,
        weight: Double,
        height: Double,
        bodyFatIndex: Double,
        bodyMassIndex: Double,
        timestamp: Double
    ) {
        self.id = id
        self.userId = userId
        self.weight = weight
        self.height = height
        self.bodyFatIndex = bodyFatIndex
        self.bodyMassIndex = bodyMassIndex
        self.timestamp = timestamp
    }

    mutating func calculate() {

        var h: Double = height / 100.0
        h *= h

        bodyMassIndex = weight / h

        //https://es.wikipedia.org/wiki/Porcentaje_de_grasa_corporal
        //bfi = 1.39 * imc + 0.16 * edad - 10.34 * genero - 9
        // sexo: 0 mujer, 1 hombre
        let q = theUser?.birthDate.toISO8601Date
        let birthDate = theUser?.birthDate.toISO8601Date?.timeIntervalSince1970 ?? 0
        let k: Double = 365 * 24 * 60 * 60
        let years = (birthDate - Date.now.timeIntervalSinceNow) / k

        bodyFatIndex =
            1.39 * bodyMassIndex + 0.16 * years
            - (10.34 * (theUser?.gender == "male" ? 1 : 0)) - 9

    }

    func save() async throws {
        try await MyContent
            .save(path: Paths.Firestore.measurements, data: self)
    }

    func delete(complete: () -> Void) async throws {
        try await MyContent.delete(path: Paths.Firestore.measurements, id: id)
        complete()
    }

    static func load(userId: String) async throws -> [BodyMeasurement] {
        let r: [BodyMeasurement] = try await MyContent.load(
            path: Paths.Firestore.measurements,
            filter: Filter.whereField("userId", isEqualTo: userId)
        )

        return r
    }

    /*

   mutating func save(done: @escaping (Error?) -> Void) async {

        var ref: DocumentReference? = nil

        do {
            let db =
                Firestore
                .firestore()
                .collection(Paths.Firestore.measurements)

            ref =
                try db
                .addDocument(from: self) { error in
                    if let error = error {
                        done(error)
                    } else {
                        self.id = ref!.documentID
                    }
                }
        } catch {
            print(error)
        }

    }

    func delete(id: String, done: @escaping (Error?) -> Void) {

        Firestore
            .firestore()
            .collection(Paths.Firestore.measurements)
            .document(id)
            .delete { error in
                done(error)
            }

    }

    static func loadByUser(userId: String) async throws -> [BodyMeasurement] {
        let db = Firestore.firestore()
        let measurementsRef = db.collection(Paths.Firestore.measurements)
        let query = measurementsRef.whereFilter(
            Filter.whereField("userId", isEqualTo: userId)
        )
        .order(by: "timestamp")

        let snapshot = try await query.getDocuments()

        var result: [BodyMeasurement] = []
        try snapshot.documents.forEach { doc in
            print(doc.data())
            let m = try doc.data(as: BodyMeasurement.self)
            result.append(m)

        }

        return result
    }
     */

}
