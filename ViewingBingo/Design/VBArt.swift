import SwiftUI
import UIKit

struct VBArt {
static let vbWelcome = "vbArtWelcome"
static let vbOwnPhone = "vbArtOwnPhone"
static let vbTable = "vbArtTable"
static let vbEmptyPlay = "vbArtEmptyPlay"
static let vbEmptyArchive = "vbArtEmptyArchive"
static let vbBingo = "vbArtBingo"
static let vbTabPacks = "vbTabPacks"
static let vbTabPlay = "vbTabPlay"
static let vbTabArchive = "vbTabArchive"
}

struct VBArtImage: View {
let vbName: String
let vbFallbackEmoji: String
let vbHeight: CGFloat
var vbFill: Color = VBColor.vbKraftDeep

var body: some View {
ZStack {
if let vbImage = UIImage(named: vbName) {
Image(uiImage: vbImage)
.resizable()
.scaledToFill()
} else {
Rectangle()
.fill(vbFill)
Text(vbFallbackEmoji)
.font(VBFont.vbEmoji(size: vbHeight * 0.42))
}
}
.frame(height: vbHeight)
.frame(maxWidth: .infinity)
.clipped()
}
}

struct VBArtSquare: View {
let vbName: String
let vbFallbackEmoji: String
let vbSide: CGFloat
var vbFill: Color = VBColor.vbKraftDeep

var body: some View {
ZStack {
if let vbImage = UIImage(named: vbName) {
Image(uiImage: vbImage)
.resizable()
.scaledToFill()
} else {
Rectangle()
.fill(vbFill)
Text(vbFallbackEmoji)
.font(VBFont.vbEmoji(size: vbSide * 0.5))
}
}
.frame(width: vbSide, height: vbSide)
.clipped()
}
}

struct VBTabGlyph: View {
let vbAssetName: String
let vbSymbolName: String

var body: some View {
if let vbImage = UIImage(named: vbAssetName) {
Image(uiImage: vbImage.withRenderingMode(.alwaysTemplate))
.resizable()
.scaledToFit()
} else {
Image(systemName: vbSymbolName)
.resizable()
.scaledToFit()
}
}
}
