import SwiftUI

@main
struct Pale_In_ComparisonApp: App {
    @NSApplicationDelegateAdaptor(Pale.self) private var pale

    var body: some Scene {
        MenuBarExtra("Pale", systemImage: "circle.lefthalf.filled") {
            ContentView(pale: pale)
        }
        .menuBarExtraStyle(.window)
    }
}
