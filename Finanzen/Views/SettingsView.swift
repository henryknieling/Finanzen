import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Darstellung") {
                    Picker(selection: $viewModel.theme) {
                        ForEach(AppTheme.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    } label: {
                        Label("Erscheinungsbild", systemImage: "circle.lefthalf.filled")
                    }
                }
                Section {
                    Toggle(isOn: $viewModel.monthlyReminderEnabled) {
                        Label("Monatsbudget erinnern", systemImage: "bell.badge")
                    }
                } header: {
                    Text("Erinnerungen")
                } footer: {
                    Text("Erinnert dich am Monatsersten um 9 Uhr daran, dein Budget festzulegen.")
                }
                Section("Allgemein") {
                    LabeledContent {
                        Text("Euro (€)")
                    } label: {
                        Label("Währung", systemImage: "eurosign.circle")
                    }
                    LabeledContent {
                        Text(Locale.current.localizedString(forLanguageCode: Locale.current.language.languageCode?.identifier ?? "de")?.capitalized ?? "Deutsch")
                    } label: {
                        Label("Sprache", systemImage: "globe")
                    }
                }
            }
            .navigationTitle("Einstellungen")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
