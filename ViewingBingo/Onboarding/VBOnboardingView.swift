import SwiftUI

struct VBOnboardingView: View {
@EnvironmentObject var vbStore: VBStore
@State private var vbStep = 0
@State private var vbName = ""
@State private var vbOccasionId = VBShelf.vbNewYearId
@State private var vbMode = VBMode.vbOwnPhone
@State private var vbCompany: [String] = []
@State private var vbNewCompanion = ""

static let vbStepName = 0
static let vbStepOccasion = 1
static let vbStepMode = 2
static let vbStepCompany = 3

var body: some View {
VStack(spacing: 0) {
vbProgress
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.top, VBMetric.vbSpaceM)
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
if (vbStep == VBOnboardingView.vbStepName) {
vbNameStep
} else if (vbStep == VBOnboardingView.vbStepOccasion) {
vbOccasionStep
} else if (vbStep == VBOnboardingView.vbStepMode) {
vbModeStep
} else {
vbCompanyStep
}
}
.id(vbStep)
.transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)))
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.vertical, VBMetric.vbSpaceL)
}
.scrollDismissesKeyboard(.interactively)
vbFooter
}
.background(VBColor.vbKraft.ignoresSafeArea())
}

var vbStepCount: Int {
if (vbMode == VBMode.vbTable) {
return 4
}
return 3
}

var vbProgress: some View {
HStack(spacing: VBMetric.vbSpaceXS) {
ForEach(0..<vbStepCount, id: \.self) { vbIndex in
Rectangle()
.fill(vbIndex <= vbStep ? VBColor.vbStamp : VBColor.vbKraftDeep)
.frame(height: VBMetric.vbSpaceXS)
}
}
.animation(VBMotion.vbSpring, value: vbStep)
}

var vbNameStep: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBArtImage(vbName: VBArt.vbWelcome, vbFallbackEmoji: VBEmoji.vbWelcome, vbHeight: VBMetric.vbArtHero)
.clipShape(VBTicketShape())
VBTabHeader(vbEyebrowKey: "onboarding.name.eyebrow", vbTitleKey: "onboarding.name.title")
Text("onboarding.name.body")
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
VBTextField(vbPlaceholderKey: "onboarding.name.placeholder", vbText: $vbName)
Text("onboarding.name.hint")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
}
}

var vbOccasionStep: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "onboarding.occasion.eyebrow", vbTitleKey: "onboarding.occasion.title")
Text("onboarding.occasion.body")
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
LazyVGrid(columns: [GridItem(.flexible(), spacing: VBMetric.vbSpaceM), GridItem(.flexible(), spacing: VBMetric.vbSpaceM)], spacing: VBMetric.vbSpaceM) {
ForEach(VBShelf.vbHousePacks()) { vbPack in
VBOccasionTile(vbPack: vbPack, vbIsSelected: vbPack.id == vbOccasionId) {
VBHaptics.vbTick()
vbOccasionId = vbPack.id
}
}
}
}
}

var vbModeStep: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "onboarding.mode.eyebrow", vbTitleKey: "onboarding.mode.title")
Text("onboarding.mode.body")
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
VBModeCard(vbArtName: VBArt.vbOwnPhone, vbEmoji: VBEmoji.vbOwnPhone, vbTitleKey: "mode.ownphone.title", vbBodyKey: "mode.ownphone.body", vbIsSelected: vbMode == VBMode.vbOwnPhone) {
VBHaptics.vbTick()
vbMode = VBMode.vbOwnPhone
}
VBModeCard(vbArtName: VBArt.vbTable, vbEmoji: VBEmoji.vbTable, vbTitleKey: "mode.table.title", vbBodyKey: "mode.table.body", vbIsSelected: vbMode == VBMode.vbTable) {
VBHaptics.vbTick()
vbMode = VBMode.vbTable
}
}
}

var vbCompanyStep: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBTabHeader(vbEyebrowKey: "onboarding.company.eyebrow", vbTitleKey: "onboarding.company.title")
Text("onboarding.company.body")
.font(VBFont.vbBody)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
VBSeatList(vbOwnerName: vbName, vbNames: $vbCompany, vbNewName: $vbNewCompanion, vbLimit: VBDeal.vbMaxCompany)
}
}

var vbFooter: some View {
HStack(spacing: VBMetric.vbSpaceM) {
if (vbStep > 0) {
Button {
VBHaptics.vbTick()
withAnimation(VBMotion.vbSpring) {
vbStep -= 1
}
} label: {
Text("common.back")
}
.buttonStyle(VBOutlineButtonStyle())
.frame(maxWidth: VBMetric.vbArtCard)
}
Button {
vbNext()
} label: {
Text(LocalizedStringKey(vbNextKey))
}
.buttonStyle(VBSlabButtonStyle())
.disabled(vbCanContinue == false)
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.top, VBMetric.vbSpaceM)
.padding(.bottom, VBMetric.vbSpaceL)
.background(VBColor.vbKraft)
}

var vbNextKey: String {
if (vbIsLastStep == true) {
return "onboarding.finish"
}
return "common.next"
}

var vbIsLastStep: Bool {
return vbStep >= vbStepCount - 1
}

var vbCanContinue: Bool {
if (vbStep == VBOnboardingView.vbStepName) {
return vbName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
}
return true
}

func vbNext() {
if (vbIsLastStep == true) {
VBHaptics.vbSuccess()
let vbCompanyToKeep = vbMode == VBMode.vbTable
var vbFinalCompany: [String] = []
if (vbCompanyToKeep == true) {
vbFinalCompany = vbCompany
}
vbStore.vbFinishOnboarding(name: vbName, occasionId: vbOccasionId, mode: vbMode, company: vbFinalCompany)
return
}
VBHaptics.vbStamp()
withAnimation(VBMotion.vbSpring) {
vbStep += 1
}
}
}

