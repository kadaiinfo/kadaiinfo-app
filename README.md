<!-- # 環境構築 -->

## 環境構築方法
flutterを利用します。環境構築してください。
### Windowsの場合<br>
https://zenn.dev/heyhey1028/books/flutter-basics/viewer/getting_started_windows

### Macの場合<br>
https://zenn.dev/heyhey1028/books/flutter-basics/viewer/getting_started_mac


## 動かし方<br>
```
% git clone https://github.com/kadaiinfo/kadaiinfo-app.git
% cd kadaiinfo_app
% flutter pub get
```

### 起動方法<br>
エミュレータが起動した状態で以下のコマンドで実行することで起動できます。
```
% flutter run
```

以下のコマンドで、接続可能なデバイスを一覧表示することができます。
```
% flutter deveices
```

上記のコマンドで取得したデバイスIDを指定して実行することで、実機上（スマホ上）で起動することもできます。
```
% flutter run -d "<デバイスID>"
```

### ディレクトリ構造
コードは基本的に`lib`の中に書きます。各ページはkadaiinfo.comをWebViewで表示しています。<br>
```
lib
├── main.dart                 // アプリの起動、ボトムナビゲーション（タブ切り替え）
├── home_page.dart            // ホームタブ（https://kadaiinfo.com/）
├── contents_page.dart        // フリーペーパータブ（https://kadaiinfo.com/freepaper）
├── gourmet_page.dart         // グルメタブ（https://gourmet.kadaiinfo.com/）
├── club_page.dart            // サークルタブ（https://kadaiinfo.com/club）
├── setting_page.dart         // その他ページ（About us・お問い合わせ・プライバシーポリシーへのリンク）
├── post_navigator.dart       // 記事ページで前後の記事へ移動するための処理
├── firebase_options.dart     // Firebaseの設定（FlutterFire CLIで自動生成）
└── widgets                   // 共通のUI部品（Liquid Glass風デザイン）
    ├── liquid_glass.dart                  // ガラス面の描画（各部品の土台）
    ├── liquid_glass_nav_bar.dart          // ボトムナビゲーションバー
    ├── liquid_glass_post_nav_bar.dart     // 記事ページ用の前後の記事へ移動するバー
    ├── liquid_glass_top_bar.dart          // 上部バー
    └── liquid_glass_back_button.dart      // 戻るボタン

assets
├── icon                      // アプリアイコン・スプラッシュ画像
└── image                     // 画像素材

ios / android                 // 各OS向けのネイティブ設定
```

### パッケージのインストール方法
```
% flutter pub add パッケージ名
```

削除する場合はこちらです。
```
% flutter pub remove パッケージ名
```

他の人が追加したパッケージを取り込むときは、`git pull`のあとに以下を実行してください。
```
% flutter pub get
```

### デプロイ作業
AppleStoreConnectからデプロイします。Reviewを出して、審査が通ればリリースになります。

**注意**
- アプリは清田の個人のAppleStoreConnectアカウントに紐付いているため、清田しかデプロイできません。チームアカウントを作るには、法人や会社でないといけないみたいです。
- iOS向けのビルドはMacのXcodeでしかできません（Windowsではビルドできません）。

### バージョンの指定
アプリの「何回目の更新か」を表す番号です。AppStoreのアプリページにも表示されます。

`pubspec.yaml`の`version`で指定します。例：`1.5.0+11`

| 部分 | 意味 | 上げるタイミング |
| --- | --- | --- |
| `1.5.0` | バージョン | リリース内容に応じて下表のとおり |
| `11` | ビルド番号 | ストアに上げるたびに1つ上げる |

| 変更の規模 | 例 |
| --- | --- |
| 大規模（システムの大幅な変更） | `1.0.0` → `2.0.0` |
| 中規模（新機能の追加など） | `1.0.0` → `1.1.0` |
| 小規模（バグ修正・メンテナンス） | `1.0.0` → `1.0.1` |

**注意**：前回と同じ番号のままではストアにアップロードできません。デプロイ前に必ず番号を上げてください。
