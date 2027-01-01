import SwiftUI

extension MobileSettings {
    var hashToken: Int {
        var hasher = Hasher()
        hasher.combine(theme)
        hasher.combine(cssTheme)
        hasher.combine(accentColor)
        hasher.combine(baseFontSize)
        hasher.combine(enabledCssSnippets)
        hasher.combine(readableLineLength)
        hasher.combine(strictLineBreaks)
        hasher.combine(showInlineTitle)
        hasher.combine(propertiesInDocument)
        return hasher.finalize()
    }

    var preferredSwiftUIColorScheme: ColorScheme? {
        switch theme {
        case "moonstone":
            return .light
        case "obsidian":
            return .dark
        default:
            return nil
        }
    }

    var swiftUIAccentColor: Color {
        if let hex = accentColor, let parsed = Color(hexString: hex) {
            return parsed
        }
        return Color(red: 1.0, green: 0.341, blue: 0.129)
    }
}

extension Color {
    init?(hexString: String) {
        let cleaned = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6 || cleaned.count == 3 else { return nil }
        let expanded: String
        if cleaned.count == 3 {
            expanded = cleaned.map { "\($0)\($0)" }.joined()
        } else {
            expanded = cleaned
        }
        guard let value = UInt64(expanded, radix: 16) else { return nil }
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

private enum SettingsCategory: String, Hashable, Identifiable {
    case general = "General"
    case appearance = "Appearance"
    case interface = "Interface"
    case editor = "Editor"
    case filesAndLinks = "Files and links"
    case keychain = "Keychain"
    case corePlugins = "Core plugins"
    case communityPlugins = "Community plugins"
    case pluginBacklinks = "Backlinks"
    case pluginCanvas = "Canvas"
    case pluginCommandPalette = "Command palette"
    case pluginDailyNotes = "Daily notes"
    case pluginFileRecovery = "File recovery"
    case pluginNoteComposer = "Note composer"
    case pluginPagePreview = "Page preview"
    case pluginQuickSwitcher = "Quick switcher"
    case pluginSync = "Sync"
    case pluginTemplates = "Templates"

    var id: String { rawValue }
}

private struct SettingsRowDescriptor: Identifiable {
    let category: SettingsCategory
    let title: String
    let systemImage: String
    let keywords: String

    var id: String { category.id }
}

struct SettingsSheetView: View {
    @ObservedObject var store: VaultStore
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private let accentPresets: [(name: String, hex: String)] = [
        ("Scoria Orange", "#ff5721"),
        ("Clast Red", "#ca2b27"),
        ("Sienna", "#a6462c"),
        ("Cobalt", "#3b82f6"),
        ("Violet", "#8b5cf6"),
        ("Emerald", "#10b981"),
    ]

    private let optionRows: [SettingsRowDescriptor] = [
        SettingsRowDescriptor(
            category: .general,
            title: "General",
            systemImage: "person.circle",
            keywords: "language version vault config about"
        ),
        SettingsRowDescriptor(
            category: .appearance,
            title: "Appearance",
            systemImage: "paintpalette",
            keywords: "theme dark light accent font size css snippet"
        ),
        SettingsRowDescriptor(
            category: .interface,
            title: "Interface",
            systemImage: "iphone",
            keywords: "inline title properties readable line"
        ),
        SettingsRowDescriptor(
            category: .editor,
            title: "Editor",
            systemImage: "pencil.line",
            keywords: "tabs indent tab size strict line breaks default view"
        ),
        SettingsRowDescriptor(
            category: .filesAndLinks,
            title: "Files and links",
            systemImage: "folder.badge.gearshape",
            keywords: "files links markdown wikilinks config"
        ),
        SettingsRowDescriptor(
            category: .keychain,
            title: "Keychain",
            systemImage: "key",
            keywords: "credentials secrets passwords"
        ),
        SettingsRowDescriptor(
            category: .corePlugins,
            title: "Core plugins",
            systemImage: "square.stack.3d.up",
            keywords: "plugins built-in core"
        ),
        SettingsRowDescriptor(
            category: .communityPlugins,
            title: "Community plugins",
            systemImage: "puzzlepiece.extension",
            keywords: "community third party plugins"
        ),
    ]

    private let corePluginRows: [SettingsRowDescriptor] = [
        SettingsRowDescriptor(
            category: .pluginBacklinks,
            title: "Backlinks",
            systemImage: "link",
            keywords: "backlinks linked mentions"
        ),
        SettingsRowDescriptor(
            category: .pluginCanvas,
            title: "Canvas",
            systemImage: "square.grid.2x2",
            keywords: "canvas cards"
        ),
        SettingsRowDescriptor(
            category: .pluginCommandPalette,
            title: "Command palette",
            systemImage: "terminal",
            keywords: "command palette pinned swipe"
        ),
        SettingsRowDescriptor(
            category: .pluginDailyNotes,
            title: "Daily notes",
            systemImage: "calendar",
            keywords: "daily notes journal"
        ),
        SettingsRowDescriptor(
            category: .pluginFileRecovery,
            title: "File recovery",
            systemImage: "clock.arrow.circlepath",
            keywords: "history snapshot recovery"
        ),
        SettingsRowDescriptor(
            category: .pluginNoteComposer,
            title: "Note composer",
            systemImage: "arrow.triangle.merge",
            keywords: "merge notes composer"
        ),
        SettingsRowDescriptor(
            category: .pluginPagePreview,
            title: "Page preview",
            systemImage: "viewfinder",
            keywords: "hover preview"
        ),
        SettingsRowDescriptor(
            category: .pluginQuickSwitcher,
            title: "Quick switcher",
            systemImage: "doc.text.magnifyingglass",
            keywords: "quick switcher jump note"
        ),
        SettingsRowDescriptor(
            category: .pluginSync,
            title: "Sync",
            systemImage: "arrow.triangle.2.circlepath",
            keywords: "sync cloud"
        ),
        SettingsRowDescriptor(
            category: .pluginTemplates,
            title: "Templates",
            systemImage: "doc.on.doc",
            keywords: "templates insert"
        ),
    ]

    private var filteredOptionRows: [SettingsRowDescriptor] {
        filterRows(optionRows)
    }

    private var filteredCorePluginRows: [SettingsRowDescriptor] {
        filterRows(corePluginRows)
    }

    private func filterRows(_ rows: [SettingsRowDescriptor]) -> [SettingsRowDescriptor] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return rows }
        return rows.filter {
            $0.title.localizedCaseInsensitiveContains(q)
                || $0.keywords.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color(.systemBackground).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        if !filteredOptionRows.isEmpty {
                            settingsSection(title: "Options", rows: filteredOptionRows)
                        }

                        if !filteredCorePluginRows.isEmpty {
                            settingsSection(title: "Core plugins", rows: filteredCorePluginRows)
                        }

                        if filteredOptionRows.isEmpty && filteredCorePluginRows.isEmpty {
                            Text("No matching settings.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 36)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 64)
                    .padding(.bottom, 92)
                }

                VStack {
                    ZStack {
                        Text("Settings")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)

                        HStack {
                            Spacer()
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(.primary)
                                    .frame(width: 40, height: 40)
                                    .background(
                                        Color(.secondarySystemBackground).opacity(0.92),
                                        in: Circle()
                                    )
                                    .overlay(
                                        Circle().stroke(Color.primary.opacity(0.12), lineWidth: 0.75)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Close settings")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 14)
                    .background(
                        LinearGradient(
                            stops: [
                                .init(color: Color(.systemBackground), location: 0.0),
                                .init(color: Color(.systemBackground).opacity(0.92), location: 0.72),
                                .init(color: Color(.systemBackground).opacity(0.0), location: 1.0),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea(edges: .top)
                    )

                    Spacer()
                }
                .allowsHitTesting(true)

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.secondary)
                    TextField("Search settings...", text: $searchText)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(.secondarySystemBackground).opacity(0.96), in: Capsule())
                .overlay(Capsule().stroke(Color.primary.opacity(0.14), lineWidth: 0.75))
                .shadow(color: Color.black.opacity(0.22), radius: 12, y: 4)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SettingsCategory.self) { category in
                settingsDetailView(for: category)
            }
        }
    }

    private func settingsSection(title: String, rows: [SettingsRowDescriptor]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)

            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    NavigationLink(value: row.category) {
                        HStack(spacing: 14) {
                            Image(systemName: row.systemImage)
                                .font(.system(size: 17, weight: .regular))
                                .foregroundStyle(.secondary)
                                .frame(width: 24)
                            Text(row.title)
                                .font(.body)
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if index < rows.count - 1 {
                        Divider()
                            .opacity(0.45)
                            .padding(.leading, 54)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.primary.opacity(0.08), lineWidth: 0.75)
            )
        }
    }

    @ViewBuilder
    private func settingsDetailView(for category: SettingsCategory) -> some View {
        Form {
            switch category {
            case .general:
                Section("Language") {
                    Picker(
                        "Language",
                        selection: Binding(
                            get: { store.selectedLanguage },
                            set: { store.setLanguage($0) }
                        )
                    ) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                }

                if let s = store.settings {
                    Section("Vault") {
                        Picker(
                            "Default view for new notes",
                            selection: Binding(
                                get: { s.defaultViewMode },
                                set: { store.applySettingsPatch(SettingsPatch(defaultViewMode: $0)) }
                            )
                        ) {
                            Text("Reading view").tag("preview")
                            Text("Editing view").tag("source")
                        }
                    }
                }

                Section("About") {
                    LabeledContent("Bridge version", value: "v\(ScoriaBridge.version)")
                    if let info = store.sessionInfo {
                        LabeledContent("Vault name", value: info.name)
                        LabeledContent("Vault config", value: info.configDir)
                    }
                }

            case .appearance:
                if let s = store.settings {
                    Section("Appearance") {
                        Picker(
                            "Base color scheme",
                            selection: Binding(
                                get: { s.theme },
                                set: { store.applySettingsPatch(SettingsPatch(theme: $0)) }
                            )
                        ) {
                            Text("System").tag("system")
                            Text("Light").tag("moonstone")
                            Text("Dark").tag("obsidian")
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Accent color")
                                .font(.subheadline)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(accentPresets, id: \.hex) { preset in
                                        Button {
                                            store.applySettingsPatch(SettingsPatch(accentColor: preset.hex))
                                        } label: {
                                            Circle()
                                                .fill(Color(hexString: preset.hex) ?? Color.accentColor)
                                                .frame(width: 28, height: 28)
                                                .overlay(
                                                    Circle().stroke(
                                                        (s.accentColor?.lowercased() == preset.hex) ? Color.primary : Color.clear,
                                                        lineWidth: 2
                                                    )
                                                )
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel(preset.name)
                                    }
                                    if s.accentColor != nil {
                                        Button("Reset") {
                                            store.applySettingsPatch(SettingsPatch(accentColor: ""))
                                        }
                                        .font(.caption)
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }

                        Stepper(
                            "Font size: \(s.baseFontSize) px",
                            value: Binding(
                                get: { s.baseFontSize },
                                set: { store.applySettingsPatch(SettingsPatch(baseFontSize: $0)) }
                            ),
                            in: 12...28
                        )

                        if !s.availableThemes.isEmpty {
                            Picker(
                                "Community theme",
                                selection: Binding(
                                    get: { s.cssTheme ?? "" },
                                    set: { store.applySettingsPatch(SettingsPatch(cssTheme: $0)) }
                                )
                            ) {
                                Text("Default").tag("")
                                ForEach(s.availableThemes, id: \.self) { name in
                                    Text(name).tag(name)
                                }
                            }
                        }

                        if !s.availableSnippets.isEmpty {
                            ForEach(s.availableSnippets, id: \.self) { snippet in
                                Toggle(
                                    "Snippet: \(snippet)",
                                    isOn: Binding(
                                        get: { s.enabledCssSnippets.contains(snippet) },
                                        set: { enabled in
                                            var updated = s.enabledCssSnippets
                                            if enabled {
                                                if !updated.contains(snippet) {
                                                    updated.append(snippet)
                                                }
                                            } else {
                                                updated.removeAll { $0 == snippet }
                                            }
                                            store.applySettingsPatch(SettingsPatch(enabledCssSnippets: updated))
                                        }
                                    )
                                )
                            }
                        }
                    }
                } else {
                    Text("Open a vault to configure appearance settings.")
                        .foregroundStyle(.secondary)
                }

            case .interface:
                if let s = store.settings {
                    Section("Display") {
                        Toggle(
                            "Show inline title",
                            isOn: Binding(
                                get: { s.showInlineTitle },
                                set: { store.applySettingsPatch(SettingsPatch(showInlineTitle: $0)) }
                            )
                        )
                        Toggle(
                            "Readable line length",
                            isOn: Binding(
                                get: { s.readableLineLength },
                                set: { store.applySettingsPatch(SettingsPatch(readableLineLength: $0)) }
                            )
                        )
                        Picker(
                            "Properties in document",
                            selection: Binding(
                                get: { s.propertiesInDocument },
                                set: { store.applySettingsPatch(SettingsPatch(propertiesInDocument: $0)) }
                            )
                        ) {
                            Text("Visible").tag("visible")
                            Text("Hidden").tag("hidden")
                            Text("Source").tag("source")
                        }
                    }
                } else {
                    Text("Open a vault to configure interface settings.")
                        .foregroundStyle(.secondary)
                }

            case .editor:
                if let s = store.settings {
                    Section("Behavior") {
                        Picker(
                            "Default view for new notes",
                            selection: Binding(
                                get: { s.defaultViewMode },
                                set: { store.applySettingsPatch(SettingsPatch(defaultViewMode: $0)) }
                            )
                        ) {
                            Text("Reading view").tag("preview")
                            Text("Editing view").tag("source")
                        }

                        Toggle(
                            "Readable line length",
                            isOn: Binding(
                                get: { s.readableLineLength },
                                set: { store.applySettingsPatch(SettingsPatch(readableLineLength: $0)) }
                            )
                        )

                        Toggle(
                            "Strict line breaks",
                            isOn: Binding(
                                get: { s.strictLineBreaks },
                                set: { store.applySettingsPatch(SettingsPatch(strictLineBreaks: $0)) }
                            )
                        )

                        Toggle(
                            "Smart indent lists",
                            isOn: Binding(
                                get: { s.smartIndentList },
                                set: { store.applySettingsPatch(SettingsPatch(smartIndentList: $0)) }
                            )
                        )

                        Toggle(
                            "Indent using tabs",
                            isOn: Binding(
                                get: { s.useTab },
                                set: { store.applySettingsPatch(SettingsPatch(useTab: $0)) }
                            )
                        )

                        Stepper(
                            "Tab size: \(s.tabSize)",
                            value: Binding(
                                get: { s.tabSize },
                                set: { store.applySettingsPatch(SettingsPatch(tabSize: $0)) }
                            ),
                            in: 1...8
                        )
                    }
                } else {
                    Text("Open a vault to configure editor settings.")
                        .foregroundStyle(.secondary)
                }

            case .filesAndLinks:
                if let s = store.settings {
                    Section("Markdown & Links") {
                        Toggle(
                            "Strict line breaks",
                            isOn: Binding(
                                get: { s.strictLineBreaks },
                                set: { store.applySettingsPatch(SettingsPatch(strictLineBreaks: $0)) }
                            )
                        )
                        Toggle(
                            "Show inline title",
                            isOn: Binding(
                                get: { s.showInlineTitle },
                                set: { store.applySettingsPatch(SettingsPatch(showInlineTitle: $0)) }
                            )
                        )
                    }
                }
                if let info = store.sessionInfo {
                    Section("Vault Directory") {
                        LabeledContent("Config folder", value: info.configDir)
                    }
                }

            case .keychain:
                Section {
                    Text("Keychain stores saved credentials and tokens used by mobile vault integrations.")
                        .foregroundStyle(.secondary)
                }

            case .corePlugins:
                Section("Built-in Plugins") {
                    ForEach(corePluginRows) { row in
                        NavigationLink(value: row.category) {
                            Label(row.title, systemImage: row.systemImage)
                        }
                    }
                }

            case .communityPlugins:
                Section {
                    Text("Community JavaScript plugins are disabled in Scoria Mobile.")
                        .foregroundStyle(.secondary)
                }

            case .pluginBacklinks:
                Section("Backlinks") {
                    Text("View incoming backlinks and outgoing links in the right sidebar drawer.")
                        .foregroundStyle(.secondary)
                    Button("Open Backlinks panel") {
                        dismiss()
                        store.openRightSideView(.backlinks)
                    }
                }

            case .pluginCanvas:
                Section("Canvas") {
                    Text("Canvas files are indexed in the vault explorer; full mobile Canvas editing is planned.")
                        .foregroundStyle(.secondary)
                }

            case .pluginCommandPalette:
                Section("Command palette") {
                    Text("Swipe down on the workspace to open the Command palette. Reads pinned commands from command-palette.json.")
                        .foregroundStyle(.secondary)
                    Button("Open Command palette") {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            store.openCommandPalette()
                        }
                    }
                }

            case .pluginQuickSwitcher:
                Section("Quick switcher") {
                    Text("Quickly jump between notes or create new ones using fuzzy matching.")
                        .foregroundStyle(.secondary)
                    Button("Open Quick switcher") {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            store.openQuickSwitcher()
                        }
                    }
                }

            case .pluginNoteComposer:
                Section("Note composer") {
                    Text("Merge a note into another note from the file hold context menu (Merge file with...).")
                        .foregroundStyle(.secondary)
                }

            case .pluginDailyNotes, .pluginFileRecovery, .pluginPagePreview, .pluginSync, .pluginTemplates:
                Section(category.rawValue) {
                    Text("\(category.rawValue) respects your vault configuration. Additional mobile controls will appear in incremental updates.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}
