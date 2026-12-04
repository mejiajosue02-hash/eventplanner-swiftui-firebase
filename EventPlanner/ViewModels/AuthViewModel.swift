import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
class AuthViewModel: ObservableObject {
    @Published var currentUser: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false

    private let auth = Auth.auth()
    private let db = Firestore.firestore()

    init() {
        checkSession()
    }

    func checkSession() {
        guard let uid = auth.currentUser?.uid else {
            self.currentUser = nil
            return
        }
        Task {
            await fetchUserProfile(uid: uid)
        }
    }

    func login(email: String, password: String) async {
        guard validateEmail(email), !password.isEmpty else {
            triggerError("Ingresa un correo válido y tu contraseña.")
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await auth.signIn(withEmail: email, password: password)
            await fetchUserProfile(uid: result.user.uid)
        } catch {
            triggerError("Error al iniciar sesión: \(error.localizedDescription)")
        }
    }

    func register(name: String, organization: String, email: String, password: String) async {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            triggerError("El nombre completo es obligatorio.")
            return
        }
        guard !organization.trimmingCharacters(in: .whitespaces).isEmpty else {
            triggerError("La organización o rol es obligatorio.")
            return
        }
        guard validateEmail(email) else {
            triggerError("Ingresa un correo electrónico válido.")
            return
        }
        guard password.count >= 6 else {
            triggerError("La contraseña debe tener al menos 6 caracteres.")
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await auth.createUser(withEmail: email, password: password)
            let profile = UserProfile(
                id: result.user.uid,
                name: name.trimmingCharacters(in: .whitespaces),
                email: email.trimmingCharacters(in: .whitespaces),
                organization: organization.trimmingCharacters(in: .whitespaces),
                createdAt: Date()
            )
            try db.collection("users").document(result.user.uid).setData(from: profile)
            self.currentUser = profile
        } catch {
            triggerError("Error al registrar usuario: \(error.localizedDescription)")
        }
    }

    func logout() {
        do {
            try auth.signOut()
            self.currentUser = nil
        } catch {
            triggerError("No se pudo cerrar sesión: \(error.localizedDescription)")
        }
    }

    private func fetchUserProfile(uid: String) async {
        do {
            let snapshot = try await db.collection("users").document(uid).getDocument()
            self.currentUser = try snapshot.data(as: UserProfile.self)
        } catch {
            triggerError("No se pudo cargar el perfil: \(error.localizedDescription)")
        }
    }

    private func validateEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        return trimmed.contains("@") && trimmed.contains(".")
    }

    private func triggerError(_ message: String) {
        self.errorMessage = message
        self.showError = true
    }
}