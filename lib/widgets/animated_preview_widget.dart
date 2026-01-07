import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedPreviewWidget extends StatefulWidget {
  final void Function(bool complete)? onAnimationComplete;
  const AnimatedPreviewWidget({super.key, this.onAnimationComplete});

  @override
  State<AnimatedPreviewWidget> createState() => _AnimatedPreviewWidgetState();
}

class _AnimatedPreviewWidgetState extends State<AnimatedPreviewWidget>
    with TickerProviderStateMixin {
  late AnimationController _transformController;
  late AnimationController _textController;
  late Animation<double> _transformAnimation;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;

  bool _showAnimeVersion = false;
  bool _showCallToAction = false;

  final String realImage = 'assets/original.jpg';
  final String animeImage = 'assets/anime.jpg';

  @override
  void initState() {
    super.initState();

    _transformController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _transformAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _transformController, curve: Curves.easeInOut),
    );

    _textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeIn));

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    _startAnimation();
  }

  void _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _transformController.forward();
    await Future.delayed(const Duration(milliseconds: 1000));
    setState(() => _showAnimeVersion = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    setState(() => _showCallToAction = true);
    _textController.forward();
    widget.onAnimationComplete?.call(true);
    await Future.delayed(const Duration(milliseconds: 3000));
    _resetAnimation();
  }

  void _resetAnimation() async {
    _textController.reverse();
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() {
      _showCallToAction = false;
      _showAnimeVersion = false;
    });
    _transformController.reset();
    widget.onAnimationComplete?.call(false);
    await Future.delayed(const Duration(milliseconds: 1000));
    _startAnimation();
  }

  @override
  void dispose() {
    _transformController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 600),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ...List.generate(8, (index) => _buildParticle(index)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _buildImageContainer(
                  isOriginal: true,
                  opacity: 1.0,
                  imageUrl: realImage,
                ),
              ),
              AnimatedBuilder(
                animation: _transformAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _transformAnimation.value > 0.2 ? 1.0 : 0.0,
                    child: Transform.scale(
                      scale: 1.0 + (_transformAnimation.value * 0.3),
                      child: Icon(
                        Icons.arrow_forward,
                        color: Color.lerp(
                          const Color(0xFF667eea),
                          Colors.orange,
                          _transformAnimation.value,
                        ),
                        size: 36,
                      ),
                    ),
                  );
                },
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: _transformAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _showAnimeVersion ? 1.0 : 0.0,
                      child: _buildImageContainer(
                        isOriginal: false,
                        opacity: _showAnimeVersion ? 1.0 : 0.0,
                        imageUrl: animeImage,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_showCallToAction)
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _textController,
                builder: (context, child) {
                  return SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textOpacity,
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Many more you can do! Start Creating →",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageContainer({
    required bool isOriginal,
    required double opacity,
    required String imageUrl,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      opacity: opacity,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        width: double.infinity,
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOriginal ? Colors.grey[300]! : const Color(0xFF667eea),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isOriginal ? Colors.grey : const Color(0xFF667eea))
                  .withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Icon(
              isOriginal ? Icons.person : Icons.auto_fix_high,
              color: isOriginal ? Colors.grey[600] : Colors.white,
              size: 32,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParticle(int index) {
    final random = (index * 0.1) % 1.0;
    return AnimatedBuilder(
      animation: _transformController,
      builder: (context, child) {
        final progress = (_transformController.value + random) % 1.0;
        final angle = progress * 2 * math.pi;
        final radius = 50 + (random * 30);
        final x = 150 + math.cos(angle) * radius;
        final y = 100 + math.sin(angle) * radius;
        final opacity = (1.0 - progress) * 0.6;
        return Positioned(
          left: x,
          top: y,
          child: Container(
            width: 4 + (random * 4),
            height: 4 + (random * 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF667eea).withOpacity(opacity),
            ),
          ),
        );
      },
    );
  }
}
