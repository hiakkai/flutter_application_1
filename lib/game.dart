// lib/game.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart'; // HomePage.routeName を使う
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart';

class GamePage extends StatefulWidget {
  static const routeName = '/game';
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final ShibaEatGame _game;

  @override
  void initState() {
    super.initState();
    _game = ShibaEatGame();
  }

  void _drinkLater() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('お酒ボタンは後日実装予定です')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 背景グラデーション
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE3F2FD), Color(0xFFE8EAF6)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // 左上：＜ 戻る（ホームへ）
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, left: 8),
                child: InkWell(
                  onTap: () => Navigator.of(
                    context,
                  ).pushReplacementNamed(HomePage.routeName),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 44,
                    height: 44,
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
                    alignment: Alignment.center,
                    child: const Icon(Icons.chevron_left, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          // 中央：Flame Game
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: GameWidget(game: _game),
              ),
            ),
          ),
        ],
      ),

      // 下：4ボタン（ご飯/お酒/ご飯/お酒）
      bottomNavigationBar: Container(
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _BottomActionButton(
                    label: 'ご飯ボタン',
                    icon: Icons.restaurant,
                    onTap: _game.playEat,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BottomActionButton(
                    label: 'お酒ボタン',
                    icon: Icons.local_bar,
                    onTap: _drinkLater,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BottomActionButton(
                    label: 'ご飯ボタン',
                    icon: Icons.restaurant,
                    onTap: _game.playEat,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BottomActionButton(
                    label: 'お酒ボタン',
                    icon: Icons.local_bar,
                    onTap: _drinkLater,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _BottomActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, overflow: TextOverflow.ellipsis),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// ================== Flame 側（最小“食べる”演出・assets/character 版） ==================

class ShibaEatGame extends FlameGame {
  // 画像は assets/character/ に配置（pubspec.yaml に登録済み）
  static const _pBase = 'assets/character/IMG_2062.png'; // ベース全身
  static const _pArms = 'assets/character/IMG_2069.png'; // 腕オーバーレイ

  late final SpriteComponent _body;
  late final SpriteComponent _arms;
  late final TextComponent _apple; // 🍎（絵文字でOK）

  bool _busy = false;

  // 口の目標位置（画面高さに対する比率）
  static const double _mouthYFrac = 0.62;
  // 見栄え調整：口よりやや下
  static const double _mouthExtraDown = 0.06;

  // 腕画像のキャンバス差異を吸収するオフセット
  static final Vector2 _armsOffset = Vector2(0, 0);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    await images.loadAll([_pBase, _pArms]);

    _body = SpriteComponent(
      sprite: Sprite(images.fromCache(_pBase)),
      anchor: Anchor.center,
    );
    add(_body);

    _arms = SpriteComponent(
      sprite: Sprite(images.fromCache(_pArms)),
      anchor: Anchor.center,
    )..scale = Vector2.zero();
    add(_arms);

    _apple = TextComponent(text: '🍎', anchor: Anchor.center)
      ..scale = Vector2.zero();
    add(_apple);

    // ★ ここを追加：サイズがもう決まっているケースに対応して即レイアウト適用
    _relayout();
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    _relayout();
  }

  void _relayout() {
    if (size.x == 0 || size.y == 0) return;

    // ベースの表示サイズを画面高の 72% に
    final baseH = size.y * 0.72;
    final baseSprite = _body.sprite!;
    final baseW = baseH * (baseSprite.srcSize.x / baseSprite.srcSize.y);

    _body
      ..size = Vector2(baseW, baseH)
      ..position = size / 2;

    _arms
      ..size = Vector2(baseW, baseH)
      ..position = size / 2 + _armsOffset
      ..angle = 0;

    if (!_busy) {
      // アイドル時は下に待機（見せない＝scale 0のまま）
      _apple..position = Vector2(size.x / 2, size.y * 0.88);
    }
  }

  /// UI（ご飯ボタン）から呼ぶ：最小の食べる演出
  Future<void> playEat() async {
    if (_busy) return;
    _busy = true;

    _relayout(); // 念のため最新サイズ反映

    // 初期化
    _arms
      ..scale = Vector2.zero()
      ..angle = 0.0
      ..position = size / 2 + _armsOffset;

    _apple
      ..position = Vector2(size.x / 2, size.y * 0.88)
      ..scale = Vector2.all(0.96); // 0.96 → 1.0 でポップ表示

    // 腕：出現（scale 0 → 1）＋少し前へ＋軽回転（並列）
    _arms.addAll([
      ScaleEffect.to(
        Vector2.all(1.0),
        EffectController(duration: 0.20, curve: Curves.easeOut),
      ),
      MoveByEffect(
        Vector2(0, -size.y * 0.02),
        EffectController(duration: 0.60, curve: Curves.easeOutCubic),
      ),
      RotateEffect.by(
        -0.05,
        EffectController(duration: 0.60, curve: Curves.easeOut),
      ),
    ]);

    // りんご：ポップ→口の少し下へ→スケール0で消える（直列）
    final goalY = size.y * (_mouthYFrac + _mouthExtraDown);
    _apple.add(
      SequenceEffect([
        ScaleEffect.to(
          Vector2.all(1.0),
          EffectController(duration: 0.18, curve: Curves.easeOut),
        ),
        MoveEffect.to(
          Vector2(size.x / 2, goalY),
          EffectController(duration: 0.90, curve: Curves.easeInOut),
        ),
        ScaleEffect.to(
          Vector2.all(0.0),
          EffectController(duration: 0.20, curve: Curves.easeIn),
        ),
      ]),
    );

    // 全体の〆：少し待って腕をしまう（scale 0）→ busy解除
    Future.delayed(const Duration(milliseconds: 1350), () {
      _arms.add(
        ScaleEffect.to(
          Vector2.zero(),
          EffectController(duration: 0.25, curve: Curves.easeOut),
        ),
      );
      _busy = false;
    });
  }
}
