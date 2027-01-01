import SwiftUI
import UIKit

struct EditorActionItem: Identifiable {
    let id: String
    let label: String
    let systemImage: String

    static let obsidianToolbar: [EditorActionItem] = [
        EditorActionItem(id: "checklist", label: "Checklist", systemImage: "checklist"),
        EditorActionItem(id: "bullet", label: "Bullet list", systemImage: "list.bullet"),
        EditorActionItem(id: "ordered", label: "Numbered list", systemImage: "list.number"),
        EditorActionItem(id: "bold", label: "Bold", systemImage: "bold"),
        EditorActionItem(id: "italic", label: "Italic", systemImage: "italic"),
        EditorActionItem(id: "strikethrough", label: "Strikethrough", systemImage: "strikethrough"),
        EditorActionItem(id: "highlight", label: "Highlight", systemImage: "highlighter"),
        EditorActionItem(id: "code", label: "Inline code", systemImage: "chevron.left.forwardslash.chevron.right"),
        EditorActionItem(id: "wikilink", label: "Wikilink", systemImage: "link"),
        EditorActionItem(id: "link", label: "Markdown link", systemImage: "link.badge.plus"),
        EditorActionItem(id: "heading_1", label: "Heading 1", systemImage: "h.square"),
        EditorActionItem(id: "heading_2", label: "Heading 2", systemImage: "h.square.fill"),
        EditorActionItem(id: "blockquote", label: "Quote", systemImage: "text.quote"),
        EditorActionItem(id: "code_block", label: "Code block", systemImage: "curlybraces.square"),
        EditorActionItem(id: "callout", label: "Callout", systemImage: "exclamationmark.bubble"),
        EditorActionItem(id: "hr", label: "Divider", systemImage: "minus"),
        EditorActionItem(id: "outdent", label: "Outdent", systemImage: "decrease.indent"),
        EditorActionItem(id: "indent", label: "Indent", systemImage: "increase.indent"),
    ]
}

struct NoteEditorView: View {
    @ObservedObject var store: VaultStore
    let state: EditorState

    @State private var showingFormatStrip = false

    var body: some View {
        ZStack(alignment: .bottom) {
            MarkdownTextView(
                text: state.text,
                fontSize: CGFloat(store.settings?.baseFontSize ?? 16),
                accentColor: UIColor(store.resolvedAccentColor),
                selStartUTF16: store.editorSelectionStartUTF16,
                selEndUTF16: store.editorSelectionEndUTF16,
                programmaticVersion: store.editorProgrammaticVersion,
                focusVersion: store.editorFocusVersion,
                onTextOrSelectionChange: { updatedText, selStart, selEnd in
                    store.syncEditorInput(text: updatedText, selStart: selStart, selEnd: selEnd)
                }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                if showingFormatStrip {
                    EditorFormatPopupBar { actionID in
                        store.runEditorAction(actionID)
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                EditorFloatingToolbar(
                    canUndo: state.canUndo,
                    canRedo: state.canRedo,
                    isFormatStripOpen: showingFormatStrip,
                    onAction: { actionID in
                        store.runEditorAction(actionID)
                    },
                    onOpenCommandPalette: {
                        store.openCommandPalette()
                    },
                    onToggleFormatStrip: {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            showingFormatStrip.toggle()
                        }
                    },
                    onDismissEditor: {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        store.saveAndExitEditMode()
                    }
                )
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .background(Color(.systemBackground).ignoresSafeArea())
    }
}

private struct EditorFloatingToolbar: View {
    let canUndo: Bool
    let canRedo: Bool
    let isFormatStripOpen: Bool
    let onAction: (String) -> Void
    let onOpenCommandPalette: () -> Void
    let onToggleFormatStrip: () -> Void
    let onDismissEditor: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 2) {
                    ToolbarIconButton(systemImage: "paperclip", label: "Insert attachment link", disabled: false) {
                        onAction("embed")
                    }
                    ToolbarIconButton(systemImage: "command", label: "Command palette", disabled: false) {
                        onOpenCommandPalette()
                    }
                    ToolbarIconButton(systemImage: "link", label: "Insert wikilink", disabled: false) {
                        onAction("wikilink")
                    }
                    ToolbarIconButton(systemImage: "arrow.uturn.backward", label: "Undo", disabled: !canUndo) {
                        onAction("undo")
                    }
                    ToolbarIconButton(systemImage: "arrow.uturn.forward", label: "Redo", disabled: !canRedo) {
                        onAction("redo")
                    }
                    Button(action: onToggleFormatStrip) {
                        Text("Aa")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.primary)
                            .frame(width: 40, height: 36)
                            .background(
                                isFormatStripOpen ? Color(.tertiarySystemFill) : Color.clear,
                                in: Capsule()
                            )
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Text formatting")

                    ToolbarIconButton(systemImage: "checklist", label: "Checklist", disabled: false) {
                        onAction("checklist")
                    }
                    ToolbarIconButton(systemImage: "list.bullet", label: "Bullet list", disabled: false) {
                        onAction("bullet")
                    }
                    ToolbarIconButton(systemImage: "list.number", label: "Numbered list", disabled: false) {
                        onAction("ordered")
                    }
                    ToolbarIconButton(systemImage: "decrease.indent", label: "Outdent", disabled: false) {
                        onAction("outdent")
                    }
                    ToolbarIconButton(systemImage: "increase.indent", label: "Indent", disabled: false) {
                        onAction("indent")
                    }
                }
                .padding(.horizontal, 8)
            }
            .frame(height: 44)
            .background(Color(.secondarySystemBackground).opacity(0.92), in: Capsule())
            .overlay(Capsule().stroke(Color.primary.opacity(0.10), lineWidth: 0.75))

            Button(action: onDismissEditor) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
                    .background(Color(.secondarySystemBackground).opacity(0.92), in: Circle())
                    .overlay(Circle().stroke(Color.primary.opacity(0.10), lineWidth: 0.75))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Done editing")
        }
    }
}

