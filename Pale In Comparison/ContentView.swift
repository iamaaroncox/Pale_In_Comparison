import SwiftUI

struct ContentView: View {
    @ObservedObject var pale: Pale
    @State private var lockDate: Date?
    @State private var isConfirming = false

    /// The end of the current lock, or the time picked for the next one, or two hours from now.
    private var lockEnd: Date { pale.config.lockUntil ?? lockDate ?? Date().addingTimeInterval(2 * 3600) }

    private var question: String {
        let length = lockEnd.timeIntervalSinceNow
        if length > Pale.maximumLock { return "Lock for 3 days (maximum)?" }
        let minutes = max(0, Int((length / 60).rounded(.up)))
        return "Lock for \(minutes / 1440) days, \(minutes / 60 % 24) hours and \(minutes % 60) minutes?"
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Pale In Comparison").foregroundStyle(.secondary)
            Toggle("On", isOn: $pale.config.enabled)

            Divider()
            HStack(spacing: 4) {
                preset("Light", PaleSettings(opacity: 0.25, warmth: 0, grain: 0.03, vignette: 0.20))
                preset("Medium", PaleSettings())
                preset("Strong", PaleSettings(opacity: 0.65, warmth: 0, grain: 0.10, vignette: 0.50))
                preset("Night", PaleSettings(opacity: 0.40, warmth: 0.8, grain: 0.03, vignette: 0.40))
            }
            Slider(value: $pale.config.settings.opacity) { Text("Opacity") }
            Slider(value: $pale.config.settings.warmth) { Text("Warmth") }
            Slider(value: $pale.config.settings.grain) { Text("Grain") }
            Slider(value: $pale.config.settings.vignette) { Text("Vignette") }

            Divider()
            // Each case is two rows, so the window keeps its height.
            if isConfirming {
                Label(question, systemImage: "circle.lefthalf.filled").frame(height: 24)
                Divider()
                HStack {
                    Button("Cancel") { isConfirming = false }
                    Button("Confirm") {
                        pale.lock(until: lockEnd)
                        lockDate = nil
                        isConfirming = false
                    }
                    .disabled(!pale.config.canLock)
                }
            } else {
                HStack {
                    Toggle("Lock until", isOn: Binding(
                        get: { pale.config.lockUntil != nil },
                        set: { _ in
                            isConfirming = lockEnd > Date()
                            pale.objectWillChange.send()  // Unchecks the box.
                        }))
                    DatePicker("", selection: Binding(get: { lockEnd }, set: { lockDate = $0 }))
                }
                .frame(height: 24)
                .disabled(!pale.config.canLock)
                Divider()
                Button("Quit") { pale.quit() }
            }
        }
        .disabled(pale.config.lockUntil != nil)
        .padding()
        .frame(width: 320)
    }

    private func preset(_ name: String, _ settings: PaleSettings) -> some View {
        Button { pale.config.settings = settings } label: { Text(name).frame(maxWidth: .infinity) }
    }
}
