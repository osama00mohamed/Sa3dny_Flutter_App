import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sa3dny/core/providers/points_provider.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/generated/l10n.dart';

class ProfileViewBody extends StatefulWidget {
  const ProfileViewBody({super.key});

  @override
  State<ProfileViewBody> createState() => _ProfileViewBodyState();
}

class _ProfileViewBodyState extends State<ProfileViewBody> {
  String name = "";
  String email = "";
  String? _imageUrl;
  File? _localImage;
  bool isLoading = true;
  bool isUploading = false;
  String? _customerId;

  static const _bg = Color(0xFFF4F6F8);
  static const _primary = Color(0xFF007052);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final n = await TokenStorage.getName();
    final e = await TokenStorage.getEmail();
    _customerId = await TokenStorage.getUserId();

    if (_customerId != null) {
      try {
        final res = await DioClient.dio.get(
          ApiConstants.customerProfile(_customerId!),
        );
        final data = res.data as Map<String, dynamic>?;
        if (data != null && data['profileImageUrl'] != null) {
          _imageUrl = '${ApiConstants.baseUrl}${data['profileImageUrl']}';
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        name = n ?? "User";
        email = e ?? "—";
        isLoading = false;
      });
      context.read<PointsProvider>().fetchPoints();
    }
  }

  Future<void> _pickAndUploadImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null || _customerId == null) return;

    setState(() {
      _localImage = File(picked.path);
      isUploading = true;
    });

    try {
      final formData = FormData.fromMap({
        'customerId': _customerId,
        'image': await MultipartFile.fromFile(
          picked.path,
          filename: picked.name,
        ),
      });

      final res = await DioClient.dio.post(
        ApiConstants.uploadCustomerProfileImage,
        data: formData,
      );

      final url = res.data['imageUrl'] as String?;
      if (url != null && mounted) {
        setState(() => _imageUrl = '${ApiConstants.baseUrl}$url');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشل رفع الصورة، حاول تاني'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }
    return ColoredBox(
      color: _bg,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────
            _ProfileHeader(
              name: name,
              email: email,
              imageUrl: _imageUrl,
              localImage: _localImage,
              isUploading: isUploading,
              onEditTap: _pickAndUploadImage,
            ),
            const SizedBox(height: 20),

            // ── Points Wallet ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _PointsWallet(),
            ),
            const SizedBox(height: 20),

            // ── Personal Info ────────────────────────────────────────────────
            _CardSection(
              title: S.of(context).personal_info,
              children: [
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: S.of(context).name,
                  value: name,
                ),
                const _RowDivider(),
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: S.of(context).email,
                  value: email,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Settings ─────────────────────────────────────────────────────
            _CardSection(
              title: S.of(context).settings,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: LanguageSwitcherWidget(),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Logout ────────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _LogoutBtn(
                onTap: () async {
                  await TokenStorage.clear();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (_) => false,
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PROFILE HEADER
// ═══════════════════════════════════════════════════════════════════════════
class _ProfileHeader extends StatelessWidget {
  final String name, email;
  final String? imageUrl;
  final File? localImage;
  final bool isUploading;
  final VoidCallback onEditTap;

  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.localImage,
    required this.isUploading,
    required this.onEditTap,
  });

  ImageProvider? get _imageProvider {
    if (localImage != null) return FileImage(localImage!);
    if (imageUrl != null) return NetworkImage(imageUrl!);
    return const AssetImage('assets/images/user.png');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        0,
        MediaQuery.of(context).padding.top + 20,
        0,
        28,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF007052),
                    width: 2.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFF334155),
                  backgroundImage: _imageProvider,
                ),
              ),
              GestureDetector(
                onTap: isUploading ? null : onEditTap,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF007052),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF1E293B),
                      width: 2,
                    ),
                  ),
                  child: isUploading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _PointsWallet extends StatelessWidget {
  static const _tierData = [
    {
      'min': 0,
      'max': 49,
      'label': 'Bronze',
      'icon': Icons.shield_outlined,
      'color': Color(0xFF92400E),
    },
    {
      'min': 50,
      'max': 99,
      'label': 'Silver',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF475569),
    },
    {
      'min': 100,
      'max': 9999,
      'label': 'Gold',
      'icon': Icons.verified_rounded,
      'color': Color(0xFFB45309),
    },
  ];

  Map<String, dynamic> _tier(int pts) {
    for (final t in _tierData.reversed) {
      if (pts >= (t['min'] as int)) return t;
    }
    return _tierData.first;
  }

  int _next(int pts) => pts < 50
      ? 50
      : pts < 100
      ? 100
      : 100;
  double _prog(int pts) => pts < 50
      ? pts / 50
      : pts < 100
      ? (pts - 50) / 50
      : 1.0;
  bool _atMax(int pts) => pts >= 100;
  String _nextLabel(int pts) => pts < 50 ? 'Silver' : 'Gold';

  @override
  Widget build(BuildContext context) {
    return Consumer<PointsProvider>(
      builder: (_, prov, __) {
        final pts = prov.points;
        final tier = _tier(pts);
        final col = tier['color'] as Color;
        final max = _atMax(pts);

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: col.withOpacity(0.25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Tier header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: col.withOpacity(0.07),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(19),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: col.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        tier['icon'] as IconData,
                        color: col,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).membership_level,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          "${tier['label']} Member",
                          style: TextStyle(
                            color: col,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      S.of(context).points_wallet_label,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              // Balance + ring
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    prov.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Color(0xFF007052),
                              strokeWidth: 2.5,
                            ),
                          )
                        : RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "$pts",
                                  style: const TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 52,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: -2,
                                  ),
                                ),
                                TextSpan(
                                  text: "  ${S.of(context).pts_label}",
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                    const Spacer(),
                    SizedBox(
                      width: 58,
                      height: 58,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: _prog(pts),
                            strokeWidth: 5.5,
                            backgroundColor: const Color(0xFFF1F5F9),
                            valueColor: AlwaysStoppedAnimation<Color>(col),
                          ),
                          Icon(tier['icon'] as IconData, color: col, size: 22),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Progress bar
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          max
                              ? S.of(context).max_tier_reached
                              : "${S.of(context).next_level}: ${_nextLabel(pts)}",
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11,
                          ),
                        ),
                        if (!max)
                          Text(
                            "${_next(pts) - pts} ${S.of(context).pts_remaining}",
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _prog(pts),
                        minHeight: 7,
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation<Color>(col),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFF007052,
                    ).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF007052).withOpacity(0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.stars_rounded,
                        color: Color(0xFF007052),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          S.of(context).convertPointsHint,
                          style: const TextStyle(
                            color: Color(0xFF007052),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Footer note
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFF94A3B8),
                        size: 15,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          S.of(context).points_earn_hint,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SECTION CARD
// ═══════════════════════════════════════════════════════════════════════════
class _CardSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _CardSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 10,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// INFO ROW
// ═══════════════════════════════════════════════════════════════════════════
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF007052).withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF007052), size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();
  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    indent: 54,
    endIndent: 0,
    color: Color(0xFFF1F5F9),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// LOGOUT BUTTON
// ═══════════════════════════════════════════════════════════════════════════
class _LogoutBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutBtn({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.shade100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: Colors.red.shade600, size: 20),
            const SizedBox(width: 10),
            Text(
              S.of(context).logout,
              style: TextStyle(
                color: Colors.red.shade600,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
