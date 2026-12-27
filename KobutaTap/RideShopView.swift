import StoreKit
import SwiftUI

/// 着せ替えの画面（タイトルの「着せ替え」から開く）。
/// 上の大きな見本に、一覧で選んだ降り方が揺れて出る。購入前でも、鍵のついた降り方をタップすれば動きを見られる。
/// 購入前は葉っぱの傘（無料）だけ使え、一覧の下に課金「広告なし＋降り方 5 種」の内容・購入・復元を置く。
/// 購入後は一覧で選び、「決定」で覚えてタイトルへ戻る（次のプレイから使う）。「戻る」では覚えない
struct RideShopView: View {
    let onBack: () -> Void

    @Environment(\.purchase) private var purchase
    /// 一覧で選んでいる降り方（見本に出す。「決定」を押すまで覚えない）
    @State private var pending = RideStyle.current(purchased: Store.shared.isPurchased)
    @State private var isBusy = false
    @State private var notice: Notice?

    private var store: Store { .shared }

    /// 購入・復元のあとに出すダイアログ
    struct Notice: Equatable {
        let title: String
        let message: String
    }

    /// 選んでいる降り方が、まだ使えないものか（見本だけ見ている）
    private var pendingLocked: Bool { !pending.isFree && !store.isPurchased }

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 8) {
                HStack {
                    BackButton(action: onBack)
                    Spacer()
                }
                ScrollView {
                    VStack(spacing: 14) {
                        VStack(spacing: 4) {
                            OutlinedText(text: String(localized: "着せ替え"), size: 26, color: .ink)
                            Text("降りてくるときの姿を選べます")
                                .font(.kRounded(13, .medium))
                                .foregroundStyle(Color.ink.opacity(0.75))
                        }
                        if store.isPurchased {
                            purchasedBadge
                        }
                        bigPreview
                        rideGrid
                        if store.isPurchased {
                            PillButton(title: String(localized: "決定"), fill: .kGreen, textColor: .white) {
                                RideStyle.select(pending)
                                onBack()
                            }
                            .accessibilityIdentifier("rides_done")
                        } else {
                            premiumCard
                        }
                    }
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .frame(maxWidth: 420)
        }
        .task { await store.loadProduct() }
        .noticeAlert($notice)
    }

    /// 選んでいる降り方の大きな見本
    private var bigPreview: some View {
        VStack(spacing: 4) {
            RidePreview(ride: pending, width: 130, sways: true)
                // 切り替えたら、揺れを最初からやり直す
                .id(pending)
            Text(pending.title).font(.kRounded(16, .bold)).foregroundStyle(Color.ink)
            if pendingLocked {
                Text("購入すると使えます")
                    .font(.kRounded(13, .bold))
                    .foregroundStyle(Color.kPink)
                    .accessibilityIdentifier("rides_locked_note")
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: 課金の内容と購入

    private var premiumCard: some View {
        VStack(spacing: 10) {
            Text("広告なし＋降り方5種").font(.kRounded(20)).foregroundStyle(Color.kPink)
            Text("1回の購入で、5種すべてが使えて、広告もなくなります。点数や難しさは変わりません。")
                .font(.kRounded(13, .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            PillButton(title: purchaseTitle, fill: .kGreen, textColor: .white) {
                Task { await buy() }
            }
            .disabled(isBusy)
            .accessibilityIdentifier("rides_purchase")
            Button {
                SoundPlayer.shared.play(.button)
                Task { await restore() }
            } label: {
                Text("購入を復元").font(.kRounded(14, .bold)).foregroundStyle(.secondary).padding(6)
            }
            .buttonStyle(.plain)
            .disabled(isBusy)
            .accessibilityIdentifier("rides_restore")
        }
        .padding(20)
        .background(.white, in: .rect(cornerRadius: 24))
    }

    /// 購入済みの印
    private var purchasedBadge: some View {
        Text("購入済み：広告なし・降り方5種")
            .font(.kRounded(14, .bold))
            .foregroundStyle(Color.kGreen)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.white.opacity(0.9), in: Capsule())
            .accessibilityIdentifier("rides_purchased")
    }

    /// 値段は App Store から届いた displayPrice をそのまま出す（金額や通貨をアプリに書かない）
    private var purchaseTitle: String {
        if isBusy { return String(localized: "お待ちください…") }
        guard let product = store.product else { return String(localized: "購入する") }
        return String(localized: "\(product.displayPrice) で購入")
    }

    private func buy() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        if store.product == nil { await store.loadProduct() }
        guard let product = store.product else {
            notice = Notice(
                title: String(localized: "購入できませんでした"),
                message: String(localized: "ネットワークを見直してみてね")
            )
            return
        }
        do {
            switch await store.handle(try await purchase(product)) {
            case .purchased:
                notice = Notice(
                    title: String(localized: "ありがとうございます！"),
                    message: String(localized: "広告なしで遊べるようになり、降り方を選べるようになりました")
                )
            case .pending:
                notice = Notice(
                    title: String(localized: "承認を待っています"),
                    message: String(localized: "承認されると、使えるようになります")
                )
            case .failed(let reason):
                notice = Notice(title: String(localized: "購入できませんでした"), message: reason)
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: String(localized: "購入できませんでした"), message: error.localizedDescription)
        }
    }

    private func restore() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        if let notice = Self.notice(for: await store.restore()) {
            self.notice = notice
        }
    }

    /// 購入を復元した結果のダイアログ（設定画面でも使う）。やめたときは出さない
    static func notice(for outcome: Store.RestoreOutcome) -> Notice? {
        switch outcome {
        case .restored:
            Notice(title: String(localized: "購入を復元しました"), message: String(localized: "広告なしで遊べ、降り方を選べます"))
        case .notFound:
            Notice(
                title: String(localized: "復元できる購入がありません"),
                message: String(localized: "購入したときと同じ Apple アカウントでサインインしているか確かめてね")
            )
        case .failed(let reason):
            Notice(title: String(localized: "復元できませんでした"), message: reason)
        case .cancelled:
            nil
        }
    }

    // MARK: 降り方の一覧

    private var rideGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
            ForEach(RideStyle.allCases) { ride in
                rideCell(ride)
            }
        }
    }

    private func rideCell(_ ride: RideStyle) -> some View {
        let locked = !ride.isFree && !store.isPurchased
        let selected = ride == pending
        // 使えるものは緑の枠、見本だけ見ている鍵つきはピンクの枠
        let border: Color = selected ? (locked ? .kPink : .kGreen) : .clear
        return Button {
            SoundPlayer.shared.play(.button)
            // 購入前でも見本は切り替える。覚えるのは「決定」を押したとき
            pending = ride
        } label: {
            VStack(spacing: 6) {
                RidePreview(ride: ride, width: 78)
                    // 薄くしすぎると白い綿毛やシャボン玉が見えなくなる
                    .opacity(locked ? 0.7 : 1)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .topTrailing) {
                        if locked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color.ink)
                                .padding(6)
                                .background(.white, in: Circle())
                                .accessibilityHidden(true)
                        }
                    }
                    .overlay(alignment: .topLeading) {
                        if ride.isFree {
                            Text("無料")
                                .font(.kRounded(11, .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color(hex: 0x4F9A43), in: Capsule())
                        }
                    }
                Text(ride.title)
                    .font(.kRounded(12, .bold))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            // 白い綿毛やシャボン玉が見えるよう、カードは空色。後ろの空と色が近い高さでも溶けないよう、白い細いふちを付ける
            .background(Color(hex: 0x8ACAF0), in: .rect(cornerRadius: 18))
            .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(.white.opacity(0.9), lineWidth: 2) }
            .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(border, lineWidth: 3) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(ride.title))
        .accessibilityIdentifier("ride_\(ride.rawValue)")
        .accessibilityValue(Text(Self.cellValue(selected: selected, locked: locked, free: ride.isFree)))
    }

    /// 読み上げで伝える一覧のカードの状態
    private static func cellValue(selected: Bool, locked: Bool, free: Bool) -> String {
        var parts: [String] = []
        if selected { parts.append(String(localized: "選択中")) }
        if locked { parts.append(String(localized: "購入すると使えます")) }
        if free { parts.append(String(localized: "無料")) }
        return parts.joined(separator: "、")
    }
}

extension View {
    /// 購入・復元の結果のダイアログ（OK で閉じる）
    func noticeAlert(_ notice: Binding<RideShopView.Notice?>) -> some View {
        alert(
            notice.wrappedValue?.title ?? "",
            isPresented: Binding(get: { notice.wrappedValue != nil }, set: { if !$0 { notice.wrappedValue = nil } }),
            presenting: notice.wrappedValue
        ) { _ in
            Button("OK") {}
        } message: { notice in
            Text(notice.message)
        }
    }
}
