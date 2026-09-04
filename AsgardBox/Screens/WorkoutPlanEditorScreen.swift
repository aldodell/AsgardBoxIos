//
//  RoutinesEditorScreen.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import FirebaseFirestore
import SwiftUI

struct WorkoutPlanEditorScreen: View {

    @State private var workoutPlansTemplate: [WorkoutPlansTemplate] = []
    @State private var workoutPlans: [WorkoutPlan]
    @State private var users: [User]
    @State private var selectedUserId: String
    @State private var show: Bool = false
    @State private var scrollPosition = ScrollPosition(id: 0)
    @State private var snackBarMessage = ""

    init() {
        self.workoutPlansTemplate = []
        self.workoutPlans = []
        self.users = []
        self.selectedUserId = ""
    }

    func loadWorkoutPlans() {
        Task {
            do {
                let w: [WorkoutPlan] = try await MyContent.load(
                    path: Paths.Firestore.workoutPlans,
                    filter: Filter.whereField(
                        "userId",
                        isEqualTo: selectedUserId
                    )
                )
                self.workoutPlans.removeAll()
                self.workoutPlans.append(contentsOf: w)
            } catch {
                print("func loadWorkoutPlans(): \(error)")
            }
        }
    }

    var body: some View {
        SnackBar2($snackBarMessage) {
            VStack {
                if show {
                    HStack {

                        //Piucker del USUARIO
                        Picker("User", selection: $selectedUserId) {
                            ForEach(users, id: \.self) { user in
                                Text("\(user.name) \(user.surname)")
                                    .tag(user.id)
                            }
                        }
                        .onChange(of: selectedUserId) {
                            loadWorkoutPlans()
                        }

                        Spacer()

                        Button("Add") {

                            let t = workoutPlansTemplate.first!

                            let w = WorkoutPlan(
                                id: UUID().uuidString,
                                userId: selectedUserId,
                                name_es: t.name_es,
                                name_us: t.name_us,
                                intensity: Intensity.HIGH,
                                series: 1,
                                repetitions: 1,
                                timestamp: 0,
                                instructions: "",
                                routine: t.routine,
                                days: (0...13).map { _ in false }
                            )

                            workoutPlans.insert(w, at: 0)
                            scrollPosition.scrollTo(edge: .top)
                        }

                    }
                    .padding()

                    ScrollView {
                        LazyVStack {
                            ForEach($workoutPlans, id: \.self) { workoutPlan in
                                WorkoutPlanEditorCard(
                                    workoutPlansTemplates: workoutPlansTemplate,
                                    workoutPlan: workoutPlan.wrappedValue,
                                    isEditing: true
                                ) {
                                    m in
                                    snackBarMessage = m
                                }

                            }

                        }
                    }  // ScrollView
                    .scrollPosition($scrollPosition)
                }  //IF
            }  // View
        }
        .onAppear {

            Task {
                do {

                    //Cargamos los usuarios que tengan al usuario actual como "teacher"

                    let id = User.userId ?? "0"

                    self.users = try await MyContent.load(
                        path: Paths.Firestore.users,
                        filter: Filter.whereField(
                            "teachers",
                            arrayContains: id
                        )
                    )

                    // Cargamos los templates
                    self.workoutPlansTemplate =
                        try await MyContent.load(
                            path: Paths.Firestore.workoutPlansTemplate
                        )

                    selectedUserId = self.users.first?.id ?? ""

                    loadWorkoutPlans()

                    show = true

                } catch {
                    print("WorkoutPlanEditorScreen/onAppear: \(error)")
                }
            }

        }
    }
}

#Preview {
    WorkoutPlanEditorScreen()
}
