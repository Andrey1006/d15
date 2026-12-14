import SwiftUI
import Combine

class VBStore: ObservableObject {
static let vbProfileKey = "vb.profile"
static let vbPacksKey = "vb.packs"
static let vbGamesKey = "vb.games"
static let vbHapticsKey = "vb.haptics"
static let vbFormatKey = "vb.format"
static let vbFormatVersion = 1
static let vbSpotLimit = 0.16
static let vbTopLeaders = 5

@Published var vbProfile: VBProfile?
@Published var vbCustomPacks: [VBPack] = []
@Published var vbGames: [VBGame] = []
@Published var vbHapticsOn: Bool = true
@Published var vbSelectedTab: Int = VBTab.vbPlay
@Published var vbBingoSeatId: String = ""

init() {
vbLoad()
}

func vbLoad() {
let vbDefaults = UserDefaults.standard
if let vbProfileDictionary = vbDefaults.dictionary(forKey: VBStore.vbProfileKey) {
vbProfile = VBProfile(vbDictionary: vbProfileDictionary)
}
let vbPackDictionaries = vbDefaults.array(forKey: VBStore.vbPacksKey) as? [[String : Any]] ?? []
vbCustomPacks = vbPackDictionaries.compactMap { vbDictionary in
VBPack(vbDictionary: vbDictionary)
}
let vbGameDictionaries = vbDefaults.array(forKey: VBStore.vbGamesKey) as? [[String : Any]] ?? []
vbGames = vbGameDictionaries.compactMap { vbDictionary in
VBGame(vbDictionary: vbDictionary)
}
if (vbDefaults.object(forKey: VBStore.vbHapticsKey) != nil) {
vbHapticsOn = vbDefaults.bool(forKey: VBStore.vbHapticsKey)
}
}

func vbSave() {
let vbDefaults = UserDefaults.standard
if let vbProfile = vbProfile {
vbDefaults.set(vbProfile.vbDictionary(), forKey: VBStore.vbProfileKey)
} else {
vbDefaults.removeObject(forKey: VBStore.vbProfileKey)
}
vbDefaults.set(vbCustomPacks.map { vbPack in
vbPack.vbDictionary()
}, forKey: VBStore.vbPacksKey)
vbDefaults.set(vbGames.map { vbGame in
vbGame.vbDictionary()
}, forKey: VBStore.vbGamesKey)
vbDefaults.set(vbHapticsOn, forKey: VBStore.vbHapticsKey)
vbDefaults.set(VBStore.vbFormatVersion, forKey: VBStore.vbFormatKey)
}

var vbPlayerName: String {
return vbProfile?.vbName ?? ""
}

var vbHousePacks: [VBPack] {
let vbOccasionId = vbProfile?.vbOccasionPackId ?? ""
let vbPacks = VBShelf.vbHousePacks()
let vbFavorite = vbPacks.filter { vbPack in
vbPack.id == vbOccasionId
}
let vbOthers = vbPacks.filter { vbPack in
vbPack.id != vbOccasionId
}
return vbFavorite + vbOthers
}

var vbSortedCustomPacks: [VBPack] {
return vbCustomPacks.sorted { vbFirst, vbSecond in
vbFirst.vbCreatedAt > vbSecond.vbCreatedAt
}
}

var vbAllPacks: [VBPack] {
return vbHousePacks + vbSortedCustomPacks
}

var vbOccasionPack: VBPack? {
return vbPack(withId: vbProfile?.vbOccasionPackId ?? "") ?? vbHousePacks.first
}

func vbPack(withId: String) -> VBPack? {
return vbAllPacks.first { vbPack in
vbPack.id == withId
}
}

func vbPack(withTag: String) -> VBPack? {
return vbAllPacks.first { vbPack in
vbPack.vbTag == withTag.uppercased()
}
}

var vbCurrentGame: VBGame? {
return vbGames.first { vbGame in
vbGame.vbIsFinished == false
}
}

var vbFinishedGames: [VBGame] {
let vbFinished = vbGames.filter { vbGame in
vbGame.vbIsFinished
}
return vbFinished.sorted { vbFirst, vbSecond in
vbFirst.vbStartedAt > vbSecond.vbStartedAt
}
}

func vbGame(withId: String) -> VBGame? {
return vbGames.first { vbGame in
vbGame.id == withId
}
}

func vbGamesPlayed(forPack: VBPack) -> Int {
return vbFinishedGames.filter { vbGame in
vbGame.vbPackId == forPack.id
}.count
}

func vbHitParade(forPack: VBPack) -> [VBHitLine] {
let vbPackGames = vbFinishedGames.filter { vbGame in
vbGame.vbPackId == forPack.id
}
let vbLines = forPack.vbPhrases.map { vbPhrase in
let vbHits = vbPackGames.filter { vbGame in
vbGame.vbHappenedPhrases.contains(vbPhrase)
}.count
let vbDealt = vbPackGames.filter { vbGame in
vbGame.vbDealtPhrases.contains(vbPhrase)
}.count
return VBHitLine(id: vbPhrase, vbHits: vbHits, vbDealt: vbDealt)
}
return vbLines.sorted { vbFirst, vbSecond in
if (vbFirst.vbDealt == 0 || vbSecond.vbDealt == 0) {
return vbFirst.vbDealt > vbSecond.vbDealt
}
if (vbFirst.vbRate == vbSecond.vbRate) {
return vbFirst.vbHits > vbSecond.vbHits
}
return vbFirst.vbRate > vbSecond.vbRate
}
}

var vbLeaderboard: [VBLeader] {
let vbSeats = vbFinishedGames.flatMap { vbGame in
vbGame.vbSeats
}
let vbNames = Set(vbSeats.map { vbSeat in
vbSeat.vbName
})
let vbLeaders = vbNames.map { vbName in
let vbWins = vbSeats.filter { vbSeat in
vbSeat.vbName == vbName && vbSeat.vbPlace == 1
}.count
let vbRounds = vbSeats.filter { vbSeat in
vbSeat.vbName == vbName
}.count
return VBLeader(id: vbName, vbWins: vbWins, vbRounds: vbRounds)
}
let vbSorted = vbLeaders.sorted { vbFirst, vbSecond in
if (vbFirst.vbWins == vbSecond.vbWins) {
return vbFirst.id < vbSecond.id
}
return vbFirst.vbWins > vbSecond.vbWins
}
return Array(vbSorted.prefix(VBStore.vbTopLeaders))
}

var vbMyBingos: Int {
return vbFinishedGames.flatMap { vbGame in
vbGame.vbSeats
}.filter { vbSeat in
vbSeat.vbName == vbPlayerName && vbSeat.vbPlace > 0
}.count
}

var vbTopCliche: String {
let vbHappened = vbFinishedGames.flatMap { vbGame in
Array(vbGame.vbHappenedPhrases)
}
let vbCounts = vbHappened.reduce(into: [String : Int]()) { vbCounter, vbPhrase in
vbCounter[vbPhrase, default: 0] += 1
}
let vbBest = vbCounts.max { vbFirst, vbSecond in
if (vbFirst.value == vbSecond.value) {
return vbFirst.key > vbSecond.key
}
return vbFirst.value < vbSecond.value
}
return vbBest?.key ?? ""
}

func vbFinishOnboarding(name: String, occasionId: String, mode: Int, company: [String]) {
let vbName = name.trimmingCharacters(in: .whitespacesAndNewlines)
vbProfile = VBProfile(vbName: vbName, vbOccasionPackId: occasionId, vbMode: mode, vbCompany: company)
let vbDemoPacks = VBSeed.vbDemoPacks()
let vbDemoPackIds = vbDemoPacks.map { vbPack in
vbPack.id
}
vbCustomPacks = vbCustomPacks.filter { vbPack in
vbDemoPackIds.contains(vbPack.id) == false
} + vbDemoPacks
vbGames = VBSeed.vbDemoGames(playerName: vbName)
vbSelectedTab = VBTab.vbPlay
vbSave()
}

func vbUpdateProfile(name: String, mode: Int, company: [String]) {
if var vbUpdated = vbProfile {
let vbName = name.trimmingCharacters(in: .whitespacesAndNewlines)
if (vbName.isEmpty == false) {
vbUpdated.vbName = vbName
}
vbUpdated.vbMode = mode
vbUpdated.vbCompany = company
vbProfile = vbUpdated
vbSave()
}
}

func vbSetHaptics(isOn: Bool) {
vbHapticsOn = isOn
vbSave()
}

func vbStartGame(pack: VBPack, gridSize: Int, roomNumber: Int, mode: Int, names: [String], note: String) {
vbCloseCurrentGame()
let vbCode = VBDealer.vbRoomCode(tag: pack.vbTag, gridSize: gridSize, roomNumber: roomNumber)
let vbSeats = names.map { vbName in
VBSeat(id: UUID().uuidString, vbName: vbName, vbCells: VBDealer.vbDealCells(phraseCount: pack.vbPhrases.count, gridSize: gridSize, seedText: VBDealer.vbSeedText(roomCode: vbCode, playerName: vbName)), vbStamps: [], vbStampSpots: [:], vbPlace: 0, vbClaimedAt: 0, vbClaimedLine: [])
}
let vbGame = VBGame(id: UUID().uuidString, vbPackId: pack.id, vbPackTitle: pack.vbTitle, vbPackEmoji: pack.vbEmoji, vbPackTag: pack.vbTag, vbNote: note.trimmingCharacters(in: .whitespacesAndNewlines), vbPhrases: pack.vbPhrases, vbGridSize: gridSize, vbRoomNumber: roomNumber, vbMode: mode, vbStartedAt: Date().timeIntervalSince1970, vbEndedAt: 0, vbSeats: vbSeats)
vbGames.append(vbGame)
vbBingoSeatId = ""
vbSelectedTab = VBTab.vbPlay
vbSave()
}

func vbDeal(pack: VBPack, gridSize: Int, mode: Int, names: [String], note: String) {
vbStartGame(pack: pack, gridSize: gridSize, roomNumber: Int.random(in: VBDealer.vbRoomNumbers), mode: mode, names: names, note: note)
}

func vbJoin(code: String, name: String) -> Int {
let vbName = name.trimmingCharacters(in: .whitespacesAndNewlines)
if (vbName.isEmpty) {
return VBJoinResult.vbNoName
}
if let vbTicket = VBDealer.vbReadRoomCode(text: code) {
if let vbPack = vbPack(withTag: vbTicket.vbTag) {
if (vbPack.vbFits(gridSize: vbTicket.vbGridSize) == false) {
return VBJoinResult.vbPackTooSmall
}
vbStartGame(pack: vbPack, gridSize: vbTicket.vbGridSize, roomNumber: vbTicket.vbRoomNumber, mode: VBMode.vbOwnPhone, names: [vbName], note: "")
return VBJoinResult.vbJoined
}
if (vbTicket.vbTag.hasPrefix(VBDealer.vbCustomTagMark) && vbTicket.vbTag.count == 4) {
return VBJoinResult.vbMissingCustomPack
}
return VBJoinResult.vbUnknownPack
}
return VBJoinResult.vbBadCode
}

func vbRedealSeat(seatId: String) {
vbChangeSeat(seatId: seatId) { vbGame, vbSeat in
if (vbSeat.vbStamps.isEmpty) {
let vbSalt = String(Int.random(in: VBDealer.vbRoomNumbers))
vbSeat.vbCells = VBDealer.vbDealCells(phraseCount: vbGame.vbPhrases.count, gridSize: vbGame.vbGridSize, seedText: VBDealer.vbSeedText(roomCode: vbGame.vbRoomCode, playerName: vbSeat.vbName + "#" + vbSalt))
}
}
}

func vbStampCell(seatId: String, cell: Int, spot: CGPoint) -> Bool {
var vbNewLine = false
vbChangeSeat(seatId: seatId) { vbGame, vbSeat in
if (cell < 0 || cell >= vbSeat.vbCells.count || vbSeat.vbCells[cell] == VBGrid.vbFreeCell || vbSeat.vbStamps.contains(cell)) {
return
}
let vbLinesBefore = VBGrid.vbCompletedLines(forSeat: vbSeat, size: vbGame.vbGridSize).count
vbSeat.vbStamps.append(cell)
let vbSpotX = min(max(Double(spot.x), -VBStore.vbSpotLimit), VBStore.vbSpotLimit)
let vbSpotY = min(max(Double(spot.y), -VBStore.vbSpotLimit), VBStore.vbSpotLimit)
vbSeat.vbStampSpots[String(cell)] = [vbSpotX, vbSpotY]
let vbLinesAfter = VBGrid.vbCompletedLines(forSeat: vbSeat, size: vbGame.vbGridSize).count
vbNewLine = vbLinesAfter > vbLinesBefore
}
return vbNewLine
}

func vbWipeStamp(seatId: String, cell: Int) {
vbChangeSeat(seatId: seatId) { _, vbSeat in
vbSeat.vbStamps = vbSeat.vbStamps.filter { vbStamped in
vbStamped != cell
}
vbSeat.vbStampSpots[String(cell)] = nil
}
}

func vbClaim(seatId: String, line: [Int]) {
var vbClaimed = false
vbChangeSeat(seatId: seatId) { vbGame, vbSeat in
if (vbSeat.vbPlace == 0) {
vbSeat.vbPlace = vbGame.vbNextPlace
vbSeat.vbClaimedAt = Date().timeIntervalSince1970
vbSeat.vbClaimedLine = line
vbClaimed = true
}
}
if (vbClaimed == true) {
vbBingoSeatId = seatId
}
}

func vbChangeSeat(seatId: String, change: (VBGame, inout VBSeat) -> Void) {
if let vbGameIndex = vbGames.firstIndex(where: { vbGame in
vbGame.vbIsFinished == false && vbGame.vbSeats.contains { vbSeat in
vbSeat.id == seatId
}
}) {
var vbGame = vbGames[vbGameIndex]
if let vbSeatIndex = vbGame.vbSeats.firstIndex(where: { vbSeat in
vbSeat.id == seatId
}) {
var vbSeat = vbGame.vbSeats[vbSeatIndex]
change(vbGame, &vbSeat)
vbGame.vbSeats[vbSeatIndex] = vbSeat
vbGames[vbGameIndex] = vbGame
vbSave()
}
}
}

func vbCloseCurrentGame() {
vbBingoSeatId = ""
if let vbGameIndex = vbGames.firstIndex(where: { vbGame in
vbGame.vbIsFinished == false
}) {
if (vbGames[vbGameIndex].vbStampCount == 0) {
vbGames.remove(at: vbGameIndex)
} else {
vbGames[vbGameIndex].vbEndedAt = Date().timeIntervalSince1970
}
vbSave()
}
}

func vbDeleteGame(gameId: String) {
vbGames = vbGames.filter { vbGame in
vbGame.id != gameId
}
vbSave()
}

func vbCleanPhrases(_ phrases: [String]) -> [String] {
let vbTrimmed = phrases.map { vbPhrase in
vbPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
}.filter { vbPhrase in
vbPhrase.isEmpty == false
}
return vbTrimmed.reduce(into: [String]()) { vbUnique, vbPhrase in
let vbAlreadyThere = vbUnique.contains { vbExisting in
vbExisting.lowercased() == vbPhrase.lowercased()
}
if (vbAlreadyThere == false) {
vbUnique.append(vbPhrase)
}
}
}

func vbSavePack(packId: String, title: String, emoji: String, phrases: [String]) -> VBPack {
let vbPhrases = vbCleanPhrases(phrases)
let vbExisting = vbCustomPacks.first { vbPack in
vbPack.id == packId
}
let vbPack = VBPack(id: vbExisting?.id ?? UUID().uuidString, vbTitle: title.trimmingCharacters(in: .whitespacesAndNewlines), vbBlurb: vbExisting?.vbBlurb ?? "", vbTag: VBDealer.vbTag(forPhrases: vbPhrases), vbEmoji: emoji, vbArtName: "", vbPhrases: vbPhrases, vbIsBuiltIn: false, vbCreatedAt: vbExisting?.vbCreatedAt ?? Date().timeIntervalSince1970)
if let vbIndex = vbCustomPacks.firstIndex(where: { vbCustom in
vbCustom.id == vbPack.id
}) {
vbCustomPacks[vbIndex] = vbPack
} else {
vbCustomPacks.append(vbPack)
}
vbSave()
return vbPack
}

func vbCopyPack(_ pack: VBPack) -> VBPack {
let vbTitle = String(format: NSLocalizedString("pack.copy.title", comment: ""), pack.vbTitle)
return vbSavePack(packId: "", title: vbTitle, emoji: pack.vbEmoji, phrases: pack.vbPhrases)
}

func vbDeletePack(packId: String) {
vbCustomPacks = vbCustomPacks.filter { vbPack in
vbPack.id != packId
}
vbSave()
}

func vbShareText(forPack: VBPack) -> String {
let vbHeader = NSLocalizedString("pack.share.header", comment: "")
let vbTitleLine = NSLocalizedString("pack.share.titlemarker", comment: "") + forPack.vbTitle
let vbEmojiLine = NSLocalizedString("pack.share.emojimarker", comment: "") + forPack.vbEmoji
let vbPhraseLines = forPack.vbPhrases.map { vbPhrase in
VBStore.vbPhraseMarker + vbPhrase
}
let vbFooter = String(format: NSLocalizedString("pack.share.footer", comment: ""), forPack.vbTag)
return ([vbHeader, vbTitleLine, vbEmojiLine, ""] + vbPhraseLines + ["", vbFooter]).joined(separator: "\n")
}

static let vbPhraseMarker = "- "
static let vbBulletMarker = "• "

func vbImportPack(text: String) -> VBPack? {
let vbLines = text.components(separatedBy: .newlines).map { vbLine in
vbLine.trimmingCharacters(in: .whitespaces)
}.filter { vbLine in
vbLine.isEmpty == false
}
let vbTitleMarker = NSLocalizedString("pack.share.titlemarker", comment: "")
let vbEmojiMarker = NSLocalizedString("pack.share.emojimarker", comment: "")
let vbHeader = NSLocalizedString("pack.share.header", comment: "")
let vbFooterStart = NSLocalizedString("pack.share.footerstart", comment: "")
let vbTitleLine = vbLines.first { vbLine in
vbLine.hasPrefix(vbTitleMarker)
}
let vbEmojiLine = vbLines.first { vbLine in
vbLine.hasPrefix(vbEmojiMarker)
}
let vbMarked = vbLines.filter { vbLine in
vbLine.hasPrefix(VBStore.vbPhraseMarker) || vbLine.hasPrefix(VBStore.vbBulletMarker)
}.map { vbLine in
String(vbLine.dropFirst(VBStore.vbPhraseMarker.count))
}
var vbPhrases = vbMarked
if (vbPhrases.isEmpty) {
vbPhrases = vbLines.filter { vbLine in
vbLine != vbHeader && vbLine.hasPrefix(vbTitleMarker) == false && vbLine.hasPrefix(vbEmojiMarker) == false && vbLine.hasPrefix(vbFooterStart) == false
}
}
vbPhrases = vbCleanPhrases(vbPhrases)
if (vbPhrases.count < VBGrid.vbPhrasesNeeded(forSize: 3)) {
return nil
}
let vbTag = VBDealer.vbTag(forPhrases: vbPhrases)
if let vbKnown = vbCustomPacks.first(where: { vbPack in
vbPack.vbTag == vbTag
}) {
return vbKnown
}
var vbTitle = NSLocalizedString("pack.import.untitled", comment: "")
if let vbTitleLine = vbTitleLine {
let vbRead = String(vbTitleLine.dropFirst(vbTitleMarker.count)).trimmingCharacters(in: .whitespaces)
if (vbRead.isEmpty == false) {
vbTitle = vbRead
}
}
var vbEmoji = VBEmoji.vbCustomPack
if let vbEmojiLine = vbEmojiLine {
let vbRead = String(vbEmojiLine.dropFirst(vbEmojiMarker.count)).trimmingCharacters(in: .whitespaces)
if (vbRead.isEmpty == false) {
vbEmoji = vbRead
}
}
return vbSavePack(packId: "", title: vbTitle, emoji: vbEmoji, phrases: vbPhrases)
}

func vbClearHistory() {
vbBingoSeatId = ""
vbGames = []
vbSave()
}

func vbClearEverything() {
let vbDefaults = UserDefaults.standard
vbDefaults.removeObject(forKey: VBStore.vbProfileKey)
vbDefaults.removeObject(forKey: VBStore.vbPacksKey)
vbDefaults.removeObject(forKey: VBStore.vbGamesKey)
vbDefaults.removeObject(forKey: VBStore.vbHapticsKey)
vbDefaults.removeObject(forKey: VBStore.vbFormatKey)
vbBingoSeatId = ""
vbGames = []
vbCustomPacks = []
vbHapticsOn = true
vbSelectedTab = VBTab.vbPlay
vbProfile = nil
}
}
