import SwiftUI

struct VBBingoOverlay: View {
@EnvironmentObject var vbStore: VBStore
@State private var vbLettersShown = 0
@State private var vbDetailsShown = false

var vbLetters: [String] {
return NSLocalizedString("bingo.word", comment: "").map { vbCharacter in
String(vbCharacter)
}
}

var vbGame: VBGame? {
return vbStore.vbCurrentGame
}

var vbSeat: VBSeat? {
return vbGame?.vbSeats.first { vbSeat in
vbSeat.id == vbStore.vbBingoSeatId
}
}

var body: some View {
ZStack {
VBColor.vbBark
.ignoresSafeArea()
if let vbGame = vbGame, let vbSeat = vbSeat {
ScrollView(showsIndicators: false) {
VStack(spacing: VBMetric.vbSpaceL) {
VBArtSquare(vbName: VBArt.vbBingo, vbFallbackEmoji: VBEmoji.vbMegaphone, vbSide: VBMetric.vbArtHero * 0.7, vbFill: VBColor.vbBarkRaised)
.scaleEffect(vbDetailsShown ? 1 : 0.6)
.opacity(vbDetailsShown ? 1 : 0)
vbWord
VStack(spacing: VBMetric.vbSpaceS) {
Text(vbSeat.vbName)
.font(VBFont.vbTitle)
.textCase(.uppercase)
.foregroundColor(VBColor.vbOnBark)
Text(vbPlaceLine(seat: vbSeat))
.font(VBFont.vbSubhead)
.textCase(.uppercase)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(VBColor.vbMustard)
}
.opacity(vbDetailsShown ? 1 : 0)
.offset(y: vbDetailsShown ? 0 : VBMetric.vbSpaceXL)
vbLinePhrases(game: vbGame, seat: vbSeat)
.opacity(vbDetailsShown ? 1 : 0)
VStack(spacing: VBMetric.vbSpaceM) {
Button {
VBHaptics.vbTick()
vbStore.vbBingoSeatId = ""
} label: {
Text("bingo.keep")
}
.buttonStyle(VBSlabButtonStyle(vbFill: VBColor.vbMustard, vbLabelColor: VBColor.vbInk))
Button {
VBHaptics.vbSuccess()
vbStore.vbCloseCurrentGame()
} label: {
Text("bingo.end")
}
.buttonStyle(VBOutlineButtonStyle(vbLabelColor: VBColor.vbOnBark, vbFill: VBColor.vbBark))
}
.opacity(vbDetailsShown ? 1 : 0)
}
.padding(VBMetric.vbScreenEdge)
.padding(.top, VBMetric.vbSpaceXL)
}
.frame(maxWidth: VBMetric.vbColumnWidth)
}
}
.onAppear {
VBHaptics.vbSuccess()
vbRevealLetters(fromIndex: 0)
}
}

var vbWord: some View {
HStack(spacing: 0) {
ForEach(Array(vbLetters.enumerated()), id: \.offset) { vbEntry in
Text(vbEntry.element)
.font(VBFont.vbBingoLetter)
.foregroundColor(vbEntry.offset % 2 == 0 ? VBColor.vbStamp : VBColor.vbOnBark)
.scaleEffect(vbEntry.offset < vbLettersShown ? 1 : 2.2)
.opacity(vbEntry.offset < vbLettersShown ? 1 : 0)
.rotationEffect(.degrees(vbEntry.offset < vbLettersShown ? 0 : -18))
}
}
.lineLimit(1)
.minimumScaleFactor(0.5)
}

func vbRevealLetters(fromIndex: Int) {
if (fromIndex >= vbLetters.count) {
withAnimation(VBMotion.vbSpring) {
vbDetailsShown = true
}
return
}
VBHaptics.vbStamp()
withAnimation(VBMotion.vbBounce) {
vbLettersShown = fromIndex + 1
}
DispatchQueue.main.asyncAfter(deadline: .now() + VBMotion.vbLetterDelay) {
vbRevealLetters(fromIndex: fromIndex + 1)
}
}

func vbPlaceLine(seat: VBSeat) -> String {
return String(format: NSLocalizedString("bingo.place", comment: ""), VBPlaceBadge.vbOrdinal(forPlace: seat.vbPlace))
}

func vbLinePhrases(game: VBGame, seat: VBSeat) -> some View {
VStack(alignment: .leading, spacing: 0) {
ForEach(seat.vbClaimedLine, id: \.self) { vbCell in
HStack(spacing: VBMetric.vbSpaceM) {
Rectangle()
.fill(VBColor.vbOlive)
.frame(width: VBMetric.vbSpaceS, height: VBMetric.vbSpaceS)
Text(vbCellText(game: game, seat: seat, cell: vbCell))
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbInk)
.strikethrough(true, color: VBColor.vbOlive)
.fixedSize(horizontal: false, vertical: true)
Spacer(minLength: 0)
}
.padding(.horizontal, VBMetric.vbSpaceM)
.padding(.vertical, VBMetric.vbSpaceS)
}
}
.padding(.vertical, VBMetric.vbSpaceS)
.background(VBColor.vbTicket)
.clipShape(VBTicketShape())
}

func vbCellText(game: VBGame, seat: VBSeat, cell: Int) -> String {
if (cell < seat.vbCells.count && seat.vbCells[cell] == VBGrid.vbFreeCell) {
return NSLocalizedString("bingo.free", comment: "")
}
return game.vbPhrase(forSeat: seat, cell: cell)
}
}
