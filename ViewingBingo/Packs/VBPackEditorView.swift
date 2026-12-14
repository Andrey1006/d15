import SwiftUI

struct VBPackEditorView: View {
@EnvironmentObject var vbStore: VBStore
let vbPackId: String
@Environment(\.dismiss) private var vbDismiss
@State private var vbTitle = ""
@State private var vbEmoji = VBEmoji.vbCustomPack
@State private var vbPhrases: [String] = []
@State private var vbNewPhrase = ""
@State private var vbWarningKey = ""
@State private var vbDidLoad = false

var body: some View {
VStack(spacing: 0) {
VBBackBar(vbTitle: NSLocalizedString(vbBarKey, comment: ""))
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBSectionLabel(vbKey: "editor.section.name")
VBTextField(vbPlaceholderKey: "editor.title.placeholder", vbText: $vbTitle)
ScrollView(.horizontal, showsIndicators: false) {
HStack(spacing: VBMetric.vbSpaceS) {
ForEach(VBEmoji.vbPackChoices, id: \.self) { vbChoice in
Button {
VBHaptics.vbTick()
vbEmoji = vbChoice
} label: {
Text(vbChoice)
.font(VBFont.vbHeadline)
.frame(width: VBMetric.vbFieldHeight, height: VBMetric.vbFieldHeight)
.background(vbEmoji == vbChoice ? VBColor.vbMustard : VBColor.vbTicket)
.overlay(Rectangle().stroke(vbEmoji == vbChoice ? VBColor.vbInk : VBColor.vbRule, lineWidth: VBMetric.vbBorder))
}
.buttonStyle(VBPressButtonStyle())
}
}
.padding(VBMetric.vbHairline * 2)
}
VBSectionLabel(vbKey: "editor.section.phrases")
vbMeter
HStack(spacing: VBMetric.vbSpaceS) {
VBTextField(vbPlaceholderKey: "editor.phrase.placeholder", vbText: $vbNewPhrase) {
vbAddPhrase()
}
Button {
vbAddPhrase()
} label: {
Image(systemName: "plus")
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbTicket)
.frame(width: VBMetric.vbFieldHeight, height: VBMetric.vbFieldHeight)
.background(VBColor.vbInk)
}
.buttonStyle(VBPressButtonStyle())
}
if (vbWarningKey.isEmpty == false) {
Text(LocalizedStringKey(vbWarningKey))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbStampDeep)
}
if (vbPhrases.isEmpty) {
Text("editor.phrases.empty")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
} else {
Text("editor.phrases.hint")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
VStack(spacing: 0) {
ForEach(Array(vbPhrases.enumerated()), id: \.element) { vbEntry in
vbPhraseRow(number: vbEntry.offset + 1, phrase: vbEntry.element)
}
}
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(VBColor.vbRule, lineWidth: VBMetric.vbHairline))
}
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.bottom, VBMetric.vbSpaceXXL)
}
.scrollDismissesKeyboard(.interactively)
VStack(spacing: VBMetric.vbSpaceXS) {
Button {
vbSave()
} label: {
Text("editor.save")
}
.buttonStyle(VBSlabButtonStyle())
.disabled(vbCanSave == false)
if (vbCanSave == false) {
Text(LocalizedStringKey(vbBlockerKey))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
}
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.vertical, VBMetric.vbSpaceM)
.background(VBColor.vbKraft)
}
.background(VBColor.vbKraft.ignoresSafeArea())
.toolbar(.hidden, for: .navigationBar)
.toolbar(.hidden, for: .tabBar)
.onAppear {
vbLoadPack()
}
}

var vbBarKey: String {
if (vbPackId.isEmpty) {
return "editor.bar.new"
}
return "editor.bar.edit"
}

var vbMeter: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceS) {
Text(String(format: NSLocalizedString("editor.meter.count", comment: ""), vbPhrases.count))
.font(VBFont.vbHeadline)
.foregroundColor(VBColor.vbInk)
HStack(spacing: VBMetric.vbSpaceS) {
ForEach(VBGrid.vbSizes, id: \.self) { vbSize in
vbMeterStub(size: vbSize)
}
}
.fixedSize(horizontal: false, vertical: true)
}
}

