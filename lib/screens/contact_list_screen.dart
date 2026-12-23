import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../models/contact_model.dart';
import '../services/contact_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/contact_avatar.dart';
import '../widgets/contact_card.dart';
import 'contact_detail_screen.dart';
import 'contact_form_screen.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  static const double _maxContentWidth = 760;
  static const double _minBodyHeight = 260;

  final ContactStorageService _storage = ContactStorageService();

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  List<Contact> _contacts = [];

  String _selectedGroup = 'Semua';
  bool _isLoading = true;
  bool _isSavingFavorite = false;
  bool _fabExtended = true;
  bool _listScrolled = false;

  final List<String> _groups = ['Semua', 'Keluarga', 'Teman', 'Kampus'];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _searchFocus.addListener(_onSearchChanged);
    _loadContacts();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchFocus.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  void _showMessage(String message, {SnackBarAction? action, IconData? icon}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          action: action,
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

  Future<void> _loadContacts() async {
    if (_isSavingFavorite) return;

    setState(() {
      _isLoading = _contacts.isEmpty;
    });

    try {
      final data = await _storage.getContacts();

      if (!mounted) return;

      setState(() {
        _contacts = data;
      });
    } catch (e) {
      _showMessage('Gagal memuat kontak: $e', icon: Icons.error_rounded);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<Contact> get _filteredContacts {
    final keyword = _searchController.text.trim().toLowerCase();

    final result = _contacts.where((contact) {
      final matchesName = contact.nama.toLowerCase().contains(keyword);

      final matchesPhone = contact.nomorHp.contains(keyword);

      final matchesGroup =
          _selectedGroup == 'Semua' || contact.grup == _selectedGroup;

      return (matchesName || matchesPhone) && matchesGroup;
    }).toList();

    result.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }

      final byName = a.nama.toLowerCase().compareTo(b.nama.toLowerCase());

      if (byName != 0) return byName;

      return a.id.compareTo(b.id);
    });

    return result;
  }

  int get _favoriteCount => _contacts.where((c) => c.isFavorite).length;

  int _countFor(String group) => group == 'Semua'
      ? _contacts.length
      : _contacts.where((c) => c.grup == group).length;

  bool get _hasActiveFilter =>
      _searchController.text.trim().isNotEmpty || _selectedGroup != 'Semua';

  void _resetFilter() {
    _searchController.clear();
    _searchFocus.unfocus();
    setState(() => _selectedGroup = 'Semua');
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  Future<void> _toggleFavorite(Contact contact) async {
    if (_isSavingFavorite || _isLoading) return;

    final index = _contacts.indexWhere((item) => item.id == contact.id);

    if (index == -1) return;

    final previousContact = _contacts[index];

    HapticFeedback.lightImpact();

    setState(() {
      _isSavingFavorite = true;
      _contacts[index] = previousContact.copyWith(
        isFavorite: !previousContact.isFavorite,
      );
    });

    try {
      await _storage.toggleFavorite(contact.id);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        final rollbackIndex = _contacts.indexWhere(
          (item) => item.id == contact.id,
        );

        if (rollbackIndex != -1) {
          _contacts[rollbackIndex] = previousContact;
        }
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

  /// Dipanggil setelah kartu digeser & konfirmasi hapus disetujui.
  Future<void> _deleteWithUndo(Contact contact) async {
    setState(() {
      _contacts.removeWhere((c) => c.id == contact.id);
    });

    try {
      await _storage.deleteContact(contact.id);

      _showMessage(
        '"${contact.nama}" dihapus',
        icon: Icons.delete_rounded,
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () async {
            try {
              await _storage.addContact(contact);
            } catch (_) {
              // Kontak mungkin sudah dipulihkan sebelumnya.
            }
            await _loadContacts();
          },
        ),
      );
    } catch (e) {
      _showMessage('Gagal menghapus kontak: $e', icon: Icons.error_rounded);
      await _loadContacts();
    }
  }

  Future<void> _openAddContact() async {
    if (_isLoading || _isSavingFavorite) return;

    _searchFocus.unfocus();

    final result = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (context) => const ContactFormScreen()),
    );

    if (!mounted) return;

    await _loadContacts();

    if (result != null && mounted) {
      _showMessage('Kontak berhasil ditambahkan');
    }
  }

  Future<void> _openDetail(Contact contact) async {
    if (_isLoading || _isSavingFavorite) return;

    _searchFocus.unfocus();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContactDetailScreen(contact: contact),
      ),
    );

    if (!mounted) return;

    await _loadContacts();
  }

  bool _onScroll(UserScrollNotification notification) {
    // Hanya ikuti guliran halaman, bukan guliran filter grup.
    if (notification.depth != 0) return false;

    final direction = notification.direction;
    final atTop = notification.metrics.pixels <= 24;
    final shouldExtend = atTop || direction == ScrollDirection.forward;
    final shouldCollapse = !atTop && direction == ScrollDirection.reverse;

    if (shouldExtend && !_fabExtended) {
      setState(() => _fabExtended = true);
    } else if (shouldCollapse && _fabExtended) {
      setState(() => _fabExtended = false);
    }
    return false;
  }

  /// Menampilkan garis di bawah kolom pencarian saat daftar digulir.
  bool _onListScroll(ScrollNotification notification) {
    final scrolled = notification.metrics.pixels > 0;
    if (scrolled != _listScrolled) {
      setState(() => _listScrolled = scrolled);
    }
    return false;
  }

  // ───────────────────────── UI ─────────────────────────

  PreferredSizeWidget _buildAppBar({required bool compact}) {
    final p = context.palette;
    final width = MediaQuery.sizeOf(context).width;

    // Sejajarkan AppBar dengan isi halaman pada layar lebar.
    final side = width > _maxContentWidth
        ? (width - _maxContentWidth) / 2 + 20
        : 20.0;

    // AppBar membatasi pembesaran teks judul sampai 1,34 kali.
    final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      1.34,
    );

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: (compact ? 8 : 16) + 60 * textScale,
      titleSpacing: side,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$_greeting 👋',
            style: context.text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text('Buku Kontak', style: context.text.headlineMedium),
        ],
      ),
      actions: [
        _CircleIconButton(
          tooltip: context.isDark ? 'Mode terang' : 'Mode gelap',
          icon: context.isDark
              ? Icons.light_mode_rounded
              : Icons.dark_mode_rounded,
          onPressed: () => ContactBookApp.toggleTheme(context),
          color: p.ink,
        ),
        const SizedBox(width: 8),
        _CircleIconButton(
          tooltip: 'Muat ulang kontak',
          icon: Icons.refresh_rounded,
          onPressed: _isLoading || _isSavingFavorite ? null : _loadContacts,
          color: p.ink,
        ),
        SizedBox(width: side),
      ],
    );
  }

  Widget _buildStatsCard({required bool compact}) {
    final p = context.palette;
    final previews = [
      ..._contacts.where((c) => c.isFavorite),
      ..._contacts.where((c) => !c.isFavorite),
    ].take(3).toList();

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.heroGradient,
        ),
        boxShadow: [
          BoxShadow(
            color: p.heroGradient[1].withValues(alpha: 0.35),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _OrbPainter())),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 18 : 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL KONTAK',
                            style: context.text.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: 4),
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0,
                              end: _contacts.length.toDouble(),
                            ),
                            duration: context.reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) => Text(
                              '${value.round()}',
                              style: context.text.displaySmall?.copyWith(
                                color: Colors.white,
                                fontSize: compact ? 40 : 48,
                                height: 1.05,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (previews.isNotEmpty) _AvatarStack(contacts: previews),
                  ],
                ),
                SizedBox(height: compact ? 14 : 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _GlassStat(
                      icon: Icons.star_rounded,
                      label: '$_favoriteCount Favorit',
                      iconColor: const Color(0xFFFDE68A),
                    ),
                    for (final g in _groups.skip(1))
                      _GlassStat(
                        icon: GroupStyle.of(g, Brightness.light).icon,
                        label: '${_countFor(g)} $g',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final p = context.palette;
    final focused = _searchFocus.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          if (focused)
            BoxShadow(
              color: p.primary.withValues(alpha: 0.18),
              blurRadius: 0,
              spreadRadius: 4,
            ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        textInputAction: TextInputAction.search,
        style: context.text.bodyLarge,
        onTapOutside: (_) => _searchFocus.unfocus(),
        decoration: InputDecoration(
          hintText: 'Cari nama atau nomor HP...',
          prefixIcon: const Icon(Icons.search_rounded),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: p.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: p.primary, width: 1.5),
          ),
          suffixIcon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: _searchController.text.isEmpty
                ? const SizedBox.shrink(key: ValueKey('empty'))
                : IconButton(
                    key: const ValueKey('clear'),
                    tooltip: 'Hapus pencarian',
                    onPressed: _searchController.clear,
                    icon: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: p.surfaceAlt,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close_rounded, size: 16, color: p.muted),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final group in _groups)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterPill(
                label: group,
                count: _countFor(group),
                icon: group == 'Semua'
                    ? Icons.apps_rounded
                    : GroupStyle.of(group, Theme.of(context).brightness).icon,
                selected: group == _selectedGroup,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedGroup = group);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count, {IconData? icon}) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: p.star),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(title, style: context.text.titleMedium)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: context.text.labelMedium?.copyWith(color: p.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(Contact contact, int index) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Entrance(
        index: index,
        child: Dismissible(
          key: ValueKey('dismiss-${contact.id}'),
          background: _SwipeBackground(
            alignment: Alignment.centerLeft,
            color: p.starSoft,
            foreground: p.star,
            icon: contact.isFavorite
                ? Icons.star_outline_rounded
                : Icons.star_rounded,
            label: contact.isFavorite ? 'Batal favorit' : 'Favorit',
          ),
          secondaryBackground: _SwipeBackground(
            alignment: Alignment.centerRight,
            color: p.dangerSoft,
            foreground: p.danger,
            icon: Icons.delete_rounded,
            label: 'Hapus',
          ),
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              _toggleFavorite(contact);
              return false;
            }
            HapticFeedback.mediumImpact();
            return showConfirmDeleteDialog(context, contact.nama);
          },
          onDismissed: (_) => _deleteWithUndo(contact),
          child: ContactCard(
            key: ValueKey(contact.id),
            contact: contact,
            favoriteEnabled: !_isSavingFavorite,
            onTap: () => _openDetail(contact),
            onFavorite: () => _toggleFavorite(contact),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    final p = context.palette;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: p.background,
        border: Border(
          bottom: BorderSide(
            color: _listScrolled ? p.line : p.line.withValues(alpha: 0),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSearchField(),
          const SizedBox(height: 12),
          _buildGroupFilter(),
        ],
      ),
    );
  }

  /// Daftar kontak: favorit di atas, lalu kontak lainnya.
  Widget _buildContactList(List<Contact> filtered) {
    final favorites = filtered.where((c) => c.isFavorite).toList();
    final others = filtered.where((c) => !c.isFavorite).toList();

    // Berisi judul bagian (record) dan kontak secara berurutan.
    final entries = <Object>[
      if (favorites.isNotEmpty) ...[
        ('Favorit', favorites.length, Icons.star_rounded),
        ...favorites,
      ],
      if (others.isNotEmpty) ...[
        ('Daftar Kontak', others.length, null),
        ...others,
      ],
    ];

    final int itemCount;
    if (_isLoading) {
      itemCount = 5; // kartu kerangka saat memuat
    } else if (entries.isEmpty) {
      itemCount = 1; // pesan daftar kosong
    } else {
      itemCount = entries.length;
    }

    return ListView.builder(
      primary: true,
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
      itemCount: itemCount,
      findChildIndexCallback: (key) {
        if (_isLoading || key is! ValueKey<String>) return null;
        final i = entries.indexWhere(
          (e) => e is Contact && 'item-${e.id}' == key.value,
        );
        return i == -1 ? null : i;
      },
      itemBuilder: (context, i) {
        if (_isLoading) return const _SkeletonCard();

        if (entries.isEmpty) {
          return _EmptyState(
            noResults: _contacts.isNotEmpty && _hasActiveFilter,
            onAdd: _openAddContact,
            onReset: _resetFilter,
          );
        }

        final entry = entries[i];
        if (entry is Contact) {
          return KeyedSubtree(
            key: ValueKey('item-${entry.id}'),
            child: _buildContactItem(entry, i),
          );
        }
        final (title, count, icon) = entry as (String, int, IconData?);
        return _buildSectionHeader(title, count, icon: icon);
      },
    );
  }

  Widget _buildFab() {
    final p = context.palette;
    final disabled = _isLoading || _isSavingFavorite;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: p.primary.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: AnimatedSize(
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: FloatingActionButton.extended(
          onPressed: disabled ? null : _openAddContact,
          isExtended: _fabExtended,
          tooltip: _fabExtended ? null : 'Tambah Kontak',
          extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Tambah Kontak'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final filtered = _filteredContacts;
    final compact = MediaQuery.sizeOf(context).height < 700;

    return Scaffold(
      appBar: _buildAppBar(compact: compact),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: NotificationListener<UserScrollNotification>(
              onNotification: _onScroll,
              // Kartu statistik ikut tergulir, sedangkan kolom pencarian
              // tetap terlihat di atas daftar.
              child: NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, compact ? 8 : 14, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: _buildStatsCard(compact: compact),
                    ),
                  ),
                ],
                body: LayoutBuilder(
                  builder: (context, constraints) => ClipRect(
                    // Tinggi minimum mencegah overflow di layar pendek.
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: 0,
                      maxHeight: constraints.maxHeight < _minBodyHeight
                          ? _minBodyHeight
                          : constraints.maxHeight,
                      child: Column(
                        children: [
                          _buildSearchHeader(),
                          Expanded(
                            child: NotificationListener<ScrollNotification>(
                              onNotification: _onListScroll,
                              child: RefreshIndicator(
                                onRefresh: _loadContacts,
                                color: p.primary,
                                backgroundColor: p.surface,
                                child: _buildContactList(filtered),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: _buildFab(),
    );
  }
}

// ───────────────────────── Komponen pendukung ─────────────────────────

class _CircleIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;

  const _CircleIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: p.surface,
        foregroundColor: color,
        minimumSize: const Size(46, 46),
        side: BorderSide(color: p.line),
      ),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => RotationTransition(
          turns: Tween(begin: 0.6, end: 1.0).animate(anim),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Icon(icon, key: ValueKey(icon), size: 21),
      ),
    );
  }
}

class _GlassStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;

  const _GlassStat({
    required this.icon,
    required this.label,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: kFontFamily,
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  final List<Contact> contacts;

  const _AvatarStack({required this.contacts});

  @override
  Widget build(BuildContext context) {
    const size = 40.0;
    const overlap = 14.0;

    return SizedBox(
      width: size + (contacts.length - 1) * (size - overlap),
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < contacts.length; i++)
            Positioned(
              left: i * (size - overlap),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 2,
                  ),
                ),
                child: ContactAvatar(
                  nama: contacts[i].nama,
                  grup: contacts[i].grup,
                  size: size - 4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? p.background : p.muted;
    final duration = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.fromLTRB(12, 9, 9, 9),
          decoration: BoxDecoration(
            color: selected ? p.ink : p.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: selected ? p.ink : p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? p.background : p.subtle),
              const SizedBox(width: 6),
              AnimatedDefaultTextStyle(
                duration: duration,
                style: TextStyle(
                  fontFamily: kFontFamily,
                  color: selected ? p.background : fg,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
                child: Text(label),
              ),
              const SizedBox(width: 6),
              AnimatedContainer(
                duration: duration,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? p.background.withValues(alpha: 0.18)
                      : p.surfaceAlt,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    color: selected ? p.background : p.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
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

class _SwipeBackground extends StatelessWidget {
  final Alignment alignment;
  final Color color;
  final Color foreground;
  final IconData icon;
  final String label;

  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment == Alignment.centerLeft;
    final children = [
      Icon(icon, color: foreground, size: 24),
      const SizedBox(width: 8),
      Text(
        label,
        style: TextStyle(
          fontFamily: kFontFamily,
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: isLeft ? children : children.reversed.toList(),
      ),
    );
  }
}

/// Animasi masuk bertahap (fade + slide) untuk item daftar.
class _Entrance extends StatelessWidget {
  final int index;
  final Widget child;

  const _Entrance({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;

    final delay = (index.clamp(0, 8)) * 55;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + delay),
      curve: Interval(
        delay / (380 + delay),
        1,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(140, 14),
              const SizedBox(height: 8),
              bar(100, 11),
              const SizedBox(height: 8),
              bar(64, 18),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool noResults;
  final VoidCallback onAdd;
  final VoidCallback onReset;

  const _EmptyState({
    required this.noResults,
    required this.onAdd,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 24),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 500),
        curve: Curves.easeOutBack,
        builder: (context, v, child) => Opacity(
          opacity: v.clamp(0, 1),
          child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: p.primarySoft.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: p.heroGradient.take(2).toList(),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: p.primary.withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      noResults
                          ? Icons.search_off_rounded
                          : Icons.person_add_alt_1_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              noResults ? 'Kontak Tidak Ditemukan' : 'Belum Ada Kontak',
              textAlign: TextAlign.center,
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                noResults
                    ? 'Coba kata kunci lain atau ubah filter grup.'
                    : 'Simpan nomor orang-orang terdekatmu agar selalu mudah dihubungi.',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
            ),
            const SizedBox(height: 20),
            if (noResults)
              OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
                label: const Text('Reset pencarian'),
              )
            else
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                ),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('Tambah kontak pertama'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ornamen lingkaran lembut di kartu statistik.
class _OrbPainter extends CustomPainter {
  const _OrbPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(Offset(size.width * 0.92, -10), 90, fill);
    canvas.drawCircle(
      Offset(size.width * 0.6, size.height + 30),
      70,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.12);
    canvas.drawCircle(Offset(size.width * 0.92, -10), 130, ring);
    canvas.drawCircle(Offset(size.width * 0.92, -10), 170, ring);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) => false;
}
