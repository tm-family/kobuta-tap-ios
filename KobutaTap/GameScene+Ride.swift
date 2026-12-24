import SpriteKit

/// 降り方（鳥・パラシュート・風船・綿毛・シャボン玉）の乗り物を、キャラクターに付ける・外す。
/// 部品はキャラクター（ItemNode）の子にするので、体と一緒に揺れながら落ちる。
/// タップの当たり判定は ItemNode 自身の枠（frame）だけで決まり、部品は入らない
extension GameScene {
    private static let ridePartName = "ride_part"
    private static let isFrontKey = "is_front"

    // MARK: 付ける（出てきたとき）

    /// 乗り物の部品を付ける。animated を false にすると動かさない（撮影モードの盤面）
    func attachRide(to node: ItemNode, animated: Bool = true) {
        guard node.kind.isAnimal else { return }
        for part in ride.parts {
            let sprite = SKSpriteNode(imageNamed: part.texture)
            sprite.name = Self.ridePartName
            sprite.size = node.size
            // 絵の座標（左上が 0）を、SpriteKit の anchorPoint（左下が 0）に直す
            let anchor = CGPoint(x: part.pivot.x / RideStyle.artSize.width, y: 1 - part.pivot.y / RideStyle.artSize.height)
            sprite.anchorPoint = anchor
            // 支点をずらした分だけ動かし、キャラクターの絵とぴったり重ねる
            sprite.position = CGPoint(
                x: (anchor.x - node.anchorPoint.x) * node.size.width,
                y: (anchor.y - node.anchorPoint.y) * node.size.height
            )
            sprite.zPosition = part.isFront ? 1 : -1
            sprite.userData = [Self.isFrontKey: part.isFront]
            node.addChild(sprite)
            if animated {
                sprite.run(Self.idleAction(for: part.motion), withKey: "idle")
            }
        }
    }

    private static func idleAction(for motion: RideStyle.PartMotion) -> SKAction {
        switch motion {
        case .flap:
            return .repeatForever(.animate(with: birdTextures, timePerFrame: 0.25))

        case .swing(let angle, let half, let delay):
            return .sequence([.wait(forDuration: delay), swing(angle: angle, half: half)])

        case .drift(let angle, let half):
            let grow = SKAction.scale(to: 1.04, duration: 1.2)
            let shrink = SKAction.scale(to: 1.0, duration: 1.2)
            grow.timingMode = .easeInEaseOut
            shrink.timingMode = .easeInEaseOut
            return .group([swing(angle: angle, half: half), .repeatForever(.sequence([grow, shrink]))])

        case .wobble:
            let wide = SKAction.scaleX(to: 1.03, y: 0.97, duration: 0.8)
            let tall = SKAction.scaleX(to: 0.97, y: 1.03, duration: 0.8)
            wide.timingMode = .easeInEaseOut
            tall.timingMode = .easeInEaseOut
            return .repeatForever(.sequence([wide, tall]))
        }
    }

    private static func swing(angle: CGFloat, half: TimeInterval) -> SKAction {
        let forth = SKAction.rotate(toAngle: angle, duration: half)
        let back = SKAction.rotate(toAngle: -angle, duration: half)
        forth.timingMode = .easeInEaseOut
        back.timingMode = .easeInEaseOut
        return .repeatForever(.sequence([forth, back]))
    }

    private static var birdTextures: [SKTexture] {
        RideStyle.birdFrames.map { SKTexture(imageNamed: $0) }
    }

    // MARK: 外す（タップされたとき・着地したとき）

    /// 部品をキャラクターから外してシーンに移し、降り方ごとの去り方で消す。
    /// キャラクターの位置や支点を変える前に呼ぶ（部品のいまの位置を、キャラクターから求めるため）
    /// - Parameters:
    ///   - tapped: タップされたとき（鳥は驚いて飛び立ち、羽が舞う。パラシュートは上へ浮く）
    ///   - runDirection: 着地のあとにキャラクターが逃げる向き。乗り物は反対へ去る。タップのときは左右どちらかへ
    func releaseRide(from node: ItemNode, tapped: Bool, awayFrom runDirection: CGFloat? = nil) {
        let parts = node.children.compactMap { $0 as? SKSpriteNode }.filter { $0.name == Self.ridePartName }
        guard !parts.isEmpty else { return }
        let width = node.size.width
        let height = node.size.height
        let direction: CGFloat = runDirection.map { -$0 } ?? (Bool.random() ? 1 : -1)

        for (index, part) in parts.enumerated() {
            let position = convert(part.position, from: node)
            let isFront = (part.userData?[Self.isFrontKey] as? Bool) ?? false
            part.removeAllActions()
            part.removeFromParent()
            part.position = position
            part.zRotation += node.zRotation
            part.zPosition = node.zPosition + (isFront ? 1 : -1)
            addChild(part)
            part.run(exitAction(index: index, tapped: tapped, direction: direction, width: width, height: height))
        }

        if tapped, ride == .bird {
            dropFeathers(at: convert(CGPoint(x: 0, y: height * 0.1), from: node), width: width)
        }
        if ride == .bubble {
            popup(L10n.pop, at: CGPoint(x: node.frame.midX, y: node.frame.maxY + 48), size: 16)
        }
    }

