import SwiftUI

struct VBShellView: View {
@EnvironmentObject var vbStore: VBStore
@State private var vbPacksPath = NavigationPath()
@State private var vbArchivePath = NavigationPath()

var body: some View {
ZStack(alignment: .bottom) {
VBColor.vbKraft
.ignoresSafeArea()
TabView(selection: $vbStore.vbSelectedTab) {
VBPacksView(vbPath: $vbPacksPath)
.tag(VBTab.vbPacks)
VBPlayView()
.tag(VBTab.vbPlay)
VBArchiveView(vbPath: $vbArchivePath)
.tag(VBTab.vbArchive)
}
.frame(maxWidth: VBMetric.vbColumnWidth)
VStack(spacing: 0) {
VBColor.vbKraft
.frame(height: 0)
.background(VBColor.vbKraft.ignoresSafeArea(edges: .top))
Spacer()
}
.allowsHitTesting(false)
if (vbShowsTabBar == true) {
VBTabBar(vbSelectedTab: vbStore.vbSelectedTab) { vbTab in
vbSelect(tab: vbTab)
}
.transition(.move(edge: .bottom))
}
}
.ignoresSafeArea(.keyboard, edges: .bottom)
.animation(VBMotion.vbSpring, value: vbShowsTabBar)
.overlay {
if (vbStore.vbBingoSeatId.isEmpty == false) {
VBBingoOverlay()
.transition(.opacity)
}
}
.animation(VBMotion.vbFade, value: vbStore.vbBingoSeatId)
}

var vbShowsTabBar: Bool {
if (vbStore.vbSelectedTab == VBTab.vbPacks) {
return vbPacksPath.isEmpty
} else if (vbStore.vbSelectedTab == VBTab.vbArchive) {
return vbArchivePath.isEmpty
}
return true
}

func vbSelect(tab: Int) {
VBHaptics.vbTick()
if (tab == vbStore.vbSelectedTab) {
if (tab == VBTab.vbPacks) {
vbPacksPath = NavigationPath()
} else if (tab == VBTab.vbArchive) {
vbArchivePath = NavigationPath()
}
}
vbStore.vbSelectedTab = tab
}
}

struct VBTabBar: View {
let vbSelectedTab: Int
let vbOnSelect: (Int) -> Void

var body: some View {
HStack(spacing: 0) {
VBTabBarItem(vbAssetName: VBArt.vbTabPacks, vbSymbolName: "square.stack.3d.up", vbTitleKey: "tab.packs", vbIsSelected: vbSelectedTab == VBTab.vbPacks) {
vbOnSelect(VBTab.vbPacks)
}
VBTabBarItem(vbAssetName: VBArt.vbTabPlay, vbSymbolName: "circle.grid.3x3", vbTitleKey: "tab.play", vbIsSelected: vbSelectedTab == VBTab.vbPlay) {
vbOnSelect(VBTab.vbPlay)
}
VBTabBarItem(vbAssetName: VBArt.vbTabArchive, vbSymbolName: "archivebox", vbTitleKey: "tab.archive", vbIsSelected: vbSelectedTab == VBTab.vbArchive) {
vbOnSelect(VBTab.vbArchive)
}
}
.frame(height: VBMetric.vbTabBarHeight)
.background(VBColor.vbBark.ignoresSafeArea(edges: .bottom))
}
}

struct VBTabBarItem: View {
let vbAssetName: String
let vbSymbolName: String
let vbTitleKey: String
let vbIsSelected: Bool
let vbAction: () -> Void

var body: some View {
Button {
vbAction()
} label: {
VStack(spacing: VBMetric.vbSpaceXS) {
Rectangle()
.fill(vbIsSelected ? VBColor.vbStamp : VBColor.vbBark)
.frame(width: VBMetric.vbSpaceXL, height: VBMetric.vbSpaceXS)
VBTabGlyph(vbAssetName: vbAssetName, vbSymbolName: vbSymbolName)
.frame(width: VBMetric.vbSpaceXL, height: VBMetric.vbSpaceXL)
Text(LocalizedStringKey(vbTitleKey))
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
}
.foregroundColor(vbIsSelected ? VBColor.vbOnBark : VBColor.vbOnBarkFaded)
.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
.contentShape(Rectangle())
}
.buttonStyle(VBPressButtonStyle())
.animation(VBMotion.vbSnap, value: vbIsSelected)
}
}
