//
//  MarketingPicture.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 26/4/26.
//

import FirebaseFirestore
import FirebaseStorage
import Foundation

struct MarketingPicture: Codable, Sendable, Hashable {
    var fileName: String
    var data: Data? = nil

    static func loadAll() async throws -> [MarketingPicture] {

        let fileManager = FileManager.default
        var pictures: [MarketingPicture] = []

        let snapshot =
            try await Firestore
            .firestore()
            .collection(Paths.Firestore.marketingPictures)
            .getDocuments()

        snapshot.documents.forEach { doc in

            print("Revisando \(doc.documentID)")

            let fileName = doc.documentID
            let storePath = "\(Paths.Storage.marketingPictures)/\(fileName)"
            let localPath = fileManager.urls(
                for: .cachesDirectory,
                in: .userDomainMask
            )[0].appendingPathComponent("/\(fileName)")

            if !fileManager.fileExists(atPath: localPath.path) {

                print(
                    "No se ha descargado el archivo antes... procedemos a descargar \(localPath.path)"
                )

                let ref = FirebaseStorage
                    .Storage
                    .storage()
                    .reference(withPath: storePath)

                ref.write(toFile: localPath) { url, error in
                    print(url as Any, error as Any)

                    if error == nil {
                        let data = fileManager.contents(atPath: url!.path())
                        pictures.append(.init(fileName: fileName, data: data))
                    }

                }

            } else {
                let data = fileManager.contents(atPath: localPath.path)
                pictures.append(.init(fileName: fileName, data: data))
            }

        }

        return pictures

    }

}