    private func exitAction(index: Int, tapped: Bool, direction: CGFloat, width: CGFloat, height: CGFloat) -> SKAction {
        let exit: SKAction
        switch ride {
        case .leaf:
            return .removeFromParent()
        case .bird:
            exit = birdExit(tapped: tapped, direction: direction, width: width, height: height)
        case .parachute:
            exit = parachuteExit(tapped: tapped, direction: direction, width: width, height: height)
        case .balloons:
            // 風船だけが、1 つずつずれて空へ帰る
            let spread = CGFloat(index - 1) * width * 0.25
            let up = SKAction.moveBy(x: spread + direction * width * 0.2, y: height * 2.2, duration: 1.4 + Double(index) * 0.15)
            up.timingMode = .easeIn
            exit = .group([up, Self.fadeOut(after: 1.0, duration: 0.4)])
        case .fluff:
            // ふわりと斜め上へ飛んでいく
            let up = SKAction.moveBy(x: direction * width * 0.6, y: height * 1.2, duration: 1.6)
            up.timingMode = .easeInEaseOut
            exit = .group([up, .rotate(byAngle: direction * 0.4, duration: 1.6), Self.fadeOut(after: 1.1, duration: 0.5)])
        case .bubble:
            // ふくらんで、ぱちんと割れる
            exit = .sequence([.scale(to: 1.15, duration: 0.08), .fadeOut(withDuration: 0.1)])
        }
        return .sequence([exit, .removeFromParent()])
    }

    /// 羽ばたきを速くして、斜め上へ飛び去る
    private func birdExit(tapped: Bool, direction: CGFloat, width: CGFloat, height: CGFloat) -> SKAction {
        let duration: TimeInterval = tapped ? 0.6 : 0.8
        let perFrame: TimeInterval = tapped ? 0.1 : 0.15
        let fly = SKAction.moveBy(x: direction * width * 0.9, y: height * (tapped ? 1.8 : 1.5), duration: duration)
        fly.timingMode = .easeIn
        // group は中のいちばん長い動きで終わるので、羽ばたきは回数を決めて止める（repeatForever にしない）
        let flaps = Int((duration / (perFrame * 2)).rounded(.up))
        return .group([
            .repeat(.animate(with: Self.birdTextures, timePerFrame: perFrame), count: flaps),
            fly,
            Self.fadeOut(after: duration - 0.2, duration: 0.2)
        ])
    }

    /// タップされたら上へ浮いて消える。着地したら、しぼみながら後ろに落ちる
    private func parachuteExit(tapped: Bool, direction: CGFloat, width: CGFloat, height: CGFloat) -> SKAction {
        if tapped {
            let up = SKAction.moveBy(x: direction * width * 0.2, y: height * 1.2, duration: 1.0)
            up.timingMode = .easeOut
            return .group([up, Self.fadeOut(after: 0.6, duration: 0.4)])
        }
        return .sequence([
            .group([
                .scaleY(to: 0.35, duration: 0.4),
                .moveBy(x: direction * width * 0.4, y: -height * 0.35, duration: 0.4),
                .rotate(toAngle: direction * 0.5, duration: 0.4)
            ]),
            .wait(forDuration: 0.5),
            .fadeOut(withDuration: 0.3)
        ])
    }

    private static func fadeOut(after delay: TimeInterval, duration: TimeInterval) -> SKAction {
        .sequence([.wait(forDuration: delay), .fadeOut(withDuration: duration)])
    }

    /// 鳥が驚いて飛び立ったときに舞い落ちる羽（2〜3 枚）
    private func dropFeathers(at point: CGPoint, width: CGFloat) {
        for index in 0..<Int.random(in: 2...3) {
            let feather = SKSpriteNode(imageNamed: "ride_feather")
            feather.size = CGSize(width: width * 0.16, height: width * 0.08)
            feather.position = CGPoint(x: point.x + CGFloat(index - 1) * width * 0.15, y: point.y)
            feather.zRotation = .random(in: -0.6...0.6)
            feather.zPosition = 20
            addChild(feather)
            let fall = SKAction.moveBy(x: .random(in: -width * 0.3...width * 0.3), y: -width * 0.5, duration: 1.0)
            fall.timingMode = .easeOut
            feather.run(.sequence([
                .group([
                    fall,
                    .rotate(byAngle: .random(in: -1.2...1.2), duration: 1.0),
                    .sequence([.wait(forDuration: 0.6), .fadeOut(withDuration: 0.4)])
                ]),
                .removeFromParent()
            ]))
        }
    }
}
