import 'dart:math' as math;
import 'dart:ui';

// import 'package:audioplayers/audioplayers.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  bool _showGradient = false;
  late Future<String?> _onboardFuture;
  final List<AnimationController> _logoControllers = [];
  late AnimationController _rotationController;
  late AnimationController _circleController;
  String? _initialRoute;
  // final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    // Controller cho hiệu ứng xoay
    _rotationController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

    // Controller cho quả cầu rơi xuống với bounce
    _circleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAnimations();
    });
    _onboardFuture = getItem(KeyStorage.onBoard);

    // Prepare 6 controllers for falling logos
    for (int i = 0; i < 6; i++) {
      _logoControllers.add(AnimationController(vsync: this, duration: const Duration(milliseconds: 250)));
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _circleController.dispose();
    // _audioPlayer.dispose();
    for (final c in _logoControllers) {
      c.dispose();
    }
    super.dispose();
  }

  // Hàm phát âm thanh bounce
  // Future<void> _playBounceSound() async {
  //   try {
  //     // Bạn cần thêm file âm thanh vào assets/sounds/bounce.wav
  //     // Hoặc tạo âm thanh cạch cạch từ code
  //     await _audioPlayer.play(AssetSource('bounce.wav'));
  //   } catch (e) {
  //     print('Error playing sound: $e');
  //   }
  // }

  // Curve tùy chỉnh cho hiệu ứng bounce
  double _bounceEffect(double t) {
    if (t < 0.5) {
      // Rơi xuống nhanh
      return 1 - (1 - t * 2) * (1 - t * 2);
    } else if (t < 0.7) {
      // Bounce lần 1 (cao)
      final bt = (t - 0.5) / 0.2;
      return 1.0 - (math.sin(bt * math.pi) * 0.3);
    } else if (t < 0.85) {
      // Bounce lần 2 (thấp hơn)
      final bt = (t - 0.7) / 0.15;
      return 1.0 - (math.sin(bt * math.pi) * 0.15);
    } else if (t < 0.95) {
      // Bounce lần 3 (rất thấp)
      final bt = (t - 0.85) / 0.1;
      return 1.0 - (math.sin(bt * math.pi) * 0.05);
    } else {
      // Ổn định
      return 1.0;
    }
  }

  Future<void> _playAnimations() async {
    // Bước 1: Hiện và rơi quả cầu xuống
    setState(() {
      _showGradient = true;
    });

    // Animation listener để phát âm thanh khi bounce
    // _circleController.addListener(() {
    //   // final value = _circleController.value;
    //   // Phát âm thanh tại các điểm bounce
    //   // if (value >= 0.5 && value <= 0.51) {
    //   //   _playBounceSound(); // Cạch lần 1
    //   // } else if (value >= 0.7 && value <= 0.71) {
    //   //   _playBounceSound(); // Cạch lần 2
    //   // } else if (value >= 0.85 && value <= 0.86) {
    //   //   _playBounceSound(); // Cạch lần 3
    //   // }
    // });

    await _circleController.forward();

    // Đợi một chút sau khi cầu rơi xong
    await Future.delayed(const Duration(milliseconds: 200));

    // Bước 2: Rơi các logo chữ
    for (var c in _logoControllers) {
      await c.forward();
    }

    if (mounted && _initialRoute != null) {
      debugPrint("Qua");
      Navigator.pushNamedAndRemoveUntil(context, _initialRoute!, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _onboardFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
        }

        final isViewed = snapshot.data == '0';
        final initial = isViewed ? AppRoutes.welcomecomeAuth : AppRoutes.onboarding;
        _initialRoute = initial;

        return Scaffold(
          extendBodyBehindAppBar: true,
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // BACKGROUND + CIRCLE + FALLING LOGOS
                    AnimatedOpacity(
                      opacity: _showGradient ? 1 : 0,
                      duration: 300.milliseconds,
                      curve: Curves.easeInOut,
                      child: Container(
                        alignment: Alignment.center,
                        child:
                            _showGradient
                                ? AnimatedBuilder(
                                  animation: _circleController,
                                  builder: (context, child) {
                                    final t = _circleController.value;
                                    final bounceValue = _bounceEffect(t);
                                    final dy = lerpDouble(-1.5, 0, bounceValue)!;
                                    final scale = lerpDouble(0.3, 1.0, math.min(t * 2, 1.0))!;

                                    // Thêm squash và stretch effect khi chạm đất
                                    double scaleX = 1.0;
                                    double scaleY = 1.0;
                                    if (t >= 0.48 && t <= 0.52) {
                                      scaleX = 1.0 + (0.52 - t) * 0.8;
                                      scaleY = 1.0 - (0.52 - t) * 0.5;
                                    } else if (t >= 0.68 && t <= 0.72) {
                                      scaleX = 1.0 + (0.72 - t) * 0.4;
                                      scaleY = 1.0 - (0.72 - t) * 0.3;
                                    } else if (t >= 0.83 && t <= 0.87) {
                                      scaleX = 1.0 + (0.87 - t) * 0.2;
                                      scaleY = 1.0 - (0.87 - t) * 0.15;
                                    }

                                    return Transform.translate(
                                      offset: Offset(0, dy * 200),
                                      child: Transform.scale(
                                        scale: scale,
                                        child: Transform(
                                          transform: Matrix4.identity()..scale(scaleX, scaleY),
                                          alignment: Alignment.center,
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: EdgeInsets.symmetric(horizontal: 50.w),
                                    width: double.infinity,
                                    child: AnimatedBuilder(
                                      animation: _rotationController,
                                      builder: (context, child) {
                                        final angle = _rotationController.value * 2 * math.pi;
                                        final highlightX = -0.3 + math.cos(angle) * 0.4; // chỉ 1 trục
                                        final highlightY = -0.4;
                                        return Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: RadialGradient(
                                              center: Alignment(highlightX, highlightY),
                                              radius: 0.8,
                                              colors: [
                                                Color(0xffFDB857), // Vàng sáng
                                                Color(0xffFA8214), // Cam chính
                                                Color(0xffFF9F45), // Cam nhạt
                                                Color(0xffE06600), // Cam đậm
                                                Color(0xffFDB857), // Vàng sáng (lặp lại)
                                              ],
                                              stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                                            ),
                                            boxShadow: [
                                              // Shadow chính
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.4),
                                                spreadRadius: 5,
                                                blurRadius: 30,
                                                offset: Offset(10, 15),
                                              ),
                                              // Shadow mềm hơn
                                              BoxShadow(
                                                color: Color(0xffFA8214).withOpacity(0.3),
                                                spreadRadius: 2,
                                                blurRadius: 20,
                                                offset: Offset(0, 5),
                                              ),
                                              // Highlight phản chiếu động
                                              BoxShadow(
                                                color: Colors.white.withOpacity(0.2),
                                                spreadRadius: -10,
                                                blurRadius: 15,
                                                offset: Offset(math.cos(angle) * -5, math.sin(angle) * -5),
                                              ),
                                            ],
                                          ),
                                          padding: EdgeInsets.symmetric(horizontal: 30.w),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: List.generate(
                                              6,
                                              (index) => Expanded(
                                                flex: index == 5 ? 3 : 4,
                                                child: Center(
                                                  child: FallingLogo(
                                                    key: ValueKey('falling-logo-$index'),
                                                    index: index,
                                                    path: "assets/images/logo/logo-${index + 1}.svg",
                                                    controller: _logoControllers[index],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                )
                                : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FallingLogo extends StatefulWidget {
  final String path;
  final int index;
  final AnimationController controller;

  const FallingLogo({super.key, required this.path, required this.index, required this.controller});

  @override
  State<FallingLogo> createState() => _FallingLogoState();
}

class _FallingLogoState extends State<FallingLogo> {
  @override
  Widget build(BuildContext context) {
    final isLastLogo = widget.index == 5;
    final endPosition = isLastLogo ? -0.3 : 0.0;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (_, child) {
        final t = widget.controller.value;
        final dy = lerpDouble(-2, endPosition, t)!;
        final opacity = t;
        return Transform.translate(offset: Offset(0, dy * 100), child: Opacity(opacity: opacity, child: child));
      },
      child: SvgPicture.asset(
        widget.path,
        color: Colors.white,
        height: isLastLogo ? 140.h : 120.h,
        fit: BoxFit.contain,
        alignment: Alignment.center,
      ),
    );
  }
}
