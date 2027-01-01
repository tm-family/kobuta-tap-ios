# KobutaTap

こぶたタップ（英語名 Kobuta Tap）は、画面の上から葉っぱの傘で降りてくるこぶたをタップして集める、iPhone・iPad 向けのカジュアルゲームです。
モードは 5 つの難易度です。画面は SwiftUI、ゲーム部分は SpriteKit で作り、`SpriteView` で埋め込んでいます。

| モード | 時間 | りんご（ライフ） | りんごが尽きたら | ランキング |
| --- | --- | --- | --- | --- |
| のんびり | 制限なし | なし（りんごは +3 点） | ― | なし |
| かんたん・ふつう・むずかしい | 60 秒 | 3 つから最大 5 つ | 広告を見て 1 回だけ続けられる | なし |
| ちゃれんじ | 制限なし（だんだん速くなる） | 3 つから最大 9 つ。広告を外す購入をしていない人は、取れた数で 1・4・7・10…個目のりんごを広告を見て取る（見送ったりんごは数えない） | 終わり | Game Center |

広告から戻るときは、一時停止して 3・2・1 とカウントダウンしてから再開します。
プレイ中に App Switcher・コントロールセンター・電話などでアプリが裏に回ったら、すぐに止めて盤面を「ひと休み中」の画面で隠します。「続ける」を押すと、盤面を隠したまま 3・2・1 と数え、0 で盤面を出して再開します（止めているあいだに盤面を見て考える、という使い方ができないように）。

ランキング（Game Center）は、ちゃれんじの結果画面から開きます（遊び方のルールでそう案内します。タイトルには入口を置きません）。Game Center へのサインインは起動時には求めず、初めてランキングを開いたときに求めます。一度開いたことがあれば、次の起動からは裏でサインインを済ませ、ちゃれんじの点数を送ります。サインインできていないときは、ランキングを押すたびにサインインを試し直し、それでもだめなら理由に合わせて案内します（サインインの画面を閉じた・端末でサインインしていない →「設定」アプリでのサインイン、通信など → GameKit のエラーの説明）。リーダーボードは `AppStore/game_center.json` で App Store Connect に作ります（下の「Game Center のリーダーボード」）。

リポジトリは template-app-ios から作成しました。「テンプレートの使い方」以降は、テンプレート由来の手順（署名・CI・App Store の掲載情報）の説明です。

## ゲームのソース

| ファイル | 役割 |
| --- | --- |
| `GameScene.swift` | 出現、揺れ、タップ判定、点数、着地の判定、ひと休み、りんごと終了 |
| `GameScene+Landing.swift` / `GameScene+Popup.swift` | 着地したときの動き、点数やセリフの文字の演出 |
| `GameState.swift` | スコア、りんご、コンボ、レンガ、内訳、自己ベスト（SpriteKit と SwiftUI で共有する `@Observable`） |
| `GameMode.swift` | モード、難易度ごとの速さ（`Difficulty`）、時間帯、調整用の数値（`Tuning`） |
| `ItemKind.swift` | キャラクターの種類、画像名、大きさ、出現の重み |
| `RideStyle.swift` / `GameScene+Ride.swift` | 降り方（葉っぱの傘は無料、ほかの 5 種は課金）と選んだ降り方、乗り物の部品の付け外しと動き |
| `Store.swift` / `RideShopView.swift` | 課金「広告なし＋着せ替え 5 種」（StoreKit 2）、着せ替えの画面（購入・復元・降り方を選ぶ） |
| `Scenery.swift` | 時間帯と季節の判定、重ねて描く背景、60 秒のモードとちゃれんじの太陽と月の動き（`SkyBodies`） |
| `GameView.swift` | プレイ画面の上部の表示、初登場のお知らせ、ひと休みの画面、続ける画面、結果 |
| `TitleView.swift` / `HowToView.swift` / `Backdrop.swift` | タイトル、モード選択、遊び方、共通部品（ロゴ、ボタン） |
| `L10n.swift` / `Monetization.swift` | 画面に出す文字、課金と広告の窓口（課金はまだ仮の値） |
| `Ads.swift` / `UIApplication+Top.swift` | AdMob のリワード広告、広告の同意（UMP）、トラッキングの許可（ATT）、いちばん手前の画面 |
| `Fonts.swift` | フォント（M PLUS Rounded 1c）の登録と、太さごとのフォント名 |
| `Sound.swift` / `Haptics.swift` | 効果音・BGM・ジングルの再生、振動 |
| `SettingsView.swift` / `AppSettings.swift` / `Credits.swift` | 設定（音と振動のオン・オフ。初めて開いたときは音がオフ、振動がオン）、ライセンス、素材のクレジット |
| `GameCenter.swift` | Game Center のサインインとランキング（ちゃれんじの自己ベスト） |

