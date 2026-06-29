//
//  RoutineCard.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 3/5/26.
//

import SwiftUI

extension View {
    @ViewBuilder func hidden(_ shouldHide: Bool) -> some View {
        if shouldHide {
            self.hidden()
        } else {
            self
        }
    }
}

struct WorkoutPlanEditorCard: View {

    @State var workoutPlan: WorkoutPlan
    @State var routines: [String]
    @State var exercises: [String]
    @State var workoutPlansTemplates: [WorkoutPlansTemplate]
    @State var selectedRoutine: String
    @State var selectedExercise: String
    @State var days: [Bool]

    @State private var excersise = ""
    @State private var series = 1.0
    @State private var repetitions = 1.0
    @State private var isEditing = true
    @State private var intensity = ""
    @State private var instructions = ""
    @State private var namesOrNumbers = true  //true = names

    @State private var showDeleteDialog = false
    @State private var showCard = true
    @State private var snackBarMessageCallBack: (String) -> Void
    private let daysIds = 0...13
    private let daysAsNumbers = (1...14).map(String.init)
    private let daysAsName =
        Calendar.current.weekdaySymbols + Calendar.current.weekdaySymbols

    init(
        workoutPlansTemplates: [WorkoutPlansTemplate],
        workoutPlan: WorkoutPlan,
        isEditing: Bool = true,
        snackBarMessageCallBack: @escaping (String) -> Void = { _ in
        }
    ) {
        self.workoutPlansTemplates = workoutPlansTemplates
        self.routines = []
        self.exercises = []
        self.workoutPlan = workoutPlan
        self.selectedRoutine = workoutPlan.routine
        self.selectedExercise = workoutPlan.name_es
        self.isEditing = isEditing
        self.instructions = workoutPlan.instructions
        self.intensity = workoutPlan.intensity
        self.series = Double(workoutPlan.series)
        self.repetitions = Double(workoutPlan.repetitions)
        self.days = workoutPlan.days
        self.snackBarMessageCallBack = snackBarMessageCallBack

    }

    func loadExercises(routine: String) {
        exercises.removeAll()
        workoutPlansTemplates.forEach {
            w in
            if w.routine == routine {
                if !exercises.contains(w.name_es) {
                    exercises.append(w.name_es)
                }
            }
        }
        exercises.sort()
        selectedExercise = exercises.first ?? ""

    }

    var body: some View {

        Card {

            //Selector de rutinas
            LabeledContent("Routine") {
                Picker("Routine", selection: $selectedRoutine) {
                    ForEach(routines, id: \.self) { routine in
                        Text(routine).tag(routine)
                    }
                }
                .disabled(!isEditing)
                .onChange(of: selectedRoutine) {
                    loadExercises(routine: selectedRoutine)
                }
            }

            LabeledContent("Exercises") {
                Picker("Exercises", selection: $selectedExercise) {
                    ForEach(exercises, id: \.self) { exercise in
                        Text(exercise).tag(exercise)
                    }
                }
            }

            Text("Series: \(Int(series))")
            Slider(value: $series, in: 1...10, step: 1)
                .disabled(!isEditing)

            Text("Repetitions: \(Int(repetitions))")

            Slider(value: $repetitions, in: 1...10, step: 1)

                .disabled(!isEditing)

            Text("Intensity")
                .frame(maxWidth: .infinity, alignment: .leading)

            Picker("Intensity", selection: $intensity) {

                Button(
                    "High"
                ) {
                    intensity = Intensity.HIGH
                }
                .tag(
                    Intensity.HIGH
                )

                Button(
                    "Medium"
                ) {
                    intensity = Intensity.MEDIUM
                }
                .tag(
                    Intensity.MEDIUM
                )

                Button(
                    "Low"
                ) {
                    intensity = Intensity.LOW
                }
                .tag(
                    Intensity.LOW
                )
            }
            .pickerStyle(.segmented)
            .disabled(!isEditing)

            Rectangle()
                .frame(height: 5)  // Grosor de 5 puntos
                .foregroundColor(.gray)

            Text("Instructions")
                .frame(maxWidth: .infinity, alignment: .leading)

            TextField("Instructions", text: $instructions, axis: .vertical)
                .disabled(!isEditing)

            VStack {

                Rectangle()
                    .frame(height: 5)  // Grosor de 5 puntos
                    .foregroundColor(.gray)

                Toggle("Days (names or numbers)", isOn: $namesOrNumbers)

                Divider().frame(height: 8)

                ForEach(daysIds, id: \.self) { dayId in
                    let d =
                        namesOrNumbers
                        ? daysAsName[dayId] : daysAsNumbers[dayId]

                    Spacer()
                        .frame(height: 20)
                    Toggle(d, isOn: $days[dayId])

                }

            }

            HStack {

                Spacer()

                Button("Save") {

                    let w = WorkoutPlan(
                        id: workoutPlan.id,
                        userId: workoutPlan.userId,
                        name_es: selectedExercise,
                        name_us: "",
                        intensity: intensity,
                        series: Int(series),
                        repetitions: Int(repetitions),
                        timestamp: 0,
                        instructions: instructions,
                        routine: selectedRoutine,
                        days: days
                    )

                    Task {
                        do {
                            try await MyContent.save(
                                path: Paths.Firestore.workoutPlans,
                                data: w
                            )

                            snackBarMessageCallBack("Saved!")

                        } catch {
                            print(error)
                        }
                    }
                }

                Spacer()

                Button("Delete") {

                    showDeleteDialog = true

                }

                .confirmationDialog(
                    "Are you sure?",
                    isPresented: $showDeleteDialog,
                    titleVisibility: .visible
                ) {

                    Button("Delete", role: .destructive) {

                        Task {
                            try await MyContent.delete(
                                path: Paths.Firestore.workoutPlans,
                                id: workoutPlan.id
                            ) {
                                showCard = false
                                snackBarMessageCallBack("Deleted!")
                            }

                        }

                    }

                    Button("Cancel", role: .cancel) {}

                } message: {
                    Text("This action can't be undone!")
                }

                Spacer()

            }

        }  // Del card
        .padding()
        .onAppear {
            //Detectmos las rutinas
            workoutPlansTemplates.forEach { w in
                if !routines.contains(w.routine) {
                    routines.append(w.routine)
                }
            }
            selectedRoutine = workoutPlan.routine
            loadExercises(routine: selectedRoutine)
            selectedExercise = workoutPlan.name_es
            instructions = workoutPlan.instructions
            intensity = workoutPlan.intensity
            series = Double(workoutPlan.series)
            repetitions = Double(workoutPlan.repetitions)
        }
        .hidden(!showCard)

    }  // Del view

}

#Preview {

    let w1 = WorkoutPlan(
        id: "x",
        userId: "x",
        name_es: "rutina 1",
        name_us: "routine 1",
        intensity: Intensity.MEDIUM,
        series: 1,
        repetitions: 1,
        timestamp: 0,
        instructions: "nada",
        routine: "x",
        days: (0...13).map { _ in false }
    )
    let ws = [w1]
    let r = "rutina 1"
    let rts: [WorkoutPlansTemplate] = []

    WorkoutPlanEditorCard(
        workoutPlansTemplates: rts,
        workoutPlan: w1
    )

}
