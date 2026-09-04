//
//  AuthenticationView.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 30/8/26.
//

import SwiftUI
import AuthenticationServices

struct AuthenticationView: View {
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        ZStack {
            NavigationView {
                VStack(spacing: 24) {
                    Spacer()
                    
                    // Encabezado dinámico
                    Text(viewModel.isSignUp ? "Create an account" : "Welcome")
                        .font(.largeTitle)
                        .bold()
                    
                    // Campos de Texto Correo/Contraseña
                    VStack(spacing: 16) {
                        TextField("Email", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        
                        SecureField("Password", text: $viewModel.password)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Botón Principal Correo
                    Button(action: { viewModel.handleEmailAction() }) {
                        Text(viewModel.isSignUp ? "Sign up" : "Sign in")
                            .foregroundColor(.white)
                            .font(.headline)
                            .frame(maxWidth: 100)
                            .frame(height: 55)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Divisor
                    HStack {
                        VStack { Divider() }
                        Text("or continue with").font(.footnote).foregroundColor(.gray)
                        VStack { Divider() }
                    }
                    .padding(.horizontal)
                    
                    // BOTONES SOCIALES (Apple y Google)
                    VStack(spacing: 12) {
                        // Apple Button Nativo
                        SignInWithAppleButton(
                            .signIn,
                            onRequest: viewModel.prepareAppleRequest,
                            onCompletion: viewModel.handleAppleResult
                        )
                        .signInWithAppleButtonStyle(.black)
                        .frame(height: 50)
                        .cornerRadius(12)
                        
                        // Google Button Personalizado
                        Button(action: { viewModel.signInWithGoogle() }) {
                            HStack {
                                
                                Image("google")
                                //Image(systemName: "g.circle.fill") // Reemplazar por logo de Google oficial en assets
                                 //   .font(.title2)
                                Text("Continue with Google")
                                    .font(.headline)
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Cambiar entre Login y Registro
                    Button(action: { withAnimation { viewModel.isSignUp.toggle() } }) {
                        HStack {
                            Text(viewModel.isSignUp ? "Do you already have an account?" : "Don't have an account?")
                            Text(viewModel.isSignUp ? "Sign in" : "Sign up")
                                .bold()
                        }
                        .foregroundColor(.blue)
                        .font(.subheadline)
                    }
                    .padding(.bottom, 20)
                }
                .navigationBarHidden(true)
                .alert(isPresented: $viewModel.showError) {
                    Alert(title: Text("Error"), message: Text(viewModel.errorMessage), dismissButton: .default(Text("OK")))
                }
                // Alerta informativa si se registra satisfactoriamente mediante Correo
                .alert(isPresented: $viewModel.verificationEmailSent) {
                    Alert(
                        title: Text("Check your email"),
                        message: Text("We have sent a confirmation link to \(viewModel.email). Please, check it before continuing"),
                        dismissButton: .default(Text("Ok"))
                    )
                }
            }
            
            // Pantalla de Carga tras acciones de red
            if viewModel.isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                ProgressView()
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(12)
            }
        }
    }
}

// Preview corporativo para Xcode Canvas
struct AuthenticationView_Previews: PreviewProvider {
    static var previews: some View {
        AuthenticationView()
    }

}
