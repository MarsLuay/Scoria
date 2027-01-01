package cc.scoria.mobile.ui

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AccountCircle
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.ArrowBack
import androidx.compose.material.icons.outlined.CalendarToday
import androidx.compose.material.icons.outlined.CallMerge
import androidx.compose.material.icons.outlined.ChevronRight
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.ContentCopy
import androidx.compose.material.icons.outlined.CreateNewFolder
import androidx.compose.material.icons.outlined.Dashboard
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.Extension
import androidx.compose.material.icons.outlined.FindInPage
import androidx.compose.material.icons.outlined.History
import androidx.compose.material.icons.outlined.Key
import androidx.compose.material.icons.outlined.Link
import androidx.compose.material.icons.outlined.Palette
import androidx.compose.material.icons.outlined.PhoneAndroid
import androidx.compose.material.icons.outlined.Preview
import androidx.compose.material.icons.outlined.Remove
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material.icons.outlined.Sync
import androidx.compose.material.icons.outlined.Terminal
import androidx.compose.material.icons.outlined.Widgets
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import cc.scoria.mobile.MobileSettings
import cc.scoria.mobile.ScoriaBridge
import cc.scoria.mobile.SettingsPatch
import cc.scoria.mobile.VaultInfo

private val AccentPresets = listOf(
    "#ff5721" to 0xFFFF5721L,
    "#ca2b27" to 0xFFCA2B27L,
    "#a6462c" to 0xFFA6462CL,
    "#3b82f6" to 0xFF3B82F6L,
    "#8b5cf6" to 0xFF8B5CF6L,
    "#10b981" to 0xFF10B981L,
)

private enum class AndroidSettingsCategory(val title: String) {
    GENERAL("General"),
    APPEARANCE("Appearance"),
    INTERFACE("Interface"),
    EDITOR("Editor"),
    FILES_AND_LINKS("Files and links"),
    KEYCHAIN("Keychain"),
    CORE_PLUGINS("Core plugins"),
    COMMUNITY_PLUGINS("Community plugins"),
    PLUGIN_BACKLINKS("Backlinks"),
    PLUGIN_CANVAS("Canvas"),
    PLUGIN_COMMAND_PALETTE("Command palette"),
    PLUGIN_DAILY_NOTES("Daily notes"),
    PLUGIN_FILE_RECOVERY("File recovery"),
    PLUGIN_NOTE_COMPOSER("Note composer"),
    PLUGIN_PAGE_PREVIEW("Page preview"),
    PLUGIN_QUICK_SWITCHER("Quick switcher"),
    PLUGIN_SYNC("Sync"),
    PLUGIN_TEMPLATES("Templates"),
}

private data class AndroidSettingsRow(
    val category: AndroidSettingsCategory,
    val title: String,
    val icon: ImageVector,
    val keywords: String,
)

private val OptionRows = listOf(
    AndroidSettingsRow(AndroidSettingsCategory.GENERAL, "General", Icons.Outlined.AccountCircle, "language version vault config about"),
    AndroidSettingsRow(AndroidSettingsCategory.APPEARANCE, "Appearance", Icons.Outlined.Palette, "theme dark light accent font size css snippet"),
    AndroidSettingsRow(AndroidSettingsCategory.INTERFACE, "Interface", Icons.Outlined.PhoneAndroid, "inline title properties readable line"),
    AndroidSettingsRow(AndroidSettingsCategory.EDITOR, "Editor", Icons.Outlined.Edit, "tabs indent tab size strict line breaks default view"),
    AndroidSettingsRow(AndroidSettingsCategory.FILES_AND_LINKS, "Files and links", Icons.Outlined.CreateNewFolder, "files links markdown wikilinks config"),
    AndroidSettingsRow(AndroidSettingsCategory.KEYCHAIN, "Keychain", Icons.Outlined.Key, "credentials secrets passwords"),
    AndroidSettingsRow(AndroidSettingsCategory.CORE_PLUGINS, "Core plugins", Icons.Outlined.Widgets, "plugins built-in core"),
    AndroidSettingsRow(AndroidSettingsCategory.COMMUNITY_PLUGINS, "Community plugins", Icons.Outlined.Extension, "community third party plugins"),
)

