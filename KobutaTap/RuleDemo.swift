import CoreGraphics
import Foundation

/// 遊び方のルールタブに載せる、小さな動く見本の種類
nonisolated enum RuleDemo: CaseIterable {
    case tapPiglet      // こぶたをタップ
    case avoidWolf      // おおかみはタップしない
    case spotDisguise   // 着ぐるみを見破る
    case brickShield    // レンガで守る
    case grabApple      // りんごを取る
    case combo          // コンボ

    /// 見本の枠の大きさ（pt）
    static let size = CGSize(width: 120, height: 132)
    /// 地面の高さ（枠の下からの pt）
    static let groundHeight: CGFloat = 21

    /// 1 回の長さ（秒）
    var duration: TimeInterval {
        switch self {
        case .tapPiglet: 4.2
        case .avoidWolf, .spotDisguise: 4.5
        case .brickShield: 6.5
        case .grabApple: 3.0
        case .combo: 3.6
        }
    }

    /// 動かさないときに見せる、見どころの時刻（秒）
    var stillTime: TimeInterval {
        let progress = switch self {
        case .tapPiglet: 0.5
        case .avoidWolf: 0.68
        case .spotDisguise: 0.7
        case .brickShield: 0.65
        case .grabApple: 0.52
        case .combo: 0.65
        }
        return progress * duration
    }

    /// 時刻（秒）の場面。長さを超えた時刻は、くり返しの中の時刻に直す
    func scene(at time: TimeInterval) -> RuleDemoScene {
        let wrapped = time.truncatingRemainder(dividingBy: duration)
        let progress = (wrapped < 0 ? wrapped + duration : wrapped) / duration
        return switch self {
        case .tapPiglet: .tapPiglet(progress)
        case .avoidWolf: .avoidWolf(progress)
        case .spotDisguise: .spotDisguise(progress)
        case .brickShield: .brickShield(progress, duration: duration)
        case .grabApple: .grabApple(progress)
        case .combo: .combo(progress)
        }
    }
}

/// 見本のある時刻に描くもの。位置は枠の左上からの pt で、どれも絵の中心
nonisolated struct RuleDemoScene: Equatable {
    struct Sprite: Equatable {
        let image: String
        let width: CGFloat
        let center: CGPoint
        var opacity: Double = 1
        var scale: CGFloat = 1
    }

    /// 指の丸
    struct Finger: Equatable {
        let center: CGPoint
        /// 触れた瞬間（丸を小さくする）
        let isPressed: Bool
    }

    /// ふわっと上がって消える文字
    struct Popup: Equatable {
        let kind: PopupKind
        let center: CGPoint
        let opacity: Double
    }

    enum PopupKind { case point, pass, spotted, safe, apple, combo }

    /// 下に出す字幕（レンガの手順）
    enum Caption { case tapBrick, shielded, wolfIsSafe }

    var sprites: [Sprite] = []
    var finger: Finger?
    var popup: Popup?
    /// レンガで守られる残り秒数
    var shieldSeconds: Int?
    var caption: Caption?
    /// 続けてタップした数
    var comboCount: Int?
}

// MARK: - 見本ごとの場面（progress は 1 回の中の進み具合。0 以上 1 未満）

