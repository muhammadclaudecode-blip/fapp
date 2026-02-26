import SwiftUI

struct ConversationView: View {
    @Bindable var viewModel: ConversationViewModel
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageBubbleView(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _, _ in
                        if let lastID = viewModel.messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                }

                Divider()

                VStack(spacing: 16) {
                    Text(viewModel.state.displayText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .animation(.easeInOut, value: viewModel.state)

                    PushToTalkButton(
                        isRecording: viewModel.state == .recording,
                        isDisabled: !viewModel.state.allowsRecording,
                        onPress: { viewModel.startRecording() },
                        onRelease: { viewModel.stopRecordingAndProcess() }
                    )
                }
                .padding()
                .background(.ultraThinMaterial)
            }
            .navigationTitle("fapp")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(viewModel: viewModel)
            }
        }
        .task {
            await viewModel.setupAudio()
            viewModel.startSession()
        }
        .onDisappear {
            viewModel.endSession()
        }
    }
}
