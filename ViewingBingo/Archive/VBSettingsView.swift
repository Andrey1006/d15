import SwiftUI

struct VBSettingsView: View {
@EnvironmentObject var vbStore: VBStore
@State private var vbName = ""
@State private var vbMode = VBMode.vbOwnPhone
@State private var vbCompany: [String] = []
@State private var vbNewName = ""
@State private var vbHapticsOn = true
@State private var vbDidLoad = false
@State private var vbConfirmsBurn = false
@State private var vbConfirmsClose = false

var body: some View {
VStack(spacing: 0) {
VBBackBar(vbTitle: NSLocalizedString("settings.bar", comment: ""))
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceL) {
VBSectionLabel(vbKey: "settings.section.you")
VBTextField(vbPlaceholderKey: "onboarding.name.placeholder", vbText: $vbName) {
vbSaveProfile()
}
VBSectionLabel(vbKey: "settings.section.mode")
HStack(spacing: VBMetric.vbSpaceS) {
Button {
VBHaptics.vbTick()
vbMode = VBMode.vbOwnPhone
vbSaveProfile()
} label: {
Text("mode.ownphone.title")
.frame(maxWidth: .infinity)
}
.buttonStyle(VBChipButtonStyle(vbIsSelected: vbMode == VBMode.vbOwnPhone))
Button {
VBHaptics.vbTick()
vbMode = VBMode.vbTable
vbSaveProfile()
} label: {
Text("mode.table.title")
.frame(maxWidth: .infinity)
}
.buttonStyle(VBChipButtonStyle(vbIsSelected: vbMode == VBMode.vbTable))
}
VBSectionLabel(vbKey: "settings.section.regulars")
Text("settings.regulars.body")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
VBSeatList(vbOwnerName: "", vbNames: $vbCompany, vbNewName: $vbNewName, vbLimit: VBDeal.vbMaxCompany)
VBSectionLabel(vbKey: "settings.section.feel")
HStack(spacing: VBMetric.vbSpaceM) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text("settings.haptics.title")
.font(VBFont.vbBodyStrong)
.foregroundColor(VBColor.vbInk)
Text("settings.haptics.body")
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.fixedSize(horizontal: false, vertical: true)
}
Spacer()
VBStampSwitch(vbIsOn: $vbHapticsOn)
}
.padding(VBMetric.vbSpaceM)
.background(VBColor.vbTicket)
VBSectionLabel(vbKey: "settings.section.cleanup")
vbCleanupRow(titleKey: "settings.burn.title", bodyKey: "settings.burn.body") {
vbConfirmsBurn = true
}
vbCleanupRow(titleKey: "settings.close.title", bodyKey: "settings.close.body") {
vbConfirmsClose = true
}
Text(vbVersionText)
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.textCase(.uppercase)
.foregroundColor(VBColor.vbFadedInk)
.frame(maxWidth: .infinity)
.padding(.top, VBMetric.vbSpaceL)
}
.padding(.horizontal, VBMetric.vbScreenEdge)
.padding(.bottom, VBMetric.vbSpaceXXL)
}
.scrollDismissesKeyboard(.interactively)
}
.background(VBColor.vbKraft.ignoresSafeArea())
.toolbar(.hidden, for: .navigationBar)
.toolbar(.hidden, for: .tabBar)
.onAppear {
vbLoad()
}
.onDisappear {
vbSaveProfile()
}
.onChange(of: vbCompany) { _ in
vbSaveProfile()
}
.onChange(of: vbHapticsOn) { vbIsOn in
vbStore.vbSetHaptics(isOn: vbIsOn)
}
.alert("settings.burn.alert.title", isPresented: $vbConfirmsBurn) {
Button("settings.burn.alert.confirm", role: .destructive) {
VBHaptics.vbThump()
vbStore.vbClearHistory()
}
Button("common.cancel", role: .cancel) {
}
} message: {
Text("settings.burn.alert.body")
}
.alert("settings.close.alert.title", isPresented: $vbConfirmsClose) {
Button("settings.close.alert.confirm", role: .destructive) {
VBHaptics.vbThump()
vbStore.vbClearEverything()
}
Button("common.cancel", role: .cancel) {
}
} message: {
Text("settings.close.alert.body")
}
}

var vbVersionText: String {
let vbVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
return String(format: NSLocalizedString("settings.version", comment: ""), vbVersion)
}

func vbCleanupRow(titleKey: String, bodyKey: String, action: @escaping () -> Void) -> some View {
Button {
VBHaptics.vbRefuse()
action()
} label: {
HStack(spacing: VBMetric.vbSpaceM) {
VStack(alignment: .leading, spacing: VBMetric.vbSpaceXS) {
Text(LocalizedStringKey(titleKey))
.font(VBFont.vbSubhead)
.textCase(.uppercase)
.foregroundColor(VBColor.vbStampDeep)
Text(LocalizedStringKey(bodyKey))
.font(VBFont.vbCaption)
.foregroundColor(VBColor.vbFadedInk)
.multilineTextAlignment(.leading)
.fixedSize(horizontal: false, vertical: true)
}
Spacer()
Image(systemName: "flame")
.font(VBFont.vbSubhead)
.foregroundColor(VBColor.vbStamp)
}
.padding(VBMetric.vbSpaceM)
.background(VBColor.vbTicket)
.overlay(Rectangle().stroke(VBColor.vbStamp, lineWidth: VBMetric.vbHairline))
}
.buttonStyle(VBPressButtonStyle())
}

func vbLoad() {
if (vbDidLoad == true) {
return
}
vbDidLoad = true
vbName = vbStore.vbProfile?.vbName ?? ""
vbMode = vbStore.vbProfile?.vbMode ?? VBMode.vbOwnPhone
vbCompany = vbStore.vbProfile?.vbCompany ?? []
vbHapticsOn = vbStore.vbHapticsOn
}

func vbSaveProfile() {
if (vbStore.vbProfile == nil) {
return
}
vbStore.vbUpdateProfile(name: vbName, mode: vbMode, company: vbCompany)
}
}