nonisolated extension RuleDemoScene {
    private static let width = RuleDemo.size.width
    private static let height = RuleDemo.size.height
    private static let middle = width / 2
    /// キャラクターの幅
    private static let bodyWidth: CGFloat = 60
    /// 着地したときの絵の中心の高さ（足もとが地面に少し入る）
    private static let landedY = height - RuleDemo.groundHeight - bodyWidth * 0.55 + 6

    static func tapPiglet(_ progress: Double) -> Self {
        let targetY = height * 0.42
        let tapAt = 0.45
        var scene = Self()
        scene.addSprite(Sprite(image: progress < tapAt ? "piglet_normal" : "piglet_tapped",
                               width: bodyWidth,
                               center: CGPoint(x: middle, y: fall(to: targetY, progress / tapAt)),
                               opacity: fadeOut(progress, from: 0.75)))
        scene.finger = finger(at: CGPoint(x: middle + 14, y: targetY + 18), progress, during: 0.35..<0.6, tapAt: tapAt)
        scene.popup = popup(.point, y: targetY - bodyWidth * 0.55, progress, during: tapAt..<0.8)
        return scene
    }

    static func avoidWolf(_ progress: Double) -> Self {
        let landAt = 0.55
        let image = progress < landAt ? "wolf_normal" : (progress < 0.62 ? "wolf_sit" : "wolf_run")
        // 走る絵に変わってから、右の外へ逃げる
        let x = mix(middle, width + bodyWidth, ease((progress - 0.62) / 0.25))
        var scene = Self()
        scene.addSprite(Sprite(image: image, width: bodyWidth, center: CGPoint(x: x, y: fall(to: landedY, progress / landAt))))
        scene.popup = popup(.pass, y: height * 0.3, progress, during: 0.62..<0.95)
        return scene
    }

    static func spotDisguise(_ progress: Double) -> Self {
        let landAt = 0.55
        var scene = Self()
        scene.addSprite(Sprite(image: progress < landAt ? "disguise_normal" : "disguise_sit",
                               width: bodyWidth,
                               center: CGPoint(x: middle, y: fall(to: landedY, progress / landAt))))
        scene.popup = popup(.spotted, y: height * 0.28, progress, during: 0.58..<0.95)
        return scene
    }

    static func brickShield(_ progress: Double, duration: TimeInterval) -> Self {
        let brickY = height * 0.4
        let wolfY = height * 0.56
        let brickTapAt = 0.2
        let wolfFrom = 0.34
        let wolfTapAt = 0.62
        let shieldFrom = 0.22
        var scene = Self()
        scene.addSprite(Sprite(image: "item_brick",
                               width: bodyWidth * 0.75,
                               center: CGPoint(x: middle, y: fall(to: brickY, progress / 0.15)),
                               opacity: fadeOut(progress, from: brickTapAt, over: 0.06),
                               scale: progress < brickTapAt ? 1 : 1.25))
        if progress >= wolfFrom {
            scene.addSprite(Sprite(image: "wolf_normal",
                                   width: bodyWidth,
                                   center: CGPoint(x: middle, y: fall(to: wolfY, (progress - wolfFrom) / 0.22)),
                                   opacity: fadeOut(progress, from: 0.68)))
        }
        scene.finger = finger(at: CGPoint(x: middle + 12, y: brickY + 14), progress, during: 0.12..<0.28, tapAt: brickTapAt)
            ?? finger(at: CGPoint(x: middle + 14, y: wolfY + 18), progress, during: 0.54..<0.74, tapAt: wolfTapAt)
        scene.popup = popup(.safe, y: height * 0.24, progress, during: 0.64..<0.97)
        if progress >= shieldFrom {
            // 実際の 1 秒ごとに 1 つ減らす
            scene.shieldSeconds = max(1, 5 - Int((progress - shieldFrom) * duration))
        }
        scene.caption = progress < 0.3 ? .tapBrick : (progress < 0.58 ? .shielded : .wolfIsSafe)
        return scene
    }

    static func grabApple(_ progress: Double) -> Self {
        let targetY = height * 0.42
        let tapAt = 0.45
        var scene = Self()
        if progress < 0.55 {
            scene.addSprite(Sprite(image: "item_apple",
                                   width: bodyWidth * 0.6,
                                   center: CGPoint(x: middle, y: fall(to: targetY, progress / tapAt)),
                                   scale: progress < tapAt ? 1 : 1.2))
        }
        scene.finger = finger(at: CGPoint(x: middle + 12, y: targetY + 14), progress, during: 0.35..<0.6, tapAt: tapAt)
        scene.popup = popup(.apple, y: height * 0.18, progress, during: 0.5..<0.9)
        return scene
    }

    static func combo(_ progress: Double) -> Self {
        let total = 5
        let count = min(total, Int(progress / 0.12))
        let pigletWidth: CGFloat = 21.5
        var scene = Self()
        for index in 0..<total {
            let isTapped = index < count
            scene.addSprite(Sprite(image: isTapped ? "piglet_tapped" : "piglet_normal",
                                   width: pigletWidth,
                                   center: CGPoint(x: middle + CGFloat(index - total / 2) * (pigletWidth + 0.7), y: height * 0.42),
                                   opacity: isTapped ? 1 : 0.35))
        }
        scene.comboCount = count
        scene.popup = popup(.combo, y: height * 0.2, progress, during: 0.62..<0.95)
        return scene
    }

    // MARK: 動きの部品

    /// 見えない絵は足さない
    private mutating func addSprite(_ sprite: Sprite) {
        if sprite.opacity > 0 { sprites.append(sprite) }
    }

    /// 枠の上の外から targetY まで降りる
    private static func fall(to targetY: CGFloat, _ progress: Double) -> CGFloat {
        mix(-bodyWidth, targetY, ease(progress))
    }

    private static func finger(at center: CGPoint, _ progress: Double, during range: Range<Double>, tapAt: Double) -> Finger? {
        guard range.contains(progress) else { return nil }
        return Finger(center: center, isPressed: (tapAt..<tapAt + 0.06).contains(progress))
    }

    /// 少しずつ上がり、終わりの 1/4 で消える
    private static func popup(_ kind: PopupKind, y: CGFloat, _ progress: Double, during range: Range<Double>) -> Popup? {
        guard range.contains(progress) else { return nil }
        let local = (progress - range.lowerBound) / (range.upperBound - range.lowerBound)
        return Popup(kind: kind, center: CGPoint(x: middle, y: y - local * 14), opacity: min(1, (1 - local) / 0.25))
    }

    private static func fadeOut(_ progress: Double, from start: Double, over length: Double = 0.1) -> Double {
        1 - clamp((progress - start) / length)
    }

    private static func mix(_ from: CGFloat, _ to: CGFloat, _ ratio: Double) -> CGFloat {
        from + (to - from) * ratio
    }

    private static func clamp(_ value: Double) -> Double {
        min(1, max(0, value))
    }

    /// ゆっくり始まり、ゆっくり止まる
    private static func ease(_ value: Double) -> Double {
        let ratio = clamp(value)
        return ratio < 0.5 ? 2 * ratio * ratio : 1 - pow(-2 * ratio + 2, 2) / 2
    }
}
