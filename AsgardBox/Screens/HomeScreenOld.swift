//
//  Inicio.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import SwiftUI

struct HomeScreen: View {
    @State var marketingPictures: [MarketingPicture] = []
    @State private var welcomeMessage = ""

    var body: some View {

        ScrollView {
            LazyVStack {

                
                ForEach(marketingPictures, id: \.self) { marketingPicture in
                    if let data = marketingPicture.data {
                        Image(uiImage: UIImage(data: data)!)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                    }
                }
            }

        }
        .onAppear {
            Task {
                do {
                    let pictures = try await MarketingPicture.loadAll()
                    self.marketingPictures.append(contentsOf: pictures)

                } catch {
                    print(error)
                }
            }

            if let user = theUser {

                if user.gender == "Male" {
                    welcomeMessage.append("Welcome1")
                } else {
                    welcomeMessage.append("Welcome0")
                }

                welcomeMessage.append(" \(user.name) \(user.surname)")

            }

        }
    }
}
