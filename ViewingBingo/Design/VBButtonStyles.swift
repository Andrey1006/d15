import SwiftUI

struct VBSlabButtonStyle: ButtonStyle {
var vbFill: Color = VBColor.vbStamp
var vbLabelColor: Color = VBColor.vbTicket
@Environment(\.isEnabled) private var vbIsEnabled

func makeBody(configuration: Configuration) -> some View {
configuration.label
.font(VBFont.vbSubhead)
.textCase(.uppercase)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(vbIsEnabled ? vbLabelColor : VBColor.vbFadedInk)
.frame(maxWidth: .infinity)
.frame(height: VBMetric.vbButtonHeight)
.background(vbIsEnabled ? vbFill : VBColor.vbKraftDeep)
.offset(x: configuration.isPressed ? VBMetric.vbPlateOffset : 0, y: configuration.isPressed ? VBMetric.vbPlateOffset : 0)
.background(VBColor.vbInk.offset(x: VBMetric.vbPlateOffset, y: VBMetric.vbPlateOffset))
.animation(VBMotion.vbSnap, value: configuration.isPressed)
}
}

struct VBOutlineButtonStyle: ButtonStyle {
var vbLabelColor: Color = VBColor.vbInk
var vbFill: Color = VBColor.vbTicket

func makeBody(configuration: Configuration) -> some View {
configuration.label
.font(VBFont.vbSubhead)
.textCase(.uppercase)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(vbLabelColor)
.frame(maxWidth: .infinity)
.frame(height: VBMetric.vbButtonHeight)
.background(vbFill)
.overlay(Rectangle().stroke(vbLabelColor, lineWidth: VBMetric.vbBorder))
.offset(x: configuration.isPressed ? VBMetric.vbPlateOffset / 2 : 0, y: configuration.isPressed ? VBMetric.vbPlateOffset / 2 : 0)
.animation(VBMotion.vbSnap, value: configuration.isPressed)
}
}

struct VBChipButtonStyle: ButtonStyle {
var vbIsSelected: Bool

func makeBody(configuration: Configuration) -> some View {
configuration.label
.font(VBFont.vbLabel)
.textCase(.uppercase)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(vbIsSelected ? VBColor.vbTicket : VBColor.vbInk)
.padding(.horizontal, VBMetric.vbSpaceM)
.frame(height: VBMetric.vbChipHeight)
.background(vbIsSelected ? VBColor.vbInk : VBColor.vbTicket)
.overlay(Rectangle().stroke(VBColor.vbInk, lineWidth: VBMetric.vbHairline))
.scaleEffect(configuration.isPressed ? 0.94 : 1)
.animation(VBMotion.vbSnap, value: configuration.isPressed)
}
}

struct VBPressButtonStyle: ButtonStyle {
func makeBody(configuration: Configuration) -> some View {
configuration.label
.scaleEffect(configuration.isPressed ? 0.97 : 1)
.animation(VBMotion.vbSpring, value: configuration.isPressed)
}
}

struct VBQuietButtonStyle: ButtonStyle {
var vbLabelColor: Color = VBColor.vbStampDeep

func makeBody(configuration: Configuration) -> some View {
configuration.label
.font(VBFont.vbLabel)
.textCase(.uppercase)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(vbLabelColor)
.opacity(configuration.isPressed ? 0.5 : 1)
}
}
