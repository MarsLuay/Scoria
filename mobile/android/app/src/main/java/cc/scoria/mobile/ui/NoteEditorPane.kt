package cc.scoria.mobile.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AlternateEmail
import androidx.compose.material.icons.outlined.AttachFile
import androidx.compose.material.icons.outlined.Checklist
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Code
import androidx.compose.material.icons.outlined.DataObject
import androidx.compose.material.icons.outlined.FormatBold
import androidx.compose.material.icons.outlined.FormatIndentDecrease
import androidx.compose.material.icons.outlined.FormatIndentIncrease
import androidx.compose.material.icons.outlined.FormatItalic
import androidx.compose.material.icons.outlined.FormatListBulleted
import androidx.compose.material.icons.outlined.FormatListNumbered
import androidx.compose.material.icons.outlined.FormatQuote
import androidx.compose.material.icons.outlined.FormatStrikethrough
import androidx.compose.material.icons.outlined.Highlight
import androidx.compose.material.icons.outlined.HorizontalRule
import androidx.compose.material.icons.outlined.KeyboardCommandKey
import androidx.compose.material.icons.outlined.Link
import androidx.compose.material.icons.outlined.Redo
import androidx.compose.material.icons.outlined.Title
import androidx.compose.material.icons.outlined.Undo
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import cc.scoria.mobile.EditorState

private data class ToolbarAction(
    val id: String,
    val label: String,
    val icon: ImageVector,
)

private val ObsidianFormatStripActions = listOf(
    ToolbarAction("bold", "Bold", Icons.Outlined.FormatBold),
    ToolbarAction("italic", "Italic", Icons.Outlined.FormatItalic),
    ToolbarAction("strikethrough", "Strikethrough", Icons.Outlined.FormatStrikethrough),
    ToolbarAction("highlight", "Highlight", Icons.Outlined.Highlight),
    ToolbarAction("code", "Inline code", Icons.Outlined.Code),
    ToolbarAction("heading_1", "Heading 1", Icons.Outlined.Title),
    ToolbarAction("blockquote", "Quote", Icons.Outlined.FormatQuote),
    ToolbarAction("code_block", "Code block", Icons.Outlined.DataObject),
    ToolbarAction("hr", "Divider", Icons.Outlined.HorizontalRule),
    ToolbarAction("link", "Markdown link", Icons.Outlined.AlternateEmail),
)

@Composable
fun NoteEditorPane(
    state: EditorState,
    fontSizeSp: Int,
    selStartUtf16: Int,
    selEndUtf16: Int,
    programmaticVersion: Int,
    focusVersion: Int,
    onTextOrSelectionChange: (String, Int, Int) -> Unit,
    onAction: (String) -> Unit,
    onOpenCommandPalette: () -> Unit = {},
    onDismissEditor: () -> Unit = {},
    modifier: Modifier = Modifier,
) {
    val focusRequester = remember { FocusRequester() }
    val keyboardController = LocalSoftwareKeyboardController.current
    var showFormatStrip by remember { mutableStateOf(false) }
    var fieldValue by remember(state.path) {
        val len = state.text.length
        val s = selStartUtf16.coerceIn(0, len)
        val e = selEndUtf16.coerceIn(s, len)
        mutableStateOf(TextFieldValue(text = state.text, selection = TextRange(s, e)))
    }

    LaunchedEffect(programmaticVersion) {
        val len = state.text.length
        val s = selStartUtf16.coerceIn(0, len)
        val e = selEndUtf16.coerceIn(s, len)
        fieldValue = TextFieldValue(text = state.text, selection = TextRange(s, e))
    }

    LaunchedEffect(state.path, focusVersion) {
        focusRequester.requestFocus()
        keyboardController?.show()
    }

    Box(modifier = modifier.imePadding()) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(PaddingValues(start = 20.dp, top = 64.dp, end = 20.dp, bottom = 96.dp)),
        ) {
            BasicTextField(
                value = fieldValue,
                onValueChange = { updated ->
                    fieldValue = updated
                    onTextOrSelectionChange(
                        updated.text,
                        updated.selection.min,
                        updated.selection.max,
                    )
                },
                textStyle = TextStyle(
                    fontFamily = FontFamily.SansSerif,
                    fontSize = fontSizeSp.coerceIn(12, 28).sp,
                    lineHeight = (fontSizeSp.coerceIn(12, 28) + 9).sp,
                    color = MaterialTheme.colorScheme.onSurface,
                ),
                cursorBrush = SolidColor(MaterialTheme.colorScheme.primary),
                modifier = Modifier
                    .fillMaxSize()
                    .focusRequester(focusRequester),
            )
        }

        Column(
            verticalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 8.dp),
        ) {
            if (showFormatStrip) {
                Surface(
                    shape = CircleShape,
                    color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.94f),
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f)),
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier
                            .horizontalScroll(rememberScrollState())
                            .padding(horizontal = 6.dp),
                    ) {
                        ObsidianFormatStripActions.forEach { item ->
                            IconButton(
                                onClick = { onAction(item.id) },
                                modifier = Modifier.size(38.dp),
                            ) {
                                Icon(item.icon, contentDescription = item.label, modifier = Modifier.size(18.dp))
                            }
                        }
                    }
                }
            }

            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(10.dp),
                modifier = Modifier.fillMaxWidth(),
            ) {
                Surface(
                    shape = CircleShape,
                    color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.92f),
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f)),
                    modifier = Modifier.weight(1f),
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier
                            .horizontalScroll(rememberScrollState())
                            .padding(horizontal = 6.dp),
                    ) {
                        IconButton(onClick = { onAction("embed") }, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.AttachFile, contentDescription = "Insert embed", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = onOpenCommandPalette, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.KeyboardCommandKey, contentDescription = "Command palette", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = { onAction("wikilink") }, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.Link, contentDescription = "Insert wikilink", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = { onAction("undo") }, enabled = state.canUndo, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.Undo, contentDescription = "Undo", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = { onAction("redo") }, enabled = state.canRedo, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.Redo, contentDescription = "Redo", modifier = Modifier.size(18.dp))
                        }
                        TextButton(onClick = { showFormatStrip = !showFormatStrip }) {
                            Text("Aa", color = MaterialTheme.colorScheme.onSurface, fontWeight = FontWeight.Medium)
                        }
                        IconButton(onClick = { onAction("checklist") }, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.Checklist, contentDescription = "Checklist", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = { onAction("bullet") }, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.FormatListBulleted, contentDescription = "Bullet list", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = { onAction("ordered") }, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.FormatListNumbered, contentDescription = "Numbered list", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = { onAction("outdent") }, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.FormatIndentDecrease, contentDescription = "Outdent", modifier = Modifier.size(18.dp))
                        }
                        IconButton(onClick = { onAction("indent") }, modifier = Modifier.size(38.dp)) {
                            Icon(Icons.Outlined.FormatIndentIncrease, contentDescription = "Indent", modifier = Modifier.size(18.dp))
                        }
                    }
                }

                Surface(
                    shape = CircleShape,
                    color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.92f),
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f)),
                ) {
                    IconButton(
                        onClick = {
                            keyboardController?.hide()
                            onDismissEditor()
                        },
                        modifier = Modifier.size(44.dp),
                    ) {
                        Icon(Icons.Outlined.Close, contentDescription = "Done editing", modifier = Modifier.size(18.dp))
                    }
                }
            }
        }
    }
}
