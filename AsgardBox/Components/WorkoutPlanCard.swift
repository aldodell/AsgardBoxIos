//
//  WorkoutPlanCard.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 4/6/26.
//

import SwiftUI

struct WorkoutPlanCard: View {

    @State private var namesOrNumbers = true  //true = names
    @State private var workoutPlan: WorkoutPlan

    private let daysIds = 0...13
    private let daysAsNumbers = (1...14).map(String.init)
    private let daysAsName =
        Calendar.current.weekdaySymbols + Calendar.current.weekdaySymbols

    @State private var intensity: String = ""

    init(_ workoutPlan: WorkoutPlan) {
        self.workoutPlan = workoutPlan
    }

    var body: some View {
        Card {
            LabeledContent("Routine") {
                Text(workoutPlan.routine)
            }

            LabeledContent("Exercise") {
                Text(workoutPlan.name_es)
            }

            LabeledContent("Series") {
                Text(String(workoutPlan.series))
            }

            LabeledContent("Repetitions") {
                Text(String(workoutPlan.repetitions))
            }

            LabeledContent("Intensity") {
                Text(intensity)
            }

            LabeledContent("Instructions") {
                Text(String(workoutPlan.instructions))
            }

            Divider()

            Toggle("Days (names or numbers)", isOn: $namesOrNumbers)

            ForEach(daysIds, id: \.self) { dayId in
                let dayText =
                    namesOrNumbers
                    ? daysAsName[dayId] : daysAsNumbers[dayId]

                Spacer()
                    .frame(height: 20)

                CheckBox(dayText, isChecked: workoutPlan.days[dayId])

            }
            .id($namesOrNumbers.wrappedValue)

        }
        .onAppear {

         

            
            switch workoutPlan.intensity {
            case Intensity.LOW:
                intensity = String(localized: "LOW")
                break
            case Intensity.MEDIUM:
                intensity = String(localized: "MEDIUM")
                break
            case Intensity.HIGH:
                intensity = String(localized: "HIGH")
                break
            default:
                intensity = String(localized: "LOW")
            }
             

        }
    }
}

#Preview {
    let w = WorkoutPlan(
        id: "",
        userId: "",
        name_es: "Cardio",
        name_us: "",
        intensity: "Low",
        series: 1,
        repetitions: 1,
        timestamp: 0,
        instructions: "",
        routine: "routine",
        days: [
            true, true, true, true, true, true, true, true, true, true, true,
            true, true, true,
        ]
    )

    WorkoutPlanCard(w)

}
