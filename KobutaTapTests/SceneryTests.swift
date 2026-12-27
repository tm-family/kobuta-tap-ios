@testable import KobutaTap
import Testing
import UIKit

/// 季節の飾り（地面の上の絵）の暗くし方
@MainActor
struct SceneryTests {
    /// どの季節にも、飾りの絵がある
    @Test
    func everySeasonHasDecoration() {
        for season in Season.allCases {
            #expect(UIImage(named: "deco_\(season.rawValue)") != nil, "deco_\(season.rawValue) がありません")
        }
    }

    /// 昼は、どの季節も色を寄せない
    @Test
    func dayIsNotTinted() {
        for season in Season.allCases {
            #expect(BackgroundNode.decorationTint(season: season, phase: .day).factor == 0)
        }
    }

    /// 冬のほかは、夕方と夜に黒へ寄せる
    @Test
    func otherSeasonsDarkenTowardBlack() {
        for season in Season.allCases where season != .winter {
            let evening = BackgroundNode.decorationTint(season: season, phase: .evening)
            let night = BackgroundNode.decorationTint(season: season, phase: .night)
            #expect(evening.color == .black)
            #expect(evening.factor == 0.12)
            #expect(night.color == .black)
            #expect(night.factor == 0.35)
        }
    }

    /// 冬は雪が灰色にくすまないよう、夕方は夕焼けの色、夜は紺色に寄せる
    @Test
    func winterTintsSnowWithSkyColors() {
        let evening = BackgroundNode.decorationTint(season: .winter, phase: .evening)
        let night = BackgroundNode.decorationTint(season: .winter, phase: .night)
        #expect(evening.color == UIColor(hex: 0xE8907A))
        #expect(evening.factor == 0.18)
        #expect(night.color == UIColor(hex: 0x2E3F75))
        #expect(night.factor == 0.45)
    }
}
