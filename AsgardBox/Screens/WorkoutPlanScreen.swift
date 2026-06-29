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
                ForEach(workoutPlans, id: \.self) { wp in
                    WorkoutPlanCard(wp)
                }
            }
        }
        .onAppear {
            Task {
                do {
                    workoutPlans = try await MyContent.load(
                        path: Paths.Firestore.workoutPlans,
                        filter: Filter.whereField(
                            "userId",
                            isEqualTo: User.userId ?? ""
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
