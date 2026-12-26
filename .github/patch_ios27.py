from pathlib import Path

theme = Path('app/DshIOS/Views/Theme.swift')
s = theme.read_text()
old = '''    @ViewBuilder func steadyBar() -> some View {
        if #available(iOS 27.0, *) {
            toolbarMinimizationBehavior(.never, for: .navigationBar)
        } else {
            self
        }
    }'''
new = '''    @ViewBuilder func steadyBar() -> some View {
        self
    }'''
assert old in s, 'steadyBar block not found'
s = s.replace(old, new, 1)

start = s.find('        // Reserved regions came with the iOS 27.1 SDK')
assert start != -1, 'fold block start not found'
end = s.find('        #endif', start)
assert end != -1, 'fold block end not found'
end += len('        #endif')
s = s[:start] + '        nil // iOS 27.1 reserved API disabled for iOS 27.0 beta' + s[end:]
theme.write_text(s)

live = Path('app/LiveActivity/DshLiveActivity.swift')
s = live.read_text()
bstart = s.find('        // The upright island came with the iOS 27 SDK')
assert bstart != -1, 'CompactLeading body start not found'
bend = s.find('        #endif', bstart)
assert bend != -1, 'CompactLeading body endif not found'
bend += len('        #endif')
s = s[:bstart] + '        Self.full(state)' + s[bend:]

nstart = s.find('    #if canImport(SwiftUI, _version: 8.0)\n    @available(iOS 27.0, *)')
assert nstart != -1, 'Narrowable start not found'
nend = s.find('    #endif\n}', nstart)
assert nend != -1, 'Narrowable end not found'
s = s[:nstart] + s[nend + len('    #endif\n'):]
live.write_text(s)

p = Path('app/project.yml')
s = p.read_text()
old = 'CURRENT_PROJECT_VERSION: "12"'
assert old in s, 'CURRENT_PROJECT_VERSION not found'
s = s.replace(old, 'CURRENT_PROJECT_VERSION: "142"', 1)
p.write_text(s)
print('Patched Theme.swift, DshLiveActivity.swift, project.yml')

activity = Path('app/DshIOS/Views/ActivityPage.swift')
s = activity.read_text()
old_width = '        let width = rows.map { row in row.map(\\.width).reduce(0, +) + spacing * CGFloat(max(row.count - 1, 0)) }.max() ?? 0\n'
new_width = '''        let widths: [CGFloat] = rows.map { row in
            let widths = row.map(\\.width)
            return widths.reduce(0, +) + spacing * CGFloat(max(row.count - 1, 0))
        }
        let width = widths.max() ?? 0
'''
assert old_width in s, 'ChipFlow width expression not found'
s = s.replace(old_width, new_width, 1)
old_height = '        let height = rows.map { $0.map(\\.height).max() ?? 0 }.reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))\n'
new_height = '''        let heights: [CGFloat] = rows.map { row in
            row.map(\\.height).max() ?? 0
        }
        let height = heights.reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
'''
assert old_height in s, 'ChipFlow height expression not found'
s = s.replace(old_height, new_height, 1)
activity.write_text(s)
print('Patched ActivityPage.swift')

composer = Path('app/DshIOS/Views/ComposerView.swift')
s = composer.read_text()
old_onchange = """        .onChange(of: app.commandsRevision) { if context.commandsLoaded { Task { await context.loadCommands(model, app: app) } } }
        .onChange(of: app.revision("permission-presets/catalog-changed")) { Task { await context.loadPermissions(app: app) } }
        .onChange(of: app.settingsRevision) { Task { await context.loadSettings(app: app) } }
"""
new_onchange = """        .onChange(of: app.commandsRevision) { reloadCommandsIfLoaded() }
        .onChange(of: app.revision("permission-presets/catalog-changed")) { reloadPermissions() }
        .onChange(of: app.settingsRevision) { reloadSettings() }
"""
assert old_onchange in s, 'ComposerView onChange block not found'
s = s.replace(old_onchange, new_onchange, 1)
marker = '\n    /// A blank conversation in the chat mode'
assert marker in s, 'ComposerView marker not found'
helpers = """

    private func reloadCommandsIfLoaded() {
        guard context.commandsLoaded else { return }
        Task { await context.loadCommands(model, app: app) }
    }

    private func reloadPermissions() {
        Task { await context.loadPermissions(app: app) }
    }

    private func reloadSettings() {
        Task { await context.loadSettings(app: app) }
    }
"""
s = s.replace(marker, helpers + marker, 1)
composer.write_text(s)
print('Patched ComposerView.swift')


# Simplify the fileImporter result closure for slower Intel Swift type-checking.
old_import = """        .fileImporter(isPresented: $showFiles, allowedContentTypes: [.item], allowsMultipleSelection: true) { result in
            guard case .success(let urls) = result else { return }
            let folders = urls.filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
            if !folders.isEmpty { app.showToast(String(localized: "只有桌面端支持添加文件夹，请添加单个文件")) }
            composer.addFiles(urls.filter { !folders.contains($0) }, origin: .file)
        }
"""
new_import = """        .fileImporter(isPresented: $showFiles, allowedContentTypes: [.item], allowsMultipleSelection: true) { result in
            handleFileImport(result)
        }
"""
assert old_import in s, 'ComposerView fileImporter block not found'
s = s.replace(old_import, new_import, 1)
marker = '\n    /// A blank conversation in the chat mode'
assert marker in s, 'ComposerView marker not found after v3 patch'
extra = """

    private func handleFileImport(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result else { return }
        let folders = urls.filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
        if !folders.isEmpty { app.showToast(String(localized: "只有桌面端支持添加文件夹，请添加单个文件")) }
        let files = urls.filter { !folders.contains($0) }
        composer.addFiles(files, origin: .file)
    }
"""
s = s.replace(marker, extra + marker, 1)
composer.write_text(s)
print('Patched ComposerView fileImporter')
