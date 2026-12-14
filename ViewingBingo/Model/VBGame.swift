import Foundation
import CoreGraphics

struct VBMode {
static let vbOwnPhone = 0
static let vbTable = 1
}

struct VBSeat: Identifiable, Hashable {
let id: String
var vbName: String
var vbCells: [Int]
var vbStamps: [Int]
var vbStampSpots: [String : [Double]]
var vbPlace: Int
var vbClaimedAt: Double
var vbClaimedLine: [Int]

func vbSpot(forCell: Int) -> CGPoint {
if let vbSaved = vbStampSpots[String(forCell)], vbSaved.count == 2 {
return CGPoint(x: vbSaved[0], y: vbSaved[1])
}
let vbNoiseX = VBInkBlot.vbNoise(seed: vbStampSeed(forCell: forCell), index: 1) - 0.5
let vbNoiseY = VBInkBlot.vbNoise(seed: vbStampSeed(forCell: forCell), index: 2) - 0.5
return CGPoint(x: vbNoiseX * 0.2, y: vbNoiseY * 0.2)
}

func vbStampSeed(forCell: Int) -> Int {
return Int(truncatingIfNeeded: VBDealer.vbFingerprint(ofText: id + "#" + String(forCell)))
}
}

extension VBSeat {
init?(vbDictionary: [String : Any]) {
let vbReadId = vbDictionary["id"] as? String ?? ""
let vbReadCells = vbDictionary["cells"] as? [Int] ?? []
if (vbReadId.isEmpty || vbReadCells.isEmpty) {
return nil
}
id = vbReadId
vbName = vbDictionary["name"] as? String ?? ""
vbCells = vbReadCells
vbStamps = vbDictionary["stamps"] as? [Int] ?? []
vbStampSpots = vbDictionary["spots"] as? [String : [Double]] ?? [:]
vbPlace = (vbDictionary["place"] as? NSNumber)?.intValue ?? 0
vbClaimedAt = (vbDictionary["claimedAt"] as? NSNumber)?.doubleValue ?? 0
vbClaimedLine = vbDictionary["claimedLine"] as? [Int] ?? []
}

func vbDictionary() -> [String : Any] {
return [
"id" : id,
"name" : vbName,
"cells" : vbCells,
"stamps" : vbStamps,
"spots" : vbStampSpots,
"place" : vbPlace,
"claimedAt" : vbClaimedAt,
"claimedLine" : vbClaimedLine
]
}
}

struct VBGame: Identifiable, Hashable {
let id: String
var vbPackId: String
var vbPackTitle: String
var vbPackEmoji: String
var vbPackTag: String
var vbNote: String
var vbPhrases: [String]
var vbGridSize: Int
var vbRoomNumber: Int
var vbMode: Int
var vbStartedAt: Double
var vbEndedAt: Double
var vbSeats: [VBSeat]

var vbIsFinished: Bool {
return vbEndedAt > 0
}

var vbRoomCode: String {
return VBDealer.vbRoomCode(tag: vbPackTag, gridSize: vbGridSize, roomNumber: vbRoomNumber)
}

var vbWinners: [VBSeat] {
let vbPlaced = vbSeats.filter { vbSeat in
vbSeat.vbPlace > 0
}
return vbPlaced.sorted { vbFirst, vbSecond in
vbFirst.vbPlace < vbSecond.vbPlace
}
}

var vbStampCount: Int {
return vbSeats.reduce(0) { vbTotal, vbSeat in
vbTotal + vbSeat.vbStamps.count
}
}

var vbDealtPhrases: Set<String> {
let vbIndexes = vbSeats.flatMap { vbSeat in
vbSeat.vbCells
}
return Set(vbIndexes.compactMap { vbIndex in
vbPhrase(atIndex: vbIndex)
})
}

var vbHappenedPhrases: Set<String> {
let vbIndexes = vbSeats.flatMap { vbSeat in
vbSeat.vbStamps.map { vbCell in
vbSeat.vbCells[vbCell]
}
}
return Set(vbIndexes.compactMap { vbIndex in
vbPhrase(atIndex: vbIndex)
})
}

var vbNextPlace: Int {
let vbBest = vbSeats.map { vbSeat in
vbSeat.vbPlace
}.max() ?? 0
return vbBest + 1
}

func vbPhrase(atIndex: Int) -> String? {
if (atIndex < 0 || atIndex >= vbPhrases.count) {
return nil
}
return vbPhrases[atIndex]
}

func vbPhrase(forSeat: VBSeat, cell: Int) -> String {
if (cell < 0 || cell >= forSeat.vbCells.count) {
return ""
}
return vbPhrase(atIndex: forSeat.vbCells[cell]) ?? ""
}
}

extension VBGame {
init?(vbDictionary: [String : Any]) {
let vbReadId = vbDictionary["id"] as? String ?? ""
let vbReadPhrases = vbDictionary["phrases"] as? [String] ?? []
let vbReadSeats = vbDictionary["seats"] as? [[String : Any]] ?? []
let vbSeats = vbReadSeats.compactMap { vbSeatDictionary in
VBSeat(vbDictionary: vbSeatDictionary)
}
if (vbReadId.isEmpty || vbReadPhrases.isEmpty || vbSeats.isEmpty) {
return nil
}
id = vbReadId
vbPackId = vbDictionary["packId"] as? String ?? ""
vbPackTitle = vbDictionary["packTitle"] as? String ?? ""
vbPackEmoji = vbDictionary["packEmoji"] as? String ?? VBEmoji.vbTicket
vbPackTag = vbDictionary["packTag"] as? String ?? ""
vbNote = vbDictionary["note"] as? String ?? ""
vbPhrases = vbReadPhrases
vbGridSize = (vbDictionary["gridSize"] as? NSNumber)?.intValue ?? 4
vbRoomNumber = (vbDictionary["roomNumber"] as? NSNumber)?.intValue ?? 0
vbMode = (vbDictionary["mode"] as? NSNumber)?.intValue ?? VBMode.vbOwnPhone
vbStartedAt = (vbDictionary["startedAt"] as? NSNumber)?.doubleValue ?? 0
vbEndedAt = (vbDictionary["endedAt"] as? NSNumber)?.doubleValue ?? 0
self.vbSeats = vbSeats
}

func vbDictionary() -> [String : Any] {
return [
"id" : id,
"packId" : vbPackId,
"packTitle" : vbPackTitle,
"packEmoji" : vbPackEmoji,
"packTag" : vbPackTag,
"note" : vbNote,
"phrases" : vbPhrases,
"gridSize" : vbGridSize,
"roomNumber" : vbRoomNumber,
"mode" : vbMode,
"startedAt" : vbStartedAt,
"endedAt" : vbEndedAt,
"seats" : vbSeats.map { vbSeat in
vbSeat.vbDictionary()
}
]
}
}
