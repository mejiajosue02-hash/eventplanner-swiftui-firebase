import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var isRegisterMode = false
    @State private var name = ""
    @State private var organization = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(isRegisterMode ? "Datos del Perfil" : "Credenciales")) {
                    if isRegisterMode {
                        TextField("Nombre completo", text: $name)
                        TextField("Organización o rol", text: $organization)
                    }
                    TextField("Correo electrónico", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    SecureField("Contraseña", text: $password)
                }

                Section {
                    Button {
                        Task {
                            if isRegisterMode {
                                await authVM.register(
                                    name: name,
                                    organization: organization,
                                    email: email,
                                    password: password
                                )
                            } else {
                                await authVM.login(email: email, password: password)
                            }
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if authVM.isLoading {
                                ProgressView()
                            } else {
                                Text(isRegisterMode ? "Crear Cuenta" : "Iniciar Sesión")
                                    .bold()
                            }
                            Spacer()
                        }
                    }
                    .disabled(authVM.isLoading)
                }

                Section {
                    Button(isRegisterMode ? "¿Ya tienes cuenta? Inicia sesión" : "¿No tienes cuenta? Regístrate") {
                        isRegisterMode.toggle()
                    }
                }
            }
            .navigationTitle("EventPlanner")
            .alert("Atención", isPresented: $authVM.showError) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(authVM.errorMessage ?? "Ocurrió un error inesperado.")
            }
        }
    }
}