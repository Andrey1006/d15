import SwiftUI

struct VBGameDetailView: View {
@EnvironmentObject var vbStore: VBStore
let vbGameId: String
@Environment(\.dismiss) private var vbDismiss
@State private var vbConfirmsDelete = false

var body: some View {
VStack(spacing: 0) {
VBBackBar(vbTitle: NSLocalizedString("round.bar", comment: ""))
if let vbGame = vbStore.vbGame(withId: vbGameId) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
vbSummary(game: vbGame)
VBSectionLabel(vbKey: "round.section.happened")
vbHappened(game: vbGame)
VBSectionLabel(vbKey: "round.section.cards")
ForEach(vbOrderedSeats(game: vbGame)) { vbSeat in
VBCardView(vbGame: vbGame, vbSeat: vbSeat, vbIsReadOnly: true)
}
Button {
VBHaptics.vbRefuse()
vbConfirmsDelete = true
} label: {
Text("round.delete")
}
.buttonStyle(VBQuietButtonStyle())
.padding(.top, VBMetric.vbSpaceS)
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.bottom, VBMetric.vbSpaceXXL)
}
} else {
VBEmptyState(vbArtName: "", vbEmoji: VBEmoji.vbArchive, vbTitleKey: "round.gone.title", vbMessage: NSLocalizedString("round.gone.body", comment: ""))
.padding(VBMetric.vbScreenEdge)
Spacer()
}
}
.background(VBColor.vbKraft.ignoresSafeArea())
.toolbar(.hidden, for: .navigationBar)
.toolbar(.hidden, for: .tabBar)
.alert("round.delete.alert.title", isPresented: $vbConfirmsDelete) {
Button("round.delete.alert.confirm", role: .destructive) {
vbStore.vbDeleteGame(gameId: vbGameId)
vbDismiss()
}
Button("common.cancel", role: .cancel) {
}
} message: {
Text("round.delete.alert.body")
}
}

func vbOrderedSeats(game: VBGame) -> [VBSeat] {
let vbUnplaced = game.vbSeats.filter { vbSeat in
vbSeat.vbPlace == 0
}
return game.vbWinners + vbUnplaced
}

func vbSummary(game: VBGame) -> some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceS) {
HStack(spacing: VBMetric.vbSpaceS) {
Text(game.vbPackEmoji)
.font(VBFont.vbHeadline)
Text(game.vbPackTitle)
.font(VBFont.vbTitle)
.tracking(VBMetric.vbTitleTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
.lineLimit(2)
.minimumScaleFactor(0.7)
}
if (game.vbNote.isEmpty == false) {
Text(game.vbNote)
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
}
Text(VBRoundTicket.vbDateText(for: game))
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking / 2)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
HStack(spacing: VBMetric.vbSpaceS) {
Text(vbModeKey(game: game))
.font(VBFont.vbLabel)
.textCase(.uppercase)
.foregroundColor(VBColor.vbTicket)
.padding(.horizontal, VBMetric.vbSpaceS)
.padding(.vertical, VBMetric.vbSpaceXS)
.background(VBColor.vbInk)
Text(String(format: NSLocalizedString("round.stamps", comment: ""), game.vbStampCount))
.font(VBFont.vbLabel)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
}
}
}

func vbModeKey(game: VBGame) -> LocalizedStringKey {
if (game.vbMode == VBMode.vbTable) {
return LocalizedStringKey("mode.table.title")
}
return LocalizedStringKey("mode.ownphone.title")
}

func vbHappened(game: VBGame) -> some View {
let vbPhrases = game.vbPhrases.filter { vbPhrase in
game.vbHappenedPhrases.contains(vbPhrase)
}
return VStack(alignment: .leading, spacing: 0) {
if (vbPhrases.isEmpty) {
Text("round.happened.empty")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.padding(VBMetric.vbSpaceM)
} else {
ForEach(vbPhrases, id: \.self) { vbPhrase in
HStack(alignment: .top, spacing: VBMetric.vbSpaceS) {
VBStampMark(vbSeed: vbPhrase.count * 13, vbDiameter: VBMetric.vbSpaceL, vbAnimatesIn: false)
Text(vbPhrase)
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbInk)
.fixedSize(horizontal: false, vertical: true)
Spacer(minLength: 0)
}
.padding(.horizontal, VBMetric.vbSpaceM)
.padding(.vertical, VBMetric.vbSpaceS)
}
}
}
.frame(maxWidth: .infinity, alignment: .leading)
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(VBColor.vbRule, lineWidth: VBMetric.vbHairline))
}
}
