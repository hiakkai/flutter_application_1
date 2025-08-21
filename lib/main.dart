// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/game.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateRoute: _onGenerateRoute,
      initialRoute: HomePage.routeName,
    );
  }
}

/// 全ページ共通：右→左のスライド遷移
Route _onGenerateRoute(RouteSettings settings) {
  Widget page;
  switch (settings.name) {
    case HomePage.routeName:
      page = const HomePage();
      break;
    case GamePage.routeName:
      page = const GamePage();
      break;
    case OmikujiPage.routeName:
      page = const OmikujiPage();
      break;
    case NewsPage.routeName:
      page = const NewsPage();
      break;
    case SettingsPage.routeName:
      page = const SettingsPage();
      break;
    default:
      page = const HomePage();
  }
  return PageRouteBuilder(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      final offset = Tween(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation);
      return SlideTransition(position: offset, child: child);
    },
  );
}

/// ======= 共通ウィジェット =======

/// 下部ナビ（0:ホーム 1:ゲーム 2:おみくじ 3:新着情報）
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  const BottomNavBar({required this.currentIndex});

  void _go(BuildContext context, int index) {
    final routes = [
      HomePage.routeName,
      GamePage.routeName,
      OmikujiPage.routeName,
      NewsPage.routeName,
    ];
    final target = routes[index];
    if (ModalRoute.of(context)?.settings.name == target) return;
    Navigator.of(context).pushReplacementNamed(target);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7D9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: currentIndex,
          onTap: (i) => _go(context, i),
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.brown[300],
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'ホーム',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.videogame_asset_outlined),
              activeIcon: Icon(Icons.videogame_asset),
              label: 'ゲーム',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_num_outlined),
              activeIcon: Icon(Icons.confirmation_num),
              label: 'おみくじ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_none),
              activeIcon: Icon(Icons.notifications),
              label: '新着情報',
            ),
          ],
        ),
      ),
    );
  }
}

/// 右上の半透明・円形「設定」ボタン（ホームにのみ表示）
class _SettingsOverlayButton extends StatelessWidget {
  const _SettingsOverlayButton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(top: 8, right: 8),
          child: GestureDetector(
            onTap: () =>
                Navigator.of(context).pushNamed(SettingsPage.routeName),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.18),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.settings, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// ======= ページ群 =======

class HomePage extends StatelessWidget {
  static const routeName = '/home';
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/character/img_2045.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          // 下端を薄くマスクして実ナビと馴染ませる
          Align(
            alignment: Alignment.bottomCenter,
            child: IgnorePointer(
              child: Container(
                height: 90,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0, -1),
                    end: Alignment(0, 1),
                    colors: [
                      Colors.transparent,
                      Color(0xAAFFF7D9),
                      Color(0xFFFFF7D9),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // ← 設定ボタンはホームだけ
          const _SettingsOverlayButton(),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }
}

class OmikujiPage extends StatelessWidget {
  static const routeName = '/omikuji';
  const OmikujiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: const [
          Positioned.fill(child: ColoredBox(color: Colors.white)),
          Center(
            child: Text('ここにおみくじ画面を実装します。', style: TextStyle(fontSize: 18)),
          ),
          // 設定ボタンは表示しない
        ],
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
    );
  }
}

class NewsPage extends StatelessWidget {
  static const routeName = '/news';
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = List.generate(10, (i) => 'お知らせ #${i + 1}');
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: Colors.white)),
          // 上の余白は通常の 16 に戻す（設定ボタンを消したため）
          ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => ListTile(
              leading: const Icon(Icons.notifications),
              title: Text(items[i]),
              trailing: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
          // 設定ボタンは表示しない
        ],
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 3),
    );
  }
}

class SettingsPage extends StatelessWidget {
  static const routeName = '/settings';
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
        centerTitle: true,
        backgroundColor: Colors.purple,
      ),
      body: ListView(
        children: const [
          _SettingSwitch(title: '通知を受け取る', initial: true),
          _SettingSwitch(title: '効果音を有効にする', initial: false),
          _SettingSwitch(title: '省データモード', initial: false),
        ],
      ),
    );
  }
}

class _SettingSwitch extends StatefulWidget {
  final String title;
  final bool initial;
  const _SettingSwitch({required this.title, required this.initial});
  @override
  State<_SettingSwitch> createState() => _SettingSwitchState();
}

class _SettingSwitchState extends State<_SettingSwitch> {
  late bool value = widget.initial;
  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(widget.title),
      value: value,
      onChanged: (v) => setState(() => value = v),
    );
  }
}
