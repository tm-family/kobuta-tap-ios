//
//  AppSettingsTests.swift
//  KobutaTapTests
//
//  設定の初期値（音はオフ、振動はオン）を確かめる。
//

import Foundation
@testable import KobutaTap
import Testing

struct AppSettingsTests {
    private func makeDefaults() throws -> UserDefaults {
        let name = "AppSettingsTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// 一度も切り替えていなければ、音はオフ、振動はオン
    @Test
    func soundIsOffAndHapticsAreOnByDefault() throws {
        let defaults = try makeDefaults()
        AppSettings.registerDefaults(in: defaults)
        #expect(!defaults.bool(forKey: AppSettings.soundKey))
        #expect(defaults.bool(forKey: AppSettings.hapticsKey))
    }

    /// 前から音をオンにしていた人は、オンのまま
    @Test
    func storedSoundSettingIsKept() throws {
        let defaults = try makeDefaults()
        defaults.set(true, forKey: AppSettings.soundKey)
        AppSettings.registerDefaults(in: defaults)
        #expect(defaults.bool(forKey: AppSettings.soundKey))
    }
}
