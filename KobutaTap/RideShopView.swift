import StoreKit
import SwiftUI

/// 降り方の画面（タイトルの「降り方」から開く）。
/// 購入前は、課金「広告なし＋降り方 5 種」の内容・購入・復元と、鍵のついた降り方の見本（葉っぱの傘だけ選べる）。
/// 購入後は 6 種から選べ、選んだものは次のプレイから使う
struct RideShopView: View {
    let onBack: () -> Void

    @Environment(\.purchase) private var purchase
    @AppStorage(RideStyle.selectedKey) private var selectedRaw = RideStyle.leaf.rawValue
    @State private var isBusy = false
    @State private var notice: Notice?

    private var store: Store { .shared }

    /// 購入・復元のあとに出すダイアログ
    struct Notice: Equatable {
        let title: String
        let message: String
    }

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 14) {
                ZStack {
                    Text("降り方").font(.kRounded(18)).foregroundStyle(Color.ink)
                    HStack {
                        BackButton(action: onBack)
                        Spacer()
                    }
                }
                ScrollView {
                    VStack(spacing: 14) {
                        if store.isPurchased {
                            purchasedBadge
                        } else {
                            premiumCard
                        }
                        rideGrid
                    }
                    .padding(.bottom, 24)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .frame(maxWidth: 420)
        }
        .task { await store.loadProduct() }
        .noticeAlert($notice)
    }

    // MARK: 課金の内容と購入

    private var premiumCard: some View {
        VStack(spacing: 12) {
            Text("広告なし＋降り方5種").font(.kRounded(18)).foregroundStyle(Color.ink)
            VStack(alignment: .leading, spacing: 6) {
                benefit("広告を見ずに続けられ、りんごも取れます")
                benefit("降り方を5種から選べます")
                benefit("点数や難しさは変わりません")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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

    private func benefit(_ text: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.kGreen)
            Text(text).font(.kRounded(14, .medium)).foregroundStyle(Color.ink)
        }
    }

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

    /// いま使う降り方（購入していなければ葉っぱの傘）。@AppStorage を読み、選び直したらすぐ描き直す
    private var current: RideStyle {
        store.isPurchased ? RideStyle(rawValue: selectedRaw) ?? .leaf : .leaf
    }

    private var rideGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
            ForEach(RideStyle.allCases) { ride in
                rideCell(ride)
            }
        }
        .padding(14)
        .background(.white.opacity(0.9), in: .rect(cornerRadius: 24))
    }

    private func rideCell(_ ride: RideStyle) -> some View {
        let locked = !ride.isFree && !store.isPurchased
        let selected = ride == current
        return Button {
            guard !locked else { return }
            SoundPlayer.shared.play(.button)
            selectedRaw = ride.rawValue
        } label: {
            VStack(spacing: 4) {
                RidePreview(ride: ride, width: 72)
                    .opacity(locked ? 0.45 : 1)
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity)
                    // 白い綿毛やシャボン玉が見えるよう、空の色を敷く
                    .background(Color(hex: 0xCFEAF9), in: .rect(cornerRadius: 12))
                    .overlay(alignment: .bottomTrailing) {
                        if locked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(6)
                                .background(Color(hex: 0x9A8F86), in: Circle())
                        }
                    }
                Text(ride.title)
                    .font(.kRounded(13, .bold))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(selected ? Color.kGreen.opacity(0.18) : Color.clear, in: .rect(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16).strokeBorder(selected ? Color.kGreen : .clear, lineWidth: 3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(ride.title))
        .accessibilityIdentifier("ride_\(ride.rawValue)")
        .accessibilityValue(Text(selected ? String(localized: "選択中") : (locked ? String(localized: "購入すると使えます") : "")))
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
