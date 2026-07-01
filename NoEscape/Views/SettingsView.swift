import SwiftUI
import SwiftData
import FamilyControls

struct SettingsView: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.modelContext) private var modelContext

    // Profilo
    @AppStorage("userName") private var userName = "Marco"

    // Aspetto
    @AppStorage("appTheme") private var themeRaw = AppTheme.system.rawValue

    // Notifiche
    @AppStorage("dailyRemindersEnabled") private var dailyRemindersEnabled = false

    // Onboarding reset
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true

    // Family Controls picker
    @State private var showAppPicker = false
    @State private var pickerSelection: FamilyActivitySelection = FamilyActivitySelection()

    // Data export
    @State private var exportURL: URL? = nil
    @State private var showExportShare = false
    @State private var exportError: String? = nil

    // Data reset confirmation
    @State private var showResetConfirm = false

    var body: some View {
        Form {
            // MARK: Profilo
            Section("Profilo") {
                HStack {
                    Text("Nome")
                    Spacer()
                    TextField("Nome", text: $userName)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.secondary)
                }
            }

            // MARK: Aspetto
            Section("Aspetto") {
                Picker("Tema", selection: $themeRaw) {
                    ForEach(AppTheme.allCases) { theme in
                        Text(theme.title).tag(theme.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }

            // MARK: App bloccate
            Section("App bloccate") {
                Button {
                    pickerSelection = env.familyControls.currentSelection()
                    showAppPicker = true
                } label: {
                    HStack {
                        Text("Gestisci app")
                            .foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                }
            }

            // MARK: Notifiche
            Section("Notifiche") {
                Toggle("Promemoria giornalieri (08:00 / 18:00)", isOn: $dailyRemindersEnabled)
                    .onChange(of: dailyRemindersEnabled) { _, newValue in
                        Task {
                            if newValue {
                                _ = await env.notifications.requestAuthorization()
                                await env.notifications.scheduleDailyReminders()
                            } else {
                                await env.notifications.cancelAll()
                            }
                        }
                    }
            }

            // MARK: Dati
            Section("Dati") {
                // Export
                Button {
                    prepareExport()
                } label: {
                    Label("Esporta dati", systemImage: "square.and.arrow.up")
                }
                if let url = exportURL {
                    ShareLink(item: url, subject: Text("NoEscape – Export"), message: Text("Exported tasks")) {
                        Label("Condividi file JSON", systemImage: "doc.text")
                            .foregroundStyle(.blue)
                    }
                }
                if let err = exportError {
                    Text(err)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                // Reset
                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Label("Reset dati", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Impostazioni")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showAppPicker, onDismiss: {
            env.familyControls.save(pickerSelection)
        }) {
            NavigationStack {
                FamilyActivityPicker(selection: $pickerSelection)
                    .navigationTitle("App bloccate")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Fine") {
                                showAppPicker = false
                            }
                        }
                    }
            }
        }
        .confirmationDialog(
            "Sei sicuro di voler resettare tutti i dati? Questa azione non può essere annullata.",
            isPresented: $showResetConfirm,
            titleVisibility: .visible
        ) {
            Button("Reset", role: .destructive) {
                performReset()
            }
            Button("Annulla", role: .cancel) {}
        }
    }

    // MARK: - Helpers

    private func prepareExport() {
        exportError = nil
        exportURL = nil
        do {
            let tasks = try modelContext.fetch(FetchDescriptor<TaskItem>())
            let data = try DataExporter.jsonData(from: tasks)
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("noescape-export.json")
            try data.write(to: url)
            exportURL = url
        } catch {
            exportError = "Esportazione fallita: \(error.localizedDescription)"
        }
    }

    @MainActor
    private func performReset() {
        do {
            try DataReset.wipe(context: modelContext)
            var store = SelectionStore()
            store.selection = FamilyActivitySelection()
            store.shouldBlock = false
            env.restrictions.clear()
            Haptics.success()
            hasCompletedOnboarding = false
        } catch {
            exportError = "Reset fallito: \(error.localizedDescription)"
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: ModelContainer.noEscapeSchema,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    NavigationStack {
        SettingsView()
    }
    .environment(AppEnvironment(context: container.mainContext))
    .modelContainer(container)
}
