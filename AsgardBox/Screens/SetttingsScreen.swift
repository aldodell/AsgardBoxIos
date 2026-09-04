//
//  Setttings.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import SwiftUI

struct SetttingsScreen: View {

    @State var isTeacher = false
    @State var isAdministrator = false

    var body: some View {
        NavigationStack {

            Text("Settings")
                .font(.largeTitle)
            Divider()

            NavigationLink(destination: AccountCenterScreen2()) {
                //NavigationLink(destination: AuthenticationView()) {

                // Contenido visual del botón
                Image(systemName: "person.crop.circle")  // Icono SF Symbols
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .clipShape(Circle())  // Forma circular
                    .shadow(radius: 4)

                Text("Account center")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            NavigationLink(destination: ProfileScreen()) {
                Image(systemName: "person.badge.shield.exclamationmark.fill")  // Icono SF Symbols
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .clipShape(Circle())  // Forma circular
                    .shadow(radius: 4)

                Text("Profile")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isTeacher  {

                NavigationLink(destination: CoursesAppointments()) {

                    // Contenido visual del botón
                    Image(systemName: "calendar.badge.lock")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .clipShape(Circle())  // Forma circular
                        .shadow(radius: 4)

                    Text("Course appointments")
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                NavigationLink(destination: UserScreen()) {

                    // Contenido visual del botón
                    Image(systemName: "person.2")  // Icono SF Symbols
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .clipShape(Circle())  // Forma circular
                        .shadow(radius: 4)

                    Text("User data")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if isAdministrator {

                NavigationLink(destination: EditUsersScreen()) {

                    // Contenido visual del botón
                    Image(systemName: "person.3")  // Icono SF Symbols
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .clipShape(Circle())  // Forma circular
                        .shadow(radius: 4)

                    Text("User editor")
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                NavigationLink(destination: WorkoutPlanEditorScreen()) {

                    // Contenido visual del botón
                    Image(systemName: "receipt")  // Icono SF Symbols
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .clipShape(Circle())  // Forma circular
                        .shadow(radius: 4)

                    Text("Workout plan editor")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer()
        }
        .padding()
        .onAppear {
            isTeacher = theUser?.isTeacher ?? false
            isAdministrator = theUser?.isAdministrator ?? false
            print("Apareciendo... Hola")
        }

    }
}

#Preview {
    SetttingsScreen()
}
