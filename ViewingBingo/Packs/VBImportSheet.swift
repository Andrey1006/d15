import SwiftUI
import UIKit

struct VBImportSheet: View {
@EnvironmentObject var vbStore: VBStore
let vbOnImported: (VBPack) -> Void
@Environment(\.dismiss) private var vbDismiss
@State private var vbText = ""
@State private var vbFailed = false

var body: some View {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "import.eyebrow", vbTitleKey: "import.title")
Text("import.body")
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
VBTextArea(vbPlaceholderKey: "import.placeholder", vbText: $vbText, vbHeight: VBMetric.vbArtHero * 1.3)
Button {
VBHaptics.vbTick()
if let vbPasted = UIPasteboard.general.string {
vbText = vbPasted
}
} label: {
Text("import.paste")
}
.buttonStyle(VBQuietButtonStyle())
if (vbFailed == true) {
Text("import.error")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbStampDeep)
.fixedSize(horizontal: false, vertical: true)
}
Button {
vbImport()
} label: {
Text("import.confirm")
}
.buttonStyle(VBSlabButtonStyle())
.disabled(vbText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
}
.padding(VBMetric.vbScreenEdge)
}
.scrollDismissesKeyboard(.interactively)
.background(VBColor.vbKraft.ignoresSafeArea())
.presentationDetents([.large])
}

func vbImport() {
if let vbPack = vbStore.vbImportPack(text: vbText) {
VBHaptics.vbSuccess()
vbDismiss()
vbOnImported(vbPack)
} else {
VBHaptics.vbRefuse()
vbFailed = true
}
}
}
