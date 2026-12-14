import SwiftUI

struct VBTicketShape: Shape {
var vbBiteRadius: CGFloat = VBMetric.vbBiteRadius
var vbBiteSpacing: CGFloat = VBMetric.vbBiteSpacing

func path(in rect: CGRect) -> Path {
var vbPath = Path()
let vbCount = max(Int(rect.width / vbBiteSpacing), 1)
let vbStep = rect.width / CGFloat(vbCount)
vbPath.move(to: CGPoint(x: rect.minX, y: rect.minY))
vbAddTopBites(toPath: &vbPath, fromIndex: 0, count: vbCount, step: vbStep, rect: rect)
vbPath.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
vbPath.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
vbAddBottomBites(toPath: &vbPath, fromIndex: vbCount - 1, step: vbStep, rect: rect)
vbPath.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
vbPath.closeSubpath()
return vbPath
}

func vbAddTopBites(toPath: inout Path, fromIndex: Int, count: Int, step: CGFloat, rect: CGRect) {
if (fromIndex >= count) {
return
}
let vbCenterX = rect.minX + step * (CGFloat(fromIndex) + 0.5)
let vbDip = vbBiteRadius * 1.33
toPath.addLine(to: CGPoint(x: vbCenterX - vbBiteRadius, y: rect.minY))
toPath.addCurve(to: CGPoint(x: vbCenterX + vbBiteRadius, y: rect.minY), control1: CGPoint(x: vbCenterX - vbBiteRadius, y: rect.minY + vbDip), control2: CGPoint(x: vbCenterX + vbBiteRadius, y: rect.minY + vbDip))
vbAddTopBites(toPath: &toPath, fromIndex: fromIndex + 1, count: count, step: step, rect: rect)
}

func vbAddBottomBites(toPath: inout Path, fromIndex: Int, step: CGFloat, rect: CGRect) {
if (fromIndex < 0) {
return
}
let vbCenterX = rect.minX + step * (CGFloat(fromIndex) + 0.5)
let vbDip = vbBiteRadius * 1.33
toPath.addLine(to: CGPoint(x: vbCenterX + vbBiteRadius, y: rect.maxY))
toPath.addCurve(to: CGPoint(x: vbCenterX - vbBiteRadius, y: rect.maxY), control1: CGPoint(x: vbCenterX + vbBiteRadius, y: rect.maxY - vbDip), control2: CGPoint(x: vbCenterX - vbBiteRadius, y: rect.maxY - vbDip))
vbAddBottomBites(toPath: &toPath, fromIndex: fromIndex - 1, step: step, rect: rect)
}
}

struct VBInkBlot: Shape {
var vbSeed: Int

func path(in rect: CGRect) -> Path {
let vbCenter = CGPoint(x: rect.midX, y: rect.midY)
let vbRadius = min(rect.width, rect.height) / 2
let vbCount = VBMetric.vbBlotPoints
let vbPoints = (0..<vbCount).map { vbIndex in
let vbAngle = Double(vbIndex) / Double(vbCount) * 2 * Double.pi
let vbWobble = 1 - VBMetric.vbBlotWobble + VBMetric.vbBlotWobble * VBInkBlot.vbNoise(seed: vbSeed, index: vbIndex)
return CGPoint(x: vbCenter.x + CGFloat(cos(vbAngle) * vbWobble) * vbRadius, y: vbCenter.y + CGFloat(sin(vbAngle) * vbWobble) * vbRadius)
}
var vbPath = Path()
if let vbLast = vbPoints.last, let vbFirst = vbPoints.first {
vbPath.move(to: VBInkBlot.vbMidpoint(from: vbLast, to: vbFirst))
vbPoints.indices.forEach { vbIndex in
let vbNext = vbPoints[(vbIndex + 1) % vbPoints.count]
vbPath.addQuadCurve(to: VBInkBlot.vbMidpoint(from: vbPoints[vbIndex], to: vbNext), control: vbPoints[vbIndex])
}
vbPath.closeSubpath()
}
return vbPath
}

static func vbMidpoint(from: CGPoint, to: CGPoint) -> CGPoint {
return CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
}

static func vbNoise(seed: Int, index: Int) -> Double {
let vbMixed = (seed &* 73856093) ^ ((index + 1) &* 19349663)
return Double(abs(vbMixed % 1000)) / 1000.0
}
}

struct VBStampMark: View {
let vbSeed: Int
let vbDiameter: CGFloat
var vbAnimatesIn: Bool = true
@State private var vbLanded = false

var body: some View {
ZStack {
VBInkBlot(vbSeed: vbSeed)
.fill(VBColor.vbStampInk)
Circle()
.stroke(VBColor.vbStampRing, lineWidth: VBMetric.vbHairline * 1.5)
.padding(vbDiameter * VBMetric.vbStampRing)
}
.frame(width: vbDiameter, height: vbDiameter)
.rotationEffect(.degrees(Double(abs(vbSeed % 50)) - 25))
.scaleEffect(vbLanded ? 1 : 1.5)
.opacity(vbLanded ? 1 : 0)
.onAppear {
if (vbAnimatesIn == true) {
withAnimation(VBMotion.vbBounce) {
vbLanded = true
}
} else {
vbLanded = true
}
}
}
}

struct VBPulsingFrame: View {
@State private var vbIsBright = false

var body: some View {
Rectangle()
.stroke(VBColor.vbOlive, lineWidth: VBMetric.vbPulseWidth)
.opacity(vbIsBright ? 1 : 0.2)
.onAppear {
withAnimation(VBMotion.vbPulse) {
vbIsBright = true
}
}
}
}