private val CorePluginRows = listOf(
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_BACKLINKS, "Backlinks", Icons.Outlined.Link, "backlinks linked mentions"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_CANVAS, "Canvas", Icons.Outlined.Dashboard, "canvas cards"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_COMMAND_PALETTE, "Command palette", Icons.Outlined.Terminal, "command palette pinned swipe"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_DAILY_NOTES, "Daily notes", Icons.Outlined.CalendarToday, "daily notes journal"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_FILE_RECOVERY, "File recovery", Icons.Outlined.History, "history snapshot recovery"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_NOTE_COMPOSER, "Note composer", Icons.Outlined.CallMerge, "merge notes composer"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_PAGE_PREVIEW, "Page preview", Icons.Outlined.Preview, "hover preview"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_QUICK_SWITCHER, "Quick switcher", Icons.Outlined.FindInPage, "quick switcher jump note"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_SYNC, "Sync", Icons.Outlined.Sync, "sync cloud"),
    AndroidSettingsRow(AndroidSettingsCategory.PLUGIN_TEMPLATES, "Templates", Icons.Outlined.ContentCopy, "templates insert"),
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SettingsBottomSheet(
    settings: MobileSettings?,
    info: VaultInfo?,
    onPatch: (SettingsPatch) -> Unit,
    onDismiss: () -> Unit,
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    var selectedCategory by remember { mutableStateOf<AndroidSettingsCategory?>(null) }
    var searchQuery by remember { mutableStateOf("") }

    BackHandler(enabled = selectedCategory != null) {
        selectedCategory = null
    }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        dragHandle = null,
        containerColor = MaterialTheme.colorScheme.background,
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .windowInsetsPadding(WindowInsets.safeDrawing),
        ) {
            val activeCategory = selectedCategory
            if (activeCategory == null) {
                val q = searchQuery.trim()
                val filteredOptions = if (q.isEmpty()) {
                    OptionRows
                } else {
                    OptionRows.filter {
                        it.title.contains(q, ignoreCase = true) || it.keywords.contains(q, ignoreCase = true)
                    }
                }
                val filteredCore = if (q.isEmpty()) {
                    CorePluginRows
                } else {
                    CorePluginRows.filter {
                        it.title.contains(q, ignoreCase = true) || it.keywords.contains(q, ignoreCase = true)
                    }
                }

                LazyColumn(
                    modifier = Modifier.fillMaxSize(),
                    contentPadding = PaddingValues(start = 16.dp, top = 66.dp, end = 16.dp, bottom = 92.dp),
                    verticalArrangement = Arrangement.spacedBy(20.dp),
                ) {
                    if (filteredOptions.isNotEmpty()) {
                        item(key = "options-section") {
                            SettingsGroupCard(
                                title = "Options",
                                rows = filteredOptions,
                                onSelect = { selectedCategory = it },
                            )
                        }
                    }
                    if (filteredCore.isNotEmpty()) {
                        item(key = "core-section") {
                            SettingsGroupCard(
                                title = "Core plugins",
                                rows = filteredCore,
                                onSelect = { selectedCategory = it },
                            )
                        }
                    }
                    if (filteredOptions.isEmpty() && filteredCore.isEmpty()) {
                        item(key = "empty") {
                            Text(
                                text = "No matching settings.",
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                modifier = Modifier.padding(top = 24.dp, start = 8.dp),
                            )
                        }
                    }
                }

                Box(
                    modifier = Modifier
                        .align(Alignment.TopCenter)
                        .fillMaxWidth()
                        .background(
                            Brush.verticalGradient(
                                0.0f to MaterialTheme.colorScheme.background,
                                0.72f to MaterialTheme.colorScheme.background.copy(alpha = 0.92f),
                                1.0f to Color.Transparent,
                            ),
                        )
                        .padding(start = 16.dp, top = 10.dp, end = 16.dp, bottom = 14.dp),
                ) {
                    Text(
                        text = "Settings",
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier.align(Alignment.Center),
                    )
                    Surface(
                        shape = CircleShape,
                        color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.92f),
                        border = BorderStroke(0.75.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),
                        modifier = Modifier
                            .align(Alignment.CenterEnd)
                            .size(38.dp)
                            .clip(CircleShape)
                            .clickable(onClick = onDismiss),
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(
                                Icons.Outlined.Close,
                                contentDescription = "Close settings",
                                modifier = Modifier.size(18.dp),
                            )
                        }
                    }
                }

                Surface(
                    shape = CircleShape,
                    color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.96f),
                    border = BorderStroke(0.75.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.5f)),
                    modifier = Modifier
                        .align(Alignment.BottomCenter)
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 12.dp)
                        .height(46.dp),
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(horizontal = 14.dp),
                    ) {
                        Icon(
                            Icons.Outlined.Search,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(18.dp),
                        )
                        Spacer(modifier = Modifier.width(8.dp))
                        Box(
                            contentAlignment = Alignment.CenterStart,
                            modifier = Modifier.weight(1f),
                        ) {
                            if (searchQuery.isEmpty()) {
                                Text(
                                    text = "Search settings...",
                                    style = MaterialTheme.typography.bodyLarge,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                )
                            }
                            BasicTextField(
                                value = searchQuery,
                                onValueChange = { searchQuery = it },
                                singleLine = true,
                                textStyle = TextStyle(
                                    color = MaterialTheme.colorScheme.onSurface,
                                    fontSize = 16.sp,
                                ),
                                cursorBrush = SolidColor(MaterialTheme.colorScheme.primary),
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        if (searchQuery.isNotEmpty()) {
                            IconButton(
                                onClick = { searchQuery = "" },
                                modifier = Modifier.size(28.dp),
                            ) {
                                Icon(
                                    Icons.Outlined.Close,
                                    contentDescription = "Clear search",
                                    modifier = Modifier.size(16.dp),
                                )
                            }
                        }
                    }
                }
            } else {
                Column(modifier = Modifier.fillMaxSize()) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 10.dp, vertical = 8.dp),
                    ) {
                        IconButton(onClick = { selectedCategory = null }) {
                            Icon(Icons.Outlined.ArrowBack, contentDescription = "Back")
                        }
                        Text(
                            text = activeCategory.title,
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.SemiBold,
                            modifier = Modifier.weight(1f),
                        )
                        IconButton(onClick = onDismiss) {
                            Icon(Icons.Outlined.Close, contentDescription = "Close settings")
                        }
                    }
                    HorizontalDivider()
                    LazyColumn(
                        modifier = Modifier.fillMaxSize(),
                        contentPadding = PaddingValues(horizontal = 20.dp, vertical = 16.dp),
                        verticalArrangement = Arrangement.spacedBy(14.dp),
                    ) {
                        settingsDetailItems(
                            category = activeCategory,
                            settings = settings,
                            info = info,
                            onPatch = onPatch,
                            onSelectCategory = { selectedCategory = it },
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun SettingsGroupCard(
    title: String,
    rows: List<AndroidSettingsRow>,
    onSelect: (AndroidSettingsCategory) -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        Text(
            text = title,
            style = MaterialTheme.typography.bodyMedium,
            fontWeight = FontWeight.Medium,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.padding(horizontal = 8.dp),
        )
        Surface(
            shape = RoundedCornerShape(22.dp),
            color = MaterialTheme.colorScheme.surfaceContainer,
            border = BorderStroke(0.75.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.35f)),
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column {
                rows.forEachIndexed { index, row ->
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onSelect(row.category) }
                            .padding(horizontal = 16.dp, vertical = 14.dp),
                    ) {
                        Icon(
                            imageVector = row.icon,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(20.dp),
                        )
                        Spacer(modifier = Modifier.width(14.dp))
                        Text(
                            text = row.title,
                            style = MaterialTheme.typography.bodyLarge,
                            modifier = Modifier.weight(1f),
                        )
                        Icon(
                            imageVector = Icons.Outlined.ChevronRight,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.65f),
                            modifier = Modifier.size(18.dp),
                        )
                    }
                    if (index < rows.lastIndex) {
                        HorizontalDivider(
                            modifier = Modifier.padding(start = 50.dp),
                            color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.35f),
                        )
                    }
                }
            }
        }
    }
}

