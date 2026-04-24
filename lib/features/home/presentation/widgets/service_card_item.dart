import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:sa3dny/generated/l10n.dart';
import 'package:video_player/video_player.dart';

class ServiceCardItem extends StatefulWidget {
  final String title;
  final String description;
  final String mediaPath;
  final bool isComingSoon;
  final double rating;
  final int totalOrders;
  final VoidCallback? onTap;

  const ServiceCardItem({
    super.key,
    required this.title,
    required this.description,
    required this.mediaPath,
    this.isComingSoon = false,
    this.rating = 0.0,
    this.totalOrders = 0,
    this.onTap, // استدعاء الدالة في الـ Constructor
  });

  @override
  State<ServiceCardItem> createState() => _ServiceCardItemState();
}

class _ServiceCardItemState extends State<ServiceCardItem> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    _controller = VideoPlayerController.asset(widget.mediaPath);

    _controller!
        .initialize()
        .then((_) {
          if (mounted) {
            _controller?.setLooping(true);
            _controller?.setVolume(0);

            setState(() {
              _isInitialized = true;
            });

            _controller?.play();

            _controller?.addListener(() {
              if (_controller != null &&
                  _controller!.value.position >= _controller!.value.duration) {
                _controller?.seekTo(Duration.zero);
                _controller?.play();
              }
            });
          }
        })
        .catchError((e) {
          debugPrint("Video Error: $e");
          return null;
        });
  }

  @override
  void dispose() {
    _controller?.removeListener(() {});
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isComingSoon ? null : widget.onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: const Color(0xFF007052),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              if (_isInitialized && _controller != null)
                AspectRatio(
                  aspectRatio: 9 / 9,
                  child: VideoPlayer(_controller!),
                )
              else
                const AspectRatio(
                  aspectRatio: 9 / 9,
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),

              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 15,
                left: 15,
                right: 15,
                child: Column(
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    ServiceStatsWidget(
                      rating: widget.rating,
                      orders: widget.totalOrders,
                    ),
                  ],
                ),
              ),

              if (widget.isComingSoon) _buildComingSoon(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComingSoon() {
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          color: Colors.black.withOpacity(0.4),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.red.shade800,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                S.of(context).comingSoon,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ServiceStatsWidget extends StatelessWidget {
  final double rating;
  final int orders;
  const ServiceStatsWidget({
    super.key,
    required this.rating,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
          const SizedBox(width: 4),
          Text(
            rating.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(
            "+$orders",
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
