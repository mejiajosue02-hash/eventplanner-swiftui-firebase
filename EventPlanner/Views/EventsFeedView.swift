import SwiftUI

struct EventsFeedView: View {
    @ObservedObject var eventsVM: EventsViewModel
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Categoría", selection: $eventsVM.selectedCategory) {
                    Text("Todas").tag(EventCategory?.none)
                    ForEach(EventCategory.allCases) { category in
                        Text(category.rawValue).tag(EventCategory?.some(category))
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if eventsVM.isLoading && eventsVM.events.isEmpty {
                    Spacer()
                    ProgressView("Cargando eventos...")
                    Spacer()
                } else if eventsVM.filteredEvents.isEmpty {
                    ContentUnavailableView(
                        "Sin eventos disponibles",
                        systemImage: "calendar.badge.exclamationmark",
                        description: Text("No hay eventos registrados en esta categoría.")
                    )
                } else {
                    List(eventsVM.filteredEvents) { event in
                        NavigationLink(destination: EventDetailView(event: event, eventsVM: eventsVM)) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(event.title)
                                        .font(.headline)
                                    Spacer()
                                    Text(event.category.rawValue)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.indigo.opacity(0.15))
                                        .cornerRadius(8)
                                }
                                Text(event.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text("Cupos disponibles: \(event.availableSpots) / \(event.maxCapacity)")
                                    .font(.caption)
                                    .foregroundStyle(event.isFull ? .red : .green)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Próximos Eventos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Salir") { authVM.logout() }
                }
            }
            .alert("Error", isPresented: $eventsVM.showError) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(eventsVM.errorMessage ?? "")
            }
        }
    }
}