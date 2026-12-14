import Foundation

struct VBTab {
static let vbPacks = 0
static let vbPlay = 1
static let vbArchive = 2
}

struct VBPackLink: Hashable {
let vbPackId: String
}

struct VBEditorLink: Hashable {
let vbPackId: String
}

struct VBGameLink: Hashable {
let vbGameId: String
}

struct VBSettingsLink: Hashable {
let vbFromTab: Int
}
