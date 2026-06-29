//
//  FloatButton.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import SwiftUI

struct FloatButton<Content: View>: View {

    let action: () -> Void
    let content: Content

    init(

        @ViewBuilder _ content: () -> Content,
        action: @escaping () -> Void,
    ) {
        self.action = action
        self.content = content()
    }

    var body: some View {

        ZStack {
            content

            VStack {
                Spacer()
                HStack {
                    Spacer()

                    Button(action: {
                       action()
                    }) {
                        Image(systemName: "plus")
                            .font(.largeTitle)
                            .foregroundColor(.white)
                            .frame(width: 70, height: 70)
                            .background(Color.blue)
                            .clipShape(Circle())
                            .shadow(radius: 5)
                    }
                    .padding()  // Espaciado del borde
                }

            }
        }

    }
}

#Preview {
    FloatButton {
        Text("Hola mundo")
    } action: {
        print("Hola mundo")
    }
}
