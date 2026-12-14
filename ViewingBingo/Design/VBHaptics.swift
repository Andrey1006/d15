import UIKit

struct VBHaptics {
static func vbIsOn() -> Bool {
if (UserDefaults.standard.object(forKey: VBStore.vbHapticsKey) == nil) {
return true
}
return UserDefaults.standard.bool(forKey: VBStore.vbHapticsKey)
}

static func vbTick() {
if (vbIsOn() == true) {
UISelectionFeedbackGenerator().selectionChanged()
}
}

static func vbStamp() {
if (vbIsOn() == true) {
UIImpactFeedbackGenerator(style: .medium).impactOccurred()
}
}

static func vbThreshold() {
if (vbIsOn() == true) {
UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 1)
}
}

static func vbRefuse() {
if (vbIsOn() == true) {
UINotificationFeedbackGenerator().notificationOccurred(.warning)
}
}

static func vbSuccess() {
if (vbIsOn() == true) {
UINotificationFeedbackGenerator().notificationOccurred(.success)
}
}

static func vbThump() {
if (vbIsOn() == true) {
UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
}
}
}