- 対応する言語は日本語と英語です。開発言語（既定の言語）は英語なので、それ以外の言語の端末では英語で表示します
- 画面の文字は日本語をキーにして `String(localized:)` か `L10n` で書き、`Localizable.xcstrings` に英語と日本語の両方の値を入れます。文字列カタログの基準の言語は英語なので、キーが日本語でも日本語の値は自動では入りません（日本語の値が 1 つも無いと、日本語の端末でも英語で表示されます）。アプリ名は `InfoPlist.xcstrings` です
- 文字は `Font.kRounded`（SwiftUI）と `AppFont.uiFont`（SpriteKit）を使い、M PLUS Rounded 1c にそろえます。フォントのライセンス（SIL Open Font License 1.1）の `OFL.txt` も同梱しています
- 画像は `KobutaAssets.xcassets` の SVG で、名前は「種類_状態」（例: `piglet_tapped`）です。キャラクターは 200×220 の枠で描いています
- 降り方は、葉っぱの傘（無料）と、羽ばたく鳥・パラシュート・風船・たんぽぽの綿毛・シャボン玉（課金）の 6 種です。変わるのは見た目だけで、当たり判定（キャラクターの枠だけ。乗り物の部品は入れません）・落ちる速さ・点数・体の揺れは、どれも葉っぱの傘と同じです
- 葉っぱの傘のほかの降り方では、キャラクターは傘を持たない絵（つかまる `_hang`、シャボン玉は `_float`、逃げるときは `_run_free`）を使い、乗り物の部品（`Rides` の `ride_*`）を重ねます。部品はキャラクターと同じ 200×220 の枠に、重なる位置で描いています。着地・タップのときは部品をキャラクターから外し、降り方ごとの去り方で消します
- こぶた・金のこぶた・おおかみ・着ぐるみのおおかみは、全員同じ乗り物で降ります（乗り物の違いで見分けられないようにするため）。選んだ降り方を使えるのは購入したあとだけで、購入していなければ葉っぱの傘です。降り方はプレイを始めたときに決め、選び直しても次のプレイから変わります
- 調整用の数値はコードに直接書かず、`Tuning` と `ItemKind` の出現の重みにまとめます
- 遊ぶ範囲は iPhone の比率（288:624）に固定し、iPad では中央に置いて左右を背景で埋めます

### 効果音・BGM・振動

- 音のファイルは `KobutaTap/Sounds/` に置き、名前は `Sound.swift` の `SoundEffect`（`se_*`）・`BGM`（`bgm_*`）・`Jingle`（`jingle_*`）の値と同じにします。拡張子は `m4a` / `caf` / `wav` / `mp3` のどれでも読みます。足りないファイルは Unit テスト（`SoundTests`）で落ちます
- 効果音は鳴り始めの遅れが出ないよう、非圧縮の CAF（モノラル 16bit）にしています。素材の鳴り始めの無音を削り、ピークを -1dBFS にそろえてから変換し、聞こえる大きさの違いは `volume` でそろえます
- ループの継ぎ目が目立つプレイ中の BGM は CAF（IMA4）、それ以外の BGM とジングルは AAC（m4a）です
- 音は消音モードでは鳴らさず、ほかのアプリの音楽とも混ぜます（`AVAudioSession` の `.ambient`）。ほかのアプリが音楽を流しているあいだは BGM を流しません
- 振動させるのは、おおかみに触れたとき・りんごを失ったとき・レンガを取ったときだけです（`Haptics.swift`）
- 音の素材は、public リポジトリにそのまま置けて商用にも使える **CC0 か CC BY のものだけ**にします（NC・ND・SA や、素材の再配布を禁じるサイトの規約のものは使いません）。素材を足したり替えたりしたら、`Credits.swift` のクレジットも直します。CC BY の素材は、作者が指定する書式のクレジットが必須です

### 課金（StoreKit）

- 課金は「広告なし＋着せ替え 5 種」（`jp.shilokuma.TinyPigTap.premium`、100 円の買い切り）の 1 つだけです。購入すると、広告を見ずに続ける・りんごを取れ、降り方を 5 種から選べます。App Store Connect への登録は下の「アプリ内課金」
- タイトルの「着せ替え」から着せ替えの画面を開きます。一覧で選んだ降り方が上の大きな見本で動き、購入前でも鍵つきの降り方の動きを見られます。購入前は一覧の下に課金の内容・購入・「購入を復元」、使えるものは、押したらその場で覚えて「〇〇を選びました」と 1 行のお知らせを出します（決定ボタンはありません。鍵つきは見本を見せるだけで、覚えません）。設定画面にも「購入を復元」があります。遊んでいる最中には購入の案内を出しません
- 購入済みかは、購入の権利（`Transaction.currentEntitlements`）で決めます。起動直後や通信できないときのために前回の結果も覚えておき、`Transaction.updates` でほかの端末での購入・返金・保護者の承認を受け取ります
- Debug ビルドでは、起動引数 `-debug_premium YES` で購入済みの見た目を確かめられます（Release では効きません）
- `KobutaTapTests/Products.storekit` は StoreKit の設定ファイルです。Xcode で購入を試すときは、スキームの Run → Options → StoreKit Configuration に指定します（共有のスキームには入れていません）
- 単体テストでは商品が読めることまでを確かめます。購入・返金は、コマンドラインのテスト実行では StoreKit のテスト環境が設定を書き込めず（`SKInternalErrorDomain` 3）購入の確認待ちで止まるため、TestFlight（Sandbox）で確かめます

### 広告（AdMob）

