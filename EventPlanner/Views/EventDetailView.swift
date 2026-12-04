import SwiftUI

struct EventDetailView: View {
    let event: Event
    @ObservedObject var eventsVM: EventsViewModel
    @EnvironmentObject var authVM: AuthViewModel

    private var isAttending: Bool {
        guard let uid = authVM.currentUser?.id else { return false }
        return event.attendees.contains(uid)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(event.title)
                    .font(.largeTitle.bold())

                Label(event.category.rawValue, systemImage: "tag.fill")
                    .foregroundStyle(.indigo)

                Label(event.date.formatted(date: .long, time: .shortened), systemImage: "calendar.clock")
                Label(event.location, systemImage: "mappin.and.ellipse")
                Label("Organizado por: \(event.organizerName)", systemImage: "person.fill")

                Divider()

                Text("Descripción")
                    .font(.headline)
                Text(event.description.isEmpty ? "Sin descripción adicional." : event.description)

                Divider()

                HStack {
                    Text("Asistentes confirmados:")
                        .font(.headline)
                    Spacer()
                    Text("\(event.attendees.count) / \(event.maxCapacity)")
                        .bold()
                        .foregroundStyle(event.isFull ? .red : .green)
                }

                if let uid = authVM.currentUser?.id {
                    Button {
                        Task {
                            await eventsVM.toggleRSVP(event: event, userId: uid)
                        }
                    } label: {
                        Text(isAttending ? "Cancelar asistencia" : (event.isFull ? "Cupo lleno" : "Confirmar asistencia"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isAttending ? Color.red : (event.isFull ? Color.gray : Color.indigo))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .disabled(!isAttending && event.isFull)
                }
            }
            .padding()
        }
        .navigationTitle("Detalle del Evento")
        .navigationBarTitleDisplayMode(.inline)
    }
}