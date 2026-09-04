//
//  MesurementExplicationSheet.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 24/8/26.
//

import SwiftUI

struct MesurementExplicationSheet: View {
    @Environment(\.dismiss) var dismiss

    let information: LocalizedStringKey =
        "The information gathered here allows you to track two important health metrics: Body Mass Index and body fat percentage. **We always recommend consulting your doctor to evaluate the results derived from this information**. Calculations are based on height and weight. We then apply formulas found in reference sources —such as Wikipedia—regarding Body Mass Index and body fat percentage. Measurements or calculations provided by this application should never be used to make decisions such as medical diagnoses."

    var body: some View {
        Text(information)
            .padding()
        Button("Ok") {
            dismiss()
        }
        .background(
            RoundedRectangle(cornerRadius: 4)
                .inset(by: -8)
                .stroke(Color.blue, lineWidth: 2)
            
        )
        .padding()

    }
}

#Preview {
    MesurementExplicationSheet()
}
