import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/contact_model.dart';
import '../services/contact_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_avatar.dart';

class ContactFormScreen extends StatefulWidget {
  final Contact? contact;

  const ContactFormScreen({super.key, this.contact});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _nomorController = TextEditingController();
  final _emailController = TextEditingController();

  final ContactStorageService _storage = ContactStorageService();

  final List<String> _groups = ['Keluarga', 'Teman', 'Kampus'];

  String _selectedGroup = 'Teman';
  bool _isFavorite = false;
  bool _isSaving = false;

  bool get _isEditing => widget.contact != null;

  @override
  void initState() {
    super.initState();

    final contact = widget.contact;

    if (contact != null) {
      _namaController.text = contact.nama;
      _nomorController.text = contact.nomorHp;
      _emailController.text = contact.email;

      _selectedGroup = _groups.contains(contact.grup) ? contact.grup : 'Teman';

      _isFavorite = contact.isFavorite;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nomorController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama wajib diisi';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor HP wajib diisi';
    }

    final validPhone = RegExp(r'^[0-9]{10,13}$');

    if (!validPhone.hasMatch(value.trim())) {
      return 'Nomor HP harus 10–13 digit angka';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }

    final validEmail = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!validEmail.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }

    return null;
  }

  Future<void> _saveContact() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final contact = Contact(
        id:
            widget.contact?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        nama: _namaController.text.trim(),
        nomorHp: _nomorController.text.trim(),
        email: _emailController.text.trim(),
        grup: _selectedGroup,
        isFavorite: _isFavorite,
      );

      if (_isEditing) {
        await _storage.updateContact(contact);
      } else {
        await _storage.addContact(contact);
      }

      if (!mounted) return;

      HapticFeedback.mediumImpact();
      Navigator.pop(context, contact);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: context.palette.danger,
          content: Text('Gagal menyimpan kontak: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ───────────────────────── UI ─────────────────────────

  Widget _buildPreview() {
    final p = context.palette;

    return AnimatedBuilder(
      animation: Listenable.merge([_namaController, _nomorController]),
      builder: (context, _) {
        final nama = _namaController.text.trim();
        final nomor = _nomorController.text.trim();

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: p.line),
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: nama.isEmpty
                    ? Container(
                        key: const ValueKey('placeholder'),
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: p.surfaceAlt,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          color: p.subtle,
                          size: 34,
                        ),
                      )
                    : ContactAvatar(
                        key: ValueKey('avatar-$_selectedGroup'),
                        nama: nama,
                        grup: _selectedGroup,
                        size: 68,
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRATINJAU',
                      style: context.text.labelSmall?.copyWith(
                        color: p.subtle,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nama.isEmpty ? 'Nama kontak' : nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge?.copyWith(
                        color: nama.isEmpty ? p.subtle : p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nomor.isEmpty ? '08xx xxxx xxxx' : nomor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedScale(
                scale: _isFavorite ? 1 : 0,
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                child: Icon(Icons.star_rounded, color: p.star, size: 26),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLabel(String title, {String? hint}) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Row(
        children: [
          Text(title, style: context.text.titleSmall?.copyWith(color: p.ink)),
          if (hint != null) ...[
            const Spacer(),
            Text(hint, style: context.text.bodySmall?.copyWith(color: p.subtle)),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: 2),
          Text(subtitle, style: context.text.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildGroupPicker() {
    return Row(
      children: [
        for (var i = 0; i < _groups.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _GroupTile(
              label: _groups[i],
              selected: _groups[i] == _selectedGroup,
              onTap: _isSaving
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedGroup = _groups[i]);
                    },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFavoriteTile() {
    final p = context.palette;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: _isFavorite ? p.starSoft : p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isFavorite ? p.star.withValues(alpha: 0.4) : p.line,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          secondary: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _isFavorite ? p.star : p.starSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.star_rounded,
              color: _isFavorite ? Colors.white : p.star,
            ),
          ),
          title: Text('Jadikan Favorit', style: context.text.titleSmall),
          subtitle: Text(
            'Tampilkan kontak di urutan atas',
            style: context.text.bodySmall,
          ),
          value: _isFavorite,
          activeThumbColor: Colors.white,
          activeTrackColor: p.star,
          onChanged: _isSaving
              ? null
              : (value) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _isFavorite = value;
                  });
                },
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    final p = context.palette;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          if (!_isSaving)
            BoxShadow(
              color: p.primary.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: _isSaving ? null : _saveContact,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: _isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.check_rounded, size: 22),
        label: Text(
          _isSaving
              ? 'Menyimpan...'
              : _isEditing
              ? 'Simpan Perubahan'
              : 'Simpan Kontak',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: IconButton(
              tooltip: 'Kembali',
              onPressed: _isSaving ? null : () => Navigator.maybePop(context),
              style: IconButton.styleFrom(
                backgroundColor: p.surface,
                side: BorderSide(color: p.line),
              ),
              icon: Icon(Icons.arrow_back_rounded, color: p.ink, size: 21),
            ),
          ),
          leadingWidth: 64,
          title: Text(_isEditing ? 'Edit Kontak' : 'Tambah Kontak'),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  _buildPreview(),
                  const SizedBox(height: 28),

                  _buildSectionTitle(
                    _isEditing ? 'Perbarui informasi' : 'Informasi kontak',
                    _isEditing
                        ? 'Ubah data yang diperlukan, lalu simpan.'
                        : 'Lengkapi data di bawah ini.',
                  ),

                  _buildLabel('Nama Lengkap'),
                  TextFormField(
                    controller: _namaController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    style: context.text.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan nama lengkap',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                      counterText: '',
                    ),
                    validator: _validateName,
                  ),

                  const SizedBox(height: 18),

                  _buildLabel('Nomor HP', hint: '10–13 digit'),
                  TextFormField(
                    controller: _nomorController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    style: context.text.bodyLarge?.copyWith(
                      letterSpacing: 0.5,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(13),
                    ],
                    decoration: const InputDecoration(
                      hintText: '08xxxxxxxxxx',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: _validatePhone,
                  ),

                  const SizedBox(height: 18),

                  _buildLabel('Email'),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    style: context.text.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: 'contoh@email.com',
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                    ),
                    validator: _validateEmail,
                  ),

                  const SizedBox(height: 28),

                  _buildSectionTitle(
                    'Grup & preferensi',
                    'Kelompokkan kontak agar mudah dicari.',
                  ),

                  _buildGroupPicker(),

                  const SizedBox(height: 14),

                  _buildFavoriteTile(),

                  const SizedBox(height: 32),

                  _buildSaveButton(),

                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 14, color: p.subtle),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Data tersimpan aman di perangkat ini.',
                          textAlign: TextAlign.center,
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
        ),
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _GroupTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final style = GroupStyle.of(label, Theme.of(context).brightness);
    final duration = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);

    return Semantics(
      button: true,
      selected: selected,
      label: 'Grup $label',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? style.soft : p.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? style.foreground : p.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: duration,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? null : p.surfaceAlt,
                  gradient: selected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: style.gradient,
                        )
                      : null,
                ),
                child: Icon(
                  style.icon,
                  size: 22,
                  color: selected ? Colors.white : p.subtle,
                ),
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? style.foreground : p.muted,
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