private fun androidx.compose.foundation.lazy.LazyListScope.settingsDetailItems(
    category: AndroidSettingsCategory,
    settings: MobileSettings?,
    info: VaultInfo?,
    onPatch: (SettingsPatch) -> Unit,
    onSelectCategory: (AndroidSettingsCategory) -> Unit,
) {
    when (category) {
        AndroidSettingsCategory.GENERAL -> {
            item {
                Text(
                    text = "scoria-mobile v${ScoriaBridge.version}" + (info?.let { " · ${it.name} · ${it.configDir}" } ?: ""),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            if (settings != null) {
                item {
                    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Text("Default view for new notes", style = MaterialTheme.typography.bodyMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            listOf("preview" to "Reading view", "source" to "Editing view").forEach { (id, label) ->
                                FilterChip(
                                    selected = settings.defaultViewMode == id,
                                    onClick = { onPatch(SettingsPatch(defaultViewMode = id)) },
                                    label = { Text(label) },
                                )
                            }
                        }
                    }
                }
            }
        }

        AndroidSettingsCategory.APPEARANCE -> {
            if (settings == null) {
                item { Text("Open a vault to configure appearance settings.", color = MaterialTheme.colorScheme.onSurfaceVariant) }
            } else {
                item {
                    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Text("Base color scheme", style = MaterialTheme.typography.bodyMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            listOf("system" to "System", "moonstone" to "Light", "obsidian" to "Dark").forEach { (id, label) ->
                                FilterChip(
                                    selected = settings.theme == id,
                                    onClick = { onPatch(SettingsPatch(theme = id)) },
                                    label = { Text(label) },
                                )
                            }
                        }
                    }
                }
                item {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Text("Accent color", style = MaterialTheme.typography.bodyMedium)
                            if (settings.accentColor != null) {
                                TextButton(onClick = { onPatch(SettingsPatch(accentColor = "")) }) {
                                    Text("Reset")
                                }
                            }
                        }
                        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            AccentPresets.forEach { (hex, argb) ->
                                val selected = settings.accentColor.equals(hex, ignoreCase = true)
                                Surface(
                                    shape = CircleShape,
                                    color = Color(argb),
                                    border = if (selected) BorderStroke(2.dp, MaterialTheme.colorScheme.onSurface) else null,
                                    modifier = Modifier
                                        .size(30.dp)
                                        .clickable { onPatch(SettingsPatch(accentColor = hex)) },
                                ) {}
                            }
                        }
                    }
                }
                item {
                    StepperRow(
                        label = "Font size",
                        valueText = "${settings.baseFontSize} px",
                        canDecrement = settings.baseFontSize > 12,
                        canIncrement = settings.baseFontSize < 28,
                        onDecrement = { onPatch(SettingsPatch(baseFontSize = settings.baseFontSize - 1)) },
                        onIncrement = { onPatch(SettingsPatch(baseFontSize = settings.baseFontSize + 1)) },
                    )
                }
                if (settings.availableThemes.isNotEmpty()) {
                    item {
                        Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text("Community theme", style = MaterialTheme.typography.bodyMedium)
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                FilterChip(
                                    selected = settings.cssTheme == null,
                                    onClick = { onPatch(SettingsPatch(cssTheme = "")) },
                                    label = { Text("Default") },
                                )
                                settings.availableThemes.forEach { name ->
                                    FilterChip(
                                        selected = settings.cssTheme == name,
                                        onClick = { onPatch(SettingsPatch(cssTheme = name)) },
                                        label = { Text(name) },
                                    )
                                }
                            }
                        }
                    }
                }
                settings.availableSnippets.forEach { snippet ->
                    item(key = "snippet:$snippet") {
                        val enabled = snippet in settings.enabledCssSnippets
                        SwitchRow(
                            label = "Snippet: $snippet",
                            checked = enabled,
                            onCheckedChange = { on ->
                                val next = settings.enabledCssSnippets.toMutableList()
                                if (on && snippet !in next) next.add(snippet) else next.remove(snippet)
                                onPatch(SettingsPatch(enabledCssSnippets = next))
                            },
                        )
                    }
                }
            }
        }

        AndroidSettingsCategory.INTERFACE -> {
            if (settings == null) {
                item { Text("Open a vault to configure interface settings.", color = MaterialTheme.colorScheme.onSurfaceVariant) }
            } else {
                item {
                    SwitchRow(
                        label = "Show inline title",
                        checked = settings.showInlineTitle,
                        onCheckedChange = { onPatch(SettingsPatch(showInlineTitle = it)) },
                    )
                }
                item {
                    SwitchRow(
                        label = "Readable line length",
                        checked = settings.readableLineLength,
                        onCheckedChange = { onPatch(SettingsPatch(readableLineLength = it)) },
                    )
                }
                item {
                    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Text("Properties in document", style = MaterialTheme.typography.bodyMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            listOf("visible" to "Visible", "hidden" to "Hidden", "source" to "Source").forEach { (id, label) ->
                                FilterChip(
                                    selected = settings.propertiesInDocument == id,
                                    onClick = { onPatch(SettingsPatch(propertiesInDocument = id)) },
                                    label = { Text(label) },
                                )
                            }
                        }
                    }
                }
            }
        }

        AndroidSettingsCategory.EDITOR -> {
            if (settings == null) {
                item { Text("Open a vault to configure editor settings.", color = MaterialTheme.colorScheme.onSurfaceVariant) }
            } else {
                item {
                    SwitchRow(
                        label = "Strict line breaks",
                        checked = settings.strictLineBreaks,
                        onCheckedChange = { onPatch(SettingsPatch(strictLineBreaks = it)) },
                    )
                }
                item {
                    SwitchRow(
                        label = "Smart indent lists",
                        checked = settings.smartIndentList,
                        onCheckedChange = { onPatch(SettingsPatch(smartIndentList = it)) },
                    )
                }
                item {
                    SwitchRow(
                        label = "Indent using tabs",
                        checked = settings.useTab,
                        onCheckedChange = { onPatch(SettingsPatch(useTab = it)) },
                    )
                }
                item {
                    StepperRow(
                        label = "Tab size",
                        valueText = "${settings.tabSize}",
                        canDecrement = settings.tabSize > 1,
                        canIncrement = settings.tabSize < 8,
                        onDecrement = { onPatch(SettingsPatch(tabSize = settings.tabSize - 1)) },
                        onIncrement = { onPatch(SettingsPatch(tabSize = settings.tabSize + 1)) },
                    )
                }
            }
        }

        AndroidSettingsCategory.FILES_AND_LINKS -> {
            if (settings != null) {
                item {
                    SwitchRow(
                        label = "Strict line breaks",
                        checked = settings.strictLineBreaks,
                        onCheckedChange = { onPatch(SettingsPatch(strictLineBreaks = it)) },
                    )
                }
            }
            if (info != null) {
                item {
                    Text(
                        text = "Config folder: ${info.configDir}",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
        }

        AndroidSettingsCategory.CORE_PLUGINS -> {
            item {
                SettingsGroupCard(
                    title = "Core plugins",
                    rows = CorePluginRows,
                    onSelect = onSelectCategory,
                )
            }
        }

        AndroidSettingsCategory.KEYCHAIN -> {
            item {
                Text(
                    text = "Keychain stores saved credentials and tokens used by mobile vault integrations.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }

        AndroidSettingsCategory.COMMUNITY_PLUGINS -> {
            item {
                Text(
                    text = "Community JavaScript plugins are disabled in Scoria Mobile.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }

        else -> {
            item {
                Text(
                    text = "${category.title} respects your vault configuration. Additional mobile controls will appear in incremental updates.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}

@Composable
private fun SwitchRow(
    label: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
        modifier = Modifier.fillMaxWidth(),
    ) {
        Text(label, style = MaterialTheme.typography.bodyMedium)
        Switch(checked = checked, onCheckedChange = onCheckedChange)
    }
}

@Composable
private fun StepperRow(
    label: String,
    valueText: String,
    canDecrement: Boolean,
    canIncrement: Boolean,
    onDecrement: () -> Unit,
    onIncrement: () -> Unit,
) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
        modifier = Modifier.fillMaxWidth(),
    ) {
        Text(label, style = MaterialTheme.typography.bodyMedium)
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onDecrement, enabled = canDecrement) {
                Icon(Icons.Outlined.Remove, contentDescription = "Decrease")
            }
            Text(valueText, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.SemiBold)
            IconButton(onClick = onIncrement, enabled = canIncrement) {
                Icon(Icons.Outlined.Add, contentDescription = "Increase")
            }
        }
    }
}
