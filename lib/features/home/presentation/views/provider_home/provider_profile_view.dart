import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/constants/app_routes.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';
import 'package:sa3dny/generated/l10n.dart';

class ProviderProfileView extends StatefulWidget {
  const ProviderProfileView({super.key});

  @override
  ProviderProfileViewState createState() => ProviderProfileViewState();
}

class ProviderProfileViewState extends State<ProviderProfileView> {
  Map<String, dynamic>? _profile;
  bool    _isLoading  = true;
  bool    _isUploading = false;
  String  _providerId = '';
  File?   _localImage;   
  String? _imageUrl;     

  static const _primary = Color(0xFF007052);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> refresh() => _fetchProfile();

  Future<void> _load() async {
    _providerId = await TokenStorage.getUserId() ?? '';
    await _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final res = await DioClient.dio.get(
        ApiConstants.providerProfile,
        queryParameters: {'providerId': _providerId},
      );
      if (mounted) {
        final data = res.data as Map<String, dynamic>?;
        String? fetchedUrl;
        if (data != null && data['profileImagePath'] != null) {
          fetchedUrl = '${ApiConstants.baseUrl}${data['profileImagePath']}';
        }
        setState(() {
          _profile   = data;
          _imageUrl  = fetchedUrl;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickAndUploadImage() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;

    setState(() {
      _localImage  = File(picked.path);
      _isUploading = true;
    });

    try {
      final formData = FormData.fromMap({
        'providerId': _providerId,
        'image': await MultipartFile.fromFile(
          picked.path,
          filename: picked.name,
        ),
      });

      final res = await DioClient.dio.post(
        ApiConstants.uploadProviderProfileImage,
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
            content:          Text('فشل رفع الصورة، حاول تاني'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _logout() async {
    await TokenStorage.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  ImageProvider get _avatarImage {
    if (_localImage != null) return FileImage(_localImage!);
    if (_imageUrl   != null) return NetworkImage(_imageUrl!);
    return const AssetImage('assets/images/user.png');
  }

  bool get _hasCustomImage => _localImage != null || _imageUrl != null;


  String _getLocalizedGovernorate(String? govKey) {
    if (govKey == null || govKey.isEmpty) return '';
    switch (govKey.trim()) {
      case 'Cairo': return S.of(context).cairo;
      case 'Giza': return S.of(context).giza;
      case 'Alexandria': return S.of(context).alexandria;
      case 'Assiut': return S.of(context).assiut;
      case 'Aswan': return S.of(context).aswan;
      case 'Luxor': return S.of(context).luxor;
      case 'Sohag': return S.of(context).sohag;
      case 'Qena': return S.of(context).qena;
      case 'Minya': return S.of(context).minya;
      case 'Beni Suef': return S.of(context).beniSuef;
      case 'Fayoum': return S.of(context).fayoum;
      case 'Dakahlia': return S.of(context).dakahlia;
      case 'Sharqia': return S.of(context).sharqia;
      case 'Gharbia': return S.of(context).gharbia;
      case 'Monufia': return S.of(context).monufia;
      case 'Qalyubia': return S.of(context).qalyubia;
      case 'Kafr El Sheikh': return S.of(context).kafrElSheikh;
      case 'Beheira': return S.of(context).beheira;
      case 'Damietta': return S.of(context).damietta;
      case 'Port Said': return S.of(context).portSaid;
      case 'Ismailia': return S.of(context).ismailia;
      case 'Suez': return S.of(context).suez;
      case 'North Sinai': return S.of(context).northSinai;
      case 'South Sinai': return S.of(context).southSinai;
      case 'Red Sea': return S.of(context).redSea;
      case 'New Valley': return S.of(context).newValley;
      case 'Matruh': return S.of(context).matruh;
      default: return govKey; 
    }
  }


  String _getLocalizedLocation(String? locKey) {
    if (locKey == null || locKey.isEmpty) return '';
    switch (locKey.trim()) {
      case 'Ferial': return S.of(context).ferial;
      case 'Mousna3 Sayed': return S.of(context).mousna3Sayed;
      case 'Governorate Street': return S.of(context).governorateStreet;
      case 'Libraries': return S.of(context).libraries;
      case 'Asmaa Allah Square': return S.of(context).asmaaAllahSquare;
      case 'Station': return S.of(context).station;
      case 'Fateh': return S.of(context).fateh;
      case 'Hamraa': return S.of(context).hamraa;
      default: return locKey;
    }
  }

 
  String _getLocalizedService(String? serviceKey) {
    if (serviceKey == null || serviceKey.isEmpty) return '';
    switch (serviceKey.trim()) {
      // Home Services
      case 'Cleaning': return S.of(context).cleaning;
      case 'Plumbing': return S.of(context).plumbing;
      case 'Electricity': return S.of(context).electricity;
      case 'Carpentry': return S.of(context).carpentry;
      // Educational Services
      case 'Word / Report': return S.of(context).wordReport;
      case 'Presentation': return S.of(context).presentation;
      case 'Excel': return S.of(context).excel;
      case 'CV Creation': return S.of(context).cvCreation;
      default: return serviceKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _primary))
          : RefreshIndicator(
              color:     _primary,
              onRefresh: _fetchProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(children: [
                  // ── Header ──────────────────────────────────────────────
                  Container(
                    width:  double.infinity,
                    color:  Colors.white,
                    padding: EdgeInsets.only(
                      top:    MediaQuery.of(context).padding.top + 16,
                      bottom: 24,
                    ),
                    child: Column(children: [
                      // Avatar
                      GestureDetector(
                        onTap: _isUploading ? null : _pickAndUploadImage,
                        child: Stack(children: [
                          CircleAvatar(
                            radius:          52,
                            backgroundColor: _primary.withOpacity(0.1),
                            backgroundImage: _hasCustomImage
                                ? _avatarImage
                                : null,
                            child: !_hasCustomImage
                                ? Text(
                                    (_profile?['name']?.toString() ??
                                        '?')[0].toUpperCase(),
                                    style: const TextStyle(
                                      fontSize:   36,
                                      fontWeight: FontWeight.bold,
                                      color:      _primary,
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                  color: _primary,
                                  shape: BoxShape.circle),
                              child: _isUploading
                                  ? const SizedBox(
                                      width:  16,
                                      height: 16,
                                      child:  CircularProgressIndicator(
                                          color:       Colors.white,
                                          strokeWidth: 2))
                                  : const Icon(Icons.camera_alt_rounded,
                                      color: Colors.white, size: 16),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 14),

                      // Name
                      Text(
                        _profile?['name']?.toString() ?? '',
                        style: const TextStyle(
                            fontSize:   22,
                            fontWeight: FontWeight.bold,
                            color:      Colors.black87),
                      ),
                      const SizedBox(height: 4),

                    
                      Text(
                        _getLocalizedService(_profile?['service']?.toString()),
                        style: const TextStyle(
                            fontSize:   14,
                            color:      _primary,
                            fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),

                      // Rating
                      if (_profile?['rate_Provider'] != null)
                        Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text(
                                _profile!['rate_Provider'].toString(),
                                style: const TextStyle(
                                    fontSize:   14,
                                    fontWeight: FontWeight.bold),
                              ),
                            ]),
                    ]),
                  ),

                  const SizedBox(height: 12),

                  // ── Stats ────────────────────────────────────────────────
                  Container(
                    margin:  const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:        Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color:      Colors.black.withOpacity(0.04),
                            blurRadius: 8)
                      ],
                    ),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat(
                            icon:  Icons.local_offer_outlined,
                            label: S.of(context).totalOffers,
                            value: '${_profile?['totalOffers'] ?? 0}',
                          ),
                          _buildStat(
                            icon:  Icons.star_outline_rounded,
                            label: S.of(context).rating,
                            value: _profile?['rate_Provider'] != null
                                ? _profile!['rate_Provider'].toString()
                                : '-',
                          ),
                        ]),
                  ),

                  const SizedBox(height: 12),

                  // ── Info tiles ───────────────────────────────────────────
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color:        Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color:      Colors.black.withOpacity(0.04),
                            blurRadius: 8)
                      ],
                    ),
                    child: Column(children: [
                      _buildInfoTile(Icons.email_outlined,
                          S.of(context).email,
                          _profile?['email']?.toString() ?? ''),
                      _buildInfoTile(Icons.phone_outlined,
                          S.of(context).phone,
                          _profile?['phone']?.toString() ?? ''),
                      
                     
                      _buildInfoTile(Icons.location_on_outlined,
                          S.of(context).governorate,
                          _getLocalizedGovernorate(_profile?['governorate']?.toString())),
                      
                    
                      _buildInfoTile(
                        Icons.place_outlined,
                        S.of(context).yourLocationInAssuit,
                        _getLocalizedLocation(_profile?['locationName']?.toString()),
                        isLast: true,
                      ),
                    ]),
                  ),

                  const SizedBox(height: 12),

                  // ── Language Switcher ────────────────────────────────────
                  Container(
                    margin:  const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color:        Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color:      Colors.black.withOpacity(0.04),
                            blurRadius: 8)
                      ],
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).settings.toUpperCase(),
                            style: const TextStyle(
                                color:         Color(0xFF94A3B8),
                                fontSize:      10,
                                letterSpacing: 1.4,
                                fontWeight:    FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          const LanguageSwitcherWidget(),
                        ]),
                  ),

                  const SizedBox(height: 24),

                  // ── Logout ───────────────────────────────────────────────
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width:  double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout_rounded,
                            color: Colors.red),
                        label: Text(
                          S.of(context).logout,
                          style: const TextStyle(
                              color:      Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize:   15),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: Colors.red, width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String   label,
    required String   value,
  }) {
    return Column(children: [
      Icon(icon, color: _primary, size: 28),
      const SizedBox(height: 6),
      Text(value,
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold)),
      Text(label,
          style: const TextStyle(fontSize: 12, color: Colors.grey)),
    ]);
  }

  Widget _buildInfoTile(
    IconData icon,
    String   label,
    String   value, {
    bool isLast = false,
  }) {
    return Column(children: [
      ListTile(
        leading: Icon(icon, color: _primary, size: 22),
        title: Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value,
            style: const TextStyle(
                fontSize:   14,
                fontWeight: FontWeight.w600,
                color:      Colors.black87)),
      ),
      if (!isLast)
        const Divider(height: 1, indent: 56, endIndent: 16),
    ]);
  }
}