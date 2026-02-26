import SwiftUI

struct NewTabAddressBarView: View {
    @Bindable var viewModel: BrowserViewModel
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack {
            Button("Cancel") {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.dismissNewTabOverlay()
                }
            }
            .buttonStyle(.plain)

            TextField("Search or enter website name", text: $viewModel.newTabQuery)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .submitLabel(.go)
                .focused($isFocused)
                .accessibilityIdentifier("NewTab.AddressField")
                .onSubmit {
                    handleSubmit()
                }

            Button("Go") {
                handleSubmit()
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canSubmitNewTab)
            .accessibilityIdentifier("NewTab.GoButton")
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(.rect(cornerRadius: 18))
        .onAppear {
            Task { @MainActor in
                isFocused = true
            }
        }
    }

    private func handleSubmit() {
        guard viewModel.canSubmitNewTab else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            viewModel.commitNewTab()
        }
    }
}
