import SwiftUI

struct MainTabView: View {
    @StateObject private var eventsVM = EventsViewModel()

    var body: some View {
        TabView {
            EventsFeedView(eventsVM: eventsVM)
                .tabItem {
                    Label("Eventos", systemImage: "calendar")
                }

            MyEventsView(eventsVM: eventsVM)
                .tabItem {
                    Label("Mis Eventos", systemImage: "person.crop.circle")
                }
        }
        .onAppear { eventsVM.startListening() }
        .onDisappear { eventsVM.stopListening() }
    }
}