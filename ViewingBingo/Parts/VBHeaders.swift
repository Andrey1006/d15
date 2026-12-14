import SwiftUI

struct VBTabHeader: View {
let vbEyebrowKey: String
let vbTitleKey: String

var body: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text(LocalizedStringKey(vbEyebrowKey))
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbStampDeep)
Text(LocalizedStringKey(vbTitleKey))
.font(VBFont.vbTitle)
.tracking(VBMetric.vbTitleTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
}
.frame(maxWidth: .infinity, alignment: .leading)
}
}

struct VBBackBar: View {
let vbTitle: String
@Environment(\.dismiss) private var vbDismiss

var body: some View {
HStack(spacing: VBMetric.vbSpaceM) {
Button {
VBHaptics.vbTick()
vbDismiss()
} label: {
Image(systemName: "arrow.left")
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbTicket)
.frame(width: VBMetric.vbChipHeight, height: VBMetric.vbChipHeight)
.background(VBColor.vbInk)
}
.buttonStyle(VBPressButtonStyle())
Text(vbTitle)
.font(VBFont.vbSubhead)
.textCase(.uppercase)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(VBColor.vbInk)
.lineLimit(1)
Spacer()
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.vertical, VBMetric.vbSpaceS)
}
}

struct VBSectionLabel: View {
let vbKey: String

var body: some View {
HStack(spacing: VBMetric.vbSpaceS) {
Text(LocalizedStringKey(vbKey))
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
Rectangle()
.fill(VBColor.vbInk)
.frame(height: VBMetric.vbHairline)
}
}
}

struct VBEmptyState: View {
let vbArtName: String
let vbEmoji: String
let vbTitleKey: String
let vbMessage: String

var body: some View {
VStack(spacing: 0) {
VBArtImage(vbName: vbArtName, vbFallbackEmoji: vbEmoji, vbHeight: VBMetric.vbArtCard * 1.4)
VStack(spacing: VBMetric.vbSpaceS) {
Text(LocalizedStringKey(vbTitleKey))
.font(VBFont.vbHeadline)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
.multilineTextAlignment(.center)
Text(vbMessage)
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.multilineTextAlignment(.center)
.fixedSize(horizontal: false, vertical: true)
}
.padding(VBMetric.vbSpaceL)
}
.frame(maxWidth: .infinity)
.background(VBColor.vbTicket)
.clipShape(VBTicketShape())
}
}

struct VBPlaceBadge: View {
let vbPlace: Int

var body: some View {
Text(VBPlaceBadge.vbOrdinal(forPlace: vbPlace))
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
.padding(.horizontal, VBMetric.vbSpaceS)
.padding(.vertical, VBMetric.vbSpaceXS)
.background(vbPlace == 1 ? VBColor.vbMustard : VBColor.vbMustardWash)
}

static func vbOrdinal(forPlace: Int) -> String {
if (forPlace == 1) {
return NSLocalizedString("place.first", comment: "")
} else if (forPlace == 2) {
return NSLocalizedString("place.second", comment: "")
} else if (forPlace == 3) {
return NSLocalizedString("place.third", comment: "")
}
return String(format: NSLocalizedString("place.other", comment: ""), forPlace)
}
}

struct VBMiniGrid: View {
let vbSize: Int
let vbCells: [Int]
let vbStamps: [Int]
let vbLine: [Int]
var vbSquare: CGFloat = VBMetric.vbMiniSquare

var body: some View {
VStack(spacing: VBMetric.vbMiniGap) {
ForEach(0..<vbSize, id: \.self) { vbRow in
HStack(spacing: VBMetric.vbMiniGap) {
ForEach(0..<vbSize, id: \.self) { vbColumn in
Rectangle()
.fill(vbColor(forCell: vbRow * vbSize + vbColumn))
.frame(width: vbSquare, height: vbSquare)
}
}
}
}
}

func vbColor(forCell: Int) -> Color {
if (vbLine.contains(forCell)) {
return VBColor.vbOlive
}
if (vbStamps.contains(forCell)) {
return VBColor.vbStamp
}
if (forCell < vbCells.count && vbCells[forCell] == VBGrid.vbFreeCell) {
return VBColor.vbMustard
}
return VBColor.vbKraftDeep
}
}

struct VBGridGlyph: View {
let vbSize: Int
let vbIsLit: Bool

var body: some View {
VStack(spacing: VBMetric.vbMiniGap) {
ForEach(0..<vbSize, id: \.self) { _ in
HStack(spacing: VBMetric.vbMiniGap) {
ForEach(0..<vbSize, id: \.self) { _ in
Rectangle()
.fill(vbIsLit ? VBColor.vbInk : VBColor.vbKraftDeep)
.frame(width: VBMetric.vbMiniSquare * 0.8, height: VBMetric.vbMiniSquare * 0.8)
}
}
}
}
}
}
