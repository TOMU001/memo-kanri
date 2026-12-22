# ねこの支払いメモ（iPhoneアプリ版）

Web版の「メモ管理」をもとにした、App Store販売用のiPhoneアプリ「ねこの支払いメモ」です。
Macがなくても、**Codemagic（クラウドのMac）** でアプリを作ってApple に送れるようにしてあります。

## 中身

| 場所 | 内容 |
| --- | --- |
| `www/index.html` | アプリの画面（Web版をもとに、通知とオリジナルデザインを加えたもの） |
| `ios/` | iPhoneアプリの本体（Xcodeプロジェクト） |
| `capacitor.config.json` | アプリ名・ID などの設定 |
| `site/privacy.html`・`site/support.html` | プライバシーポリシーとサポートページ（審査で必要。公開先：https://tomu001.github.io/memo-kanri/app/privacy.html と /app/support.html） |
| `../codemagic.yaml` | クラウドでビルドしてAppleへ送る設定 |

Web版からの変更点

- フォントをネットから読まず、iPhone標準のフォントを使うので、圏外でも動きます
- 「引き継ぎリンク」は「引き継ぎコード」に変えました（アプリにはリンクがないため）。Web版のリンクを貼っても読み込めます
- 「ファイルに保存」は、iPhoneの共有メニューから「ファイル」アプリに保存する形にしました
- データはアプリ専用の保存場所（iPhoneの設定領域）にも保存するので、空き容量が少なくなっても消えにくくしました
- 「文字の大きさ」（標準・大きめ・特大）を選べます
- iPhone専用（iPadは対象外）にしました。iPad用のスクリーンショットを作らずに済みます
- **支払日のお知らせ**：支払いごとに「日付」を選べます。「支払日のお知らせ」をオンにすると、その日の朝（時刻は選べます）にiPhoneへ通知します。前日にも知らせる設定あり。最大12か月先まで予約し、予約が切れる前に「アプリを開いてください」とお知らせします
- 支払日が3日以内なら緑、過ぎていたら赤で日付が表示されます
- **オリジナルデザイン**：グリーン×ネイビーの配色、残額を大きく見せるカード、新しいアイコン。チェックボックスはなくし、金額と支払日を並べるシンプルな一覧にしました
- 最初に入る項目は「家賃・駐車場・ネット・スマホ・電気・ガス・水道・食費・日用品・お小遣い・保険・クレジットカード・サブスク」の13項目です

アプリID（Bundle ID）は `io.github.tomu001.memokanri` です。変えるときは `capacitor.config.json`、`ios/App/App.xcodeproj/project.pbxproj`、`codemagic.yaml` の3か所を同じにしてください。

## 出すまでの手順（Windowsでできます）