private struct EditorFormatPopupBar: View {
    let onAction: (String) -> Void

    private static let formatItems: [EditorActionItem] = EditorActionItem.obsidianToolbar.filter {
        ["bold", "italic", "strikethrough", "highlight", "code", "heading_1", "heading_2", "blockquote", "code_block", "callout", "hr", "link"].contains($0.id)
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 2) {
                ForEach(Self.formatItems) { item in
                    ToolbarIconButton(systemImage: item.systemImage, label: item.label, disabled: false) {
                        onAction(item.id)
                    }
                }
            }
            .padding(.horizontal, 8)
        }
        .frame(height: 42)
        .background(Color(.secondarySystemBackground).opacity(0.94), in: Capsule())
        .overlay(Capsule().stroke(Color.primary.opacity(0.10), lineWidth: 0.75))
    }
}

private struct ToolbarIconButton: View {
    let systemImage: String
    let label: String
    let disabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(disabled ? .tertiary : .primary)
                .frame(width: 38, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .accessibilityLabel(label)
    }
}

private final class FocusableTextView: UITextView {
    var pendingAutoFocus = false

    override func didMoveToWindow() {
        super.didMoveToWindow()
        focusIfPending()
    }

    func focusIfPending() {
        guard pendingAutoFocus, window != nil else { return }
        pendingAutoFocus = false
        DispatchQueue.main.async { [weak self] in
            guard let self, self.window != nil else { return }
            if !self.isFirstResponder {
                self.becomeFirstResponder()
            }
            self.scrollRangeToVisible(self.selectedRange)
        }
    }
}

private struct MarkdownTextView: UIViewRepresentable {
    let text: String
    let fontSize: CGFloat
    let accentColor: UIColor
    let selStartUTF16: Int
    let selEndUTF16: Int
    let programmaticVersion: Int
    let focusVersion: Int
    let onTextOrSelectionChange: (String, Int, Int) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onTextOrSelectionChange: onTextOrSelectionChange)
    }

    func makeUIView(context: Context) -> FocusableTextView {
        let view = FocusableTextView()
        view.delegate = context.coordinator
        view.font = UIFont.systemFont(ofSize: fontSize, weight: .regular)
        view.tintColor = accentColor
        view.adjustsFontForContentSizeCategory = true
        view.autocapitalizationType = .sentences
        view.autocorrectionType = .default
        view.smartQuotesType = .no
        view.smartDashesType = .no
        view.smartInsertDeleteType = .no
        view.alwaysBounceVertical = true
        view.keyboardDismissMode = .interactive
        view.textContainerInset = UIEdgeInsets(top: 64, left: 20, bottom: 96, right: 20)
        view.backgroundColor = .systemBackground
        return view
    }

    func updateUIView(_ uiView: FocusableTextView, context: Context) {
        context.coordinator.onTextOrSelectionChange = onTextOrSelectionChange
        if uiView.font?.pointSize != fontSize {
            uiView.font = UIFont.systemFont(ofSize: fontSize, weight: .regular)
        }
        if uiView.tintColor != accentColor {
            uiView.tintColor = accentColor
        }

        if context.coordinator.appliedVersion != programmaticVersion {
            context.coordinator.isApplyingProgrammaticUpdate = true
            if uiView.text != text {
                uiView.text = text
            }
            let maxLen = (uiView.text as NSString).length
            let start = max(0, min(selStartUTF16, maxLen))
            let end = max(start, min(selEndUTF16, maxLen))
            uiView.selectedRange = NSRange(location: start, length: end - start)
            context.coordinator.isApplyingProgrammaticUpdate = false
            context.coordinator.appliedVersion = programmaticVersion
        }

        if context.coordinator.appliedFocusVersion != focusVersion {
            context.coordinator.appliedFocusVersion = focusVersion
            uiView.pendingAutoFocus = true
            uiView.focusIfPending()
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var appliedVersion = -1
        var appliedFocusVersion = -1
        var isApplyingProgrammaticUpdate = false
        var onTextOrSelectionChange: (String, Int, Int) -> Void

        init(onTextOrSelectionChange: @escaping (String, Int, Int) -> Void) {
            self.onTextOrSelectionChange = onTextOrSelectionChange
        }

        func textViewDidChange(_ textView: UITextView) {
            guard !isApplyingProgrammaticUpdate else { return }
            let range = textView.selectedRange
            onTextOrSelectionChange(textView.text ?? "", range.location, range.location + range.length)
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            guard !isApplyingProgrammaticUpdate else { return }
            let range = textView.selectedRange
            onTextOrSelectionChange(textView.text ?? "", range.location, range.location + range.length)
        }
    }
}
