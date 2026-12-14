import SwiftUI

struct VBPacksView: View {
@EnvironmentObject var vbStore: VBStore
@Binding var vbPath: NavigationPath
@State private var vbShowsImport = false

var body: some View {
NavigationStack(path: $vbPath) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "packs.eyebrow", vbTitleKey: "packs.title")
HStack(spacing: VBMetric.vbSpaceM) {
Button {
VBHaptics.vbTick()
vbPath.append(VBEditorLink(vbPackId: ""))
} label: {
Text("packs.new.button")
}
.buttonStyle(VBSlabButtonStyle())
Button {
VBHaptics.vbTick()
vbShowsImport = true
} label: {
Text("packs.import.button")
}
.buttonStyle(VBOutlineButtonStyle())
}
VBSectionLabel(vbKey: "packs.section.house")
ForEach(vbStore.vbHousePacks) { vbPack in
vbPackButton(forPack: vbPack)
}
VBSectionLabel(vbKey: "packs.section.yours")
if (vbStore.vbCustomPacks.isEmpty) {
VBEmptyState(vbArtName: "", vbEmoji: VBEmoji.vbCustomPack, vbTitleKey: "packs.empty.title", vbMessage: NSLocalizedString("packs.empty.body", comment: ""))
} else {
ForEach(vbStore.vbSortedCustomPacks) { vbPack in
vbPackButton(forPack: vbPack)
}
}
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.top, VBMetric.vbSpaceM)
.padding(.bottom, VBMetric.vbBottomInset)
}
.background(VBColor.vbKraft.ignoresSafeArea())
.toolbar(.hidden, for: .navigationBar)
.toolbar(.hidden, for: .tabBar)
.navigationDestination(for: VBPackLink.self) { vbLink in
VBPackDetailView(vbPackId: vbLink.vbPackId, vbPath: $vbPath)
}
.navigationDestination(for: VBEditorLink.self) { vbLink in
VBPackEditorView(vbPackId: vbLink.vbPackId)
}
.sheet(isPresented: $vbShowsImport) {
VBImportSheet { vbPack in
vbPath.append(VBPackLink(vbPackId: vbPack.id))
}
}
}
}

func vbPackButton(forPack: VBPack) -> some View {
Button {
VBHaptics.vbTick()
vbPath.append(VBPackLink(vbPackId: forPack.id))
} label: {
VBPackTicket(vbPack: forPack, vbPlayed: vbStore.vbGamesPlayed(forPack: forPack), vbIsLive: vbStore.vbCurrentGame?.vbPackId == forPack.id)
}
.buttonStyle(VBPressButtonStyle())
}
}

struct VBPackTicket: View {
let vbPack: VBPack
let vbPlayed: Int
let vbIsLive: Bool

var body: some View {
VStack(alignment: .leading, spacing: 0) {
if (vbPack.vbArtName.isEmpty == false) {
VBArtImage(vbName: vbPack.vbArtName, vbFallbackEmoji: vbPack.vbEmoji, vbHeight: VBMetric.vbArtCard)
}
HStack(alignment: .top, spacing: VBMetric.vbSpaceM) {
Text(vbPack.vbEmoji)
.font(VBFont.vbEmoji(size: VBMetric.vbSpaceXXL))
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
HStack(spacing: VBMetric.vbSpaceS) {
Text(vbPack.vbTitle)
.font(VBFont.vbHeadline)
.foregroundColor(VBColor.vbInk)
.multilineTextAlignment(.leading)
if (vbIsLive == true) {
Text("packs.badge.live")
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(VBColor.vbTicket)
.padding(.horizontal, VBMetric.vbSpaceXS)
.padding(.vertical, 2)
.background(VBColor.vbStamp)
}
}
if (vbPack.vbBlurb.isEmpty == false) {
Text(vbPack.vbBlurb)
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.multilineTextAlignment(.leading)
.fixedSize(horizontal: false, vertical: true)
}
HStack(spacing: VBMetric.vbSpaceM) {
Text(String(format: NSLocalizedString("packs.meta.phrases", comment: ""), vbPack.vbPhrases.count))
Text(String(format: NSLocalizedString("packs.meta.played", comment: ""), vbPlayed))
Spacer(minLength: 0)
ForEach(VBGrid.vbSizes, id: \.self) { vbSize in
VBGridGlyph(vbSize: vbSize, vbIsLit: vbPack.vbFits(gridSize: vbSize))
}
}
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking / 2)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
.padding(.top, VBMetric.vbSpaceXS)
}
}
.padding(VBMetric.vbSpaceL)
}
.frame(maxWidth: .infinity, alignment: .leading)
.background(VBColor.vbTicket)
.clipShape(VBTicketShape())
}
}
