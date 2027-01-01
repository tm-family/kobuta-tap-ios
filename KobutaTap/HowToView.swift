import SwiftUI

/// 遊び方（ルール／キャラクターの 2 つのタブ。開いたときはルール）。
/// タブのボタンでも、ページを指で横にすべらせても切り替わる。それぞれのタブの中は縦にスクロールする
struct HowToView: View {
    let onBack: () -> Void

    enum Tab: Hashable { case rules, characters }

    @State private var tab = Tab.rules

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 14) {
                ScreenHeader(title: String(localized: "遊び方"), onBack: onBack)
                    .padding(.horizontal, 16)
                HStack(spacing: 8) {
                    tabButton(String(localized: "ルール"), tab: .rules)
                    tabButton(String(localized: "キャラクター"), tab: .characters)
                }
                .padding(.horizontal, 16)
                TabView(selection: $tab) {
                    page { rules }.tag(Tab.rules)
                    page { characters }.tag(Tab.characters)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .padding(.top, 12)
            .frame(maxWidth: 420)
        }
    }

    /// タブ 1 つ分のページ（白いカードを縦にスクロールする）
    private func page(@ViewBuilder content: () -> some View) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: .rect(cornerRadius: 24))
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private func tabButton(_ title: String, tab target: Tab) -> some View {
        Button {
            SoundPlayer.shared.play(.button)
            withAnimation(.easeInOut(duration: 0.25)) { tab = target }
        } label: {
            Text(title)
                .font(.kRounded(14, .bold))
                .foregroundStyle(tab == target ? .white : .secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(tab == target ? Color.kGreen : .white, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(tab == target ? .isSelected : [])
    }

    // MARK: キャラクター

    /// 点数のバッジの色
    private struct Chip {
        let text: String
        let fill: Color
        let textColor: Color

        static func plus(_ text: String, golden: Bool = false) -> Chip {
            golden
                ? Chip(text: text, fill: Color(hex: 0xF9E29A), textColor: Color(hex: 0x8A5E12))
                : Chip(text: text, fill: Color(hex: 0xF9C3CF), textColor: Color(hex: 0xB8566F))
        }

        static var miss: Chip {
            Chip(text: String(localized: "ミス"), fill: Color(hex: 0xD9DEE8), textColor: Color(hex: 0x3D4A66))
        }
    }

    private var characters: some View {
        VStack(spacing: 0) {
            row("piglet_normal", L10n.name(.piglet), String(localized: "タップして集めよう"), chip: .plus("+1"))
            Divider()
            row("golden_normal", L10n.name(.golden), String(localized: "たまに出るごほうび"), chip: .plus("+10", golden: true))
            Divider()
            row("wolf_normal", L10n.name(.wolf), String(localized: "タップしちゃダメ！"), chip: .miss)
            Divider()
            row("disguise_normal", L10n.name(.disguise), String(localized: "よく見て見破ろう"), chip: .miss)
            Divider()
            row("item_brick", L10n.name(.brick), String(localized: "タップすると5秒間、おおかみをタップしてもミスにならない"), chip: nil)
            Divider()
            row("item_apple", L10n.name(.apple), L10n.introBody(.apple), chip: nil)
        }
    }

    private func row(_ image: String, _ name: String, _ desc: String, chip: Chip?) -> some View {
        HStack(spacing: 12) {
            Image(image).resizable().scaledToFit().frame(width: 52, height: 56)
            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.kRounded(15)).foregroundStyle(Color.ink)
                Text(desc).font(.kRounded(12, .medium)).foregroundStyle(.secondary)
            }
            Spacer()
            if let chip {
                Text(chip.text)
                    .font(.kRounded(13))
                    .foregroundStyle(chip.textColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(chip.fill, in: Capsule())
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: ルール

    /// 動く見本つきの 1 段（左に見本、右に見出しと短い説明）
    private struct Lesson: Identifiable {
        let demo: RuleDemo
        let title: String
        let text: String
        var id: RuleDemo { demo }
    }

    private var lessons: [Lesson] {
        [
            Lesson(demo: .tapPiglet,
                   title: String(localized: "こぶたをタップ"),
                   text: String(localized: "こぶた +1点、金のこぶた +10点。地面に着く前にタップしよう")),
            Lesson(demo: .avoidWolf,
                   title: String(localized: "おおかみはタップしない"),
                   text: String(localized: "タップするとミス。そのまま見送ればOK")),
            Lesson(demo: .spotDisguise,
                   title: String(localized: "着ぐるみを見破る"),
                   text: String(localized: "夕方から、こぶたのふりをしたおおかみが出てくる。タップせずに見送ると +2点")),
            Lesson(demo: .brickShield,
                   title: String(localized: "レンガで守る"),
                   text: L10n.introBody(.brick)),
            Lesson(demo: .grabApple,
                   title: String(localized: "りんごを取る"),
                   text: String(localized: "りんごが1つ増える（ちゃれんじは9つまで、ほかは5つまで）。のんびりは +3点")),
            Lesson(demo: .combo,
                   title: String(localized: "コンボ"),
                   text: String(localized: "こぶたを5匹続けてタップすると +1点。ミスや見逃しで数え直し"))
        ]
    }

    private var rules: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("上から降りてくるこぶたを、地面に着く前にタップしよう。")
                .font(.kRounded(14, .bold))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(lessons) { lesson($0) }
            Divider()
            heading(String(localized: "モードのちがい"))
            section(String(localized: "かんたん・ふつう・むずかしい"), color: Color(hex: 0xFBD9B5), text: Color(hex: 0x9A5A1E), lines: [
                String(localized: "60秒でたくさん集めよう"),
                String(localized: "こぶたを見逃す・おおかみをタップ → りんご −1"),
                String(localized: "りんごがなくなったら終了（1回だけ続けられる）")
            ])
            section(String(localized: "ちゃれんじ"), color: Color(hex: 0xF9C3CF), text: Color(hex: 0xB8566F), lines: [
                String(localized: "時間制限なし。どんどん速くなる"),
                String(localized: "落ちてくるりんごで、りんごは9つまで増える"),
                String(localized: "りんごがなくなったら終了。ランキングで競おう")
            ])
            section(String(localized: "のんびり"), color: Color(hex: 0xBFE3B4), text: Color(hex: 0x3E7A33), lines: [
                String(localized: "時間制限なし"),
                String(localized: "おおかみをタップ → −1点"),
                String(localized: "りんご → +3点")
            ])
            Divider()
            leaderboardGuide
        }
    }

    private func lesson(_ lesson: Lesson) -> some View {
        HStack(alignment: .center, spacing: 12) {
            RuleDemoView(demo: lesson.demo)
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title).font(.kRounded(15)).foregroundStyle(Color.ink)
                Text(lesson.text).font(.kRounded(12, .medium)).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private func heading(_ title: String) -> some View {
        Text(title)
            .font(.kRounded(15))
            .foregroundStyle(Color.ink)
            .accessibilityAddTraits(.isHeader)
    }

    /// ランキングの案内（文だけで、ボタンは置かない。入口は、ちゃれんじの結果画面の「ランキング」ボタン）。
    /// 文の中に、結果画面のボタンと同じトロフィーのマークを入れる。読み上げでは、マークを「ランキング」と読む
    private var leaderboardGuide: some View {
        VStack(alignment: .leading, spacing: 8) {
            heading(String(localized: "ランキング（Game Center）"))
            Text("ちゃれんじの点数を、Game Center のランキングに載せられます。希望する場合は、ちゃれんじモードで遊んだ後に、\(Image(systemName: "trophy.fill"))ボタンを押してサインインしてください。")
                .font(.kRounded(13, .medium))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text("ちゃれんじの点数を、Game Center のランキングに載せられます。希望する場合は、ちゃれんじモードで遊んだ後に、ランキングボタンを押してサインインしてください。"))
                .accessibilityIdentifier("howto_leaderboard_guide")
        }
    }

    private func section(_ title: String, color: Color, text: Color, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.kRounded(13))
                .foregroundStyle(text)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(color, in: Capsule())
            ForEach(lines, id: \.self) { line in
                Text(line).font(.kRounded(13, .medium)).foregroundStyle(Color.ink)
            }
        }
    }
}
