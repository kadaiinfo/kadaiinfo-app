import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'home_page.dart';
import 'gourmet_page.dart';
import 'contents_page.dart';
import 'club_page.dart';
import 'post_navigator.dart';
import 'setting_page.dart';
import 'widgets/liquid_glass.dart';
import 'widgets/liquid_glass_nav_bar.dart';
import 'widgets/liquid_glass_post_nav_bar.dart';

/// ボトムナビゲーションバーのデザイン切り替えスイッチ。
///
/// true  : Liquid Glass 風のフローティングバー（lib/widgets/liquid_glass_nav_bar.dart）
/// false : 従来の CurvedNavigationBar
///
/// 元のデザインに戻したいときは、この 1 行を false にするだけでよい。
const bool kUseLiquidGlassNavBar = true;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.light),
      home: MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  MainNavigationScreen({Key? key}) : super(key: key);

  @override
  _MainNavigationScreenState createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  static const int timeoutDuration = 1800000; // 30分（ミリ秒）

  /// 記事ページを開いている間だけボトムバーを前後ボタンに差し替えるための状態。
  /// WebView を持つページをまたいで使い回すので、ここで 1 つだけ作る。
  final PostNavigator _postNavigator = PostNavigator();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeFirebase();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _postNavigator.dispose();
    super.dispose();
  }

  /// **アプリのライフサイクルが変わった時の処理**
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      await _checkTimeoutAndReset();
    } else if (state == AppLifecycleState.paused) {
      await _saveLastActiveTime();
    }
  }

  /// **Firebaseの初期化**
  ///
  /// iOS では FCM トークンの取得前に APNs デバイストークンが必要で、
  /// これは OS が非同期に返すため起動直後には揃っていない。
  /// 通知許可を求めたうえで APNs トークンが来るのを待ってから getToken() を呼ぶ。
  Future<void> _initializeFirebase() async {
    final messaging = FirebaseMessaging.instance;

    // トークンの更新はいつ来ても拾えるように、先に購読しておく。
    messaging.onTokenRefresh.listen((String token) {
      saveTokenToFirestore(token);
    });

    await messaging.requestPermission();

    if (!await _waitForApnsToken(messaging)) {
      // シミュレータや通知拒否時は APNs トークンが取れない。
      // ここで諦めても、後から届けば onTokenRefresh 側で保存される。
      return;
    }

    final String? token = await messaging.getToken();
    if (token != null) {
      saveTokenToFirestore(token);
    }
  }

  /// APNs トークンが設定されるまで短い間隔でリトライする。
  /// iOS 以外では getAPNSToken() が null を返すので、その場合は待たずに進む。
  Future<bool> _waitForApnsToken(FirebaseMessaging messaging) async {
    if (!Platform.isIOS && !Platform.isMacOS) return true;

    for (int i = 0; i < 10; i++) {
      final String? apnsToken = await messaging.getAPNSToken();
      if (apnsToken != null) return true;
      await Future.delayed(const Duration(milliseconds: 500));
    }
    return false;
  }

  /// **Firebase トークンを Firestore に保存**
  void saveTokenToFirestore(String token) {
    final String tokenId = Uuid().v4();
    FirebaseFirestore.instance.collection('tokens').doc(tokenId).set({
      'token': token,
      'timestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// **最後のアクティブ時刻を保存**
  Future<void> _saveLastActiveTime() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int currentTime = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt('last_active_time', currentTime);
  }

  /// **アプリ再開時に一定時間が経過していたら case 0 に戻す**
  Future<void> _checkTimeoutAndReset() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? lastActiveTime = prefs.getInt('last_active_time');
    int currentTime = DateTime.now().millisecondsSinceEpoch;

    if (lastActiveTime == null) {
      await prefs.setInt('last_active_time', currentTime);
      return;
    }

    if (currentTime - lastActiveTime > timeoutDuration) {
      setState(() {
        _currentIndex = 0; // case 0 に戻す
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget _body;
    switch (_currentIndex) {
      case 0:
        _body = HomePage(postNavigator: _postNavigator, onHome: _goHome);
        break;
      case 1:
        _body = ContentsPage(postNavigator: _postNavigator, onHome: _goHome);
        break;
      case 2:
        _body = GourmetPage(onBack: () => _onNavTap(0));
        break;
      case 3:
        _body = ClubPage(postNavigator: _postNavigator, onHome: _goHome);
        break;
      case 4:
        _body = SettingsPage();
        break;
      default:
        _body = Center(child: Text('ページが見つかりません'));
        break;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(0.0),
        child: AppBar(
          backgroundColor: Colors.white,
          iconTheme: IconThemeData(color: Colors.black54),
          elevation: 0,
        ),
      ),
      // Liquid Glass は背面をぼかすため、body をバーの下まで伸ばす必要がある。
      extendBody: kUseLiquidGlassNavBar,
      body: _body,
      bottomNavigationBar: _showNavBar ? _buildBottomBar() : null,
    );
  }

  /// ボトムバー。記事ページを開いている間はタブではなく前後ボタンを出す。
  Widget _buildBottomBar() {
    if (!kUseLiquidGlassNavBar) {
      return _buildCurvedNavBar();
    }
    return ListenableBuilder(
      listenable: _postNavigator,
      builder: (BuildContext context, Widget? _) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _postNavigator.isPostPage
              ? _buildPostNavBar()
              : _buildLiquidGlassNavBar(),
        );
      },
    );
  }

  /// 記事ページ用の前後ボタン。タブバーとは高さを揃えてあるので、
  /// 入れ替わってもページの下端は動かない。
  Widget _buildPostNavBar() {
    return LiquidGlassPostNavBar(
      key: const ValueKey<String>('post-nav-bar'),
      hasNewer: _postNavigator.hasNewer,
      hasOlder: _postNavigator.hasOlder,
      isLoading: _postNavigator.isResolving,
      onNewer: _postNavigator.goNewer,
      onOlder: _postNavigator.goOlder,
      glassStyle: LiquidGlassStyle.regular,
    );
  }

  /// グルメページは全画面で見せたいのでナビゲーションを出さない。
  /// 代わりにページ左上のガラスの戻るボタンからホームへ戻る。
  bool get _showNavBar => _currentIndex != _gourmetIndex;

  static const int _gourmetIndex = 2;

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// 記事ページの左上のボタンからホームへ戻る。
  /// 記事を開いている間はボトムがタブではなくなるので、ここが唯一の出口になる。
  void _goHome() {
    if (_currentIndex == 0) {
      // すでにホームタブ。WebView が記事を出しているのでトップに戻す。
      _postNavigator.goHome();
    } else {
      // タブを移ると WebView が作り直され、そのページの先頭から始まる。
      _onNavTap(0);
    }
  }

  /// Liquid Glass 風のフローティングバー。
  Widget _buildLiquidGlassNavBar() {
    return LiquidGlassNavBar(
      key: const ValueKey<String>('tab-nav-bar'),
      currentIndex: _currentIndex,
      onTap: _onNavTap,
      // ガラスの透明度。Apple が用意しているのは regular と clear の 2 段階だけ。
      // clear は実機だと背面が透けすぎてラベルが読みにくくなるため regular にする
      // （シミュレータは UIGlassEffect を忠実に再現しないので判断材料にしない）。
      glassStyle: LiquidGlassStyle.regular,
      items: const <LiquidGlassNavItem>[
        LiquidGlassNavItem(icon: Icons.home, label: 'ホーム'),
        LiquidGlassNavItem(icon: Icons.menu_book, label: 'フリーペーパー'),
        LiquidGlassNavItem(icon: Icons.restaurant, label: 'グルメ'),
        LiquidGlassNavItem(icon: Icons.sports_baseball, label: 'サークル'),
      ],
    );
  }

  /// 変更前のデザイン。kUseLiquidGlassNavBar を false にするとこちらが使われる。
  Widget _buildCurvedNavBar() {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: CurvedNavigationBar(
        index: _currentIndex,
        height: 60,
        items: <Widget>[
          Icon(Icons.home, size: 30),
          Icon(Icons.menu_book, size: 30),
          Icon(Icons.restaurant, size: 30),
          Icon(Icons.sports_baseball, size: 30),
        ],
        color: Colors.white,
        backgroundColor: Colors.white,
        buttonBackgroundColor: Colors.white,
        animationDuration: Duration(milliseconds: 300),
        onTap: _onNavTap,
      ),
    );
  }
}
