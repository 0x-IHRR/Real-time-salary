import ConfettiSwiftUI
import RealTimeWagesCore
import SwiftUI

struct GoalCelebrationView: View {
    let style: EffectStyle
    let title: String
    let message: String
    let isPreview: Bool

    @State private var rainTrigger = 0
    @State private var burstTrigger = 0
    @State private var showBackdrop = false
    @State private var showHero = false
    @State private var flash = false
    @State private var shockwave = false

    private var intensity: GoalCelebrationIntensity {
        GoalCelebrationIntensity(style: style, isPreview: isPreview)
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black
                    .opacity(showBackdrop ? intensity.backdropOpacity : 0)
                    .ignoresSafeArea()

                radialGlow(size: min(proxy.size.width, proxy.size.height))
                    .opacity(showHero ? intensity.glowOpacity : 0)
                    .scaleEffect(showHero ? 1 : 0.72)

                if shockwave {
                    shockwaveRing(size: min(proxy.size.width, proxy.size.height))
                }

                VStack(spacing: 18) {
                    Text(message)
                        .font(.system(size: intensity.titleSize, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.white, Color(red: 1, green: 0.86, blue: 0.30), Color.white],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.black.opacity(0.34), radius: 18, y: 8)
                        .shadow(color: Color(red: 1, green: 0.68, blue: 0.08).opacity(0.75), radius: 28)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.52)
                        .padding(.horizontal, 72)

                    Text(title)
                        .font(.system(size: intensity.captionSize, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.88))
                        .shadow(color: Color.black.opacity(0.28), radius: 8, y: 3)
                        .lineLimit(1)
                        .minimumScaleFactor(0.62)
                        .padding(.horizontal, 80)
                }
                .scaleEffect(showHero ? 1 : 0.58)
                .opacity(showHero ? 1 : 0)
                .offset(y: showHero ? 0 : 18)

                if flash {
                    Color.white
                        .opacity(0.26)
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .confettiCannon(
                trigger: $rainTrigger,
                num: intensity.rainParticleCount,
                confettis: moneyRainConfettis,
                colors: goldColors,
                confettiSize: intensity.moneySize,
                rainHeight: proxy.size.height + 120,
                fadesOut: true,
                opacity: 1,
                openingAngle: .degrees(62),
                closingAngle: .degrees(118),
                radius: proxy.size.width * 0.52,
                repetitions: intensity.rainRepetitions,
                repetitionInterval: intensity.rainInterval,
                hapticFeedback: false
            )
            .confettiCannon(
                trigger: $burstTrigger,
                num: intensity.burstParticleCount,
                confettis: burstConfettis,
                colors: goldColors,
                confettiSize: intensity.burstSize,
                rainHeight: proxy.size.height * 0.64,
                fadesOut: true,
                opacity: 1,
                openingAngle: .degrees(0),
                closingAngle: .degrees(360),
                radius: min(proxy.size.width, proxy.size.height) * intensity.burstRadiusRatio,
                repetitions: intensity.burstRepetitions,
                repetitionInterval: 0.34,
                hapticFeedback: false
            )
            .onAppear(perform: start)
        }
        .allowsHitTesting(false)
    }

    private var moneyRainConfettis: [ConfettiType] {
        [
            .text("💸"),
            .text("💰"),
            .text("🧧"),
            .shape(.slimRectangle),
            .shape(.roundedCross),
            .shape(.circle)
        ]
    }

    private var burstConfettis: [ConfettiType] {
        [
            .text("💰"),
            .text("💸"),
            .shape(.circle),
            .shape(.square),
            .shape(.slimRectangle)
        ]
    }

    private var goldColors: [Color] {
        [
            Color(red: 1.00, green: 0.84, blue: 0.18),
            Color(red: 1.00, green: 0.66, blue: 0.08),
            Color(red: 1.00, green: 0.93, blue: 0.52),
            Color(red: 0.96, green: 0.50, blue: 0.08),
            Color.white
        ]
    }

    private func start() {
        withAnimation(.easeOut(duration: 0.18)) {
            showBackdrop = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
            flash = true
            burstTrigger += 1
            rainTrigger += 1
            shockwave = true

            withAnimation(.interpolatingSpring(stiffness: 260, damping: 14)) {
                showHero = true
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            withAnimation(.easeOut(duration: 0.22)) {
                flash = false
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.72) {
            burstTrigger += 1
        }
    }

    private func radialGlow(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 1, green: 0.86, blue: 0.22).opacity(0.95),
                            Color(red: 1, green: 0.58, blue: 0.06).opacity(0.34),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.58
                    )
                )
                .frame(width: size * 1.12, height: size * 1.12)

            Circle()
                .stroke(Color.white.opacity(0.32), lineWidth: 2)
                .frame(width: size * 0.54, height: size * 0.54)
                .blur(radius: 1.2)
        }
    }

    private func shockwaveRing(size: CGFloat) -> some View {
        Circle()
            .stroke(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.65),
                        Color(red: 1, green: 0.80, blue: 0.18).opacity(0.10)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: 3
            )
            .frame(width: size * 0.30, height: size * 0.30)
            .scaleEffect(shockwave ? 3.1 : 0.35)
            .opacity(shockwave ? 0 : 1)
            .animation(.easeOut(duration: 1.2), value: shockwave)
    }
}

