import Foundation

struct VBShelf {
static let vbNewYearId = "house.newyear"
static let vbWeddingId = "house.wedding"
static let vbDinnerId = "house.dinner"
static let vbMovieId = "house.movie"
static let vbFootballId = "house.football"
static let vbRealityId = "house.reality"
static let vbPhrasesPerPack = 28

static func vbHousePacks() -> [VBPack] {
return [
vbHousePack(id: vbNewYearId, key: "newyear", tag: "NY", emoji: "🎄", art: "vbArtPackNewYear"),
vbHousePack(id: vbWeddingId, key: "wedding", tag: "WED", emoji: "💍", art: "vbArtPackWedding"),
vbHousePack(id: vbDinnerId, key: "dinner", tag: "DIN", emoji: "🍝", art: "vbArtPackDinner"),
vbHousePack(id: vbMovieId, key: "movie", tag: "FILM", emoji: "🎬", art: "vbArtPackMovie"),
vbHousePack(id: vbFootballId, key: "football", tag: "BALL", emoji: "⚽️", art: "vbArtPackFootball"),
vbHousePack(id: vbRealityId, key: "reality", tag: "REAL", emoji: "📺", art: "vbArtPackReality")
]
}

static func vbHousePack(id: String, key: String, tag: String, emoji: String, art: String) -> VBPack {
let vbPhrases = (1...vbPhrasesPerPack).map { vbNumber in
vbLocalized(key: "pack." + key + ".phrase." + String(vbNumber))
}
return VBPack(id: id, vbTitle: vbLocalized(key: "pack." + key + ".title"), vbBlurb: vbLocalized(key: "pack." + key + ".blurb"), vbTag: tag, vbEmoji: emoji, vbArtName: art, vbPhrases: vbPhrases, vbIsBuiltIn: true, vbCreatedAt: 0)
}

static func vbLocalized(key: String) -> String {
return NSLocalizedString(key, comment: "")
}
}
