import SwiftUI

extension Color {
init(vbHex: UInt32) {
let vbRed = Double((vbHex >> 16) & 0xFF) / 255
let vbGreen = Double((vbHex >> 8) & 0xFF) / 255
let vbBlue = Double(vbHex & 0xFF) / 255
self.init(red: vbRed, green: vbGreen, blue: vbBlue)
}
}

struct VBColor {
static let vbKraft = Color(vbHex: 0xEADFC8)
static let vbKraftDeep = Color(vbHex: 0xDCCDAE)
static let vbTicket = Color(vbHex: 0xF6F0E3)
static let vbTicketShade = Color(vbHex: 0xEFE5D0)
static let vbInk = Color(vbHex: 0x2A2019)
static let vbFadedInk = Color(vbHex: 0x7A6A58)
static let vbRule = Color(vbHex: 0x2A2019).opacity(0.18)
static let vbStamp = Color(vbHex: 0xB8462A)
static let vbStampDeep = Color(vbHex: 0x8E3520)
static let vbStampInk = Color(vbHex: 0xB8462A).opacity(0.58)
static let vbStampRing = Color(vbHex: 0xF6F0E3).opacity(0.45)
static let vbOlive = Color(vbHex: 0x5F6B2E)
static let vbOliveLight = Color(vbHex: 0xA3AE63)
static let vbOliveTrail = Color(vbHex: 0x5F6B2E).opacity(0.55)
static let vbMustard = Color(vbHex: 0xD4A03A)
static let vbMustardDeep = Color(vbHex: 0x9C7220)
static let vbMustardWash = Color(vbHex: 0xF1DDA8)
static let vbBark = Color(vbHex: 0x3E3126)
static let vbBarkRaised = Color(vbHex: 0x524233)
static let vbOnBark = Color(vbHex: 0xF6F0E3)
static let vbOnBarkFaded = Color(vbHex: 0xB5A58C)
static let vbScrim = Color(vbHex: 0x2A2019).opacity(0.45)
}

struct VBFont {
static let vbHero = Font.system(size: 56, weight: .black).width(.condensed)
static let vbTitle = Font.system(size: 36, weight: .heavy).width(.condensed)
static let vbHeadline = Font.system(size: 23, weight: .bold).width(.condensed)
static let vbSubhead = Font.system(size: 18, weight: .semibold).width(.condensed)
static let vbBody = Font.system(size: 16, weight: .regular)
static let vbBodyStrong = Font.system(size: 16, weight: .semibold)
static let vbCaption = Font.system(size: 13, weight: .regular)
static let vbLabel = Font.system(size: 12, weight: .bold).width(.condensed)
static let vbMicro = Font.system(size: 10, weight: .semibold).width(.condensed)
static let vbMono = Font.system(size: 16, weight: .bold, design: .monospaced)
static let vbMonoLarge = Font.system(size: 30, weight: .bold, design: .monospaced)
static let vbBingoLetter = Font.system(size: 92, weight: .black).width(.condensed)

static func vbCell(forGrid: Int) -> Font {
if (forGrid <= 3) {
return Font.system(size: 15, weight: .medium).width(.condensed)
} else if (forGrid == 4) {
return Font.system(size: 12, weight: .medium).width(.condensed)
}
return Font.system(size: 10, weight: .medium).width(.condensed)
}

static func vbEmoji(size: CGFloat) -> Font {
return Font.system(size: size)
}
}

struct VBMetric {
static let vbSpaceXS: CGFloat = 4
static let vbSpaceS: CGFloat = 8
static let vbSpaceM: CGFloat = 12
static let vbSpaceL: CGFloat = 16
static let vbSpaceXL: CGFloat = 24
static let vbSpaceXXL: CGFloat = 36
static let vbScreenEdge: CGFloat = 18
static let vbColumnWidth: CGFloat = 680
static let vbBorder: CGFloat = 2
static let vbHairline: CGFloat = 1
static let vbPlateOffset: CGFloat = 4
static let vbTabBarHeight: CGFloat = 60
static let vbBottomInset: CGFloat = 110
static let vbCellSpacing: CGFloat = 4
static let vbCellAspect: CGFloat = 1.18
static let vbStrikeWidth: CGFloat = 9
static let vbTrailWidth: CGFloat = 14
static let vbPulseWidth: CGFloat = 3
static let vbDragThreshold: CGFloat = 10
static let vbDragSampleStep: CGFloat = 8
static let vbArtHero: CGFloat = 200
static let vbArtCard: CGFloat = 112
static let vbArtTile: CGFloat = 84
static let vbArtBadge: CGFloat = 56
static let vbBiteRadius: CGFloat = 5
static let vbBiteSpacing: CGFloat = 18
static let vbFieldHeight: CGFloat = 52
static let vbButtonHeight: CGFloat = 54
static let vbChipHeight: CGFloat = 36
static let vbBarHeight: CGFloat = 8
static let vbMiniSquare: CGFloat = 9
static let vbMiniGap: CGFloat = 2
static let vbSwitchWidth: CGFloat = 58
static let vbSwitchHeight: CGFloat = 30
static let vbLabelTracking: CGFloat = 1.4
static let vbTitleTracking: CGFloat = -0.4
static let vbStampCover: CGFloat = 0.92
static let vbStampSpread: CGFloat = 0.16
static let vbStampRing: CGFloat = 0.2
static let vbBlotPoints = 22
static let vbBlotWobble: Double = 0.14
}

struct VBMotion {
static let vbSpring = Animation.spring(response: 0.38, dampingFraction: 0.62)
static let vbSnap = Animation.spring(response: 0.22, dampingFraction: 0.68)
static let vbBounce = Animation.spring(response: 0.45, dampingFraction: 0.42)
static let vbFade = Animation.easeOut(duration: 0.25)
static let vbPulse = Animation.easeInOut(duration: 0.65).repeatForever(autoreverses: true)
static let vbStrike = Animation.easeOut(duration: 0.45)
static let vbLetterDelay: Double = 0.09
}

struct VBEmoji {
static let vbFree = "⭐️"
static let vbTrophy = "🏆"
static let vbTicket = "🎟️"
static let vbMegaphone = "📣"
static let vbOwnPhone = "📱"
static let vbTable = "🛋️"
static let vbArchive = "🗃️"
static let vbWelcome = "🍿"
static let vbOneAway = "🔥"
static let vbCustomPack = "✍️"
static let vbPackChoices = ["🥂", "🎄", "💍", "🍝", "🎬", "⚽️", "📺", "🎤", "🎂", "🎓", "🏛️", "🐶", "💼", "🎮"]
}
