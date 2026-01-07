import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../providers/theme_provider.dart';
import 'dart:math' as math;
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../screens/result_screen.dart';
import 'dart:typed_data';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _progressController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _progressAnimation;
  late Animation<double> _waveAnimation;

  final List<String> _processingSteps = [
    "🚀 Initializing AI model...",
    "👁️ Analyzing your photo...",
    "🎯 Detecting facial features...",
    "✨ Converting to anime style...",
    "🎨 Adding magical touches...",
    "🌟 Finalizing your anime avatar...",
  ];

  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startProcessing();
    });

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _progressController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );

    _waveController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _rotateAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _rotateController, curve: Curves.linear));

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    _waveAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _waveController, curve: Curves.linear));
  }

  void _startProcessing() async {
    final appState = Provider.of<AppState>(context, listen: false);
    _progressController.forward();

    for (int i = 0; i < _processingSteps.length; i++) {
      if (mounted) {
        setState(() => _currentStep = i);
        appState.updateProcessingProgress(
          (i + 1) / _processingSteps.length,
          _processingSteps[i],
        );
        await Future.delayed(const Duration(milliseconds: 1200));
      }
    }

    // After progress steps, send image to Flask API
    if (mounted &&
        appState.selectedImage != null &&
        appState.selectedMode != null) {
      final file = appState.selectedImage!;
      final style = appState.selectedMode!;
      try {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('http://192.168.0.107:5000/convert'),
        );
        request.fields['style'] = style;
        request.files.add(
          await http.MultipartFile.fromPath('image', file.path),
        );
        final streamedResponse = await request.send();
        if (streamedResponse.statusCode == 200) {
          final bytes = await streamedResponse.stream.toBytes();
          final fileBytes = await file.readAsBytes();
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (context) => ResultScreen(
                      originalImage: fileBytes,
                      animeImage: bytes,
                    ),
              ),
            );
          }
        } else {
          _showErrorDialog('Failed to process image. Server error.');
        }
      } catch (e) {
        _showErrorDialog(
          'Failed to connect to server. Please check your network and try again.',
        );
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _progressController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
                themeProvider.isDarkMode
                    ? [const Color(0xFF0F0F23), const Color(0xFF1A1B2E)]
                    : [const Color(0xFF667eea), const Color(0xFF764ba2)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Enhanced Progress Indicator
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    "Processing Step ${_currentStep + 1} of ${_processingSteps.length}",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: List.generate(
                                      _processingSteps.length,
                                      (index) => Expanded(
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 2,
                                          ),
                                          height: 6,
                                          decoration: BoxDecoration(
                                            gradient:
                                                index <= _currentStep
                                                    ? const LinearGradient(
                                                      colors: [
                                                        Colors.white,
                                                        Colors.white70,
                                                      ],
                                                    )
                                                    : null,
                                            color:
                                                index <= _currentStep
                                                    ? null
                                                    : Colors.white.withOpacity(
                                                      0.3,
                                                    ),
                                            borderRadius: BorderRadius.circular(
                                              3,
                                            ),
                                            boxShadow:
                                                index <= _currentStep
                                                    ? [
                                                      BoxShadow(
                                                        color: Colors.white
                                                            .withOpacity(0.5),
                                                        blurRadius: 4,
                                                        offset: const Offset(
                                                          0,
                                                          0,
                                                        ),
                                                      ),
                                                    ]
                                                    : null,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 60),

                            // Enhanced Processing Animation
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                // Outer wave rings
                                ...List.generate(
                                  3,
                                  (index) => _buildWaveRing(index),
                                ),

                                // Rotating outer ring
                                AnimatedBuilder(
                                  animation: _rotateAnimation,
                                  builder: (context, child) {
                                    return Transform.rotate(
                                      angle:
                                          _rotateAnimation.value * 2 * math.pi,
                                      child: Container(
                                        width: 160,
                                        height: 160,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 3,
                                          ),
                                          gradient: const SweepGradient(
                                            colors: [
                                              Colors.white,
                                              Colors.transparent,
                                              Colors.transparent,
                                              Colors.white,
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // Pulsing center with enhanced design
                                AnimatedBuilder(
                                  animation: _pulseAnimation,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _pulseAnimation.value,
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            colors: [
                                              Colors.white,
                                              Colors.white70,
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.white.withOpacity(
                                                0.5,
                                              ),
                                              blurRadius: 20,
                                              offset: const Offset(0, 0),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.auto_fix_high,
                                          color: Color(0xFF667eea),
                                          size: 45,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),

                            const SizedBox(height: 60),

                            // Enhanced Processing Text
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _processingSteps[_currentStep],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Using advanced AI to transform your photo into stunning anime artwork',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: 16,
                                      height: 1.4,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Enhanced Cancel Button
                      Container(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            );
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ),
                          ),
                          child: Text(
                            'Cancel Processing',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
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
    );
  }

  Widget _buildWaveRing(int index) {
    final delay = index * 0.3;
    final size = 200.0 + (index * 40);

    return AnimatedBuilder(
      animation: _waveAnimation,
      builder: (context, child) {
        final progress = (_waveAnimation.value + delay) % 1.0;
        final opacity = (1.0 - progress) * 0.3;
        final scale = 0.5 + (progress * 0.5);

        return Transform.scale(
          scale: scale,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(opacity),
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}
