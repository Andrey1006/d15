import SwiftUI

struct VBDeal {
static let vbMaxSeats = 6
static let vbMaxCompany = 5
static let vbMinTableSeats = 2
static let vbPreferredGrid = 4
}

struct VBDealSheet: View {
@EnvironmentObject var vbStore: VBStore
let vbInitialPackId: String
@Environment(\.dismiss) private var vbDismiss
@State private var vbPackId = ""
@State private var vbGridSize = VBDeal.vbPreferredGrid
@State private var vbMode = VBMode.vbOwnPhone
@State private var vbCompany: [String] = []
@State private var vbNewName = ""
@State private var vbNote = ""
@State private var vbDidLoad = false

var body: some View {
VStack(spacing: 0) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "deal.eyebrow", vbTitleKey: "deal.title")
VBSectionLabel(vbKey: "deal.section.pack")
vbPackStrip
VBTextField(vbPlaceholderKey: "deal.note.placeholder", vbText: $vbNote)
VBSectionLabel(vbKey: "deal.section.grid")
vbGridChoice
VBSectionLabel(vbKey: "deal.section.mode")
VBModeCard(vbArtName: VBArt.vbOwnPhone, vbEmoji: VBEmoji.vbOwnPhone, vbTitleKey: "mode.ownphone.title", vbBodyKey: "mode.ownphone.body", vbIsSelected: vbMode == VBMode.vbOwnPhone) {
VBHaptics.vbTick()
vbMode = VBMode.vbOwnPhone
}
VBModeCard(vbArtName: VBArt.vbTable, vbEmoji: VBEmoji.vbTable, vbTitleKey: "mode.table.title", vbBodyKey: "mode.table.body", vbIsSelected: vbMode == VBMode.vbTable) {
VBHaptics.vbTick()
vbMode = VBMode.vbTable
}
if (vbMode == VBMode.vbTable) {
VBSectionLabel(vbKey: "deal.section.players")
VBSeatList(vbOwnerName: vbStore.vbPlayerName, vbNames: $vbCompany, vbNewName: $vbNewName, vbLimit: VBDeal.vbMaxCompany)
}
if let vbLive = vbStore.vbCurrentGame {
Text(String(format: NSLocalizedString("deal.warning.live", comment: ""), vbLive.vbRoomCode))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbStampDeep)
.fixedSize(horizontal: false, vertical: true)
}
}
.padding(VBMetric.vbScreenEdge)
}
.scrollDismissesKeyboard(.interactively)
VStack(spacing: VBMetric.vbSpaceXS) {
Button {
vbDealCards()
} label: {
Text("deal.confirm")
}
.buttonStyle(VBSlabButtonStyle())
.disabled(vbCanDeal == false)
if (vbCanDeal == false) {
Text("deal.blocker.players")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
}
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.vertical, VBMetric.vbSpaceM)
}
.background(VBColor.vbKraft.ignoresSafeArea())
.presentationDetents([.large])
.onAppear {
vbLoadDefaults()
}
}

var vbSelectedPack: VBPack? {
return vbStore.vbPack(withId: vbPackId)
}

var vbPackStrip: some View {
ScrollView(.horizontal, showsIndicators: false) {
HStack(spacing: VBMetric.vbSpaceS) {
ForEach(vbStore.vbAllPacks) { vbPack in
Button {
VBHaptics.vbTick()
vbPick(pack: vbPack)
} label: {
HStack(spacing: VBMetric.vbSpaceXS) {
Text(vbPack.vbEmoji)
Text(vbPack.vbTitle)
.lineLimit(1)
}
}
.buttonStyle(VBChipButtonStyle(vbIsSelected: vbPack.id == vbPackId))
}
}
.padding(VBMetric.vbHairline * 2)
}
}

var vbGridChoice: some View {
HStack(spacing: VBMetric.vbSpaceS) {
ForEach(VBGrid.vbSizes, id: \.self) { vbSize in
vbGridTile(size: vbSize)
}
}
.fixedSize(horizontal: false, vertical: true)
}

func vbGridTile(size: Int) -> some View {
let vbFits = vbSelectedPack?.vbFits(gridSize: size) ?? false
let vbIsSelected = size == vbGridSize
return Button {
if (vbFits == true) {
VBHaptics.vbTick()
vbGridSize = size
} else {
VBHaptics.vbRefuse()
}
} label: {
VStack(spacing: VBMetric.vbSpaceXS) {
VBGridGlyph(vbSize: size, vbIsLit: vbFits)
Text(String(format: NSLocalizedString("grid.size.format", comment: ""), size, size))
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbInk)
Text(vbGridCaption(size: size, fits: vbFits))
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking / 2)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
.multilineTextAlignment(.center)
}
.frame(maxWidth: .infinity, maxHeight: .infinity)
.padding(.vertical, VBMetric.vbSpaceM)
.background(vbIsSelected ? VBColor.vbMustardWash : VBColor.vbTicket)
.overlay(Rectangle().stroke(vbIsSelected ? VBColor.vbInk : VBColor.vbRule, lineWidth: vbIsSelected ? VBMetric.vbBorder : VBMetric.vbHairline))
.opacity(vbFits ? 1 : 0.5)
}
.buttonStyle(VBPressButtonStyle())
}

func vbGridCaption(size: Int, fits: Bool) -> String {
if (fits == false) {
return String(format: NSLocalizedString("deal.grid.needs", comment: ""), VBGrid.vbPhrasesNeeded(forSize: size))
}
if (size == 3) {
return NSLocalizedString("deal.grid.quick", comment: "")
} else if (size == 4) {
return NSLocalizedString("deal.grid.evening", comment: "")
}
return NSLocalizedString("deal.grid.marathon", comment: "")
}

var vbPlayerNames: [String] {
if (vbMode == VBMode.vbTable) {
return [vbStore.vbPlayerName] + vbCompany
}
return [vbStore.vbPlayerName]
}

var vbCanDeal: Bool {
if (vbSelectedPack == nil) {
return false
}
if (vbMode == VBMode.vbTable) {
return vbPlayerNames.count >= VBDeal.vbMinTableSeats
}
return true
}

func vbLoadDefaults() {
if (vbDidLoad == true) {
return
}
vbDidLoad = true
vbMode = vbStore.vbProfile?.vbMode ?? VBMode.vbOwnPhone
vbCompany = Array((vbStore.vbProfile?.vbCompany ?? []).prefix(VBDeal.vbMaxCompany))
if let vbPack = vbStore.vbPack(withId: vbInitialPackId) ?? vbStore.vbOccasionPack {
vbPick(pack: vbPack)
}
}

func vbPick(pack: VBPack) {
vbPackId = pack.id
if (pack.vbFits(gridSize: VBDeal.vbPreferredGrid) == true) {
vbGridSize = VBDeal.vbPreferredGrid
} else {
vbGridSize = pack.vbLargestGrid
}
}

func vbDealCards() {
if let vbPack = vbSelectedPack {
VBHaptics.vbThump()
vbStore.vbDeal(pack: vbPack, gridSize: vbGridSize, mode: vbMode, names: vbPlayerNames, note: vbNote)
vbDismiss()
}
}
}
