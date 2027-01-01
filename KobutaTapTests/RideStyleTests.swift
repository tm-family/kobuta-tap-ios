import Foundation
@testable import KobutaTap
import Testing
import UIKit

/// 降り方（課金「広告なし＋着せ替え 5 種」で選べる見た目）
@MainActor
struct RideStyleTests {
    private static let animals: [ItemKind] = [.piglet, .golden, .wolf, .disguise]

    /// どの降り方でも、4 種のキャラクターの絵（落ちているとき・タップされたとき・尻もち・逃げるとき）がある
    @Test(arguments: RideStyle.allCases)
    func everyRideHasCharacterTextures(ride: RideStyle) {
        for kind in Self.animals {
            for pose in [ItemKind.Pose.normal, .tapped, .sit, .run] {
                let name = kind.textureName(pose, ride: ride)
                #expect(UIImage(named: name) != nil, "\(name) がありません")
            }
        }
        // 夜の見分けにくい着ぐるみのおおかみ
        let hard = ItemKind.disguise.textureName(.normal, hard: true, ride: ride)
        #expect(UIImage(named: hard) != nil, "\(hard) がありません")
    }

    /// どの降り方でも、乗り物の部品の絵がある
    @Test(arguments: RideStyle.allCases)
    func everyRideHasPartTextures(ride: RideStyle) {
        for name in ride.textureNames {
            #expect(UIImage(named: name) != nil, "\(name) がありません")
        }
    }

    /// 葉っぱの傘はこれまでの絵のまま。ほかは傘を持たない絵で、シャボン玉だけ手を外へ挙げる
    @Test
    func textureNames() {
        #expect(ItemKind.piglet.textureName(.normal) == "piglet_normal")
        #expect(ItemKind.disguise.textureName(.normal, hard: true) == "disguise_hard")
        #expect(ItemKind.wolf.textureName(.run) == "wolf_run")

        #expect(ItemKind.piglet.textureName(.normal, ride: .bird) == "piglet_hang")
        #expect(ItemKind.golden.textureName(.tapped, ride: .balloons) == "golden_hang_tapped")
        #expect(ItemKind.disguise.textureName(.normal, hard: true, ride: .parachute) == "disguise_hard_hang")
        #expect(ItemKind.wolf.textureName(.normal, ride: .bubble) == "wolf_float")
        #expect(ItemKind.disguise.textureName(.normal, hard: true, ride: .bubble) == "disguise_hard_float")
        #expect(ItemKind.piglet.textureName(.tapped, ride: .bubble) == "piglet_float_tapped")
        #expect(ItemKind.wolf.textureName(.run, ride: .fluff) == "wolf_run_free")
        // 尻もちの絵は、どの降り方でも同じ
        #expect(ItemKind.piglet.textureName(.sit, ride: .fluff) == "piglet_sit")
    }

    /// レンガとりんごは、降り方に関係しない
    @Test(arguments: RideStyle.allCases)
    func itemsIgnoreRide(ride: RideStyle) {
        #expect(ItemKind.brick.textureName(.normal, ride: ride) == "item_brick")
        #expect(ItemKind.apple.textureName(.normal, ride: ride) == "item_apple")
    }

    /// 着地して落とす傘は、葉っぱ・金・おおかみの 3 つ
    @Test
    func umbrellaTextures() {
        #expect(ItemKind.piglet.umbrellaTexture == "umbrella_leaf")
        #expect(ItemKind.disguise.umbrellaTexture == "umbrella_leaf")
        #expect(ItemKind.golden.umbrellaTexture == "umbrella_gold")
        #expect(ItemKind.wolf.umbrellaTexture == "umbrella_wolf")
        for kind in Self.animals {
            #expect(UIImage(named: kind.umbrellaTexture) != nil)
        }
    }

    /// 購入していなければ、選んでいても葉っぱの傘。購入していれば選んだ降り方。覚えている値が壊れていたら葉っぱの傘
    @Test
    func currentRideNeedsPurchase() throws {
        let defaults = try #require(UserDefaults(suiteName: "RideStyleTests"))
        defaults.removePersistentDomain(forName: "RideStyleTests")
        #expect(RideStyle.current(purchased: true, defaults: defaults) == .leaf)

        RideStyle.select(.balloons, defaults: defaults)
        #expect(RideStyle.current(purchased: false, defaults: defaults) == .leaf)
        #expect(RideStyle.current(purchased: true, defaults: defaults) == .balloons)

        defaults.set("unknown", forKey: RideStyle.selectedKey)
        #expect(RideStyle.current(purchased: true, defaults: defaults) == .leaf)
        defaults.removePersistentDomain(forName: "RideStyleTests")
    }

    /// 無料なのは葉っぱの傘だけで、課金で選べる降り方は 5 種
    @Test
    func fiveRidesArePaid() {
        #expect(RideStyle.allCases.filter(\.isFree) == [.leaf])
        #expect(RideStyle.allCases.filter { !$0.isFree }.count == 5)
    }

    /// 葉っぱの傘は部品が無く（傘は絵に描いてある）、ほかは部品がある。手前に描くのはシャボン玉だけ
    @Test
    func parts() {
        #expect(RideStyle.leaf.parts.isEmpty)
        for ride in RideStyle.allCases where !ride.isFree {
            #expect(!ride.parts.isEmpty)
            #expect(ride.parts.allSatisfy { $0.isFront } == (ride == .bubble))
        }
        #expect(RideStyle.balloons.parts.count == 3)
    }
}
