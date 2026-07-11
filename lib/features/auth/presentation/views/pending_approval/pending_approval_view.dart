import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/constants/app_routes.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';

class PendingApprovalView extends StatefulWidget {
  final String email;
  const PendingApprovalView({super.key, required this.email});

  @override
  State<PendingApprovalView> createState() => _PendingApprovalViewState();
}

class _PendingApprovalViewState extends State<PendingApprovalView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double>   _scaleAnim;
  late final Animation<double>   _fadeAnim;

  Timer? _pollingTimer;
  bool   _isApproved = false;
  bool   _isChecking = false;

 
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _fadeAnim  = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _startPolling();
  }

  void _startPolling() {
    _checkStatus();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _checkStatus(),
    );
  }

  Future<void> _checkStatus() async {
    if (_isChecking || _isApproved) return;
    _isChecking = true;
    try {
      final response = await DioClient.dio.get(
        ApiConstants.checkProviderStatus,
        queryParameters: {'email': widget.email},
      );
      final status = response.data['status']?.toString();
      if (status == 'Approved' && mounted) {
        _pollingTimer?.cancel();
        setState(() => _isApproved = true);
        _controller.reset();
        _controller.forward();
      }
    } on DioException catch (e) {
      debugPrint('=== CHECK STATUS ERROR: ${e.response?.data} ===');
    } finally {
      _isChecking = false;
    }
  }

  
  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).pressAgainToExit),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return false; // متقفلش
    }
    
    SystemNavigator.pop();
    return false;
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop, // 
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: _isApproved
                          ? const Color(0xFF007052).withOpacity(0.15)
                          : const Color(0xFF007052).withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isApproved
                          ? Icons.check_circle_rounded
                          : Icons.hourglass_top_rounded,
                      size: 65,
                      color: const Color(0xFF007052),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

               
                FadeTransition(
                  opacity: _fadeAnim,
                  child: Text(
                    _isApproved
                        ? S.of(context).approvedTitle
                        : S.of(context).pendingApprovalTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF007052),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                
                FadeTransition(
                  opacity: _fadeAnim,
                  child: Text(
                    _isApproved
                        ? S.of(context).approvedMessage
                        : S.of(context).pendingApprovalMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black54,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                
                if (!_isApproved) ...[
                  const _PulsingDots(),
                  const SizedBox(height: 16),
                  Text(
                    S.of(context).waitingForAdmin,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black38,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                       
                        await TokenStorage.clearPendingProviderEmail();
                        if (!mounted) return;
                        Navigator.pushReplacementNamed(
                            context, AppRoutes.login);
                      },
                      icon: const Icon(Icons.login_rounded,
                          color: Colors.white),
                      label: Text(
                        S.of(context).loginNow,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007052),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Pulsing Dots ───────────────────────────────────────────────────────────────
class _PulsingDots extends StatefulWidget {
  const _PulsingDots();

  @override
  State<_PulsingDots> createState() => _PulsingDotsState();
}

class _PulsingDotsState extends State<_PulsingDots>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>>   _anims;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (i) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 600)),
    );
    _anims = _controllers
        .map((c) => Tween<double>(begin: 0.3, end: 1.0).animate(
            CurvedAnimation(parent: c, curve: Curves.easeInOut)))
        .toList();

    for (var i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 200), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: FadeTransition(
            opacity: _anims[i],
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Color(0xFF007052),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      }),
    );
  }
}