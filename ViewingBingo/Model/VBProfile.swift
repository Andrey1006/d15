import Foundation

struct VBProfile: Hashable {
var vbName: String
var vbOccasionPackId: String
var vbMode: Int
var vbCompany: [String]
}

extension VBProfile {
init?(vbDictionary: [String : Any]) {
let vbReadName = vbDictionary["name"] as? String ?? ""
if (vbReadName.isEmpty) {
return nil
}
vbName = vbReadName
vbOccasionPackId = vbDictionary["occasion"] as? String ?? VBShelf.vbNewYearId
vbMode = (vbDictionary["mode"] as? NSNumber)?.intValue ?? VBMode.vbOwnPhone
vbCompany = vbDictionary["company"] as? [String] ?? []
}

func vbDictionary() -> [String : Any] {
return [
"name" : vbName,
"occasion" : vbOccasionPackId,
"mode" : vbMode,
"company" : vbCompany
]
}
}

struct VBHitLine: Identifiable, Hashable {
let id: String
let vbHits: Int
let vbDealt: Int

var vbRate: Double {
if (vbDealt == 0) {
return 0
}
return Double(vbHits) / Double(vbDealt)
}
}

struct VBLeader: Identifiable, Hashable {
let id: String
let vbWins: Int
let vbRounds: Int
}

struct VBRoomTicket: Hashable {
let vbTag: String
let vbGridSize: Int
let vbRoomNumber: Int
}

struct VBJoinResult {
static let vbJoined = 0
static let vbBadCode = 1
static let vbUnknownPack = 2
static let vbMissingCustomPack = 3
static let vbPackTooSmall = 4
static let vbNoName = 5
}
