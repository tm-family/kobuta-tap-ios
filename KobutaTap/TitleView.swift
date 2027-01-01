import SwiftUI

struct TitleView: View {
    let onStart: () -> Void
    let onHowTo: () -> Void
    let onSettings: () -> Void
    let onRides: () -> Void

    /// 選んでいる降り方（購入していなければ葉っぱの傘）。着せ替えの画面で選んで戻ると、選び直したもので描き直す
    @AppStorage(RideStyle.selectedKey) private var selectedRide = RideStyle.leaf.rawValue
    /// 音がオンか（オフのときだけ、左上にお知らせを出す）
    @AppStorage(AppSettings.soundKey) private var soundOn = false

    private var ride: RideStyle {
        Store.shared.isPurchased ? RideStyle(rawValue: selectedRide) ?? .leaf : .leaf
    }

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 20) {
                Spacer()
                LogoView(size: 46)
                RidePreview(ride: ride, width: 170, sways: true)
                    .id(ride)
                Spacer()
                PillButton(title: String(localized: "スタート"), action: onStart)
                HStack(spacing: 12) {
                    subButton("遊び方", icon: "questionmark.circle", tint: .ink, action: onHowTo)
                    // 着せ替えの画面（課金「広告なし＋着せ替え 5 種」の購入・復元と、降り方を選ぶ）
                    subButton("着せ替え", icon: "balloon.fill", tint: .kPink, action: onRides)
                }
                Spacer().frame(height: 60)
            }
            .padding(.horizontal, 44)
            .frame(maxWidth: 420)

            // ランキングの入口は、ちゃれんじの結果画面だけ（遊び方のルールでそう案内する）。右上は設定だけ
            VStack {
                HStack(alignment: .top, spacing: 12) {
                    if !soundOn {
                        soundOffNotice
                    }
                    Spacer(minLength: 0)
                    IconButton(systemName: "gearshape.fill", label: String(localized: "設定"), action: onSettings)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

private extension TitleView {
    /// 音がオフのときのお知らせ（表示だけで、押せない）。幅が足りなければ 2 行にして、設定のボタンに重ねない
    var soundOffNotice: some View {
        HStack(spacing: 6) {
            Image(systemName: "speaker.slash.fill")
                .font(.system(size: 13, weight: .bold))
                .accessibilityHidden(true)
            Text("音はオフです。設定で変えられます")
                .font(.kRounded(12, .bold))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color.ink)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(minHeight: 44)
        .background(.white.opacity(0.8), in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("title_sound_off")
    }

    /// 「スタート」の下に並べる、小さな絵つきのボタン（遊び方は？、着せ替えは風船）
    func subButton(_ title: LocalizedStringKey, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button {
            SoundPlayer.shared.play(.button)
            action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(tint)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.kRounded(16, .bold))
                    .foregroundStyle(Color.ink)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(.white.opacity(0.75), in: Capsule())
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ModeSelectView: View {
    let onSelect: (GameMode) -> Void
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Backdrop(showsClouds: false)
            VStack(spacing: 12) {
                ScreenHeader(title: String(localized: "モードを選ぶ"), onBack: onBack)
                    // 戻るボタンの位置を、ほかの画面（左右 16pt）とそろえる
                    .padding(.horizontal, -8)
                ScrollView {
                    VStack(spacing: 10) {
                        card(.relaxed, color: Color(hex: 0x4F9A43), note: String(localized: "ゆっくり集めよう"), image: "piglet_normal")
                        card(.easy, color: Color(hex: 0x3D9BD3), note: String(localized: "はじめての人に"), image: "piglet_tapped")
                        card(.normal, color: Color(hex: 0xE0892F), note: String(localized: "おおかみに注意！"), image: "golden_normal")
                        card(.hard, color: Color(hex: 0xD9533F), note: String(localized: "速くて、おおかみが多い"), image: "wolf_normal")
                        card(.challenge, color: .kPink, note: String(localized: "どんどん速くなる"), image: "disguise_hard")
                    }
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .frame(maxWidth: 420)
        }
    }

    private func card(_ mode: GameMode, color: Color, note: String, image: String) -> some View {
        let best = UserDefaults.standard.integer(forKey: "best_\(mode.rawValue)")
        return Button {
            SoundPlayer.shared.play(.button)
            onSelect(mode)
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(mode.title).font(.kRounded(22)).foregroundStyle(color)
                    Text(mode.subtitle).font(.kRounded(12, .medium)).foregroundStyle(.secondary)
                    Text(note).font(.kRounded(12, .medium)).foregroundStyle(.secondary)
                    if best > 0 {
                        Text("自己ベスト \(best)点").font(.kRounded(12, .bold)).foregroundStyle(Color.ink)
                    }
                }
                Spacer()
                Image(image).resizable().scaledToFit().frame(width: 56)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 92)
            .background(.white, in: .rect(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("mode_\(mode.rawValue)")
    }
}