func vbMeterStub(size: Int) -> some View {
let vbNeeded = VBGrid.vbPhrasesNeeded(forSize: size)
let vbIsLit = vbPhrases.count >= vbNeeded
return VStack(spacing: VBMetric.vbSpaceXS) {
VBGridGlyph(vbSize: size, vbIsLit: vbIsLit)
Text(String(format: NSLocalizedString("grid.size.format", comment: ""), size, size))
.font(VBFont.vbLabel)
.foregroundColor(VBColor.vbInk)
Text(vbStubCaption(needed: vbNeeded, isLit: vbIsLit))
.font(VBFont.vbMicro)
.textCase(.uppercase)
.foregroundColor(vbIsLit ? VBColor.vbOlive : VBColor.vbFadedInk)
}
.frame(maxWidth: .infinity, maxHeight: .infinity)
.padding(.vertical, VBMetric.vbSpaceS)
.background(vbIsLit ? VBColor.vbTicket : VBColor.vbKraftDeep)
.overlay(Rectangle().stroke(vbIsLit ? VBColor.vbInk : VBColor.vbRule, lineWidth: VBMetric.vbHairline))
.animation(VBMotion.vbSpring, value: vbIsLit)
}

func vbStubCaption(needed: Int, isLit: Bool) -> String {
if (isLit == true) {
return NSLocalizedString("editor.meter.ready", comment: "")
}
return String(format: NSLocalizedString("editor.meter.more", comment: ""), needed - vbPhrases.count)
}

func vbPhraseRow(number: Int, phrase: String) -> some View {
HStack(alignment: .top, spacing: VBMetric.vbSpaceM) {
Text(String(number))
.font(VBFont.vbLabel)
.foregroundColor(VBColor.vbFadedInk)
.frame(width: VBMetric.vbSpaceXL, alignment: .leading)
Text(phrase)
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbInk)
.frame(maxWidth: .infinity, alignment: .leading)
.fixedSize(horizontal: false, vertical: true)
.contentShape(Rectangle())
.onTapGesture {
VBHaptics.vbTick()
vbNewPhrase = phrase
vbRemove(phrase: phrase)
}
Button {
VBHaptics.vbTick()
vbRemove(phrase: phrase)
} label: {
Image(systemName: "xmark")
.font(VBFont.vbLabel)
.foregroundColor(VBColor.vbFadedInk)
}
.buttonStyle(VBPressButtonStyle())
}
.padding(VBMetric.vbSpaceM)
.overlay(alignment: .bottom) {
Rectangle()
.fill(VBColor.vbRule)
.frame(height: VBMetric.vbHairline)
}
}

var vbCleanTitle: String {
return vbTitle.trimmingCharacters(in: .whitespacesAndNewlines)
}

var vbCanSave: Bool {
return vbCleanTitle.isEmpty == false && vbPhrases.count >= VBGrid.vbPhrasesNeeded(forSize: 3)
}

var vbBlockerKey: String {
if (vbCleanTitle.isEmpty) {
return "editor.blocker.title"
}
return "editor.blocker.phrases"
}

func vbLoadPack() {
if (vbDidLoad == true) {
return
}
vbDidLoad = true
if let vbPack = vbStore.vbPack(withId: vbPackId) {
vbTitle = vbPack.vbTitle
vbEmoji = vbPack.vbEmoji
vbPhrases = vbPack.vbPhrases
}
}

func vbAddPhrase() {
let vbPhrase = vbNewPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
if (vbPhrase.isEmpty) {
return
}
let vbTaken = vbPhrases.contains { vbExisting in
vbExisting.lowercased() == vbPhrase.lowercased()
}
if (vbTaken == true) {
VBHaptics.vbRefuse()
vbWarningKey = "editor.warning.duplicate"
return
}
let vbCountBefore = vbPhrases.count
VBHaptics.vbStamp()
vbWarningKey = ""
withAnimation(VBMotion.vbSpring) {
vbPhrases.insert(vbPhrase, at: 0)
}
vbNewPhrase = ""
let vbReachedGrid = VBGrid.vbSizes.contains { vbSize in
VBGrid.vbPhrasesNeeded(forSize: vbSize) == vbCountBefore + 1
}
if (vbReachedGrid == true) {
VBHaptics.vbThreshold()
}
}

func vbRemove(phrase: String) {
withAnimation(VBMotion.vbSpring) {
vbPhrases = vbPhrases.filter { vbExisting in
vbExisting != phrase
}
}
}

func vbSave() {
VBHaptics.vbSuccess()
_ = vbStore.vbSavePack(packId: vbPackId, title: vbTitle, emoji: vbEmoji, phrases: vbPhrases)
vbDismiss()
}
}
