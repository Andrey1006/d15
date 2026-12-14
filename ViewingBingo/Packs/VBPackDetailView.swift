import SwiftUI

struct VBPackDetailView: View {
@EnvironmentObject var vbStore: VBStore
let vbPackId: String
@Binding var vbPath: NavigationPath
@Environment(\.dismiss) private var vbDismiss
@State private var vbShowsDeal = false
@State private var vbConfirmsDelete = false

var body: some View {
VStack(spacing: 0) {
VBBackBar(vbTitle: NSLocalizedString("pack.detail.bar", comment: ""))
if let vbPack = vbStore.vbPack(withId: vbPackId) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
vbHero(forPack: vbPack)
vbActions(forPack: vbPack)
vbHitParade(forPack: vbPack)
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.bottom, VBMetric.vbSpaceXXL)
}
.sheet(isPresented: $vbShowsDeal) {
VBDealSheet(vbInitialPackId: vbPack.id)
}
.alert("pack.delete.alert.title", isPresented: $vbConfirmsDelete) {
Button("pack.delete.alert.confirm", role: .destructive) {
vbStore.vbDeletePack(packId: vbPack.id)
vbDismiss()
}
Button("common.cancel", role: .cancel) {
}
} message: {
Text("pack.delete.alert.body")
}
} else {
VBEmptyState(vbArtName: "", vbEmoji: VBEmoji.vbTicket, vbTitleKey: "pack.gone.title", vbMessage: NSLocalizedString("pack.gone.body", comment: ""))
.padding(VBMetric.vbScreenEdge)
Spacer()
}
}
.background(VBColor.vbKraft.ignoresSafeArea())
.toolbar(.hidden, for: .navigationBar)
.toolbar(.hidden, for: .tabBar)
}

func vbHero(forPack: VBPack) -> some View {
VStack(alignment: .leading, spacing: 0) {
VBArtImage(vbName: forPack.vbArtName, vbFallbackEmoji: forPack.vbEmoji, vbHeight: VBMetric.vbArtHero)
VStack(alignment: .leading, spacing: VBMetric.vbSpaceS) {
Text(forPack.vbTitle)
.font(VBFont.vbTitle)
.tracking(VBMetric.vbTitleTracking)
.foregroundColor(VBColor.vbInk)
if (forPack.vbBlurb.isEmpty == false) {
Text(forPack.vbBlurb)
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
}
HStack(spacing: VBMetric.vbSpaceM) {
vbFact(value: String(forPack.vbPhrases.count), labelKey: "pack.detail.fact.phrases")
vbFact(value: vbLargestGridText(forPack: forPack), labelKey: "pack.detail.fact.grid")
vbFact(value: String(vbStore.vbGamesPlayed(forPack: forPack)), labelKey: "pack.detail.fact.rounds")
vbFact(value: forPack.vbTag, labelKey: "pack.detail.fact.code")
}
.padding(.top, VBMetric.vbSpaceXS)
}
.padding(VBMetric.vbSpaceL)
}
.background(VBColor.vbTicket)
.clipShape(VBTicketShape())
}

func vbLargestGridText(forPack: VBPack) -> String {
let vbSize = forPack.vbLargestGrid
return String(format: NSLocalizedString("grid.size.format", comment: ""), vbSize, vbSize)
}

func vbFact(value: String, labelKey: String) -> some View {
VStack(alignment: .leading, spacing: 2) {
Text(value)
.font(VBFont.vbMono)
.foregroundColor(VBColor.vbInk)
Text(LocalizedStringKey(labelKey))
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
}
.frame(maxWidth: .infinity, alignment: .leading)
}

func vbActions(forPack: VBPack) -> some View {
VStack(spacing: VBMetric.vbSpaceM) {
Button {
VBHaptics.vbStamp()
vbShowsDeal = true
} label: {
Text("pack.detail.deal")
}
.buttonStyle(VBSlabButtonStyle())
if (forPack.vbIsBuiltIn == true) {
Button {
VBHaptics.vbTick()
let vbCopy = vbStore.vbCopyPack(forPack)
vbPath.append(VBEditorLink(vbPackId: vbCopy.id))
} label: {
Text("pack.detail.copy")
}
.buttonStyle(VBOutlineButtonStyle())
} else {
HStack(spacing: VBMetric.vbSpaceM) {
Button {
VBHaptics.vbTick()
vbPath.append(VBEditorLink(vbPackId: forPack.id))
} label: {
Text("pack.detail.edit")
}
.buttonStyle(VBOutlineButtonStyle())
ShareLink(item: vbStore.vbShareText(forPack: forPack)) {
Text("pack.detail.share")
}
.buttonStyle(VBOutlineButtonStyle())
}
Button {
VBHaptics.vbRefuse()
vbConfirmsDelete = true
} label: {
Text("pack.detail.delete")
}
.buttonStyle(VBQuietButtonStyle())
.padding(.top, VBMetric.vbSpaceXS)
}
}
}

func vbHitParade(forPack: VBPack) -> some View {
let vbLines = vbStore.vbHitParade(forPack: forPack)
let vbHasRounds = vbStore.vbGamesPlayed(forPack: forPack) > 0
return VStack(alignment: .leading, spacing: VBMetric.vbSpaceM) {
VBSectionLabel(vbKey: "pack.parade.title")
if (vbHasRounds == true) {
Text("pack.parade.body")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
} else {
Text("pack.parade.empty")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
}
VStack(spacing: 0) {
ForEach(vbLines) { vbLine in
VBHitRow(vbLine: vbLine, vbShowsMeter: vbHasRounds)
}
}
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(VBColor.vbRule, lineWidth: VBMetric.vbHairline))
}
}
}

struct VBHitRow: View {
let vbLine: VBHitLine
let vbShowsMeter: Bool

var body: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
HStack(alignment: .firstTextBaseline, spacing: VBMetric.vbSpaceS) {
Text(vbLine.id)
.font(VBFont.vbBody)
.foregroundColor(vbLine.vbDealt > 0 || vbShowsMeter == false ? VBColor.vbInk : VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
Spacer(minLength: VBMetric.vbSpaceS)
if (vbShowsMeter == true) {
Text(vbScoreText)
.font(VBFont.vbLabel)
.foregroundColor(vbLine.vbDealt > 0 ? VBColor.vbInk : VBColor.vbFadedInk)
}
}
if (vbShowsMeter == true && vbLine.vbDealt > 0) {
GeometryReader { vbProxy in
ZStack(alignment: .leading) {
Rectangle()
.fill(VBColor.vbKraftDeep)
Rectangle()
.fill(vbLine.vbRate >= 0.99 ? VBColor.vbStamp : VBColor.vbMustard)
.frame(width: vbProxy.size.width * CGFloat(vbLine.vbRate))
}
}
.frame(height: VBMetric.vbBarHeight)
}
}
.padding(.horizontal, VBMetric.vbSpaceM)
.padding(.vertical, VBMetric.vbSpaceS)
.overlay(alignment: .bottom) {
Rectangle()
.fill(VBColor.vbRule)
.frame(height: VBMetric.vbHairline)
}
}

var vbScoreText: String {
if (vbLine.vbDealt == 0) {
return NSLocalizedString("pack.parade.notdealt", comment: "")
}
return String(format: NSLocalizedString("pack.parade.score", comment: ""), vbLine.vbHits, vbLine.vbDealt)
}
}
