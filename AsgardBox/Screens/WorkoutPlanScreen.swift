//
//  MyPlan.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import FirebaseFirestore
import SwiftUI

struct WorkoutPlanScreen: View {

    @State private var workoutPlans: [WorkoutPlan]

    init() {
        self.workoutPlans = []
    }

    var body: some View {

        ScrollView {
            VStack {
                if workoutPlans.count == 0 {
                    Text(
                        "The routines assigned by your instructor during class are shown here."
                    )
                    .padding(8)
                }
                ForEach(workoutPlans, id: \.self) { wp in
                    WorkoutPlanCard(wp)
                }
            }
        }
        .onAppear {
            Task {
                do {
                    let userId = User.userId ?? ""
                    workoutPlans = try await MyContent.load(
                        path: Paths.Firestore.workoutPlans,
                        filter: Filter.whereField(
                            "userId",
                            isEqualTo: userId
                        )
                    )
                } catch {
                    print(error)
                }
            }
        }

    }
}

#Preview {
    // WorkoutPlanScreen()
}
