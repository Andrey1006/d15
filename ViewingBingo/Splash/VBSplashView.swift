import SwiftUI

struct VBSplashView: View {
    @State private var vbPhase: Int = 0
    @State private var vbRotation: Double = 0
    @State private var vbRingScale: CGFloat = 0.3
    @State private var vbRingOpacity: Double = 0
    @State private var vbDotAngles: [Double] = Array(repeating: 0, count: 8)
    @State private var vbDotScales: [CGFloat] = Array(repeating: 0, count: 8)
    @State private var vbCenterScale: CGFloat = 0
    @State private var vbCenterRotation: Double = -180
    @State private var vbPulse: Bool = false
    @State private var vbBurstScale: CGFloat = 0
    @State private var vbBurstOpacity: Double = 0
    @State private var vbFadeOut: Bool = false

    private let vbDotColors: [Color] = [
        VBColor.vbStamp,
        VBColor.vbMustard,
        VBColor.vbOlive,
        VBColor.vbStampDeep,
        VBColor.vbMustardDeep,
        VBColor.vbOliveLight,
        VBColor.vbStamp,
        VBColor.vbMustard
    ]

    var body: some View {
        ZStack {
            VBColor.vbBark
                .ignoresSafeArea()

            ZStack {
                vbBurstRing
                vbOrbitDots
                vbCenterShape
            }
            .opacity(vbFadeOut ? 0 : 1)
        }
        .onAppear {
            vbStartAnimation()
        }
    }

    private var vbBurstRing: some View {
        Circle()
            .stroke(
                AngularGradient(
                    colors: [VBColor.vbStamp, VBColor.vbMustard, VBColor.vbOlive, VBColor.vbStamp],
                    center: .center
                ),
                lineWidth: 3
            )
            .frame(width: 200, height: 200)
            .scaleEffect(vbRingScale)
            .opacity(vbRingOpacity)
            .rotationEffect(.degrees(vbRotation))
    }

    private var vbOrbitDots: some View {
        ForEach(0..<8, id: \.self) { vbIndex in
            Circle()
                .fill(vbDotColors[vbIndex])
                .frame(width: vbDotSize(for: vbIndex), height: vbDotSize(for: vbIndex))
                .offset(y: -80)
                .rotationEffect(.degrees(vbDotAngles[vbIndex]))
                .scaleEffect(vbDotScales[vbIndex])
        }
    }

    private var vbCenterShape: some View {
        ZStack {
            VBInkBlot(vbSeed: 42)
                .fill(VBColor.vbStamp)
                .frame(width: 90, height: 90)
                .scaleEffect(vbPulse ? 1.08 : 1.0)

            VBInkBlot(vbSeed: 77)
                .fill(VBColor.vbMustard.opacity(0.7))
                .frame(width: 60, height: 60)
                .scaleEffect(vbPulse ? 0.95 : 1.05)

            Circle()
                .fill(VBColor.vbOnBark)
                .frame(width: 24, height: 24)
                .scaleEffect(vbPulse ? 1.15 : 0.9)
        }
        .scaleEffect(vbCenterScale)
        .rotationEffect(.degrees(vbCenterRotation))
    }

    private func vbDotSize(for index: Int) -> CGFloat {
        let vbSizes: [CGFloat] = [14, 10, 16, 8, 12, 10, 14, 8]
        return vbSizes[index]
    }

    private func vbStartAnimation() {
        withAnimation(.easeOut(duration: 0.6)) {
            vbRingScale = 1.0
            vbRingOpacity = 1.0
        }

        for vbIndex in 0..<8 {
            let vbDelay = Double(vbIndex) * 0.07
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(vbDelay + 0.2)) {
                vbDotAngles[vbIndex] = Double(vbIndex) * 45.0
                vbDotScales[vbIndex] = 1.0
            }
        }

        withAnimation(.spring(response: 0.6, dampingFraction: 0.5).delay(0.4)) {
            vbCenterScale = 1.0
            vbCenterRotation = 0
        }

        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true).delay(0.8)) {
            vbPulse = true
        }

        withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
            vbRotation = 360
        }

        withAnimation(.easeIn(duration: 0.4).delay(2.6)) {
            vbFadeOut = true
        }
    }
}

#Preview {
    VBSplashView()
}
