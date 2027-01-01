import SwiftUI

struct DrawerSearchView: View {
    @ObservedObject var store: VaultStore

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField(
                    "Search vault (tag:#x, path:dir, /regex/)",
                    text: Binding(
                        get: { store.vaultSearchQuery },
                        set: { store.runVaultSearch($0) }
                    )
                )
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                if !store.vaultSearchQuery.isEmpty {
                    Button {
                        store.runVaultSearch("")
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 14)
            .padding(.bottom, 8)

            if let err = store.vaultSearchError {
                Text(err)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            List {
                if store.vaultSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Supports Obsidian search operators: tag:, path:, file:, line:, -exclude, and /regex/.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else if store.vaultSearchHits.isEmpty && store.vaultSearchError == nil {
                    Text("No matches found.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.vaultSearchHits) { hit in
                        Section {
                            ForEach(hit.lines) { line in
                                Button {
                                    store.openNote(at: hit.path)
                                    store.isDrawerOpen = false
                                } label: {
                                    HighlightedSnippetText(snippet: line.snippet, ranges: line.ranges)
                                        .font(.caption)
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                        } header: {
                            Button {
                                store.openNote(at: hit.path)
                                store.isDrawerOpen = false
                            } label: {
                                HStack {
                                    Text(MarkdownDocumentHTML.displayTitle(for: hit.path))
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Text("\(hit.matchCount)")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}

private struct HighlightedSnippetText: View {
    let snippet: String
    let ranges: [[Int]]

    var body: some View {
        Text(attributedSnippet)
    }

    private var attributedSnippet: AttributedString {
        var result = AttributedString(snippet)
        let bytes = Array(snippet.utf8)
        for pair in ranges where pair.count == 2 {
            let startByte = max(0, min(pair[0], bytes.count))
            let endByte = max(startByte, min(pair[1], bytes.count))
            guard startByte < endByte,
                  let startUTF16 = String(bytes: bytes[..<startByte], encoding: .utf8)?.count,
                  let matchLenUTF16 = String(bytes: bytes[startByte..<endByte], encoding: .utf8)?.count,
                  let lower = String.Index(utf16Offset: startUTF16, in: snippet) as String.Index?,
                  let upper = String.Index(utf16Offset: startUTF16 + matchLenUTF16, in: snippet) as String.Index?,
                  let attrLower = AttributedString.Index(lower, within: result),
                  let attrUpper = AttributedString.Index(upper, within: result)
            else {
                continue
            }
            result[attrLower..<attrUpper].backgroundColor = Color.accentColor.opacity(0.24)
            result[attrLower..<attrUpper].foregroundColor = .primary
        }
        return result
    }
}

struct QuickSwitcherSheet: View {
    @ObservedObject var store: VaultStore
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isSearchFocused: Bool

    private var trimmedQuery: String {
        store.quickSwitchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasExactMatch: Bool {
        guard !trimmedQuery.isEmpty else { return true }
        let target = trimmedQuery.hasSuffix(".md") ? trimmedQuery : "\(trimmedQuery).md"
        return store.quickSwitchHits.contains {
            $0.path.caseInsensitiveCompare(target) == .orderedSame
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField(
                        "Find or create a note...",
                        text: Binding(
                            get: { store.quickSwitchQuery },
                            set: { store.runQuickSwitch($0) }
                        )
                    )
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isSearchFocused)
                    .submitLabel(.go)
                    .onSubmit {
                        if let first = store.quickSwitchHits.first {
                            if first.kind == "markdown" {
                                store.openNote(at: first.path)
                            } else if let entry = store.listing?.files.first(where: { $0.path == first.path }) {
                                store.selectedFile = entry
                            }
                            dismiss()
                        } else if !trimmedQuery.isEmpty {
                            store.createAndOpenNote(rawTitle: trimmedQuery)
                            dismiss()
                        }
                    }

                    if !store.quickSwitchQuery.isEmpty {
                        Button {
                            store.runQuickSwitch("")
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)

                List {
                    if !trimmedQuery.isEmpty && !hasExactMatch {
                        Button {
                            store.createAndOpenNote(rawTitle: trimmedQuery)
                            dismiss()
                        } label: {
                            Label("Create \"\(trimmedQuery)\"", systemImage: "plus.circle.fill")
                                .foregroundStyle(store.resolvedAccentColor)
                        }
                        .listRowBackground(Color.clear)
                    }

                    if store.quickSwitchHits.isEmpty && trimmedQuery.isEmpty {
                        Text("No notes in this vault yet. Type a name above to create one.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    } else {
                        ForEach(store.quickSwitchHits) { hit in
                            Button {
                                if hit.kind == "markdown" {
                                    store.openNote(at: hit.path)
                                } else if let entry = store.listing?.files.first(where: { $0.path == hit.path }) {
                                    store.selectedFile = entry
                                }
                                dismiss()
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(MarkdownDocumentHTML.displayTitle(for: hit.path))
                                        .foregroundStyle(.primary)
                                        .fontWeight(.medium)
                                    Text(hit.path)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .listRowBackground(Color.clear)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(Color(.systemBackground).ignoresSafeArea())
            .navigationTitle("Quick Switcher")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                isSearchFocused = true
            }
        }
    }
}

struct CommandPaletteSheet: View {
    @ObservedObject var store: VaultStore
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField(
                        "Run a Scoria command...",
                        text: Binding(
                            get: { store.commandQuery },
                            set: { store.runCommandSearch($0) }
                        )
                    )
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isSearchFocused)

                    if !store.commandQuery.isEmpty {
                        Button {
                            store.runCommandSearch("")
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)

                List {
                    ForEach(store.commandItems) { cmd in
                        Button {
                            store.executeCommand(cmd)
                        } label: {
                            HStack(spacing: 10) {
                                if cmd.pinned {
                                    Image(systemName: "pin.fill")
                                        .font(.caption)
                                        .foregroundStyle(store.resolvedAccentColor)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(cmd.name)
                                        .foregroundStyle(cmd.executableOnMobile ? .primary : .secondary)
                                    Text(cmd.id)
                                        .font(.caption2.monospaced())
                                        .foregroundStyle(.tertiary)
                                }
                                Spacer()
                                if let hotkey = cmd.hotkey {
                                    Text(hotkey)
                                        .font(.caption2.monospaced())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 5))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(Color(.systemBackground).ignoresSafeArea())
            .navigationTitle("Command Palette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                isSearchFocused = true
            }
        }
    }
}

struct RightSideInspectorDrawer: View {
    @ObservedObject var store: VaultStore
    let note: NoteView?
    let onClose: () -> Void

    @State private var showUnlinkedMentions = false

    var body: some View {
        VStack(spacing: 0) {
            List {
                switch store.inspectorPanel {
                case .backlinks:
                    Section {
                        HStack {
                            Text("Linked mentions")
                                .font(.body.weight(.medium))
                                .foregroundStyle(.primary)
                            Spacer()
                            Text("\(note?.backlinks.count ?? 0)")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                        if let note, !note.backlinks.isEmpty {
                            ForEach(note.backlinks) { backlink in
                                Button {
                                    store.openNote(at: backlink.source)
                                    onClose()
                                } label: {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(MarkdownDocumentHTML.displayTitle(for: backlink.source))
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                        Text("\(backlink.source):\(backlink.line + 1) · \(backlink.original)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            }
                        } else {
                            Text("No backlinks found.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                    }

                    Section {
                        Button {
                            showUnlinkedMentions.toggle()
                        } label: {
                            HStack {
                                Text("Unlinked mentions")
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(.secondary)
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                        if showUnlinkedMentions {
                            Text("No unlinked mentions found.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                    }

                case .outline:
                    HStack {
                        Text("Outline")
                            .font(.body.weight(.medium))
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(note?.headings.count ?? 0)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    if let note {
                        if note.headings.isEmpty {
                            Text("No headings found.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        } else {
                            ForEach(note.headings) { heading in
                                Button {
                                    store.pendingHeadingScroll = heading.heading
                                    onClose()
                                } label: {
                                    HStack(spacing: 8) {
                                        Text("H\(heading.level)")
                                            .font(.caption.monospaced())
                                            .foregroundStyle(Color.accentColor)
                                        Text(heading.heading)
                                            .foregroundStyle(.primary)
                                            .padding(.leading, CGFloat(max(0, Int(heading.level) - 1) * 10))
                                    }
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            }
                        }
                    } else {
                        Text("Open or create a note to view its outline.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }

                case .links:
                    HStack {
                        Text("Outgoing links")
                            .font(.body.weight(.medium))
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(note?.links.count ?? 0)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    if let note {
                        if note.links.isEmpty {
                            Text("No outgoing links found.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        } else {
                            ForEach(note.links) { link in
                                Button {
                                    store.openInternalLink(link.link)
                                    onClose()
                                } label: {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(link.displayText ?? link.link)
                                            .foregroundStyle(link.resolvedPath != nil ? Color.accentColor : .secondary)
                                        Text(link.resolvedPath ?? "Unresolved link")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            }
                        }
                    } else {
                        Text("Open or create a note to view outgoing links.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }

                case .info:
                    if let note {
                        Section {
                            LabeledContent("Path", value: note.path)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            LabeledContent("Words", value: "\(note.words)")
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            LabeledContent("Characters", value: "\(note.chars)")
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        } header: {
                            Text("Stats")
                        }
                        if !note.tags.isEmpty {
                            Section {
                                ForEach(note.tags, id: \.self) { tag in
                                    Button {
                                        store.openSearchDrawer(initialQuery: "tag:\(tag)")
                                    } label: {
                                        Text(tag)
                                            .font(.body.monospaced())
                                            .foregroundStyle(Color.accentColor)
                                    }
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                }
                            } header: {
                                Text("Tags")
                            }
                        }
                    } else if let info = store.sessionInfo {
                        Section {
                            LabeledContent("Name", value: info.name)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            LabeledContent("Files", value: "\(info.fileCount)")
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            LabeledContent("Notes", value: "\(info.noteCount)")
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        } header: {
                            Text("Vault")
                        }
                    } else {
                        Text("No note open.")
                            .foregroundStyle(.secondary)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .padding(.top, 8)

            HStack(spacing: 12) {
                Menu {
                    ForEach(InspectorPanel.allCases) { item in
                        Button {
                            store.inspectorPanel = item
                        } label: {
                            if store.inspectorPanel == item {
                                Label(item.rawValue, systemImage: "checkmark")
                            } else {
                                Text(item.rawValue)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(store.inspectorPanel.rawValue)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.primary)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(.tertiarySystemFill), in: Capsule())
                }
                .accessibilityLabel("Right sidebar view")

                Menu {
                    if store.inspectorPanel == .backlinks {
                        Button {
                            showUnlinkedMentions.toggle()
                        } label: {
                            Label(
                                showUnlinkedMentions ? "Hide unlinked mentions" : "Show unlinked mentions",
                                systemImage: "text.magnifyingglass"
                            )
                        }
                    }
                    Button {
                        store.refresh()
                    } label: {
                        Label("Refresh vault", systemImage: "arrow.clockwise")
                    }
                    Divider()
                    Button(action: onClose) {
                        Label("Close right sidebar", systemImage: "xmark.circle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 40, height: 40)
                        .background(Color(.tertiarySystemFill), in: Circle())
                }
                .accessibilityLabel("Right sidebar options")

                Spacer()

                Button {
                    store.refresh()
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.body)
                        .foregroundStyle(.primary)
                        .frame(width: 40, height: 40)
                        .background(Color(.tertiarySystemFill), in: Circle())
                }
                .accessibilityLabel("Refresh vault")
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 10)
        }
    }
}

struct DrawerBookmarksView: View {
    @ObservedObject var store: VaultStore
    @Binding var expandedFolders: Set<String>
    let onCloseDrawer: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            if let note = store.activeNote {
                Section {
                    Button {
                        store.toggleBookmarkForActiveNote()
                    } label: {
                        Label(
                            store.isActiveNoteBookmarked ? "Remove current note bookmark" : "Bookmark current note",
                            systemImage: store.isActiveNoteBookmarked ? "bookmark.slash" : "bookmark.fill"
                        )
                        .foregroundStyle(store.resolvedAccentColor)
                    }
                    .listRowBackground(Color.clear)
                }
            }

            if store.bookmarks.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("No bookmarks")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("Bookmark the active note above or add bookmarks in .obsidian/bookmarks.json.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(Array(store.bookmarks.enumerated()), id: \.offset) { _, item in
                    BookmarkTreeRow(
                        item: item,
                        depth: 0,
                        onSelect: handleBookmarkTap
                    )
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func handleBookmarkTap(_ item: BookmarkEntry) {
        switch item.kind {
        case "file":
            guard let path = item.path else { return }
            let heading = item.subpath.flatMap { sub -> String? in
                guard sub.hasPrefix("#"), !sub.hasPrefix("#^") else { return nil }
                return String(sub.dropFirst())
            }
            if let fileEntry = store.listing?.files.first(where: { $0.path.caseInsensitiveCompare(path) == .orderedSame }),
               fileEntry.kind != "markdown" {
                store.selectedFile = fileEntry
            } else {
                store.openNote(at: path, heading: heading)
            }
            onCloseDrawer()
        case "folder":
            guard let folderPath = item.path else { return }
            var current = ""
            for component in folderPath.split(separator: "/").map(String.init) {
                current = current.isEmpty ? component : "\(current)/\(component)"
                expandedFolders.insert(current)
            }
            store.drawerTab = .files
        case "search":
            if let query = item.query {
                store.openSearchDrawer(initialQuery: query)
            }
        case "url":
            if let raw = item.url, let url = URL(string: raw) {
                openURL(url)
            }
        default:
            break
        }
    }
}

private struct BookmarkTreeRow: View {
    let item: BookmarkEntry
    let depth: Int
    let onSelect: (BookmarkEntry) -> Void

    @State private var isExpanded = true

    var body: some View {
        if item.kind == "group" {
            Button {
                isExpanded.toggle()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 12)
                    Image(systemName: "folder")
                        .foregroundStyle(.secondary)
                    Text(item.title.isEmpty ? "Group" : item.title)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Spacer()
                }
                .padding(.leading, CGFloat(depth * 14))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if isExpanded {
                ForEach(Array(item.items.enumerated()), id: \.offset) { _, child in
                    BookmarkTreeRow(item: child, depth: depth + 1, onSelect: onSelect)
                }
            }
        } else {
            Button {
                onSelect(item)
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: iconName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 18)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        if let detail = detailText {
                            Text(detail)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer()
                }
                .padding(.leading, CGFloat(depth * 14))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
    }

    private var iconName: String {
        switch item.kind {
        case "file": return "doc.text"
        case "folder": return "folder"
        case "search": return "magnifyingglass"
        case "url": return "globe"
        case "graph": return "point.3.connected.trianglepath.dotted"
        default: return "bookmark"
        }
    }

    private var detailText: String? {
        switch item.kind {
        case "file":
            guard let path = item.path else { return nil }
            return "\(path)\(item.subpath ?? "")"
        case "search":
            return item.query
        case "url":
            return item.url
        default:
            return nil
        }
    }
}

struct DrawerPropertiesView: View {
    @ObservedObject var store: VaultStore
    @State private var filterText = ""

    private var filteredProperties: [VaultPropertyEntry] {
        let trimmed = filterText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return store.vaultProperties }
        return store.vaultProperties.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Filter properties", text: $filterText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !filterText.isEmpty {
                    Button {
                        filterText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 14)
            .padding(.bottom, 8)

            List {
                if filteredProperties.isEmpty {
                    Text(store.vaultProperties.isEmpty ? "No properties found in this vault." : "No matching properties.")
                        .foregroundStyle(.secondary)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(filteredProperties) { prop in
                        Button {
                            store.openPropertySearch(prop.name)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: propertyIconName(for: prop.valueType))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 18)
                                Text(prop.name)
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                Spacer()
                                Text("\(prop.count)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func propertyIconName(for valueType: String) -> String {
        switch valueType {
        case "tags": return "number"
        case "aliases": return "forward"
        case "number": return "number.square"
        case "checkbox": return "checkmark.square"
        case "date": return "calendar"
        case "datetime": return "clock"
        case "multitext": return "list.bullet"
        case "text": return "text.alignleft"
        default: return "questionmark.circle"
        }
    }
}

struct DrawerTagsView: View {
    @ObservedObject var store: VaultStore
    @State private var filterText = ""

    private var filteredTags: [VaultTagEntry] {
        let trimmed = filterText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return store.vaultTags }
        return store.vaultTags.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Filter tags", text: $filterText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !filterText.isEmpty {
                    Button {
                        filterText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 14)
            .padding(.bottom, 8)

            List {
                if filteredTags.isEmpty {
                    Text(store.vaultTags.isEmpty ? "No tags found in this vault." : "No matching tags.")
                        .foregroundStyle(.secondary)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(filteredTags) { tag in
                        Button {
                            store.openTagSearch(tag.name)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "number")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 18)
                                Text(tag.name)
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                Spacer()
                                Text("\(tag.count)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}
