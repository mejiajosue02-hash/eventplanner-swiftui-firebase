import SwiftUI

struct MyEventsView: View {
    @ObservedObject var eventsVM: EventsViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showCreateSheet = false

    private var myOrganizedEvents: [Event] {
        guard let uid = authVM.currentUser?.id else { return [] }
        return eventsVM.events.filter { $0.organizerId == uid }
    }

    var body: some View {
        NavigationStack {
            List {
                if myOrganizedEvents.isEmpty {
                    Text("Aún no has creado ningún evento.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(myOrganizedEvents) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.title).font(.headline)
                            Text("Confirmados: \(event.attendees.count) / \(event.maxCapacity)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            let event = myOrganizedEvents[index]
                            Task { await eventsVM.deleteEvent(event) }
                        }
                    }
                }
            }
            .navigationTitle("Mis Eventos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateEventView(eventsVM: eventsVM)
            }
        }
    }
}

struct CreateEventView: View {
    @ObservedObject var eventsVM: EventsViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var description = ""
    @State private var category: EventCategory = .academico
    @State private var location = ""
    @State private var date = Date()
    @State private var maxCapacity = 20

    var body: some View {
        NavigationStack {
            Form {
                Section("Información General") {
                    TextField("Título del evento", text: $title)
                    TextField("Descripción", text: $description, axis: .vertical)
                    Picker("Categoría", selection: $category) {
                        ForEach(EventCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }

                Section("Logística y Cupo") {
                    TextField("Lugar o enlace virtual", text: $location)
                    DatePicker("Fecha y hora", selection: $date, in: Date()...)
                    Stepper("Capacidad máxima: \(maxCapacity)", value: $maxCapacity, in: 1...500)
                }
            }
            .navigationTitle("Nuevo Evento")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        Task {
                            guard let user = authVM.currentUser else { return }
                            let success = await eventsVM.createEvent(
                                title: title,
                                description: description,
                                category: category,
                                location: location,
                                date: date,
                                maxCapacity: maxCapacity,
                                organizer: user
                            )
                            if success { dismiss() }
                        }
                    }
                }
            }
        }
    }
}