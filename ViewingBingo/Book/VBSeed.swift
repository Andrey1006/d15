import Foundation

struct VBSeed {
static let vbKlausPackId = "demo.pack.klaus"
static let vbYouMark = "@you"
static let vbKlausPhraseCount = 12

static func vbDemoPacks() -> [VBPack] {
let vbPhrases = (1...vbKlausPhraseCount).map { vbNumber in
VBShelf.vbLocalized(key: "seed.klaus.phrase." + String(vbNumber))
}
let vbCreated = vbDate(year: 2026, month: 6, day: 2, hour: 19, minute: 30)
return [
VBPack(id: vbKlausPackId, vbTitle: VBShelf.vbLocalized(key: "seed.klaus.title"), vbBlurb: VBShelf.vbLocalized(key: "seed.klaus.blurb"), vbTag: VBDealer.vbTag(forPhrases: vbPhrases), vbEmoji: "🥂", vbArtName: "", vbPhrases: vbPhrases, vbIsBuiltIn: false, vbCreatedAt: vbCreated)
]
}

static func vbDemoGames(playerName: String) -> [VBGame] {
let vbHouse = VBShelf.vbHousePacks()
let vbAll = vbHouse + vbDemoPacks()
let vbIngrid = VBShelf.vbLocalized(key: "seed.player.ingrid")
let vbLukas = VBShelf.vbLocalized(key: "seed.player.lukas")
var vbYou = playerName
let vbTaken = [vbIngrid.lowercased(), vbLukas.lowercased()]
if (vbTaken.contains(playerName.lowercased())) {
vbYou = VBShelf.vbLocalized(key: "seed.player.you")
}
var vbGames: [VBGame] = []
if let vbPack = vbFind(packId: VBShelf.vbNewYearId, inPacks: vbAll) {
vbGames.append(vbDemoGame(id: "demo.game.newyear", pack: vbPack, noteKey: "seed.game.newyear.note", gridSize: 4, roomNumber: 318, mode: VBMode.vbTable, startedAt: vbDate(year: 2025, month: 12, day: 31, hour: 20, minute: 5), names: [vbIngrid, vbLukas, vbYou], winnerName: vbIngrid, winnerLine: 8, extraHappened: [0, 1, 3, 5, 14, 19, 27]))
}
if let vbPack = vbFind(packId: vbKlausPackId, inPacks: vbAll) {
vbGames.append(vbDemoGame(id: "demo.game.klaus", pack: vbPack, noteKey: "seed.game.klaus.note", gridSize: 3, roomNumber: 512, mode: VBMode.vbOwnPhone, startedAt: vbDate(year: 2026, month: 6, day: 14, hour: 18, minute: 40), names: [vbYou], winnerName: "", winnerLine: 0, extraHappened: [0, 2, 5, 7]))
}
if let vbPack = vbFind(packId: VBShelf.vbWeddingId, inPacks: vbAll) {
vbGames.append(vbDemoGame(id: "demo.game.wedding", pack: vbPack, noteKey: "seed.game.wedding.note", gridSize: 5, roomNumber: 207, mode: VBMode.vbOwnPhone, startedAt: vbDate(year: 2026, month: 8, day: 15, hour: 16, minute: 0), names: [vbYou], winnerName: vbYou, winnerLine: 2, extraHappened: [0, 4, 9, 12]))
}
if let vbPack = vbFind(packId: VBShelf.vbFootballId, inPacks: vbAll) {
vbGames.append(vbDemoGame(id: "demo.game.football", pack: vbPack, noteKey: "seed.game.football.note", gridSize: 3, roomNumber: 744, mode: VBMode.vbTable, startedAt: vbDate(year: 2026, month: 11, day: 2, hour: 18, minute: 30), names: [vbYou, vbLukas], winnerName: vbLukas, winnerLine: 3, extraHappened: [0, 2, 6]))
}
return vbGames
}

static func vbFind(packId: String, inPacks: [VBPack]) -> VBPack? {
return inPacks.first { vbPack in
vbPack.id == packId
}
}

static func vbDemoGame(id: String, pack: VBPack, noteKey: String, gridSize: Int, roomNumber: Int, mode: Int, startedAt: Double, names: [String], winnerName: String, winnerLine: Int, extraHappened: [Int]) -> VBGame {
let vbCode = VBDealer.vbRoomCode(tag: pack.vbTag, gridSize: gridSize, roomNumber: roomNumber)
let vbDealtSeats = names.enumerated().map { vbEntry in
VBSeat(id: id + ".seat." + String(vbEntry.offset), vbName: vbEntry.element, vbCells: VBDealer.vbDealCells(phraseCount: pack.vbPhrases.count, gridSize: gridSize, seedText: VBDealer.vbSeedText(roomCode: vbCode, playerName: vbEntry.element)), vbStamps: [], vbStampSpots: [:], vbPlace: 0, vbClaimedAt: 0, vbClaimedLine: [])
}
let vbLines = VBGrid.vbLines(forSize: gridSize)
var vbHappened = Set(extraHappened)
let vbWinner = vbDealtSeats.first { vbSeat in
vbSeat.vbName == winnerName
}
if let vbWinner = vbWinner, winnerLine < vbLines.count {
vbLines[winnerLine].forEach { vbCell in
vbHappened.insert(vbWinner.vbCells[vbCell])
}
}
let vbStampedSeats = vbDealtSeats.map { vbSeat in
var vbStamped = vbSeat
vbStamped.vbStamps = vbSeat.vbCells.indices.filter { vbCell in
vbSeat.vbCells[vbCell] != VBGrid.vbFreeCell && vbHappened.contains(vbSeat.vbCells[vbCell])
}
return vbStamped
}
let vbFinishedAt = startedAt + Double(gridSize) * 900
let vbPlacedSeats = vbStampedSeats.map { vbSeat in
var vbPlaced = vbSeat
if (vbSeat.vbName == winnerName && winnerLine < vbLines.count) {
vbPlaced.vbPlace = 1
vbPlaced.vbClaimedLine = vbLines[winnerLine]
vbPlaced.vbClaimedAt = vbFinishedAt - 120
} else if (winnerName.isEmpty == false) {
if let vbLine = VBGrid.vbCompletedLines(forSeat: vbSeat, size: gridSize).first {
vbPlaced.vbPlace = 2
vbPlaced.vbClaimedLine = vbLine
vbPlaced.vbClaimedAt = vbFinishedAt - 60
}
}
return vbPlaced
}
return VBGame(id: id, vbPackId: pack.id, vbPackTitle: pack.vbTitle, vbPackEmoji: pack.vbEmoji, vbPackTag: pack.vbTag, vbNote: VBShelf.vbLocalized(key: noteKey), vbPhrases: pack.vbPhrases, vbGridSize: gridSize, vbRoomNumber: roomNumber, vbMode: mode, vbStartedAt: startedAt, vbEndedAt: vbFinishedAt, vbSeats: vbPlacedSeats)
}

static func vbDate(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Double {
var vbComponents = DateComponents()
vbComponents.year = year
vbComponents.month = month
vbComponents.day = day
vbComponents.hour = hour
vbComponents.minute = minute
let vbDate = Calendar.current.date(from: vbComponents) ?? Date()
return vbDate.timeIntervalSince1970
}
}