private struct GoalCelebrationIntensity {
    var backdropOpacity: Double
    var glowOpacity: Double
    var titleSize: CGFloat
    var captionSize: CGFloat
    var moneySize: CGFloat
    var burstSize: CGFloat
    var rainParticleCount: Int
    var rainRepetitions: Int
    var rainInterval: Double
    var burstParticleCount: Int
    var burstRepetitions: Int
    var burstRadiusRatio: CGFloat

    init(
        backdropOpacity: Double,
        glowOpacity: Double,
        titleSize: CGFloat,
        captionSize: CGFloat,
        moneySize: CGFloat,
        burstSize: CGFloat,
        rainParticleCount: Int,
        rainRepetitions: Int,
        rainInterval: Double,
        burstParticleCount: Int,
        burstRepetitions: Int,
        burstRadiusRatio: CGFloat
    ) {
        self.backdropOpacity = backdropOpacity
        self.glowOpacity = glowOpacity
        self.titleSize = titleSize
        self.captionSize = captionSize
        self.moneySize = moneySize
        self.burstSize = burstSize
        self.rainParticleCount = rainParticleCount
        self.rainRepetitions = rainRepetitions
        self.rainInterval = rainInterval
        self.burstParticleCount = burstParticleCount
        self.burstRepetitions = burstRepetitions
        self.burstRadiusRatio = burstRadiusRatio
    }

    init(style: EffectStyle, isPreview: Bool) {
        switch style {
        case .minimal:
            self.init(
                backdropOpacity: isPreview ? 0.18 : 0,
                glowOpacity: isPreview ? 0.42 : 0,
                titleSize: 34,
                captionSize: 18,
                moneySize: 20,
                burstSize: 18,
                rainParticleCount: isPreview ? 1 : 0,
                rainRepetitions: isPreview ? 14 : 0,
                rainInterval: 0.08,
                burstParticleCount: isPreview ? 18 : 0,
                burstRepetitions: isPreview ? 1 : 0,
                burstRadiusRatio: 0.26
            )
        case .restrained:
            self.init(
                backdropOpacity: 0.24,
                glowOpacity: 0.52,
                titleSize: 38,
                captionSize: 18,
                moneySize: 24,
                burstSize: 22,
                rainParticleCount: 2,
                rainRepetitions: 24,
                rainInterval: 0.055,
                burstParticleCount: 38,
                burstRepetitions: 1,
                burstRadiusRatio: 0.34
            )
        case .celebration:
            self.init(
                backdropOpacity: 0.42,
                glowOpacity: 0.78,
                titleSize: 54,
                captionSize: 23,
                moneySize: 34,
                burstSize: 28,
                rainParticleCount: 3,
                rainRepetitions: 48,
                rainInterval: 0.040,
                burstParticleCount: 72,
                burstRepetitions: 2,
                burstRadiusRatio: 0.46
            )
        case .ritual:
            self.init(
                backdropOpacity: 0.52,
                glowOpacity: 0.90,
                titleSize: 58,
                captionSize: 24,
                moneySize: 36,
                burstSize: 30,
                rainParticleCount: 4,
                rainRepetitions: 56,
                rainInterval: 0.035,
                burstParticleCount: 88,
                burstRepetitions: 3,
                burstRadiusRatio: 0.52
            )
        }
    }
}
