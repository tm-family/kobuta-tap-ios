import Foundation
@testable import KobutaTap
import Testing
import UIKit

/// 遊び方のルールタブの、小さな動く見本
@MainActor
struct RuleDemoTests {
    /// 1 回の長さは仕様どおり
    @Test(arguments: [
        (RuleDemo.tapPiglet, 4.2), (.avoidWolf, 4.5), (.spotDisguise, 4.5),
        (.brickShield, 6.5), (.grabApple, 3.0), (.combo, 3.6)
    ])
    func duration(demo: RuleDemo, expected: TimeInterval) {
        #expect(demo.duration == expected)
    }

    /// 止め絵の時刻は長さの内側にあり、見どころの文字がはっきり見えている
    @Test(arguments: RuleDemo.allCases)
    func stillSceneShowsTheHighlight(demo: RuleDemo) throws {
        #expect((0..<demo.duration).contains(demo.stillTime))
        let scene = demo.scene(at: demo.stillTime)
        let popup = try #require(scene.popup)
        #expect(popup.opacity == 1)
        #expect(!scene.sprites.isEmpty)
        #expect(scene.sprites.allSatisfy { $0.opacity == 1 })
    }

    /// 1 回の長さを過ぎると、はじめに戻る
    @Test(arguments: RuleDemo.allCases)
    func sceneRepeats(demo: RuleDemo) {
        #expect(demo.scene(at: demo.duration) == demo.scene(at: 0))
    }

    /// 見本で使う絵は、どれもアセットカタログにある
    @Test(arguments: RuleDemo.allCases)
    func imagesExist(demo: RuleDemo) {
        for name in Set(scenes(of: demo).flatMap { $0.sprites.map(\.image) }) {
            #expect(UIImage(named: name) != nil, "\(name) がありません")
        }
    }

    /// こぶたは、指が触れると「＞＜」の顔になり「+1」が出る
    @Test
    func pigletIsTapped() {
        let before = RuleDemo.tapPiglet.scene(at: 1.8)
        #expect(before.sprites.map(\.image) == ["piglet_normal"])
        #expect(before.finger?.isPressed == false)
        #expect(before.popup == nil)
        let after = RuleDemo.tapPiglet.scene(at: 2.0)
        #expect(after.sprites.map(\.image) == ["piglet_tapped"])
        #expect(after.finger?.isPressed == true)
        #expect(after.popup?.kind == .point)
    }

    /// おおかみは降りる → 着地 → 走って枠の外へ逃げる。指は出ない
    @Test
    func wolfLandsAndRunsAway() {
        let all = scenes(of: .avoidWolf)
        #expect(changes(all.map { $0.sprites.first?.image }) == ["wolf_normal", "wolf_sit", "wolf_run"])
        #expect(all.allSatisfy { $0.finger == nil })
        #expect(all.last?.sprites.first.map { $0.center.x > RuleDemo.size.width } == true)
    }

    /// 着ぐるみは着地するとお面がずれ、「見破り」が出る。指は出ない
    @Test
    func disguiseIsSpotted() {
        let all = scenes(of: .spotDisguise)
        #expect(changes(all.map { $0.sprites.first?.image }) == ["disguise_normal", "disguise_sit"])
        #expect(all.allSatisfy { $0.finger == nil })
        #expect(all.contains { $0.popup?.kind == .spotted })
    }

    /// レンガをタップすると残り秒数が 5 → 1 と減り、字幕は ① → ② → ③ と進む
    @Test
    func shieldCountsDown() {
        let all = scenes(of: .brickShield)
        #expect(changes(all.map(\.shieldSeconds)) == [nil, 5, 4, 3, 2, 1])
        #expect(changes(all.map(\.caption)) == [.tapBrick, .shielded, .wolfIsSafe])
    }

    /// おおかみをタップする（「セーフ」が出る）のは、レンガで守られている間
    @Test
    func wolfIsTappedWhileShielded() {
        let safe = scenes(of: .brickShield).filter { $0.popup?.kind == .safe }
        #expect(!safe.isEmpty)
        #expect(safe.allSatisfy { $0.shieldSeconds != nil && $0.caption == .wolfIsSafe })
    }

    /// りんごは、タップすると「りんご +1」が出て消える
    @Test
    func appleIsGrabbed() {
        #expect(RuleDemo.grabApple.scene(at: 1.0).sprites.map(\.image) == ["item_apple"])
        let after = RuleDemo.grabApple.scene(at: 1.8)
        #expect(after.sprites.isEmpty)
        #expect(after.popup?.kind == .apple)
    }

    /// コンボの数は 1 → 5 と増え、数の分だけこぶたが「＞＜」の顔になる。「コンボ」は 5 になってから出る
    @Test
    func comboCountsUp() {
        let all = scenes(of: .combo)
        #expect(changes(all.map(\.comboCount)) == [0, 1, 2, 3, 4, 5])
        for scene in all {
            #expect(scene.sprites.count == 5)
            #expect(scene.sprites.filter { $0.image == "piglet_tapped" }.count == scene.comboCount)
            #expect(scene.popup == nil || scene.comboCount == 5)
        }
    }

    /// 1 回分を 100 に分けた場面
    private func scenes(of demo: RuleDemo) -> [RuleDemoScene] {
        (0..<100).map { demo.scene(at: demo.duration * (Double($0) + 0.5) / 100) }
    }

    /// 続けて同じ値をまとめた、変わり方の順
    private func changes<Value: Equatable>(_ values: [Value]) -> [Value] {
        values.reduce(into: []) { result, value in
            if result.last != value { result.append(value) }
        }
    }
}
