//
//  MyContent.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import FirebaseFirestore
import Foundation

class MyContent {

    static let shared = MyContent()

    static func save<Obj: Codable & Identifiable>(
        path: String,
        data: Obj
    ) async throws {
        let collectionRef = Firestore.firestore().collection(path)
        let doc = collectionRef.document(data.id as! String)
        try doc.setData(from: data, merge: true)
    }

    static func delete(
        path: String,
        id: String,
        done: (()->Void)? = nil
    ) async throws {
        let db = Firestore.firestore().collection(path)
        let doc = db.document(id)
        try await doc.delete()
        done?()

    }

    static func load<Obj: Codable>(path: String, filter: Filter? = nil)
        async throws
        -> [Obj]
    {

        var objs = [Obj]()
        let db = Firestore.firestore()

        var query: Query? = nil

        if let filter = filter {
            query =
                db
                .collection(path)
                .whereFilter(filter)
        } else {
            query =
                db
                .collection(path)

        }

        let querySnapshot = try await query!.getDocuments()

        for doc in querySnapshot.documents {
            let obj = try doc.data(as: Obj.self)
            objs.append(obj)
        }

        return objs

    }

    static func count(path: String, filter: Filter? = nil)  async throws -> Int {

        let query =
            Firestore
            .firestore()
            .collection(path)

        if let filter = filter {
            query.whereFilter(filter)
        }
        
        let countQuery = query.count
        
        let snapshot = try await countQuery.getAggregation(source: .server)
        
        return snapshot.count.intValue

    }

}
