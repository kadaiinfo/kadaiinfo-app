<!-- # 環境構築 -->

## 環境構築方法
flutterを利用します。環境構築してください。
### Windowsの場合<br>
https://zenn.dev/heyhey1028/books/flutter-basics/viewer/getting_started_windows

### Macの場合<br>
https://zenn.dev/heyhey1028/books/flutter-basics/viewer/getting_started_mac


## 動かし方<br>
```
% git clone https://github.com/kadaiinfo/KADAI-INFO-STUDIO-APP.git
% cd KADAI-INFO-STUDIO-APP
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
基本的にlibの中にコードを書いていきます。<br>
```
lib
├── contents_page.dart //コンテンツページ
├── firebase_options.dart //firebaseの設定ページ
├── home_page.dart //トップページ
├── main.dart //main アプリの起動などを担うroot
├── manaba_page.dart // manabaページ
└── setting_page.dart //設定ページ
```

### パッケージのインストール方法
```
flutter pub add パッケージ名
```

### デプロイ作業
AppleStoreConnectからデプロイします。Reviewを出して、審査が通ればリリースになります。

# バージョンの指定
バージョンは、pubspec.yamlファイルに指定します。<br>
``1.5.0+11``の場合、<br>
・1.5.0はリリースのバージョン<br>
・11はビルド番号<br>

リリースのバージョンは以下のように運用してきます。

大幅なシステム改変に伴うアップデートの場合。<br>
```1.0.0→2.0.0```<br>
中規模なアップデートの場合。新規機能の追加など<br>
```1.0.0→1.1.0```<br>
小規模なアップデートやメンテナンス、バグ修正など<br>
```1.0.0→1.0.1```<br>

ビルド番号はバージョンに限らず、ビルドするたび(ストアにリリースするたび)に一つずつ上げていきます。<br>
```1→2→3```<br>

リリース番号とビルド番号を上げずにデプロイすることはできない？ので注意。<br>







