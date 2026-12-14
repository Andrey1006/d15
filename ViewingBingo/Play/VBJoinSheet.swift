import SwiftUI

struct VBJoinSheet: View {
@EnvironmentObject var vbStore: VBStore
@Environment(\.dismiss) private var vbDismiss
@State private var vbCode = ""
@State private var vbName = ""
@State private var vbResult = VBJoinResult.vbJoined
@State private var vbHasTried = false
@State private var vbShowsImport = false
@State private var vbDidLoad = false

var body: some View {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "join.eyebrow", vbTitleKey: "join.title")
Text("join.body")
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
VBSectionLabel(vbKey: "join.section.code")
VBTextField(vbPlaceholderKey: "join.code.placeholder", vbText: $vbCode, vbIsMono: true, vbCapitalizesAll: true)
VBSectionLabel(vbKey: "join.section.name")
VBTextField(vbPlaceholderKey: "join.name.placeholder", vbText: $vbName)
Text("join.name.hint")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
if (vbHasTried == true && vbResult != VBJoinResult.vbJoined) {
Text(LocalizedStringKey(vbErrorKey))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbStampDeep)
.fixedSize(horizontal: false, vertical: true)
if (vbResult == VBJoinResult.vbMissingCustomPack) {
Button {
VBHaptics.vbTick()
vbShowsImport = true
} label: {
Text("join.import.button")
}
.buttonStyle(VBOutlineButtonStyle())
}
}
if let vbLive = vbStore.vbCurrentGame {
Text(String(format: NSLocalizedString("deal.warning.live", comment: ""), vbLive.vbRoomCode))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbStampDeep)
.fixedSize(horizontal: false, vertical: true)
}
Button {
vbJoin()
} label: {
Text("join.confirm")
}
.buttonStyle(VBSlabButtonStyle())
.disabled(vbCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
}
.padding(VBMetric.vbScreenEdge)
}
.scrollDismissesKeyboard(.interactively)
.background(VBColor.vbKraft.ignoresSafeArea())
.presentationDetents([.large])
.onAppear {
if (vbDidLoad == false) {
vbDidLoad = true
vbName = vbStore.vbPlayerName
}
}
.sheet(isPresented: $vbShowsImport) {
VBImportSheet { _ in
vbJoin()
}
}
}

var vbErrorKey: String {
if (vbResult == VBJoinResult.vbBadCode) {
return "join.error.badcode"
} else if (vbResult == VBJoinResult.vbMissingCustomPack) {
return "join.error.missingpack"
} else if (vbResult == VBJoinResult.vbPackTooSmall) {
return "join.error.toosmall"
} else if (vbResult == VBJoinResult.vbNoName) {
return "join.error.noname"
}
return "join.error.unknownpack"
}

func vbJoin() {
vbHasTried = true
vbResult = vbStore.vbJoin(code: vbCode, name: vbName)
if (vbResult == VBJoinResult.vbJoined) {
VBHaptics.vbThump()
vbDismiss()
} else {
VBHaptics.vbRefuse()
}
}
}
