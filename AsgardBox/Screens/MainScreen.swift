//
//  ContentView.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import SwiftUI


struct MainScreen: View {
    var body: some View {

        TabView {
            Tab("Home", systemImage: "house.fill") {
                HomeScreen()
            }
            Tab("Measurements", systemImage: "ruler.fill") {
                MeasurementsScreen()
            }
            Tab("Routines", systemImage: "list.bullet.clipboard") {
                WorkoutPlanScreen()
            }

            Tab("Schedule", systemImage: "calendar") {
                ScheduleScreen()
            }

            Tab("Settings", systemImage: "gear") {
                SetttingsScreen()
            }
        }

    }
}

#Preview {
    MainScreen()
}