### 1. Apple Developer Program に登録（年99ドル、日本では1万5千円前後）
- iPhoneの「Apple Developer」アプリから登録するのがいちばん簡単です
- 個人で登録すると、App Storeの販売元に**本名**が表示されます
- 登録後、[App Store Small Business Program](https://developer.apple.com/jp/app-store/small-business-program/) に申し込むと、Appleの手数料が30%から15%になります

### 2. 売上を受け取る準備（App Store Connect）
- [App Store Connect](https://appstoreconnect.apple.com/) →「ビジネス」で「有料App契約」に同意し、銀行口座と税務情報を入れます（無料アプリなら不要）

### 3. アプリIDを登録して、アプリの枠を作る
1. [Identifiers](https://developer.apple.com/account/resources/identifiers/list) で「＋」→「App IDs」→「App」→ Bundle ID に `io.github.tomu001.memokanri` を入れて登録
2. App Store Connect →「アプリ」→「＋」→「新規App」。プラットフォームはiOS、名前は「ねこの支払いメモ」（使われていたら別名）、Bundle IDは上のものを選ぶ

### 4. Codemagic 用の鍵を作る
1. App Store Connect →「ユーザとアクセス」→「統合」→「App Store Connect API」→ キーを作成（アクセス権は「App Manager」）
2. 表示される **Issuer ID**、**キーID** と、ダウンロードした **.p8ファイル** を控えます（.p8は1回しかダウンロードできません）

### 5. Codemagic でビルド
1. [Codemagic](https://codemagic.io/) にGitHubでサインアップ（個人なら毎月500分無料。1回のビルドは10分前後）
2. 「Add application」で `memo-kanri` リポジトリを選ぶ
3. 右上のメニュー →「Integrations」→「Developer Portal」で、手順4の3つを登録。**名前は `codemagic`** にします
4. 「codemagic.yaml settings」→「Code signing identities」で
   - 「iOS certificates」→「Generate certificate」（種類は Apple Distribution）
   - 「iOS provisioning profiles」→「Fetch profiles」で `io.github.tomu001.memokanri` の App Store 用プロファイルを取り込む（無ければApple側で作られたものを取得）
5. アプリ画面で「Start new build」→ ワークフロー「iPhoneアプリをApp Store Connectへ」を選んで開始
6. 成功すると、App Store Connect の「TestFlight」に届きます。iPhoneに「TestFlight」アプリを入れて、実機で動きを確認します

### 6. 審査に出す
App Store Connect のアプリページで次を入れて「審査へ提出」します。

- スクリーンショット：6.9インチ（1320×2868）を最低1枚
- 説明文・キーワード・サポートURL
- プライバシーポリシーURL・サポートURL：`site/` の2ページを公開したURL
- 「Appのプライバシー」：**データを収集しない** を選ぶ
- 年齢制限の質問：すべて「なし」
- 価格：「価格および配信状況」で **無料** を選ぶ（追加機能は下の「App内課金」で800円）
- 審査はふつう1〜3日です

## 無料＋800円の全機能（App内課金）

アプリ本体は無料です。基本の記録（収入・支払い・支払日・月ごとの記録・メモ・引き継ぎ）は誰でも使えます。
無料版の支払いの項目は、最初の5つ（家賃・駐車場・ネット・スマホ・電気）と、自分で追加する5つの合計10個までです。全機能を買うと無制限になります（すでに9つ以上ある人の項目が消えることはありません）。次の機能は、800円の買い切り（App内課金）で使えるようになります。

- 支払いの項目が無制限（無料版は10個まで）
- 支払日のお知らせ（当日・前日）
- 猫の着せ替え（猫24種・色10種）※無料でもベンガル・茶トラ・はちわれの3匹は選べます※猫のひとこと（ごきげん／心配）は無料
- グラフと先月との比較
- 年払いの積み立て計算
- Face ID（またはパスコード）でのロック
- ホーム画面ウィジェット（今月の残りと次の支払日）
- 印刷・PDF保存（今月の支払い表・書き込み用シート、A4）

### App Store Connectでの設定
1. アプリページ →「収益化」→「App内課金」→「＋」
   - 種類：**非消耗型**
   - 参照名：全機能
   - 製品ID：`io.github.tomu001.memokanri.pro`（アプリの中の設定と同じにする必要があります）
2. 価格：¥800、表示名「全機能」、説明「着せ替え・グラフ・積み立て・ロック・ウィジェット・印刷」
3. 審査用スクリーンショット（全機能の画面）を1枚付け、最初のアプリ審査と一緒に提出します
4. 「有料App契約」と銀行口座・税務情報の登録が済んでいないと、App内課金は売れません

### ウィジェットとロックのための追加設定（Apple Developer）
1. [Identifiers](https://developer.apple.com/account/resources/identifiers/list) →「＋」→「App Groups」→ `group.io.github.tomu001.memokanri` を登録
2. アプリのID `io.github.tomu001.memokanri` を開き、「App Groups」にチェック →「Configure」で上のグループを選んで保存
3. ウィジェット用のIDを登録：「＋」→「App IDs」→ Bundle ID `io.github.tomu001.memokanri.widget`、「App Groups」にチェックして同じグループを選ぶ
4. Codemagicの「Code signing identities」で、アプリ用とウィジェット用の両方の App Store 用プロファイルを取り込む（Codemagicは、アプリのIDで始まるウィジェット用のプロファイルも自動で使います）

## 審査で気をつけること

Appleは「Webサイトを包んだだけのアプリ」を断ることがあります（ガイドライン4.2）。
このアプリは圏外でも動き、支払日の通知というiPhoneの機能も使っているので通る見込みは高めですが、断られた場合は、
ホーム画面のウィジェットなど、iPhoneならではの機能をさらに足して出し直します。
