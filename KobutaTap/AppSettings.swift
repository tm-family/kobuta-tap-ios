import Foundation

/// 設定画面で切り替える値（端末にだけ保存する）
enum AppSettings {
    /// 音（BGM と効果音）
    static let soundKey = "settings_sound"
    /// 振動
    static let hapticsKey = "settings_haptics"

    /// 保存した値が無いときの値。音はオフ（静かな場所で開いて、いきなり鳴らないように）、振動はオン。
    /// 設定を一度でも切り替えた人は、保存した値のまま
    static let defaults: [String: Bool] = [soundKey: false, hapticsKey: true]

    /// 起動時に呼ぶ
    static func registerDefaults(in store: UserDefaults = .standard) {
        store.register(defaults: defaults)
    }

    static var isSoundOn: Bool { UserDefaults.standard.bool(forKey: soundKey) }
    static var isHapticsOn: Bool { UserDefaults.standard.bool(forKey: hapticsKey) }
}