- 起動したら、広告の同意（UMP）→ トラッキングの許可（ATT）→ リワード広告の読み込み、の順に進めます（`Ads.setUp()`）。同意の画面は EEA・英国など、AdMob の「プライバシーとメッセージ」で設定した地域の人にだけ出ます。EEA・英国などでは、設定画面に「広告のプライバシー設定」を出し、同意をあとから変えられるようにします
- トラッキングの許可の説明は `Info.plist`（英語）と `InfoPlist.xcstrings`（日本語）の `NSUserTrackingUsageDescription` です
- 本番の広告は App Store から入れたアプリだけで出します。Debug ビルドと TestFlight（`AppTransaction` の環境が `production` 以外）は Google のテスト用のユニットを使い、本番の広告をタップしないようにします
- 広告を最後まで見たら、続ける・りんごを取る。途中で閉じたら、続ける画面に戻る・りんごは取らない。広告を見ずに続けたり、りんごを取ったりはできません（`RewardedAdResult.grantsReward`）
- 広告が読み込めていないときは、ボタンを押したときにその場で読み込みます（最長 8 秒）。それでも出せなければ、理由に合わせたダイアログを出して元の画面に戻ります（通信できない →「ネットワークを見直してみてね」、在庫が無いなど →「いまは広告を用意できなかったよ。少し待ってから、もう一度ためしてね」。`AdUnavailableReason`）
- 広告のあいだは BGM を止め、閉じたら音の扱い（`AVAudioSession`）を元に戻してから流します
- UI テストと撮影モードは、ダイアログで画面がふさがらないよう、`-disable-ads` で広告を止めて起動します（Unit テストも止まります）
- Debug ビルドで同意の画面を確かめるときは、起動引数に `-ump_debug_geography 1` を足すと EEA として扱います（`3` は規制のある米国の州、`4` は規制のない地域）
- AdMob の ID は `Info.plist` の `GADApplicationIdentifier`（アプリ ID）と `Ads.UnitID`（ユニット ID）です。`SKAdNetworkItems` は [Google の一覧](https://developers.google.com/admob/ios/3p-skadnetworks)を写したもので、一覧が変わったら写し直します

## Environment

- Xcode 26.6
- iOS 17.0 以上
- Swift 6（Swift 6 言語モード / Strict Concurrency）
- SwiftUI / Swift Testing / XCTest（UI テスト）
- SwiftLint 0.65.1（Build Tool Plugin。バイナリだけを配布する [SwiftLintPlugins](https://github.com/SimplyDanny/SwiftLintPlugins) 経由）

## Status

<div style="margin:0px;padding:0px;">
  <table width="98%" style="border-collapse: collapse;border:2px double #000080;text-align:center;margin:auto;">
    <tbody>
      <tr>
        <td style="border:2px double #000080;">branch \ workflow</td>
        <td style="border:2px double #000080;">Build</td>
        <td style="border:2px double #000080;">Archive</td>
        <td style="border:2px double #000080;">Upload</td>
      </tr>
      <tr>
        <td style="border:2px double #000080;text-align:left;">main</td>
        <td style="border:2px double #000080;text-align:center;">
          <a href="https://github.com/tm-family/kobuta-tap-ios/actions/workflows/build.yml?query=branch%3Amain">
            <img src="https://github.com/tm-family/kobuta-tap-ios/actions/workflows/build.yml/badge.svg?branch=main" alt="Build">
          </a>
        </td>
        <td style="border:2px double #000080;text-align:center;">
        </td>
        <td style="border:2px double #000080;text-align:center;">
        </td>
      </tr>
      <tr>
        <td style="border:2px double #000080;text-align:left;">develop</td>
        <td style="border:2px double #000080;text-align:center;">
          <a href="https://github.com/tm-family/kobuta-tap-ios/actions/workflows/build.yml?query=branch%3Adevelop">
            <img src="https://github.com/tm-family/kobuta-tap-ios/actions/workflows/build.yml/badge.svg?branch=develop" alt="Build">
          </a>
        </td>
        <td style="border:2px double #000080;text-align:center;">
        </td>
        <td style="border:2px double #000080;text-align:center;">
          <a href="https://github.com/tm-family/kobuta-tap-ios/actions/workflows/upload.yml?query=branch%3Adevelop">
            <img src="https://github.com/tm-family/kobuta-tap-ios/actions/workflows/upload.yml/badge.svg?branch=develop" alt="Upload">
          </a>
        </td>
      </tr>
    </tbody>
  </table>
</div>

## テンプレートの使い方

### 1. リポジトリを作成する

GitHub の「Use this template」からリポジトリを作成し、clone します。

### 2. プロジェクト名を変更する

テンプレートのプロジェクト名（`IOSTemplateApp`）を新しいアプリ名に一括変更するスクリプトを用意しています。
ディレクトリ・`.xcodeproj`・スキーム・ソース内の識別子・README のバッジ URL をまとめて置換し、GitHub リポジトリの Discussions を有効にします。

```bash
scripts/rename.sh MyApp
```

- アプリ名は英字で始まる英数字のみです（Swift のモジュール名になります）
- README のバッジ URL と Discussions の有効化に使うリポジトリ名は `origin` から推定します。別のものを使う場合は第 2 引数で `owner/repo` を渡します
- 作業ツリーがクリーンな状態で実行し、実行後に `git diff` で差分を確認してコミットしてください
- テンプレートから作成したリポジトリには Discussions の設定が引き継がれず、無効のままになります（AskHub は依頼と質問を Discussion に写します）。スクリプトは `gh repo edit --enable-discussions` で有効にするため、`gh` で認証済みで、リポジトリの管理者権限が必要です
- Discussions を有効にできなかったときは、リネームは止めずに警告と手順を表示します。表示された手順で有効にしてください

### 3. 署名情報を設定する

署名情報やバージョンは pbxproj ではなく [Configs/Project.xcconfig](Configs/Project.xcconfig) に集約しています。
リポジトリ作成後、まず以下を書き換えてください。

| 設定 | 内容 |
|---|---|
| `DEVELOPMENT_TEAM` | Apple Developer Program の Team ID |
| `APP_BUNDLE_IDENTIFIER` | アプリ本体の Bundle Identifier。テストターゲットは `.Tests` / `.UITests` を付けて自動で派生します |
| `MARKETING_VERSION` | アプリのバージョン。ビルド番号（`CURRENT_PROJECT_VERSION`）は Upload のときに App Store Connect の最新ビルドを見て Xcode が自動で増やすため、手で上げる必要はありません |
| `IPHONEOS_DEPLOYMENT_TARGET` | 最低サポート OS |

### 4. GitHub Secrets を設定する

Archive / Upload ワークフローは App Store Connect API Key で認証します。
リポジトリの Settings → Secrets and variables → Actions に以下を登録してください。

| Secret | 内容 |
|---|---|
| `EXPORT_OPTIONS` | `ExportOptions.plist` の内容。[docs/ExportOptions.sample.plist](docs/ExportOptions.sample.plist) の `teamID` を書き換えて、ファイルの中身をそのまま登録します |
| `APPLE_API_KEY_BASE64` | App Store Connect の API Key（`AuthKey_XXXXXXXXXX.p8`）を `base64 -i AuthKey_XXXXXXXXXX.p8` でエンコードした文字列 |
| `APPLE_API_KEY_ID` | API Key の Key ID |
| `APPLE_API_ISSUER_ID` | API Key の Issuer ID |

API Key は App Store Connect の「ユーザとアクセス → 統合 → App Store Connect API」で、App Manager 以上の権限で発行します。
App Store の掲載情報の反映で使う、審査の連絡先の Secrets（任意）は「8. App Store の掲載情報」を参照してください。

### 5. App Store Connect にアプリを作成する

Bundle ID・証明書・プロビジョニングプロファイルは、Export のときに API Key で自動的に作成されます（`-allowProvisioningUpdates`）。
App Store Connect でのアプリ作成だけは API で行えないため、Web 画面で行います。

アプリを作らずに `develop` へ push しても問題ありません。Upload ワークフローがアップロードの前にアプリの有無を確認し（[.github/scripts/check-app-store-app.rb](.github/scripts/check-app-store-app.rb)）、アプリが無ければ「新規アプリ」画面に入力する値（名前・バンドル ID・SKU など）を Job Summary に表示して止まります。表示された値でアプリを作成してから、ワークフローを再実行してください。

SKU は Bundle ID と同じ値にします。SKU はユーザーには見えない社内用の ID で、後から変更できないため、迷わないようにルールを固定しています。

#### TestFlight の内部テスター

Upload ワークフローは、アップロードの前に TestFlight の内部テストグループ「Internal Testers」を作り、変数 `TESTFLIGHT_INTERNAL_TESTERS` のメールアドレスを内部テスターに追加します（[.github/scripts/ensure-internal-testers.rb](.github/scripts/ensure-internal-testers.rb)）。グループは「すべてのビルドへのアクセス」を有効にして作るため、以降のビルドは処理が終わりしだい自動で配信されます。2 回目以降の Upload では確認だけで何もしません。

| 変数 | 内容 |
|---|---|
| `TESTFLIGHT_INTERNAL_TESTERS` | 内部テスターにするメールアドレス。複数のときはカンマ区切り。Organization の変数に登録しておくと、テンプレートから作ったリポジトリすべてで使われます。空なら何もしません |

- 内部テスターになれるのは App Store Connect のユーザー（「ユーザとアクセス」に登録されているメンバー）だけです
- テスターの追加に失敗してもアップロードは止めません。失敗したメールアドレスは Job Summary に表示されます
- グループの作成とテスターの追加には、API Key が App Manager 以上の権限である必要があります

### 6. ブランチ運用と CI

| ブランチ | Build（ビルド + テスト + SwiftLint） | Archive（IPA Export） | Upload（App Store Connect） |
|---|:-:|:-:|:-:|
| `main` | ✅ | | |
| `develop` | ✅ | | ✅ |
| `release/**` | ✅ | | ✅ |
| その他の作業ブランチ | ✅（Unit テストのみ） | | |
| Pull Request の作成時（opened / reopened / ready_for_review） | ✅ | | |
| Fork からの Pull Request | ✅ | | |

- Upload は Archive → IPA Export を含むため、`develop` / `release/**` では Archive を別途実行しません
- Archive は署名せずに作り（`CODE_SIGNING_ALLOWED=NO`）、Export で App Store 用に署名します。署名しない Archive にはアプリの entitlements（Game Center など）の権限が入らないので、Archive の後に権限を付けて仮の署名をしてから Export し、Export した IPA に権限が残っているかを確かめます（[.github/scripts/app-entitlements.py](.github/scripts/app-entitlements.py)）。権限が残っていなければ、TestFlight に上げる前に止まります
- `main` への push では Build だけを実行します。Archive は手動実行のみです（Actions タブの Run workflow）
- Upload も Actions タブから手動で実行できます（Run workflow）。作業ブランチを TestFlight で確認したいときは、Upload を手動実行してそのブランチを選びます
- リポジトリ変数（Settings → Secrets and variables → Actions → Variables）に `ENABLE_DELIVERY=false` を設定すると Upload をスキップします（Archive は App Store Connect にアプリが無くても通るため止めません）。テンプレートリポジトリ自身はこの設定でアップロードを止めています。テンプレートから作成したリポジトリには引き継がれないため、何もしなければ従来どおり実行されます
- Build はドキュメントだけの変更でも実行します。ルールセットで `build / build` を必須にしているため、飛ばすとチェックが出ず、PR をマージできなくなります
- 作業ブランチへの push では、時間のかかる UI テスト（`<プロジェクト名>UITests`）を省いて Unit テストだけ実行します。UI テストは Pull Request の作成時と `main` / `develop` / `release/**` への push で実行します。Fork からの Pull Request は push で実行されないため、更新（synchronize）を含むすべてのイベントで UI テストまで実行します
- Xcode のバージョンは [.github/workflows/_build.yml](.github/workflows/_build.yml) と [.github/workflows/_archive.yml](.github/workflows/_archive.yml) の `xcode-version` で固定しています。Environment の更新時はあわせて変更してください

### 7. PR 本文のスクリーンショット

UI の見た目が変わる変更では、Before / After のスクリーンショットを PR 本文に添付します。

- 画像は GitHub の添付ファイルとしてアップロードします。git の履歴やブランチには含まれず、マージ後も表示され続けます
  - ブラウザで PR を作る場合は、本文の入力欄に画像をドラッグ & ドロップします
  - CLI（エージェントを含む）では `gh` の `--attach`（gh v2.99.0 以上）を使います。本文に Markdown の表と `![Before](./before.png)` の形でローカルのパスを書き、同じファイルを `--attach` で渡すと、gh がその場でアップロード先の URL に書き換えます
  - HTML の `<img src="./before.png">` や `<table>` の中のパスは書き換わりません。表は Markdown で書き、幅をそろえたいときは作成後に `<img width="300">` へ置き換えます（下の例）
- アップロードした画像は削除できません。個人情報やトークンなどが写っていないか確認してから添付してください
- Before / After は表で横に並べ、同一条件（同じ端末・OS・外観モード・データ状態）で撮影します
- 影響する画面が複数ある場合は画面ごとに用意します。新規画面で Before が無い場合は「なし」と書きます

```bash
# body.md の表に ![Before](./before.png) と ![After](./after.png) を書いておく
gh pr create --title "..." --body-file body.md --assignee @me \
  --attach ./before.png --attach ./after.png

# 本文の画像を幅 300 の <img> に置き換える（本文を取得できたときだけ更新する）
body=$(gh pr view <番号> --json body -q .body) &&
  printf '%s\n' "$body" \
  | perl -pe 's{!\[([^\]]*)\]\((https://github\.com/user-attachments/assets/[^)\s]+)\)}{<img src="$2" alt="$1" width="300">}g' \
  | gh pr edit <番号> --body-file -
```

### 8. App Store の掲載情報（スクリーンショット・説明文・App 情報・ヘッダー）

App Store のプロダクトページに載せるものは、`AppStore/` の JSON を元ネタにして、手動実行のワークフローで App Store Connect に反映します。
反映先は「編集できる状態のバージョン」だけで、審査中・配信済みのバージョンには触りません。
どのワークフローも、リポジトリ変数 `ENABLE_DELIVERY=false` のリポジトリ（テンプレート自身など）では反映しません。

| ワークフロー | 反映するもの | 元ネタ | ランナー |
|---|---|---|---|
| `Screenshots/App Store` | スクリーンショット（iPhone 6.3 inch / iPhone Duo / iPhone 6.9 inch / iPad 13 inch × 各言語） | `AppStore/screenshots.json` / `AppStore/languages.json` / `AppStore/app.json` | 撮影だけ macOS、縮小と反映は ubuntu |
| `Metadata/App Store` | 名前・サブタイトル・説明文・キーワード・プロモーションテキスト・最新情報・URL・プライバシーポリシーの URL・著作権、カテゴリ・コンテンツの権利・年齢制限・App Review に関する情報・価格と配信状況（既定は dry-run） | `AppStore/metadata/*.json` / `AppStore/app_info.json` | ubuntu |
| `Creative assets/App Store` | プロダクトページのヘッダーと検索結果のクリエイティブアセット（既定は dry-run） | `AppStore/creative_assets.json` / `AppStore/creative/<言語>/` | ubuntu |
| `Verify/App Store metadata` | PR で、文字数の上限・App 情報の書き方・撮影設定・撮影モードの Scene との対応を検査する | `AppStore/**` | ubuntu |

**スクリーンショット**

- 撮影はアプリの撮影モード（[KobutaTap/Screenshot/ScreenshotDemo.swift](KobutaTap/Screenshot/ScreenshotDemo.swift)）で行います。`Tools/capture_screenshots.sh` が `-screenshot-demo -screenshot-scene <名前>` と言語を起動引数で渡し、アプリはデモデータで目的の画面を開きます
- 画面を足すときは、`ScreenshotDemo.Scene` に case を足し、`KobutaTap.swift` の `rootView` で開く画面を返し、`AppStore/screenshots.json` の `scenes` に同じ名前を足します（1 表示サイズにつき 10 枚まで）
- 撮影スクリプトは、連続して撮った 2 枚が同じになるまで待ってから撮ります（上限 40 秒）。`repeatForever` のようにずっと動き続けるアニメーションは、`ScreenshotDemo.isEnabled` のときは動かさず、決まった状態で止めます（タイトルのキャラクターの揺れは、揺れの真ん中で止めています）
- 並べる順は、昼のプレイ・夜のプレイ・タイトル・モード選択・のんびり（春）・着せ替え・結果（ちゃれんじの自己ベスト更新）・遊び方です
- ゲームの画面は、`ScreenshotDemo.Board`（並べるもの・浮かせる文字・点数・りんご・景色・結果の内訳）を `GameScene` に並べ、止めたまま撮ります。位置は遊ぶ範囲の幅と画面の高さに対する割合なので、iPad でも同じ並びになります。自己ベストなど端末の記録には書き込みません
- 撮影モードでは課金の商品を読みません（ストアの国で値段の表示が変わり、撮るたびにそろわないため）。着せ替えの画面は「購入する」のまま撮ります
- App Store Connect で必須なのは iPhone 6.1 / 6.3 inch（`APP_IPHONE_61`、1206x2622 か 1179x2556）と iPhone Duo（`APP_IPHONE_DUO`）です。iPad に対応するアプリは iPad 13 inch も必須です。大型ディスプレイ（6.5 / 6.7 / 6.9 inch、`APP_IPHONE_67`）は任意ですが、6.3 inch の元になるので必ず撮ります（反映だけ外すなら `display_types` に `APP_IPHONE_61,APP_IPHONE_DUO` のように必要なものだけ書きます）
- 撮るのはリリースのときだけです。`release/**` ブランチを選んで手動実行します（それ以外のブランチでは止まります）
- macOS ランナーの枠を開発のビルドと取り合わないよう、撮影は 1 本ずつ流します。6.3 inch（`deriveFrom`）は撮らずに 6.9 inch を ubuntu で縮めて作り、App Store Connect への反映も ubuntu で行います
- iPhone Duo は Xcode 27.1 と iOS 27.1 のランタイムが要るので、`xcode-27` のランナーで撮ります（`screenshots.json` の `runsOn` / `xcodeVersion`）
- Simulator のランタイムは、機種ごとに「その機種に対応したもののうち、ビルドする SDK 以下で一番新しいもの」を選びます（iOS 27.1 のランタイムは iPhone Duo にしか対応しないので、Xcode 27.1 でもほかの機種は iOS 27.0 などで撮ります）
- 手元で撮るなら `Tools/capture_screenshots.sh APP_IPHONE_67 ja`（出力は `build/screenshots/`）

**名前・説明文・最新情報**

- `AppStore/metadata/<言語>.json` と `shared.json` に書きます。テンプレートの仮の文言（`TODO:`）が残っているあいだは反映できません
- 「このバージョンの最新情報」は `whatsNew` に `{"version": "1.1.0", "text": "…"}` の形で書きます。`version` が反映先のバージョンと一致するときだけ書き込むので、リリースごとに両方を書き換えます（最初のバージョンには最新情報の欄がありません）
- 名前（`name`）・サブタイトル（`subtitle`）も言語ごとの JSON に書きます（どちらも 30 字まで）。App Store Connect では「App 情報」の項目で、説明文とは別の場所（`appInfoLocalizations`）に書き込みます。アプリを作ったときの言語（日本語）以外は、App Store Connect に App 情報の言語が無いので、`missing_locales` を `create` にして追加します。追加するには `name` が要ります
- `shared.json` の `privacyPolicyUrl`（プライバシーポリシーの URL。すべてのアプリで必須）は全言語に、`copyright`（著作権。既定は `© 2026 Takumi Muraishi`）はバージョンに書き込みます。shilokuma のアプリのプライバシーポリシーは [shilokuma-inc/shilokuma-web](https://github.com/shilokuma-inc/shilokuma-web) の `privacy/apps.json` にアプリを足して `https://shilokuma.jp/privacy/<slug>/` に置きます

**App 情報・審査の情報・価格と配信状況**

- `AppStore/app_info.json` に書き、`Metadata/App Store` が説明文の後に続けて反映します（`Tools/upload_app_info.py`）

| 項目 | JSON のキー | 書き込み方 |
|---|---|---|
| カテゴリ | `primaryCategory`（必須）・`secondaryCategory`・`primarySubcategories` / `secondarySubcategories` | カテゴリの ID（`UTILITIES` など）で書きます。ID が違えば、使える一覧を出して書き込む前に止まります。カテゴリを変えたときは、書いていない古いサブカテゴリを App Store Connect からも外します |
| コンテンツの権利 | `contentRightsDeclaration` | 第三者のコンテンツを使わないなら `DOES_NOT_USE_THIRD_PARTY_CONTENT` |
| 年齢制限 | `ageRating` | 質問ごとの回答。テンプレートはすべて「なし」（4+）なので、広告（`advertising`）・ほかの人の投稿（`userGeneratedContent`）などをアプリに合わせて見直します。質問が漏れていると PR の検査で落ちます |
| App Review に関する情報 | `review`（`demoAccountRequired`・`notesFile` か `notes`） | メモは `notesFile` に書いたファイル（既定は [AppStore/review_notes.txt](AppStore/review_notes.txt)）の英文を書き込みます。連絡先とデモアカウントは JSON に書かず、下の Secrets から渡します。値はログに出しません |
| 価格 | `pricing` | **App Store Connect で未設定のときだけ**無料にします。設定済みなら触りません |
| 配信状況 | `availability` | **App Store Connect で未設定のときだけ**、すべての国と地域（`"ALL"`）か指定した国と地域で配信します。`"ALL"` のときは `excludedTerritories` に配信しない国と地域を書けます（こぶたタップは中国本土 `CHN` を除く）。設定済みなら触らず、JSON と違えば最後に違いを出します |

- 価格と配信状況は、最初のリリースの前に一度だけ決める項目です。JSON を書き換えても配信中のアプリの価格や配信先が変わらないよう、設定済みなら書き込みません。変えるときは App Store Connect の「価格および配信状況」で行います
- App Review に関する情報の連絡先は、次の Secrets から渡します。Organization の Secrets に登録しておくと、テンプレートから作ったリポジトリすべてで使われます。登録していなければ連絡先は書き込まず、Job Summary の「審査に出す前に App Store Connect で入力が要るもの」に出ます

| Secret | 内容 |
|---|---|
| `APP_REVIEW_CONTACT_FIRST_NAME` / `APP_REVIEW_CONTACT_LAST_NAME` | 審査の連絡先の名・姓 |
| `APP_REVIEW_CONTACT_PHONE` | 審査の連絡先の電話番号（`+81 90 1234 5678` のように国番号から） |
| `APP_REVIEW_CONTACT_EMAIL` | 審査の連絡先のメールアドレス |
| `APP_REVIEW_DEMO_ACCOUNT_NAME` / `APP_REVIEW_DEMO_ACCOUNT_PASSWORD` | デモアカウント（`review.demoAccountRequired` が `true` のアプリだけ。リポジトリの Secrets に登録します） |

**審査メモと画面収録**

新しいアプリの最初の審査では、Guideline 2.1 - Information Needed で次の 6 つを求められることが多く、出していないと審査が 1 往復止まります（2026-10 に numer0n-lens-ios で実際に返されました）。
提出の時点で App Review に関する情報の「メモ」と「添付ファイル」に入れておきます。

1. 実機（最新の OS）で撮った画面収録。アプリの起動から始め、典型的な使い方を見せる。アカウントの登録・ログイン・削除、ユーザーの投稿（通報とブロック）、課金があれば、その流れも映す
2. アプリの目的・対象ユーザー・解決する課題と価値
3. 主な機能の使い方（ログイン情報やサンプルファイルが要るならそれも）
4. 使っている外部サービス（データ提供元・認証・決済・AI など）
5. 地域による機能や内容の違い（無いならそう書く）
6. 規制のある業種か、第三者の保護された素材（商標・著作物など）を含むか。含むなら使ってよいことを示す資料

- 2〜6 は [AppStore/review_notes.txt](AppStore/review_notes.txt) の雛形の `TODO:` を英語で書き換え、`Metadata/App Store` でメモに反映します。UI が英語でなければ、ボタンの文言を原文のまま引用し、角括弧で英訳を添えると、審査の担当者が画面と突き合わせられます
- 1 の画面収録は API で反映しないので、App Store Connect の「App Review に関する情報」の添付ファイルに付けます。撮る前に、審査に出すビルドを TestFlight で実機に入れ、一度削除してから入れ直して初回起動の状態にします。集中モードで通知を止め、ホーム画面からアプリを起動するところから撮ります
- アプリ名や説明文に他社の商標（番組名・ゲーム名など）を入れるなら、6 で聞かれます。許諾が無ければ Guideline 5.2.1（知的財産）で名前を変えるよう求められることがあるので、名前を決める段階で判断します

**プロダクトページのヘッダーと検索結果**（[App Store asset best practices](https://developer.apple.com/app-store/asset-best-practices/)）

- iOS 27 / iPadOS 27 以降の App Store では、スクリーンショットとは別に、プロダクトページのヘッダー（21:9、3840x1646）と検索結果（3:2、3840x2560）に画像を載せられます
- 元は [AppStore/creative/src/creative.html](AppStore/creative/src/creative.html)。色と文言（`TODO:`）をアプリに合わせて書き換え、6.9 inch のスクリーンショットを撮ってから `Tools/render_creative_assets.sh build/screenshots/APP_IPHONE_67` で書き出し（Google Chrome を使います）、画像もコミットします
- ヘッダーは初めて来た人にアプリのいちばんの価値を 1 つだけ、検索結果は何をするアプリかを実際の画面と一緒に伝えます。端末によって左右が切れるので、大事なものは中央に寄せます。他社のロゴ・価格・URL・受賞歴は入れません
- `Creative assets/App Store` を `ref-data` → `dry-run` → `upload` の順に流して反映します。置き場所のグループと画像の仕様は、App Asset Library の参照データから引きます
- 反映したら、App Store Connect のプレビューで iPhone / iPad の見え方を確かめてから審査に出します

**Game Center のリーダーボード**

- [AppStore/game_center.json](AppStore/game_center.json) に書き、`Game Center/App Store` で反映します（`Tools/upload_game_center.py`）。アプリの Game Center が無ければ有効にし、リーダーボードと言語ごとの名前・単位を作ります。あるものは、違う項目だけ書き換えます
- `vendorIdentifier` はアプリから点数を送るときの ID です。一度作ると変えられず、消しても同じ ID は使えません。そのため、JSON から消したリーダーボードや言語は App Store Connect から消しません（消すときは画面で行います）
- 言語ごとの名前を書き換えられるのは、審査に出す前のバージョンだけです。公開済みのリーダーボードの名前を変えるときは、App Store Connect の画面で新しいバージョンを作ります
- API キーに Game Center を編集できる役割（Admin か App Manager）が無いと 403 で止まります
- 書き方と言語の漏れは、PR の `Verify/App Store metadata` で検査します。流す順は、dry-run で何をするかを確かめ → `dry_run` を外して実行、です

**アプリ内課金**

- [AppStore/in_app_purchases.json](AppStore/in_app_purchases.json) に書き、`In-App Purchases/App Store` で反映します（`Tools/upload_in_app_purchases.py`）。課金・言語ごとの表示名と説明・価格・配信地域を作り、あるものは違う項目だけ書き換えます
- `productId` はアプリが StoreKit で読む ID です。一度作ると変えられず、消しても同じ ID は使えません。そのため、JSON から消した課金や言語は App Store Connect から消しません
- 価格は基準の国（`baseTerritory`）の値段を書きます。ほかの国は Apple が自動で換算します。価格帯に無い値段だと、近い値段を出して止まります
- ファミリー共有（`familySharable`）は、一度オンにするとオフに戻せません
- 課金を作るには、App Store Connect の「ビジネス」で「有料 App」の契約が有効になっていて、API キーに Admin か App Manager の役割が要ります。足りないと 403 で止まります
- 表示名は 30 文字、説明は 45 文字までです。書き方・文字数・言語の漏れは、PR の `Verify/App Store metadata` で検査します。流す順は、dry-run で何をするかを確かめ → `dry_run` を外して実行、です
- 審査用のスクリーンショットと審査メモ（英語）は `review` に書き、[AppStore/in_app_purchase_review/](AppStore/in_app_purchase_review/) に置きます。スクリーンショットは、載っているものと中身が違うときだけ載せ直します
  - いまのスクリーンショットは、英語の iPhone の Simulator で、Debug ビルドを撮影モード（`-screenshot-demo -screenshot-scene rides -debug_premium YES -ride_style balloons`）で撮った、購入済みの着せ替えの画面です（上に「Purchased: No Ads · 5 Styles」、鍵なし、風船を選んだ状態）。着せ替えの画面を変えたら撮り直します
  - ストアのスクリーンショット（`AppStore/screenshots.json`）には、課金の画面を入れません
  - アルファの無い縦向きの PNG（640x920 以上）にします。Simulator の画像はそのままで使えます。アルファがあれば `Tools/remove_alpha.swift` で消します
- 審査への提出は、このワークフローでは行いません。最初の課金は、アプリのバージョンと一緒に審査に出します（バージョンのページの「App 内課金とサブスクリプション」で選びます）

**審査に出す前に App Store Connect で手入力するもの**

API が無い・アカウントで一度だけ行うなど、ワークフローで反映できないものです。

| 項目 | 理由・手順 |
|---|---|
| アプリの作成（名前・プライマリ言語・バンドル ID・SKU） | API で作れません。「5. App Store Connect にアプリを作成する」の手順で、Upload の Job Summary に出る値で作ります |
| App Review に関する情報の添付ファイル（実機の画面収録） | API で反映していません。最初の審査では求められることが多いので、上の「審査メモと画面収録」の手順で撮って添付します |
| App のプライバシー（収集するデータの申告） | API がありません。[KobutaTap/PrivacyInfo.xcprivacy](KobutaTap/PrivacyInfo.xcprivacy) とプライバシーポリシーに合わせて「App のプライバシー」で答え、公開します |
| Game Center のバージョンへの追加 | 最初にリーダーボードを公開するときは、審査に出すバージョンの「Game Center」の欄で、`Game Center/App Store` で作ったリーダーボードを追加します |
| ビルドの選択と審査への提出 | リリースの判断なので人が行います。輸出コンプライアンスは [KobutaTap/Info.plist](KobutaTap/Info.plist) の `ITSAppUsesNonExemptEncryption`（`false`）で申告済みなので、聞かれません |
| デジタルサービス法（EU）の取引業者の情報 | アプリごとではなくアカウントで一度だけ行います（「ビジネス」）。登録済みなら不要です |

流す順は、`Metadata/App Store` を dry-run で実行して Job Summary の差分を確かめ → `dry_run` を外して実行 → 最後に出る「審査に出す前に App Store Connect で入力が要るもの」を App Store Connect で埋める、です。

## 構成

```
.
├── Configs/                 # xcconfig（署名情報・バージョン・Deployment Target）
├── KobutaTap/               # アプリ本体（SwiftUI）
├── KobutaTapTests/          # Unit テスト（Swift Testing）
├── KobutaTapUITests/        # UI テスト（XCTest）
├── KobutaTap.xcodeproj      # 共有スキーム KobutaTap を含む
├── AppStore/                # App Store の掲載情報（言語・撮る画面・説明文・クリエイティブアセット）
├── Tools/                   # スクリーンショットの撮影と App Store Connect への反映
├── docs/                    # ExportOptions.plist のサンプル
├── scripts/                 # rename.sh
├── .swiftlint.yml           # SwiftLint 設定
└── .github/
    ├── ISSUE_TEMPLATE/      # Issue テンプレート
    ├── pull_request_template.md
    ├── scripts/             # check-app-store-app.rb（App Store Connect のアプリの有無を確認）
    └── workflows/
        ├── _build.yml       # 共通処理: ビルド + テスト + SwiftLint（workflow_call）
        ├── _archive.yml     # 共通処理: Archive → Export（→ Upload）（workflow_call）
        ├── build.yml        # 全ブランチの push / Fork からの PR
        ├── archive.yml      # 手動実行のみ
        ├── upload.yml       # develop / release/** の push
        ├── app-store-*.yml  # App Store の掲載情報の反映（手動実行）
        └── verify-app-store-metadata.yml  # 掲載情報の検査（PR）
```

- プロジェクトはフォルダ同期グループ（Xcode 16 以降の形式）で管理しているため、ファイルの追加・削除で pbxproj は変わりません
- SwiftLint は Build Tool Plugin として全ターゲットに適用され、CI では `swiftlint lint --strict` としても実行されます。ルールは [.swiftlint.yml](.swiftlint.yml) で管理します
- CI のワークフローは `*.xcodeproj` の名前と同名の共有スキームが存在することを前提にしています
- [KobutaTap/PrivacyInfo.xcprivacy](KobutaTap/PrivacyInfo.xcprivacy) はプライバシーマニフェストです。UserDefaults（`@AppStorage`）の利用だけを申告しています。データの収集・トラッキング・ほかの理由の申告が必要な API を足したら、ここと App Store Connect の「App のプライバシー」を更新してください

## License

© 2026 Takumi Muraishi. All rights reserved. 詳しくは [LICENSE](LICENSE) を見てください。

- リポジトリは CI のために public にしていますが、オープンソースではありません。ソースコード・絵・App Store の掲載情報の複製、改変、再配布、ストアへの提出は、書面での許可がない限りできません（GitHub の利用規約が認める閲覧と fork は除きます）
- 「Kobuta Tap」「こぶたタップ」の名前、アイコン、キャラクターを、ほかのアプリに使うこともできません
- フォント（SIL Open Font License 1.1）と音（CC BY 4.0・CC0）は第三者の素材で、それぞれのライセンスのままです（`KobutaTap/Fonts/OFL.txt`、`KobutaTap/Credits.swift`）
- 2026 年 12 月 3 日にこの表示を入れる前の版は MIT License でした。その許諾は当時の版には引き続き及びますが、この表示を入れた後に加えた内容・変えた内容には及びません
