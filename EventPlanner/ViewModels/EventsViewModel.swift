import Foundation
import FirebaseFirestore

@MainActor
class EventsViewModel: ObservableObject {
    @Published var events: [Event] = []
    @Published var selectedCategory: EventCategory? = nil
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    var filteredEvents: [Event] {
        guard let category = selectedCategory else { return events }
        return events.filter { $0.category == category }
    }

    func startListening() {
        isLoading = true
        listener?.remove()

        listener = db.collection("events")
            .order(by: "date", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                Task { @MainActor in
                    self.isLoading = false
                    if let error = error {
                        self.triggerError("Error en tiempo real: \(error.localizedDescription)")
                        return
                    }
                    guard let documents = snapshot?.documents else { return }
                    self.events = documents.compactMap { try? $0.data(as: Event.self) }
                }
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    func createEvent(
        title: String,
        description: String,
        category: EventCategory,
        location: String,
        date: Date,
        maxCapacity: Int,
        organizer: UserProfile
    ) async -> Bool {
        guard let organizerId = organizer.id else { return false }
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty,
              !location.trimmingCharacters(in: .whitespaces).isEmpty else {
            triggerError("El título y el lugar/enlace son obligatorios.")
            return false
        }
        guard maxCapacity > 0 else {
            triggerError("La capacidad máxima debe ser mayor a 0.")
            return false
        }

        isLoading = true
        defer { isLoading = false }

        let newEvent = Event(
            title: title.trimmingCharacters(in: .whitespaces),
            description: description.trimmingCharacters(in: .whitespaces),
            category: category,
            location: location.trimmingCharacters(in: .whitespaces),
            date: date,
            maxCapacity: maxCapacity,
            organizerId: organizerId,
            organizerName: organizer.name,
            attendees: []
        )

        do {
            try db.collection("events").addDocument(from: newEvent)
            return true
        } catch {
            triggerError("Error al crear el evento: \(error.localizedDescription)")
            return false
        }
    }

    func deleteEvent(_ event: Event) async {
        guard let id = event.id else { return }
        do {
            try await db.collection("events").document(id).delete()
        } catch {
            triggerError("Error al eliminar el evento: \(error.localizedDescription)")
        }
    }

    func toggleRSVP(event: Event, userId: String) async {
        guard let eventId = event.id else { return }
        let isAttending = event.attendees.contains(userId)

        if !isAttending && event.isFull {
            triggerError("El evento ha alcanzado su capacidad máxima.")
            return
        }

        let docRef = db.collection("events").document(eventId)
        do {
            if isAttending {
                try await docRef.updateData([
                    "attendees": FieldValue.arrayRemove([userId])
                ])
            } else {
                try await docRef.updateData([
                    "attendees": FieldValue.arrayUnion([userId])
                ])
            }
        } catch {
            triggerError("No se pudo actualizar tu asistencia: \(error.localizedDescription)")
        }
    }

    private func triggerError(_ message: String) {
        self.errorMessage = message
        self.showError = true
    }
}