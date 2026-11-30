import SwiftUI

struct ShortcutHelp: View {
    var body: some View {
        List {
            Text("In Shortcuts, open Automation and add a Charger automation.")
            Text("Select Is Disconnected and Run Immediately.")
            Text("Add the Start StandIn action, then save the automation.")
            Text("iOS controls whether an app can open while your iPhone is locked.")
                .foregroundStyle(.secondary)
        }
        .navigationTitle("Open when unplugged")
    }
}
