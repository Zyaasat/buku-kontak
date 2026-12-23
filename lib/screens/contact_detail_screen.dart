import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/contact_model.dart';
import '../services/contact_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/contact_avatar.dart';
import 'contact_form_screen.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  final ContactStorageService _storage = ContactStorageService();

  late Contact _contact;

  bool _isDeleting = false;
  bool _isSavingFavorite = false;

  bool get _isBusy => _isDeleting || _isSavingFavorite;

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
  }

  GroupStyle get _group =>
      GroupStyle.of(_contact.grup, Theme.of(context).brightness);

  Duration _motion(int ms) =>
      context.reduceMotion ? Duration.zero : Duration(milliseconds: ms);

  void _showMessage(String message, {IconData? icon}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                icon ?? Icons.check_circle_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  Future<void> _copyValue(String label, String value) async {
    if (_isBusy || value.trim().isEmpty) return;

    try {
      await Clipboard.setData(ClipboardData(text: value.trim()));
      HapticFeedback.selectionClick();
      _showMessage('$label berhasil disalin', icon: Icons.copy_rounded);
    } catch (_) {
      _showMessage(
        'Belum bisa menyalin $label. Silakan coba lagi.',
        icon: Icons.error_rounded,
      );
    }
  }

  Widget _progressIndicator(Color color) {
    return SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }

  Future<void> _toggleFavorite() async {
    if (_isBusy) return;

    final previousContact = _contact;

    HapticFeedback.lightImpact();

    setState(() {
      _isSavingFavorite = true;
      _contact = _contact.copyWith(isFavorite: !_contact.isFavorite);
    });

    try {
      await _storage.toggleFavorite(_contact.id);

      if (!mounted) return;

      _showMessage(
        _contact.isFavorite
            ? 'Kontak ditambahkan ke favorit'
            : 'Kontak dihapus dari favorit',
        icon: _contact.isFavorite
            ? Icons.star_rounded
            : Icons.star_outline_rounded,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _contact = previousContact;
      });

      _showMessage('Gagal mengubah favorit: $e', icon: Icons.error_rounded);
    } finally {
      if (mounted) {
        setState(() {
          _isSavingFavorite = false;
        });
      }
    }
  }

  Future<void> _editContact() async {
    if (_isBusy) return;

    final result = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (context) => ContactFormScreen(contact: _contact),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _contact = result;
      });

      _showMessage('Kontak berhasil diperbarui');
    }
  }

  Future<void> _confirmDelete() async {
    if (_isBusy) return;

    HapticFeedback.mediumImpact();
    final confirmed = await showConfirmDeleteDialog(context, _contact.nama);

    if (!mounted || !confirmed) return;

    await _deleteContact();
  }

  Future<void> _deleteContact() async {
    if (_isBusy) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _storage.deleteContact(_contact.id);

      if (!mounted) return;

      final deletedName = _contact.nama;

      // Izinkan halaman ditutup setelah penyimpanan selesai.
      setState(() {
        _isDeleting = false;
      });

      _showMessage(
        'Kontak "$deletedName" berhasil dihapus',
        icon: Icons.delete_rounded,
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isDeleting = false;
      });

      _showMessage('Gagal menghapus kontak: $e', icon: Icons.error_rounded);
    }
  }

  // ───────────────────────── UI ─────────────────────────

  Widget _buildSquareButton({
    required String tooltip,
    required VoidCallback? onPressed,
    required Widget icon,
    Color? background,
    Color? foreground,
    Color? border,
  }) {
    final p = context.palette;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: background ?? p.surface,
        foregroundColor: foreground ?? p.ink,
        disabledBackgroundColor: background ?? p.surface,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border ?? p.line),
        ),
      ),
      icon: icon,
    );
  }

  Widget _buildHeader() {
    final p = context.palette;
    final fav = _contact.isFavorite;

    return Row(
      children: [
        _buildSquareButton(
          tooltip: 'Kembali',
          onPressed: _isBusy ? null : () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded, size: 21),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BUKU KONTAK', style: context.text.labelSmall),
              const SizedBox(height: 2),
              Text('Detail Kontak', style: context.text.headlineSmall),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildSquareButton(
          tooltip: fav ? 'Hapus dari favorit' : 'Jadikan favorit',
          onPressed: _isBusy ? null : _toggleFavorite,
          background: fav ? p.starSoft : p.surface,
          foreground: fav ? p.star : p.muted,
          border: fav ? p.star.withValues(alpha: 0.4) : p.line,
          icon: AnimatedSwitcher(
            duration: _motion(260),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
              child: child,
            ),
            child: _isSavingFavorite
                ? _progressIndicator(p.star)
                : Icon(
                    fav ? Icons.star_rounded : Icons.star_outline_rounded,
                    key: ValueKey(fav),
                    size: 25,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileBadge({
    required IconData icon,
    required String label,
    Color iconColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: kFontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    final group = _group;
    final base = group.gradient.last;
    final deep = Color.lerp(base, Colors.black, 0.35)!;

    return AnimatedContainer(
      duration: _motion(400),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [group.gradient.first, base, deep],
        ),
        boxShadow: [
          BoxShadow(
            color: base.withValues(alpha: 0.32),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ProfilePatternPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.contacts_rounded,
                      color: Colors.white.withValues(alpha: 0.75),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'KARTU KONTAK',
                        style: context.text.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: ContactAvatar(
                      nama: _contact.nama,
                      grup: _contact.grup,
                      size: 104,
                      heroTag: 'avatar-${_contact.id}',
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _contact.nama.trim().isEmpty ? 'Tanpa nama' : _contact.nama,
                  textAlign: TextAlign.center,
                  style: context.text.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildProfileBadge(
                      icon: group.icon,
                      label: _contact.grup.trim().isEmpty
                          ? 'Tanpa grup'
                          : _contact.grup,
                    ),
                    if (_contact.isFavorite)
                      _buildProfileBadge(
                        icon: Icons.star_rounded,
                        label: 'Favorit',
                        iconColor: const Color(0xFFFDE68A),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isBusy ? null : _editContact,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: deep,
                    disabledBackgroundColor: Colors.white.withValues(
                      alpha: 0.2,
                    ),
                    disabledForegroundColor: Colors.white70,
                    minimumSize: const Size(0, 54),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  icon: const Icon(Icons.edit_rounded, size: 19),
                  label: const Text('Edit Kontak'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color soft,
    bool canCopy = false,
  }) {
    final p = context.palette;
    final hasValue = value.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    hasValue ? value : 'Belum ditambahkan',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: hasValue ? FontWeight.w700 : FontWeight.w400,
                      fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
                      color: hasValue ? p.ink : p.subtle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (canCopy) ...[
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Salin $label',
              onPressed: _isBusy || !hasValue
                  ? null
                  : () => _copyValue(label, value),
              style: IconButton.styleFrom(
                foregroundColor: p.muted,
                backgroundColor: hasValue ? p.surfaceAlt : Colors.transparent,
                minimumSize: const Size(44, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.copy_rounded, size: 18),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFavoriteCard() {
    final p = context.palette;
    final fav = _contact.isFavorite;

    return AnimatedContainer(
      duration: _motion(250),
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
      decoration: BoxDecoration(
        color: fav ? p.starSoft : p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: fav ? p.star.withValues(alpha: 0.4) : p.line),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: _motion(250),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: fav ? p.star : p.starSoft,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.star_rounded,
              color: fav ? Colors.white : p.star,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fav ? 'Kontak favorit' : 'Tambahkan ke favorit',
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lebih mudah ditemukan di daftar kontak.',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: 'Kontak favorit',
            child: Switch.adaptive(
              value: fav,
              activeThumbColor: Colors.white,
              activeTrackColor: p.star,
              onChanged: _isBusy ? null : (_) => _toggleFavorite(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails() {
    final p = context.palette;
    final group = _group;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Informasi Kontak', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text('Satu tempat untuk tetap terhubung.', style: context.text.bodyMedium),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: p.line),
            boxShadow: [
              if (!context.isDark)
                BoxShadow(
                  color: const Color(0xFF1B2140).withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
            ],
          ),
          child: Column(
            children: [
              _buildInfoItem(
                icon: Icons.call_rounded,
                label: 'Nomor HP',
                value: _contact.nomorHp,
                color: p.primary,
                soft: p.primarySoft,
                canCopy: true,
              ),
              Divider(height: 1, indent: 76, endIndent: 16, color: p.line),
              _buildInfoItem(
                icon: Icons.alternate_email_rounded,
                label: 'Email',
                value: _contact.email,
                color: context.isDark
                    ? const Color(0xFF34D399)
                    : const Color(0xFF059669),
                soft: context.isDark
                    ? const Color(0xFF0F2E25)
                    : const Color(0xFFD9F7EA),
                canCopy: true,
              ),
              Divider(height: 1, indent: 76, endIndent: 16, color: p.line),
              _buildInfoItem(
                icon: group.icon,
                label: 'Grup Kontak',
                value: _contact.grup,
                color: group.foreground,
                soft: group.soft,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildFavoriteCard(),
        const SizedBox(height: 14),
        TextButton.icon(
          onPressed: _isBusy ? null : _confirmDelete,
          style: TextButton.styleFrom(
            foregroundColor: p.danger,
            backgroundColor: p.dangerSoft.withValues(alpha: 0.6),
            minimumSize: const Size(48, 54),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          icon: _isDeleting
              ? _progressIndicator(p.danger)
              : const Icon(Icons.delete_outline_rounded, size: 20),
          label: Text(_isDeleting ? 'Menghapus...' : 'Hapus Kontak'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return PopScope(
      canPop: !_isBusy,
      child: Scaffold(
        backgroundColor: p.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPadding = constraints.maxWidth < 600
                  ? 20.0
                  : 40.0;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  16,
                  horizontalPadding,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 24),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: _motion(550),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 18 * (1 - value)),
                                child: child,
                              ),
                            );
                          },
                          child: LayoutBuilder(
                            builder: (context, contentConstraints) {
                              final useColumns =
                                  contentConstraints.maxWidth >= 800 &&
                                  MediaQuery.textScalerOf(context).scale(14) <=
                                      20;

                              if (useColumns) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 4, child: _buildProfile()),
                                    const SizedBox(width: 32),
                                    Expanded(flex: 5, child: _buildDetails()),
                                  ],
                                );
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildProfile(),
                                  const SizedBox(height: 28),
                                  _buildDetails(),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 14,
                              color: p.subtle,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Tersimpan di perangkat ini',
                                style: context.text.bodySmall?.copyWith(
                                  color: p.subtle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProfilePatternPainter extends CustomPainter {
  const _ProfilePatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rings = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.12);
    final center = Offset(size.width + 18, 36);

    for (final radius in [72.0, 112.0, 152.0, 192.0]) {
      canvas.drawCircle(center, radius, rings);
    }

    canvas.drawCircle(
      Offset(0, size.height * 0.72),
      110,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );
  }

  @override
  bool shouldRepaint(covariant _ProfilePatternPainter oldDelegate) => false;
}
