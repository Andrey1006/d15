import SwiftUI

struct VBApp: View {
@StateObject private var vbStore = VBStore()

var body: some View {
VBRootView()
.environmentObject(vbStore)
}
}

struct VBRootView: View {
@EnvironmentObject var vbStore: VBStore

var body: some View {
ZStack {
VBColor.vbKraft
.ignoresSafeArea()
if (vbStore.vbProfile == nil) {
VBOnboardingView()
.frame(maxWidth: VBMetric.vbColumnWidth)
.transition(.move(edge: .leading))
} else {
VBShellView()
.transition(.move(edge: .trailing))
}
}
.animation(VBMotion.vbSpring, value: vbStore.vbProfile == nil)
}
}
