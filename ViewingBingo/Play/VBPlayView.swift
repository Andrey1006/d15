import SwiftUI

struct VBPlayView: View {
@EnvironmentObject var vbStore: VBStore
@State private var vbShowsDeal = false
@State private var vbShowsJoin = false
@State private var vbConfirmsEnd = false
@State private var vbSeatIndex = 0
@State private var vbPassForward = true

var body: some View {
NavigationStack {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
if let vbGame = vbStore.vbCurrentGame {
vbLiveRound(game: vbGame)
} else {
vbNoRound
}
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.top, VBMetric.vbSpaceM)
.padding(.bottom, VBMetric.vbBottomInset)
}
.background(VBColor.vbKraft.ignoresSafeArea())
.toolbar(.hidden, for: .navigationBar)
.toolbar(.hidden, for: .tabBar)
.onChange(of: vbStore.vbCurrentGame?.id) { _ in
vbSeatIndex = 0
}
.sheet(isPresented: $vbShowsDeal) {
VBDealSheet(vbInitialPackId: vbStore.vbOccasionPack?.id ?? "")
}
.sheet(isPresented: $vbShowsJoin) {
VBJoinSheet()
}
.alert("play.end.alert.title", isPresented: $vbConfirmsEnd) {
Button("play.end.alert.confirm", role: .destructive) {
vbEndRound()
}
Button("common.cancel", role: .cancel) {
}
} message: {
Text("play.end.alert.body")
}
}
}

var vbNoRound: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "play.eyebrow", vbTitleKey: "play.empty.headline")
VBEmptyState(vbArtName: VBArt.vbEmptyPlay, vbEmoji: VBEmoji.vbTicket, vbTitleKey: "play.empty.title", vbMessage: vbInvite)
Button {
VBHaptics.vbStamp()
vbShowsDeal = true
} label: {
Text(vbDealButtonText)
}
.buttonStyle(VBSlabButtonStyle())
Button {
VBHaptics.vbTick()
vbShowsJoin = true
} label: {
Text("play.empty.join")
}
.buttonStyle(VBOutlineButtonStyle())
if let vbLast = vbStore.vbFinishedGames.first {
vbLastRound(game: vbLast)
}
}
}

var vbInvite: String {
let vbTitle = vbStore.vbOccasionPack?.vbTitle ?? ""
return String(format: NSLocalizedString("play.empty.body", comment: ""), vbStore.vbPlayerName, vbTitle)
}

var vbDealButtonText: String {
let vbTitle = vbStore.vbOccasionPack?.vbTitle ?? ""
return String(format: NSLocalizedString("play.empty.deal", comment: ""), vbTitle)
}

func vbLastRound(game: VBGame) -> some View {
HStack(spacing: VBMetric.vbSpaceM) {
Text(game.vbPackEmoji)
.font(VBFont.vbHeadline)
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text("play.last.label")
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
Text(vbLastRoundLine(game: game))
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbInk)
}
Spacer()
}
.padding(VBMetric.vbSpaceM)
.overlay(Rectangle().stroke(VBColor.vbInk, style: StrokeStyle(lineWidth: VBMetric.vbHairline, dash: [VBMetric.vbSpaceXS, VBMetric.vbSpaceXS])))
}

func vbLastRoundLine(game: VBGame) -> String {
if let vbWinner = game.vbWinners.first {
return String(format: NSLocalizedString("play.last.winner", comment: ""), game.vbPackTitle, vbWinner.vbName)
}
return String(format: NSLocalizedString("play.last.nowinner", comment: ""), game.vbPackTitle)
}

func vbLiveRound(game: VBGame) -> some View {
let vbIndex = min(vbSeatIndex, game.vbSeats.count - 1)
let vbSeat = game.vbSeats[max(vbIndex, 0)]
return VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
vbRoundHeader(game: game)
if (game.vbMode == VBMode.vbTable) {
vbSeatPicker(game: game, selected: vbIndex)
}
VBCardView(vbGame: game, vbSeat: vbSeat, vbOnStamp: { vbCell, vbSpot in
vbStamp(seat: vbSeat, cell: vbCell, spot: vbSpot)
}, vbOnWipe: { vbCell in
VBHaptics.vbTick()
withAnimation(VBMotion.vbFade) {
vbStore.vbWipeStamp(seatId: vbSeat.id, cell: vbCell)
}
}, vbOnClaim: { vbLine in
VBHaptics.vbThump()
vbStore.vbClaim(seatId: vbSeat.id, line: vbLine)
})
.id(vbSeat.id)
.transition(.asymmetric(insertion: .move(edge: vbPassForward ? .trailing : .leading).combined(with: .opacity), removal: .move(edge: vbPassForward ? .leading : .trailing).combined(with: .opacity)))
vbStatus(game: game, seat: vbSeat)
if (game.vbWinners.isEmpty == false) {
vbWinnersStrip(game: game)
}
if (game.vbMode == VBMode.vbTable && game.vbSeats.count > 1) {
Button {
vbPass(game: game)
} label: {
Text(String(format: NSLocalizedString("play.pass.button", comment: ""), game.vbSeats[(vbIndex + 1) % game.vbSeats.count].vbName))
}
.buttonStyle(VBOutlineButtonStyle())
}
if (game.vbMode == VBMode.vbOwnPhone && vbSeat.vbStamps.isEmpty) {
Button {
VBHaptics.vbTick()
withAnimation(VBMotion.vbSpring) {
vbStore.vbRedealSeat(seatId: vbSeat.id)
}
} label: {
Text("play.redeal.button")
}
.buttonStyle(VBQuietButtonStyle())
}
Button {
VBHaptics.vbRefuse()
vbConfirmsEnd = true
} label: {
Text("play.end.button")
}
.buttonStyle(VBQuietButtonStyle(vbLabelColor: VBColor.vbFadedInk))
}
}

