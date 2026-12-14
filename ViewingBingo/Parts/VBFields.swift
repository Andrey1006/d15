import SwiftUI

struct VBTextField: View {
let vbPlaceholderKey: String
@Binding var vbText: String
var vbIsMono: Bool = false
var vbCapitalizesAll: Bool = false
var vbOnSubmit: (() -> Void)?
@FocusState private var vbIsFocused: Bool

var body: some View {
ZStack(alignment: .leading) {
if (vbText.isEmpty) {
Text(LocalizedStringKey(vbPlaceholderKey))
.font(vbIsMono ? VBFont.vbMono : VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.lineLimit(1)
}
TextField("", text: $vbText)
.font(vbIsMono ? VBFont.vbMono : VBFont.vbBody)
.foregroundColor(VBColor.vbInk)
.tint(VBColor.vbStamp)
.focused($vbIsFocused)
.textInputAutocapitalization(vbCapitalizesAll ? .characters : .sentences)
.autocorrectionDisabled(vbIsMono)
.submitLabel(.done)
.onSubmit {
vbOnSubmit?()
}
}
.padding(.horizontal, VBMetric.vbSpaceM)
.frame(height: VBMetric.vbFieldHeight)
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(vbIsFocused ? VBColor.vbStamp : VBColor.vbInk, lineWidth: VBMetric.vbBorder))
.contentShape(Rectangle())
.onTapGesture {
vbIsFocused = true
}
.animation(VBMotion.vbFade, value: vbIsFocused)
}
}

struct VBTextArea: View {
let vbPlaceholderKey: String
@Binding var vbText: String
let vbHeight: CGFloat

var body: some View {
ZStack(alignment: .topLeading) {
TextEditor(text: $vbText)
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbInk)
.tint(VBColor.vbStamp)
.scrollContentBackground(.hidden)
.padding(VBMetric.vbSpaceS)
if (vbText.isEmpty) {
Text(LocalizedStringKey(vbPlaceholderKey))
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.padding(.horizontal, VBMetric.vbSpaceM)
.padding(.vertical, VBMetric.vbSpaceL)
.allowsHitTesting(false)
}
}
.frame(height: vbHeight)
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(VBColor.vbInk, lineWidth: VBMetric.vbBorder))
}
}

struct VBStampSwitch: View {
@Binding var vbIsOn: Bool

var body: some View {
Button {
VBHaptics.vbTick()
withAnimation(VBMotion.vbSpring) {
vbIsOn.toggle()
}
} label: {
Rectangle()
.fill(vbIsOn ? VBColor.vbTicket : VBColor.vbInk)
.padding(VBMetric.vbSpaceXS)
.frame(width: VBMetric.vbSwitchHeight, height: VBMetric.vbSwitchHeight)
.frame(width: VBMetric.vbSwitchWidth, height: VBMetric.vbSwitchHeight, alignment: vbIsOn ? .trailing : .leading)
.background(vbIsOn ? VBColor.vbOlive : VBColor.vbKraftDeep)
.overlay(Rectangle().stroke(VBColor.vbInk, lineWidth: VBMetric.vbBorder))
}
.buttonStyle(VBPressButtonStyle())
}
}
