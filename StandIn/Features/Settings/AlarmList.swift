import SwiftUI

struct AlarmList: View {
    @Environment(AppState.self) private var app
    @State private var title = ""
    @State private var date = Date.now.addingTimeInterval(CountdownTimer.defaultDuration)

    var body: some View {
        Form {
            Section {
                TextField("Label", text: $title)
                DatePicker("Time", selection: $date, displayedComponents: [.date, .hourAndMinute])
                Button("Schedule alarm") {
                    let fireDate = Calendar.current.dateInterval(of: .minute, for: date)?.start ?? date
                    Task {
                        await app.alarms.add(date: fireDate, title: title)
                        if app.alarms.error == nil { title = "" }
                    }
                }
                .disabled(app.alarms.isAdding)
                if let error = app.alarms.error {
                    Text(error)
                    if error == AlertError.permission.errorDescription {
                        Button("Open Settings") { app.openPermissionSettings() }
                    }
                }
            } header: {
                Text("Schedule an alarm")
            } footer: {
                if !app.alarms.usesAlarmKit {
                    Text("Alarms use notifications and follow your Focus and silent-mode settings.")
                }
            }

            Section("Scheduled alarms") {
                if app.alarms.alarms.isEmpty {
                    Text("No scheduled alarms")
                        .foregroundStyle(.secondary)
                }
                ForEach(app.alarms.alarms) { alarm in
                    HStack {
                        VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                            Text(alarm.title)
                            Text(alarm.date, format: .dateTime.weekday().month().day().hour().minute())
                                .font(Typography.footnote)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Remove", role: .destructive) { app.alarms.stop(alarm) }
                            .buttonStyle(.borderless)
                    }
                }
            }
        }
        .navigationTitle("Alarms")
        .onDisappear { app.alarms.clearError() }
    }
}

#if DEBUG
#Preview("Alarm settings") {
    NavigationStack { AlarmList() }
        .environment(AppState.preview())
}
#endif
