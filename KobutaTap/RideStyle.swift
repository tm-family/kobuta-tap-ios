import CoreGraphics
import SwiftUI

/// 降り方（こぶたたちが何で降りてくるか）。葉っぱの傘は無料で、ほかの 5 種は課金「広告なし＋降り方 5 種」で選べる。
/// 変わるのは見た目だけで、当たり判定・落ちる速さ・点数・体の揺れはどれも同じ。
/// こぶた・金のこぶた・おおかみ・着ぐるみのおおかみは、全員同じ乗り物で降りる（乗り物の違いで見分けられないように）
enum RideStyle: String, CaseIterable, Identifiable {
    case leaf       // 葉っぱの傘
    case bird       // 羽ばたく鳥
    case parachute  // パラシュート
    case balloons   // 風船
    case fluff      // たんぽぽの綿毛
    case bubble     // シャボン玉

    /// 選んだ降り方を覚えておくキー
    static let selectedKey = "ride_style"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .leaf: String(localized: "葉っぱの傘")
        case .bird: String(localized: "羽ばたく鳥")
        case .parachute: String(localized: "パラシュート")
        case .balloons: String(localized: "風船")
        case .fluff: String(localized: "たんぽぽの綿毛")
        case .bubble: String(localized: "シャボン玉")
        }
    }

    /// 購入しなくても使えるか
    var isFree: Bool { self == .leaf }

    /// 落ちているあいだのキャラクターの絵の種類（葉っぱの傘は、傘を持ったこれまでの絵を使うので関係しない）。
    /// hang は両手を頭の上に寄せて乗り物につかまる。float は何も持たず、手を外側へ斜めに挙げる（シャボン玉）
    var characterPose: String { self == .bubble ? "float" : "hang" }

    /// いま使う降り方。購入していなければ（返金されたときも）、選んでいても葉っぱの傘にする
    static func current(purchased: Bool, defaults: UserDefaults = .standard) -> RideStyle {
        guard purchased,
              let raw = defaults.string(forKey: selectedKey),
              let ride = RideStyle(rawValue: raw) else { return .leaf }
        return ride
    }

    /// 降り方を選ぶ（購入しているかどうかは、降り方の画面が確かめる）
    static func select(_ ride: RideStyle, defaults: UserDefaults = .standard) {
        defaults.set(ride.rawValue, forKey: selectedKey)
    }
}

// MARK: - 乗り物の部品

extension RideStyle {
    /// 乗り物の部品。絵はキャラクターと同じ 200×220 の枠に、重なる位置で描いてある
    struct Part {
        /// 落ちているあいだの動き
        enum Motion {
            /// 2 枚の絵を交互に出す（鳥）
            case flap
            /// 支点のまわりに揺れる（half は片道の秒数）
            case swing(angle: CGFloat, half: TimeInterval, delay: TimeInterval)
            /// 揺れながら、少しふくらむ（綿毛）
            case drift(angle: CGFloat, half: TimeInterval)
            /// 縦横にぷるぷるする（シャボン玉）
            case wobble
        }

        let texture: String
        /// 支点（絵の座標。左上が 0）。この点を中心に動かす
        let pivot: CGPoint
        /// キャラクターより手前に描くか
        let isFront: Bool
        let motion: Motion
    }

    /// 絵の枠の大きさ（部品とキャラクターで共通）
    static let artSize = CGSize(width: 200, height: 220)
    /// 鳥の羽ばたきの 2 枚
    static let birdFrames = ["ride_bird_up", "ride_bird_down"]

    var parts: [Part] {
        switch self {
        case .leaf:
            []
        case .bird:
            [Part(texture: "ride_bird_up", pivot: CGPoint(x: 100, y: 100), isFront: false, motion: .flap)]
        case .parachute:
            [Part(texture: "ride_parachute", pivot: CGPoint(x: 100, y: 100), isFront: false,
                  motion: .swing(angle: 0.07, half: 1.3, delay: 0))]
        case .balloons:
            [
                Part(texture: "ride_balloon_blue", pivot: CGPoint(x: 90, y: 100), isFront: false,
                     motion: .swing(angle: 0.10, half: 1.1, delay: 0)),
                Part(texture: "ride_balloon_yellow", pivot: CGPoint(x: 110, y: 100), isFront: false,
                     motion: .swing(angle: 0.10, half: 1.3, delay: 0.4)),
                Part(texture: "ride_balloon_pink", pivot: CGPoint(x: 108, y: 98), isFront: false,
                     motion: .swing(angle: 0.07, half: 1.0, delay: 0.2))
            ]
        case .fluff:
            [Part(texture: "ride_fluff", pivot: CGPoint(x: 100, y: 100), isFront: false,
                  motion: .drift(angle: 0.10, half: 1.8))]
        case .bubble:
            [Part(texture: "ride_bubble", pivot: CGPoint(x: 100, y: 132), isFront: true, motion: .wobble)]
        }
    }

    /// 画面で使う絵の名前のすべて（部品と、鳥の羽ばたきのもう 1 枚、舞い落ちる羽）
    var textureNames: [String] {
        switch self {
        case .bird: Self.birdFrames + ["ride_feather"]
        default: parts.map(\.texture)
        }
    }
}

// MARK: - メニューの見本

/// 降り方つきのキャラクター（タイトルと、降り方の画面の見本）。揺らすときは、傘のてっぺんを支点にゆらゆら揺れる
struct RidePreview: View {
    let ride: RideStyle
    var kind: ItemKind = .piglet
    var width: CGFloat = 170
    var sways = false
    /// 揺れの位置。-1 が左の端、1 が右の端
    @State private var sway: Double = -1

    private var isSwaying: Bool { sways && !ScreenshotDemo.isEnabled }

    var body: some View {
        ZStack {
            ForEach(ride.parts.filter { !$0.isFront }, id: \.texture) { layer($0.texture) }
            layer(kind.textureName(.normal, ride: ride))
            ForEach(ride.parts.filter(\.isFront), id: \.texture) { layer($0.texture) }
        }
        .frame(width: width, height: width * RideStyle.artSize.height / RideStyle.artSize.width)
        .rotationEffect(.degrees(isSwaying ? 6 * sway : 0), anchor: UnitPoint(x: 0.62, y: 0.18))
        .offset(x: isSwaying ? 8 * sway : 0)
        .onAppear {
            guard isSwaying else { return }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { sway = 1 }
        }
        .accessibilityHidden(true)
    }

    private func layer(_ name: String) -> some View {
        Image(name).resizable().scaledToFit()
    }
}
