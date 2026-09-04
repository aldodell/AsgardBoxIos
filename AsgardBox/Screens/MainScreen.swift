//
//  ContentView.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import SwiftUI

struct MainScreen: View {

    @State var showRegistrationDialog = false
    @State var goToAccountCenter = false

    var body: some View {

        NavigationStack {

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
            .navigationDestination(isPresented: $goToAccountCenter) {
                AccountCenterScreen2()
            }
            .task {
                /*
                if User.userId == nil {
                    showRegistrationDialog = true
                }
                 */
            }
        }
        .alert(
            "Registration required: To take advantage of this application's potential, you need to register. It is very simple and takes very little time. We invite you to please consider registering now. Registration is free.",
            isPresented: $showRegistrationDialog
        ) {
            Button("Go to accounts center") {
                goToAccountCenter = true
            }
        }

    }

}

#Preview {
    MainScreen()
}
