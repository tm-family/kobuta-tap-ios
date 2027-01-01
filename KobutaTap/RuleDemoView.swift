import SwiftUI

/// 遊び方のルールタブに載せる、小さな動く見本（120×132pt の角丸の枠）。くり返し動く。
/// 「視差効果を減らす」がオンのときと撮影モードでは、見どころの 1 場面で止める。
/// 説明は横の見出しと文が担うので、VoiceOver では読み飛ばす
struct RuleDemoView: View {
    let demo: RuleDemo
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion || ScreenshotDemo.isEnabled {
                RuleDemoCanvas(demo: demo, scene: demo.scene(at: demo.stillTime))
            } else {
                // 6 つ並べて動かすので、描き直しは 1 秒に 30 回までにする
                TimelineView(.animation(minimumInterval: 1 / 30)) { context in
                    RuleDemoCanvas(demo: demo, scene: demo.scene(at: context.date.timeIntervalSinceReferenceDate))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// 見本の 1 場面を描く
struct RuleDemoCanvas: View {
    let demo: RuleDemo
    let scene: RuleDemoScene

    var body: some View {
        ZStack {
            background
            ForEach(Array(scene.sprites.enumerated()), id: \.offset) { _, sprite in
                Image(sprite.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: sprite.width)
                    .scaleEffect(sprite.scale)
                    .opacity(sprite.opacity)
                    .position(sprite.center)
            }
            if let count = scene.comboCount {
                Text(verbatim: "\(count)")
                    .font(.kRounded(16))
                    .foregroundStyle(Color.ink)
                    .position(x: RuleDemo.size.width / 2, y: RuleDemo.size.height * 0.62)
            }
            if let finger = scene.finger { fingerMark(finger) }
            if let popup = scene.popup { popupLabel(popup) }
            if let seconds = scene.shieldSeconds { shieldBadge(seconds) }
            if let caption = scene.caption { captionLabel(caption) }
        }
        .frame(width: RuleDemo.size.width, height: RuleDemo.size.height)
        .clipShape(.rect(cornerRadius: 16))
    }

    private var background: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: demo == .spotDisguise
                               ? [Color(hex: 0xF29A7E), Color(hex: 0xFBD9A8)]
                               : [Color(hex: 0x9BD3F5), Color(hex: 0xE4F4FC)],
                           startPoint: .top,
                           endPoint: .bottom)
            Color(hex: 0x7CC46A).frame(height: RuleDemo.groundHeight)
        }
    }

    private func fingerMark(_ finger: RuleDemoScene.Finger) -> some View {
        Circle()
            .fill(.white.opacity(0.9))
            .strokeBorder(Color.ink.opacity(0.5), lineWidth: 2)
            .frame(width: 22, height: 22)
            .scaleEffect(finger.isPressed ? 0.75 : 1)
            .position(finger.center)
    }

    private func popupLabel(_ popup: RuleDemoScene.Popup) -> some View {
        Text(popup.kind.text)
            .font(.kRounded(14))
            .foregroundStyle(popup.kind.color)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 7)
            .background(.white.opacity(0.85), in: Capsule())
            .frame(maxWidth: RuleDemo.size.width - 8)
            .opacity(popup.opacity)
            .position(popup.center)
    }

    /// 左下（地面のすぐ上）の残り秒数
    private func shieldBadge(_ seconds: Int) -> some View {
        HStack(spacing: 4) {
            Image("icon_brick").resizable().scaledToFit().frame(width: 15)
            Text(verbatim: "\(seconds)")
                .font(.kRounded(12))
                .monospacedDigit()
                .foregroundStyle(Color.ink)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 1)
        .background(.white, in: Capsule())
        .padding(.leading, 6)
        .padding(.bottom, RuleDemo.groundHeight + 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    }

    private func captionLabel(_ caption: RuleDemoScene.Caption) -> some View {
        Text(caption.text)
            .font(.kRounded(11))
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 4)
            .frame(height: RuleDemo.groundHeight)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

extension RuleDemoScene.PopupKind {
    var text: String {
        switch self {
        case .point: L10n.points(1)
        case .pass: String(localized: "OK")
        case .spotted: "\(String(localized: "見破り")) \(L10n.points(2))"
        case .safe: String(localized: "セーフ")
        case .apple: L10n.appleUp
        case .combo: "\(String(localized: "コンボ")) \(L10n.points(1))"
        }
    }

    var color: Color {
        switch self {
        case .point: .kPink
        case .pass: Color(hex: 0x4F9A43)
        case .spotted: Color(hex: 0x2E7D32)
        case .safe: Color(hex: 0x8B5A2B)
        case .apple: Color(hex: 0xD32F2F)
        case .combo: Color(hex: 0xE67E22)
        }
    }
}

extension RuleDemoScene.Caption {
    var text: String {
        switch self {
        case .tapBrick: String(localized: "① レンガをタップ")
        case .shielded: String(localized: "② 5秒間守られる")
        case .wolfIsSafe: String(localized: "③ おおかみもセーフ")
        }
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.fixed(130)), GridItem(.fixed(130))]) {
        ForEach(RuleDemo.allCases, id: \.self) { RuleDemoView(demo: $0) }
    }
}
