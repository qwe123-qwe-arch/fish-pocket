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
s = s[:start] + '        nil // iOS 27.1 reservedRegions disabled for iOS 27.0 beta' + s[end:]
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