func vbRoundHeader(game: VBGame) -> some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceS) {
Text("play.live.eyebrow")
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbStampDeep)
HStack(alignment: .firstTextBaseline, spacing: VBMetric.vbSpaceS) {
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
HStack(spacing: VBMetric.vbSpaceM) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text("play.code.label")
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbOnBarkFaded)
Text(game.vbRoomCode)
.font(VBFont.vbMonoLarge)
.foregroundColor(VBColor.vbOnBark)
}
Spacer()
Text(vbCodeHintKey(game: game))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbOnBarkFaded)
.multilineTextAlignment(.trailing)
.frame(maxWidth: VBMetric.vbArtHero * 0.7, alignment: .trailing)
}
.padding(VBMetric.vbSpaceM)
.background(VBColor.vbBark)
}
}

func vbCodeHintKey(game: VBGame) -> LocalizedStringKey {
if (game.vbMode == VBMode.vbTable) {
return LocalizedStringKey("play.code.hint.table")
}
return LocalizedStringKey("play.code.hint.own")
}

func vbSeatPicker(game: VBGame, selected: Int) -> some View {
ScrollView(.horizontal, showsIndicators: false) {
HStack(spacing: VBMetric.vbSpaceS) {
ForEach(Array(game.vbSeats.enumerated()), id: \.element.id) { vbEntry in
Button {
VBHaptics.vbTick()
vbPassForward = vbEntry.offset > selected
withAnimation(VBMotion.vbSpring) {
vbSeatIndex = vbEntry.offset
}
} label: {
HStack(spacing: VBMetric.vbSpaceXS) {
Text(vbEntry.element.vbName)
Text(String(vbEntry.element.vbStamps.count))
.foregroundColor(vbEntry.offset == selected ? VBColor.vbMustard : VBColor.vbStampDeep)
if (vbEntry.element.vbPlace > 0) {
Text(VBEmoji.vbTrophy)
}
}
}
.buttonStyle(VBChipButtonStyle(vbIsSelected: vbEntry.offset == selected))
}
}
.padding(VBMetric.vbHairline * 2)
}
}

func vbStatus(game: VBGame, seat: VBSeat) -> some View {
let vbMissing = VBGrid.vbCellsMissingInBestLine(forSeat: seat, size: game.vbGridSize)
let vbCanClaim = seat.vbPlace == 0 && vbMissing == 0
return VStack(alignment: .leading, spacing: VBMetric.vbSpaceS) {
HStack(spacing: VBMetric.vbSpaceS) {
Text(String(format: NSLocalizedString("play.status.stamps", comment: ""), seat.vbStamps.count))
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
if (seat.vbPlace == 0 && vbMissing == 1) {
Text(String(format: NSLocalizedString("play.status.oneaway", comment: ""), VBEmoji.vbOneAway))
.font(VBFont.vbLabel)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
.padding(.horizontal, VBMetric.vbSpaceS)
.padding(.vertical, VBMetric.vbSpaceXS)
.background(VBColor.vbMustard)
}
Spacer()
}
if (vbCanClaim == true) {
Text("play.hint.swipe")
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbOlive)
.fixedSize(horizontal: false, vertical: true)
Button {
VBHaptics.vbThump()
if let vbLine = VBGrid.vbCompletedLines(forSeat: seat, size: game.vbGridSize).first {
vbStore.vbClaim(seatId: seat.id, line: vbLine)
}
} label: {
Text("play.hint.button")
}
.buttonStyle(VBQuietButtonStyle(vbLabelColor: VBColor.vbOlive))
} else {
Text("play.hint.stamp")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
}
}
}

func vbWinnersStrip(game: VBGame) -> some View {
HStack(spacing: VBMetric.vbSpaceS) {
Text(VBEmoji.vbTrophy)
ForEach(game.vbWinners) { vbWinner in
HStack(spacing: VBMetric.vbSpaceXS) {
VBPlaceBadge(vbPlace: vbWinner.vbPlace)
Text(vbWinner.vbName)
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbInk)
}
}
Spacer(minLength: 0)
}
.padding(VBMetric.vbSpaceM)
.background(VBColor.vbTicket)
}

func vbStamp(seat: VBSeat, cell: Int, spot: CGPoint) {
if (seat.vbStamps.contains(cell)) {
VBHaptics.vbRefuse()
return
}
let vbNewLine = vbStore.vbStampCell(seatId: seat.id, cell: cell, spot: spot)
if (vbNewLine == true && seat.vbPlace == 0) {
VBHaptics.vbThreshold()
} else {
VBHaptics.vbStamp()
}
}

func vbPass(game: VBGame) {
VBHaptics.vbTick()
vbPassForward = true
withAnimation(VBMotion.vbSpring) {
vbSeatIndex = (min(vbSeatIndex, game.vbSeats.count - 1) + 1) % game.vbSeats.count
}
}

func vbEndRound() {
VBHaptics.vbSuccess()
vbSeatIndex = 0
vbStore.vbCloseCurrentGame()
}
}
