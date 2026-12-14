import Foundation

struct VBDealer {
static let vbCustomTagMark = "X"
static let vbFingerprintStart: UInt64 = 14695981039346656037
static let vbFingerprintPrime: UInt64 = 1099511628211
static let vbDiceMultiplier: UInt64 = 6364136223846793005
static let vbDiceIncrement: UInt64 = 1442695040888963407
static let vbRoomNumbers = 100...999

static func vbFingerprint(ofText: String) -> UInt64 {
return ofText.utf8.reduce(vbFingerprintStart) { vbHash, vbByte in
(vbHash ^ UInt64(vbByte)) &* vbFingerprintPrime
}
}

static func vbShuffle(items: [Int], state: UInt64, fromIndex: Int) -> [Int] {
if (fromIndex <= 0) {
return items
}
let vbNextState = state &* vbDiceMultiplier &+ vbDiceIncrement
let vbSwapIndex = Int((vbNextState >> 33) % UInt64(fromIndex + 1))
var vbShuffled = items
vbShuffled.swapAt(fromIndex, vbSwapIndex)
return vbShuffle(items: vbShuffled, state: vbNextState, fromIndex: fromIndex - 1)
}

static func vbSeedText(roomCode: String, playerName: String) -> String {
return roomCode.uppercased() + "|" + playerName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
}

static func vbDealCells(phraseCount: Int, gridSize: Int, seedText: String) -> [Int] {
let vbNeeded = VBGrid.vbPhrasesNeeded(forSize: gridSize)
let vbShuffled = vbShuffle(items: Array(0..<phraseCount), state: vbFingerprint(ofText: seedText), fromIndex: phraseCount - 1)
var vbCells = Array(vbShuffled.prefix(vbNeeded))
let vbFreeIndex = VBGrid.vbFreeIndex(forSize: gridSize)
if (vbFreeIndex >= 0) {
vbCells.insert(VBGrid.vbFreeCell, at: vbFreeIndex)
}
return vbCells
}

static func vbTag(forPhrases: [String]) -> String {
let vbNormalized = forPhrases.map { vbPhrase in
vbPhrase.lowercased()
}.sorted().joined(separator: "|")
let vbHash = vbFingerprint(ofText: vbNormalized)
let vbLetters = [0, 1, 2].map { vbPosition in
vbLetter(fromHash: vbHash, position: vbPosition)
}
return vbCustomTagMark + vbLetters.joined()
}

static func vbLetter(fromHash: UInt64, position: Int) -> String {
let vbShifted = fromHash >> UInt64(position * 8)
let vbOffset = UInt8(vbShifted % 26)
return String(Character(UnicodeScalar(65 + vbOffset)))
}

static func vbRoomCode(tag: String, gridSize: Int, roomNumber: Int) -> String {
return tag + String(gridSize) + "-" + String(roomNumber)
}

static func vbReadRoomCode(text: String) -> VBRoomTicket? {
let vbClean = text.uppercased()
let vbLetters = String(vbClean.filter { vbCharacter in
vbCharacter.isLetter && vbCharacter.isASCII
})
let vbDigits = String(vbClean.filter { vbCharacter in
vbCharacter.isNumber && vbCharacter.isASCII
})
if (vbLetters.isEmpty || vbDigits.count < 2) {
return nil
}
let vbGridSize = Int(String(vbDigits.prefix(1))) ?? 0
let vbRoomNumber = Int(String(vbDigits.dropFirst())) ?? 0
if (VBGrid.vbSizes.contains(vbGridSize) == false) {
return nil
}
return VBRoomTicket(vbTag: vbLetters, vbGridSize: vbGridSize, vbRoomNumber: vbRoomNumber)
}
}
