import SwiftUI

@main
struct FappApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var viewModel = ConversationViewModel()

    var body: some View {
        Group {
            if viewModel.hasAPIKey {
                ConversationView(viewModel: viewModel)
            } else {
                SettingsView(viewModel: viewModel)
            }
        }
        .onAppear {
            viewModel.checkAPIKey()
        }
    }
}
