import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Mengambil inisial (maks. 2 huruf) dari nama, aman untuk emoji/Unicode.
String contactInitials(String nama) {
  final words = nama.trim().split(RegExp(r'\s+'));
  if (words.first.isEmpty) return '?';

  final first = words.first.characters.first;
  final last = words.length > 1 ? words.last.characters.first : '';
  return '$first$last'.toUpperCase();
}

/// Avatar bulat bergradien sesuai grup, dengan opsi animasi Hero.
class ContactAvatar extends StatelessWidget {
  final String nama;
  final String grup;
  final double size;
  final Object? heroTag;
  final bool showRing;

  const ContactAvatar({
    super.key,
    required this.nama,
    required this.grup,
    this.size = 52,
    this.heroTag,
    this.showRing = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = GroupStyle.of(grup, Theme.of(context).brightness);

    Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style.gradient,
        ),
        border: showRing
            ? Border.all(color: Colors.white.withValues(alpha: 0.9), width: 4)
            : null,
        boxShadow: [
          BoxShadow(
            color: style.gradient.last.withValues(alpha: 0.35),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      alignment: Alignment.center,
      padding: EdgeInsets.all(size * 0.16),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          contactInitials(nama),
          maxLines: 1,
          style: TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: size * 0.36,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );

    avatar = ExcludeSemantics(child: avatar);

    if (heroTag == null) return avatar;

    return Hero(
      tag: heroTag!,
      child: Material(type: MaterialType.transparency, child: avatar),
    );
  }
}
