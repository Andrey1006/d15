import SwiftUI

struct VBArchiveView: View {
@EnvironmentObject var vbStore: VBStore
@Binding var vbPath: NavigationPath

var body: some View {
NavigationStack(path: $vbPath) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
HStack(alignment: .top) {
VBTabHeader(vbEyebrowKey: "archive.eyebrow", vbTitleKey: "archive.title")
Button {
VBHaptics.vbTick()
vbPath.append(VBSettingsLink(vbFromTab: VBTab.vbArchive))
} label: {
Image(systemName: "gearshape")
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbTicket)
.frame(width: VBMetric.vbChipHeight, height: VBMetric.vbChipHeight)
.background(VBColor.vbInk)
}
.buttonStyle(VBPressButtonStyle())
}
if (vbStore.vbFinishedGames.isEmpty) {
VBEmptyState(vbArtName: VBArt.vbEmptyArchive, vbEmoji: VBEmoji.vbArchive, vbTitleKey: "archive.empty.title", vbMessage: NSLocalizedString("archive.empty.body", comment: ""))
Button {
VBHaptics.vbTick()
vbStore.vbSelectedTab = VBTab.vbPlay
} label: {
Text("archive.empty.button")
}
.buttonStyle(VBSlabButtonStyle())
} else {
vbCounters
vbLeaderboard
VBSectionLabel(vbKey: "archive.section.rounds")
ForEach(vbStore.vbFinishedGames) { vbGame in
Button {
VBHaptics.vbTick()
vbPath.append(VBGameLink(vbGameId: vbGame.id))
} label: {
VBRoundTicket(vbGame: vbGame)
}
.buttonStyle(VBPressButtonStyle())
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
.navigationDestination(for: VBGameLink.self) { vbLink in
VBGameDetailView(vbGameId: vbLink.vbGameId)
}
.navigationDestination(for: VBSettingsLink.self) { _ in
VBSettingsView()
}
}
}

var vbCounters: some View {
HStack(spacing: VBMetric.vbSpaceS) {
vbCounter(value: String(vbStore.vbFinishedGames.count), labelKey: "archive.counter.rounds", fill: VBColor.vbTicket)
vbCounter(value: String(vbStore.vbMyBingos), labelKey: "archive.counter.bingos", fill: VBColor.vbMustardWash)
vbCounter(value: String(vbTotalStamps), labelKey: "archive.counter.stamps", fill: VBColor.vbTicket)
}
.fixedSize(horizontal: false, vertical: true)
}

var vbTotalStamps: Int {
return vbStore.vbFinishedGames.reduce(0) { vbTotal, vbGame in
vbTotal + vbGame.vbStampCount
}
}

func vbCounter(value: String, labelKey: String, fill: Color) -> some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text(value)
.font(VBFont.vbTitle)
.foregroundColor(VBColor.vbInk)
Text(LocalizedStringKey(labelKey))
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
}
.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
.padding(VBMetric.vbSpaceM)
.background(fill)
.overlay(Rectangle().stroke(VBColor.vbInk, lineWidth: VBMetric.vbHairline))
}

var vbLeaderboard: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceS) {
VBSectionLabel(vbKey: "archive.section.leaders")
ForEach(vbStore.vbLeaderboard) { vbLeader in
HStack(spacing: VBMetric.vbSpaceM) {
Text(vbLeader.id)
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbInk)
.frame(width: VBMetric.vbArtHero * 0.6, alignment: .leading)
.lineLimit(1)
HStack(spacing: VBMetric.vbSpaceXS) {
ForEach(0..<vbLeader.vbRounds, id: \.self) { vbRound in
VBStampMark(vbSeed: vbRound * 17 + vbLeader.id.count, vbDiameter: VBMetric.vbSpaceL, vbAnimatesIn: false)
.opacity(vbRound < vbLeader.vbWins ? 1 : 0.18)
}
}
Spacer(minLength: 0)
Text(String(format: NSLocalizedString("archive.leader.wins", comment: ""), vbLeader.vbWins, vbLeader.vbRounds))
.font(VBFont.vbLabel)
.foregroundColor(VBColor.vbFadedInk)
}
}
if (vbStore.vbTopCliche.isEmpty == false) {
HStack(alignment: .top, spacing: VBMetric.vbSpaceS) {
Text(VBEmoji.vbOneAway)
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text("archive.cliche.label")
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
Text(vbStore.vbTopCliche)
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbInk)
.fixedSize(horizontal: false, vertical: true)
}
}
.padding(.top, VBMetric.vbSpaceS)
}
}
.padding(VBMetric.vbSpaceL)
.background(VBColor.vbTicket)
.clipShape(VBTicketShape())
}
}

struct VBRoundTicket: View {
let vbGame: VBGame

var body: some View {
HStack(alignment: .top, spacing: VBMetric.vbSpaceM) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
HStack(spacing: VBMetric.vbSpaceS) {
Text(vbGame.vbPackEmoji)
Text(vbGame.vbPackTitle)
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbInk)
.lineLimit(1)
}
if (vbGame.vbNote.isEmpty == false) {
Text(vbGame.vbNote)
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.lineLimit(2)
}
Text(VBRoundTicket.vbDateText(for: vbGame))
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking / 2)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
Spacer(minLength: VBMetric.vbSpaceXS)
if let vbWinner = vbGame.vbWinners.first {
HStack(spacing: VBMetric.vbSpaceXS) {
Text(VBEmoji.vbTrophy)
Text(vbWinner.vbName)
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbInk)
}
} else {
Text("archive.round.nowinner")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
}
}
Spacer(minLength: 0)
if let vbSeat = vbGame.vbWinners.first ?? vbGame.vbSeats.first {
VBMiniGrid(vbSize: vbGame.vbGridSize, vbCells: vbSeat.vbCells, vbStamps: vbSeat.vbStamps, vbLine: vbSeat.vbClaimedLine)
}
}
.padding(VBMetric.vbSpaceL)
.frame(maxWidth: .infinity, alignment: .leading)
.background(VBColor.vbTicket)
.clipShape(VBTicketShape())
}

static func vbDateText(for game: VBGame) -> String {
let vbFormatter = DateFormatter()
vbFormatter.dateStyle = .medium
vbFormatter.timeStyle = .none
let vbDate = vbFormatter.string(from: Date(timeIntervalSince1970: game.vbStartedAt))
return vbDate + " · " + game.vbRoomCode
}
}
