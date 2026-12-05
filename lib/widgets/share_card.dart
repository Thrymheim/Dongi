// کارت تصویری نتیجه — برای ساخت PNG با RepaintBoundary
import 'package:flutter/material.dart';

import '../models/game_record.dart';
import '../models/share_card_style.dart';
import '../utils/format.dart';
import '../utils/jalali.dart';
import '../utils/strings.dart';

class ShareCard extends StatelessWidget {
  /// عرض ثابت کارت؛ با pixelRatio ۳ خروجی ۱۰۸۰ پیکسل عرض دارد
  static const double cardWidth = 360;
  static const double squareHeight = 360;
  static const double storyHeight = 640;

  final GameRecord record;
  final ShareCardStyle style;
  final String message;
  final bool story;

  const ShareCard({
    super.key,
    required this.record,
    required this.style,
    required this.message,
    this.story = false,
  });

  double get _height => story ? storyHeight : squareHeight;

  @override
  Widget build(BuildContext context) {
    final ShareCardPalette palette = style.palette;
    final String date = JalaliDate.fromDateTime(record.date).longFormatted;
    final String playersLabel =
        '${formatNumber(record.players.length)} ${AppStrings.playerCountLabel}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery.withNoTextScaling(
        child: Container(
          width: cardWidth,
          height: _height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: palette.gradient,
            ),
          ),
          child: Stack(
            children: <Widget>[
              // دایره‌های تزئینی
              Positioned(
                top: -70,
                left: -50,
                child: _Glow(
                  size: 210,
                  color: palette.text.withValues(alpha: 0.07),
                ),
              ),
              Positioned(
                bottom: -80,
                right: -40,
                child: _Glow(
                  size: 230,
                  color: palette.text.withValues(alpha: 0.06),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  story ? 32 : 18,
                  24,
                  story ? 28 : 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _header(palette, date),
                    const Spacer(flex: 2),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      maxLines: story ? 4 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: story ? 18 : 15,
                        height: story ? 1.75 : 1.6,
                        fontWeight: FontWeight.w500,
                        color: palette.text,
                      ),
                    ),
                    SizedBox(height: story ? 20 : 10),
                    SizedBox(
                      height: story ? 74 : 48,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          record.loser,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: story ? 54 : 40,
                            fontWeight: FontWeight.w700,
                            color: palette.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _Pill(text: record.mode.label, palette: palette),
                        const SizedBox(width: 6),
                        _Pill(text: playersLabel, palette: palette),
                      ],
                    ),
                    if (record.amount != null) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        formatToman(record.amount!),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: palette.accent,
                        ),
                      ),
                    ],
                    const Spacer(flex: 3),
                    _participants(palette),
                    SizedBox(height: story ? 18 : 10),
                    Divider(
                      height: 1,
                      color: palette.text.withValues(alpha: 0.18),
                    ),
                    SizedBox(height: story ? 10 : 8),
                    Text(
                      AppStrings.cardFooter,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(ShareCardPalette palette, String date) {
    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: palette.text.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Image.asset(
            'assets/icon/splash_logo.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 9),
        Text(
          AppStrings.appName,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: palette.text,
          ),
        ),
        const Spacer(),
        Text(
          date,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 11,
            color: palette.muted,
          ),
        ),
      ],
    );
  }

  Widget _participants(ShareCardPalette palette) {
    return SizedBox(
      height: story ? 92 : 60,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: cardWidth - 48,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: <Widget>[
              for (final String name in record.players)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: palette.chip,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: palette.text,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final ShareCardPalette palette;

  const _Pill({required this.text, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: BoxDecoration(
        color: palette.chip,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: palette.text,
        ),
      ),
    );
  }
}
