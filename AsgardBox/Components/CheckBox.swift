//
//  CheckBox.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 4/6/26.
//

import SwiftUI

struct CheckBox: View {

    @State var isChecked: Bool
    @State var text: String

    init(_ text: String, isChecked: Bool = false) {
        self.text = text
        self.isChecked = isChecked
    }

    var body: some View {
        HStack {
            Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                .font(.title2)
                .foregroundColor(isChecked ? .blue : .secondary)
            Text(text)
            Spacer()
        }
        
    }
}

#Preview {
    CheckBox("Abc", isChecked: true).padding()
    CheckBox("Abc", isChecked: false).padding()
}
