import 'package:flutter/material.dart';

import '../models/contact_model.dart';
import '../theme/app_theme.dart';
import 'contact_avatar.dart';
import 'pressable.dart';

class ContactCard extends StatelessWidget {
  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool favoriteEnabled;

  const ContactCard({
    super.key,
    required this.contact,
    required this.onTap,
    required this.onFavorite,
    this.favoriteEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final group = GroupStyle.of(contact.grup, Theme.of(context).brightness);

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.line),
        boxShadow: [
          if (!context.isDark)
            BoxShadow(
              color: const Color(0xFF1B2140).withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: Pressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          child: Row(
            children: [
              ContactAvatar(
                nama: contact.nama,
                grup: contact.grup,
                size: 54,
                heroTag: 'avatar-${contact.id}',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.call_rounded, size: 13, color: p.subtle),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            contact.nomorHp,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _GroupPill(label: contact.grup, style: group),
                  ],
                ),
              ),
              _FavoriteButton(
                isFavorite: contact.isFavorite,
                onPressed: favoriteEnabled ? onFavorite : null,
              ),
              Icon(Icons.chevron_right_rounded, color: p.subtle, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupPill extends StatelessWidget {
  final String label;
  final GroupStyle style;

  const _GroupPill({required this.label, required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 4, 10, 4),
      decoration: BoxDecoration(
        color: style.soft,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 12, color: style.foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: kFontFamily,
                color: style.foreground,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol bintang dengan animasi "pop" saat status favorit berubah.
class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onPressed;

  const _FavoriteButton({required this.isFavorite, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return IconButton(
      tooltip: isFavorite ? 'Hapus dari favorit' : 'Jadikan favorit',
      onPressed: onPressed,
      icon: TweenAnimationBuilder<double>(
        key: ValueKey(isFavorite),
        tween: Tween(begin: 0.4, end: 1),
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 450),
        curve: Curves.elasticOut,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: Icon(
          isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
          color: isFavorite ? p.star : p.subtle,
          size: 26,
        ),
      ),
    );
  }
}
