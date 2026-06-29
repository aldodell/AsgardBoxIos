//
//  Setttings.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import SwiftUI

struct SetttingsScreen: View {
    var body: some View {
        NavigationStack {

            Text("Settings")
                .font(.largeTitle)
            Divider()

            NavigationLink(destination: AccountCenterScreen()) {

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
            
            
            if(theUser?.isTeacher ?? false) {
                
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
            
            
            if(theUser?.isAdministrator ?? false) {
                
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

    }
}

#Preview {
    SetttingsScreen()
}
