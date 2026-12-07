import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'transaction_list_page.dart';
import 'your_reward_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _authService = AuthService();
  final _supabase = Supabase.instance.client;

  bool _isLoggingOut = false;
  bool _isLoadingStats = true;
  double _totalDepositKg = 0;
  int _coinsBalance = 0;
  int _claimedVoucherCount = 0;

  static const _primaryGreen = Color(0xFF2E8540);
  static const _statGreen = Color(0xFF1F8A4C);
  static const _coinGold = Color(0xFFD49B1A);
  static const _bgLight = Color(0xFFF5F6F7);
  static const _cardSurface = Color(0xFFFFFFFF);
  static const _statBg = Color(0xFFF1F5F8);
  static const _iconTileBg = Color(0xFFEFF3F6);
  static const _textDark = Color(0xFF1A202C);
  static const _textMuted = Color(0xFF6B7280);
  static const _logoutBg = Color(0xFFF8E5E5);
  static const _logoutRed = Color(0xFFD64545);
  static const _coinAssetPath = 'assets/images/orgle_coin.png';
  static const _appVersion = 'v2.4.0';

  @override
  void initState() {
    super.initState();
    _loadProfileStats();
  }

  Future<void> _loadProfileStats() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _totalDepositKg = 0;
          _coinsBalance = 0;
          _claimedVoucherCount = 0;
          _isLoadingStats = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() => _isLoadingStats = true);
    }

    double depositKg = 0;
    int coins = 0;
    int claimedCount = 0;
    bool foundCoinRow = false;

    for (final col in ['user_id', 'id_user', 'id']) {
      if (foundCoinRow) break;
      try {
        final rows = await _supabase
            .from('coins')
            .select()
            .eq(col, user.id)
            .limit(1);
        final list = List.from(rows);
        if (list.isNotEmpty) {
          final row = list.first;
          final rawCoin = row['balance'] ??
              row['coins'] ??
              row['total_coins'] ??
              row['amount'] ??
              row['points'] ??
              0;
          coins = rawCoin is num
              ? rawCoin.round()
              : (int.tryParse(rawCoin.toString()) ?? 0);
          foundCoinRow = true;
        }
      } catch (_) {
        // Coba nama kolom berikutnya
      }
    }

    try {
      final redeemedRows = await _supabase
          .from('redeem_vouchers')
          .select('id')
          .eq('id_user', user.id);
      claimedCount = List.from(redeemedRows).length;
    } catch (_) {
      // Biarkan nilai default jika tabel belum ada
    }

    try {
      final depositRows = await _supabase
          .from('deposit')
          .select('id, estimate_weight, status')
          .eq('id_user', user.id);
      final deposits = List.from(depositRows);

      final validDeposits = deposits.where((d) {
        final st = (d['status'] ?? '').toString().toLowerCase();
        return st != 'cancelled' && st != 'rejected' && st != 'expired';
      }).toList();

      final validIds = validDeposits.map((d) => d['id'].toString()).toList();
      final actualByDeposit = <String, double>{};

      if (validIds.isNotEmpty) {
        final details = await _supabase
            .from('detail_deposit')
            .select('id_deposit, actual_weight')
            .inFilter('id_deposit', validIds);

        for (final det in List.from(details)) {
          final depId = det['id_deposit']?.toString();
          final rawAct = det['actual_weight'];
          if (depId != null && rawAct != null) {
            final parsed = rawAct is num
                ? rawAct.toDouble()
                : double.tryParse(rawAct.toString());
            if (parsed != null) {
              actualByDeposit[depId] = parsed;
            }
          }
        }
      }

      for (final d in validDeposits) {
        final id = d['id'].toString();
        if (actualByDeposit.containsKey(id)) {
          depositKg += actualByDeposit[id]!;
        } else {
          final rawEst = d['estimate_weight'] ?? 0;
          depositKg += rawEst is num
              ? rawEst.toDouble()
              : (double.tryParse(rawEst.toString()) ?? 0);
        }
      }
    } catch (_) {
      // Biarkan nilai default jika query deposit gagal
    }

    if (!mounted) return;
    setState(() {
      _totalDepositKg = depositKg;
      _coinsBalance = coins;
      _claimedVoucherCount = claimedCount;
      _isLoadingStats = false;
    });
  }

  String _formatDepositKg(double kg) {
    return kg == kg.roundToDouble() ? '${kg.toInt()}' : kg.toStringAsFixed(1);
  }

  String _formatThousands(int value) {
    final str = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  Future<void> _handleEditProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final currentName = (user.userMetadata?['nama'] as String?) ?? '';
    final controller = TextEditingController(text: currentName);

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profil'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newName == null || newName.isEmpty) return;

    try {
      await _supabase.auth.updateUser(
        UserAttributes(data: {'nama': newName}),
      );
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui profil: $e')),
      );
    }
  }

  Future<void> _handleDeleteAccountPrompt() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pusat Akun'),
        content: const Text(
          'Untuk penghapusan akun secara permanen dan pembersihan data terkait, silakan hubungi tim dukungan Scanik melalui email resmi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAboutAppDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tentang Scanik'),
        content: const Text(
          'Scanik — Aplikasi sirkular organik ($_appVersion).\nKelola setoran organik, pantau koin, dan tukarkan voucher reward.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _logoutRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoggingOut = true);
    try {
      await _authService.signOut();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal logout: $e'),
          backgroundColor: _logoutRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _supabase.auth.currentUser;
    final email = user?.email ?? '-';
    final nama = (user?.userMetadata?['nama'] as String?) ?? 'Pengguna';
    final avatarUrl = user?.userMetadata?['avatar_url'] as String?;

    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: RefreshIndicator(
          color: _primaryGreen,
          onRefresh: _loadProfileStats,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHeroCard(
                  nama: nama,
                  email: email,
                  avatarUrl: avatarUrl,
                ),
                const SizedBox(height: 22),

                _buildSectionLabel('AKUN & RIWAYAT'),
                const SizedBox(height: 10),
                _buildMenuCard(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profil',
                  subtitle: 'Informasi pribadi & biodata',
                  onTap: _handleEditProfile,
                ),
                const SizedBox(height: 10),
                _buildMenuCard(
                  icon: Icons.receipt_long_outlined,
                  title: 'Riwayat Aktivitas',
                  subtitle: 'Log deposit & pembelian voucher',
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const TransactionListPage(showBackButton: true),
                      ),
                    );
                    _loadProfileStats();
                  },
                ),
                const SizedBox(height: 22),

                _buildSectionLabel('BANTUAN & INFORMASI'),
                const SizedBox(height: 10),
                _buildMenuCard(
                  icon: Icons.verified_user_outlined,
                  title: 'Pusat Akun',
                  subtitle: 'Hapus Akun',
                  onTap: _handleDeleteAccountPrompt,
                ),
                const SizedBox(height: 10),
                _buildMenuCard(
                  icon: Icons.info_outline_rounded,
                  title: 'Tentang Scanik',
                  subtitle: 'Aplikasi sirkular organik • $_appVersion',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7ECF0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      _appVersion,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4A5568),
                      ),
                    ),
                  ),
                  onTap: _showAboutAppDialog,
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: Material(
                    color: _logoutBg,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _isLoggingOut ? null : _handleLogout,
                      child: Center(
                        child: _isLoggingOut
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: _logoutRed,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.logout_rounded,
                                    color: _logoutRed,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Log Out',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: _logoutRed,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                const Center(
                  child: Text(
                    'Scanik © 2025',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8A94A6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeroCard({
    required String nama,
    required String email,
    String? avatarUrl,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF6FBF7),
            Color(0xFFE6F6EC),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: const Color(0xFFDCE8DF),
                    backgroundImage:
                        (avatarUrl != null && avatarUrl.isNotEmpty)
                            ? NetworkImage(avatarUrl)
                            : null,
                    child: (avatarUrl == null || avatarUrl.isEmpty)
                        ? const Icon(
                            Icons.person_rounded,
                            size: 38,
                            color: _primaryGreen,
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _handleEditProfile,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: _primaryGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  label: 'Total Deposit',
                  valueWidget: _isLoadingStats
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _statGreen,
                          ),
                        )
                      : RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${_formatDepositKg(_totalDepositKg)} ',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _statGreen,
                                ),
                              ),
                              const TextSpan(
                                text: 'kg',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: _statGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatBox(
                  label: 'Coins',
                  valueWidget: _isLoadingStats
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _coinGold,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              _coinAssetPath,
                              width: 17,
                              height: 17,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.circle,
                                size: 16,
                                color: _coinGold,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                _formatThousands(_coinsBalance),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _coinGold,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatBox(
                  label: 'Voucher',
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const YourRewardPage(),
                      ),
                    );
                    _loadProfileStats();
                  },
                  valueWidget: _isLoadingStats
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _textDark,
                          ),
                        )
                      : RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$_claimedVoucherCount ',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _textDark,
                                ),
                              ),
                              const TextSpan(
                                text: 'Claim',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: Color(0xFF5A6577),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _iconTileBg,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF5A6577),
            size: 22,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: _textDark,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: _textMuted,
            ),
          ),
        ),
        trailing: trailing ??
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF9AA5B4),
              size: 22,
            ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    required Widget valueWidget,
    VoidCallback? onTap,
  }) {
    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: _statBg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 6),
          valueWidget,
        ],
      ),
    );

    if (onTap == null) return content;

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: content,
    );
  }
}