struct VBOccasionTile: View {
let vbPack: VBPack
let vbIsSelected: Bool
let vbAction: () -> Void

var body: some View {
Button {
vbAction()
} label: {
VStack(alignment: .leading, spacing: 0) {
VBArtImage(vbName: vbPack.vbArtName, vbFallbackEmoji: vbPack.vbEmoji, vbHeight: VBMetric.vbArtTile)
HStack(alignment: .top, spacing: VBMetric.vbSpaceXS) {
Text(vbPack.vbEmoji)
.font(VBFont.vbSubhead)
Text(vbPack.vbTitle)
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbInk)
.multilineTextAlignment(.leading)
.fixedSize(horizontal: false, vertical: true)
Spacer(minLength: 0)
}
.padding(VBMetric.vbSpaceS)
Spacer(minLength: 0)
}
.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(vbIsSelected ? VBColor.vbStamp : VBColor.vbRule, lineWidth: vbIsSelected ? VBMetric.vbBorder * 1.5 : VBMetric.vbHairline))
.overlay(alignment: .topTrailing) {
if (vbIsSelected == true) {
VBStampMark(vbSeed: vbPack.vbTag.count * 31, vbDiameter: VBMetric.vbArtBadge * 0.7)
.padding(VBMetric.vbSpaceXS)
}
}
}
.buttonStyle(VBPressButtonStyle())
}
}

struct VBModeCard: View {
let vbArtName: String
let vbEmoji: String
let vbTitleKey: String
let vbBodyKey: String
let vbIsSelected: Bool
let vbAction: () -> Void

var body: some View {
Button {
vbAction()
} label: {
HStack(spacing: VBMetric.vbSpaceM) {
VBArtSquare(vbName: vbArtName, vbFallbackEmoji: vbEmoji, vbSide: VBMetric.vbArtTile)
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text(LocalizedStringKey(vbTitleKey))
.font(VBFont.vbSubhead)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
Text(LocalizedStringKey(vbBodyKey))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.multilineTextAlignment(.leading)
.fixedSize(horizontal: false, vertical: true)
}
Spacer(minLength: 0)
}
.padding(VBMetric.vbSpaceS)
.background(vbIsSelected ? VBColor.vbMustardWash : VBColor.vbTicket)
.overlay(Rectangle().stroke(vbIsSelected ? VBColor.vbInk : VBColor.vbRule, lineWidth: vbIsSelected ? VBMetric.vbBorder : VBMetric.vbHairline))
}
.buttonStyle(VBPressButtonStyle())
}
}

struct VBSeatList: View {
let vbOwnerName: String
@Binding var vbNames: [String]
@Binding var vbNewName: String
let vbLimit: Int
@State private var vbWarningKey = ""

var body: some View {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceS) {
if (vbOwnerName.isEmpty == false) {
VBSeatRow(vbName: vbOwnerName, vbIsOwner: true, vbOnRemove: nil)
}
ForEach(vbNames, id: \.self) { vbName in
VBSeatRow(vbName: vbName, vbIsOwner: false) {
VBHaptics.vbTick()
withAnimation(VBMotion.vbSpring) {
vbNames = vbNames.filter { vbOther in
vbOther != vbName
}
}
}
.transition(.move(edge: .leading).combined(with: .opacity))
}
if (vbNames.count < vbLimit) {
HStack(spacing: VBMetric.vbSpaceS) {
VBTextField(vbPlaceholderKey: "seats.add.placeholder", vbText: $vbNewName) {
vbAdd()
}
Button {
vbAdd()
} label: {
Image(systemName: "plus")
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbTicket)
.frame(width: VBMetric.vbFieldHeight, height: VBMetric.vbFieldHeight)
.background(VBColor.vbInk)
}
.buttonStyle(VBPressButtonStyle())
}
}
if (vbWarningKey.isEmpty == false) {
Text(LocalizedStringKey(vbWarningKey))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbStampDeep)
}
}
}

func vbAdd() {
let vbName = vbNewName.trimmingCharacters(in: .whitespacesAndNewlines)
if (vbName.isEmpty) {
return
}
let vbTaken = (vbNames + [vbOwnerName]).contains { vbOther in
vbOther.lowercased() == vbName.lowercased()
}
if (vbTaken == true) {
VBHaptics.vbRefuse()
vbWarningKey = "seats.warning.duplicate"
return
}
VBHaptics.vbStamp()
vbWarningKey = ""
withAnimation(VBMotion.vbSpring) {
vbNames.append(vbName)
}
vbNewName = ""
}
}

struct VBSeatRow: View {
let vbName: String
let vbIsOwner: Bool
var vbOnRemove: (() -> Void)?

var body: some View {
HStack(spacing: VBMetric.vbSpaceM) {
Text(String(vbName.prefix(1)).uppercased())
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbTicket)
.frame(width: VBMetric.vbChipHeight, height: VBMetric.vbChipHeight)
.background(vbIsOwner ? VBColor.vbStamp : VBColor.vbInk)
Text(vbName)
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbInk)
if (vbIsOwner == true) {
Text("seats.you")
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbStampDeep)
}
Spacer()
if let vbOnRemove = vbOnRemove {
Button {
vbOnRemove()
} label: {
Image(systemName: "xmark")
.font(VBFont.vbLabel)
.foregroundColor(VBColor.vbFadedInk)
.frame(width: VBMetric.vbChipHeight, height: VBMetric.vbChipHeight)
}
.buttonStyle(VBPressButtonStyle())
}
}
.padding(VBMetric.vbSpaceS)
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(VBColor.vbRule, lineWidth: VBMetric.vbHairline))
}
}
