import Foundation

struct VBPack: Identifiable, Hashable {
let id: String
var vbTitle: String
var vbBlurb: String
var vbTag: String
var vbEmoji: String
var vbArtName: String
var vbPhrases: [String]
var vbIsBuiltIn: Bool
var vbCreatedAt: Double

var vbLargestGrid: Int {
if (vbFits(gridSize: 5) == true) {
return 5
} else if (vbFits(gridSize: 4) == true) {
return 4
} else if (vbFits(gridSize: 3) == true) {
return 3
}
return 0
}

func vbFits(gridSize: Int) -> Bool {
return vbPhrases.count >= VBGrid.vbPhrasesNeeded(forSize: gridSize)
}
}

extension VBPack {
init?(vbDictionary: [String : Any]) {
let vbReadId = vbDictionary["id"] as? String ?? ""
let vbReadPhrases = vbDictionary["phrases"] as? [String] ?? []
if (vbReadId.isEmpty || vbReadPhrases.isEmpty) {
return nil
}
id = vbReadId
vbTitle = vbDictionary["title"] as? String ?? ""
vbBlurb = vbDictionary["blurb"] as? String ?? ""
vbTag = vbDictionary["tag"] as? String ?? VBDealer.vbTag(forPhrases: vbReadPhrases)
vbEmoji = vbDictionary["emoji"] as? String ?? VBEmoji.vbCustomPack
vbArtName = vbDictionary["art"] as? String ?? ""
vbPhrases = vbReadPhrases
vbIsBuiltIn = false
vbCreatedAt = (vbDictionary["createdAt"] as? NSNumber)?.doubleValue ?? Date().timeIntervalSince1970
}

func vbDictionary() -> [String : Any] {
return [
"id" : id,
"title" : vbTitle,
"blurb" : vbBlurb,
"tag" : vbTag,
"emoji" : vbEmoji,
"art" : vbArtName,
"phrases" : vbPhrases,
"createdAt" : vbCreatedAt
]
}
}
