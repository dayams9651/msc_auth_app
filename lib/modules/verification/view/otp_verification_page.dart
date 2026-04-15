import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/modules/dashboard/dashboard_screen.dart';
import 'package:msc_auth_app/modules/signIn/view/login_page.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';
import 'dart:async';

class PrimaryButton extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const PrimaryButton({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1.0,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF4B5EFC),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  int _countdown = 60;
  bool _canResend = false;
  Timer? _timer;

  bool get _isOtpComplete =>
      _controllers.every((c) => c.text.length == 1);

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    setState(() {
      _countdown = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    if (value.length == 1 && index < 3) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Verification',
                style: AppTextStyles.kBody24SemiBoldTextStyle
                    .copyWith(color: AppColors.info60),
              ),
              Text(
                'Enter the code to continue.',
                style: AppTextStyles.kSmall12SemiBoldTextStyle
                    .copyWith(color: AppColors.white60),
              ),

              const SizedBox(height: 40),
              Center(child: _VerificationIllustration()),
              const SizedBox(height: 40),

              Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF555555),
                      height: 1.6,
                    ),
                    children: [
                      TextSpan(
                        text: 'We sent a code to\n',
                        style: AppTextStyles.kSmall12RegularTextStyle,
                      ),
                      TextSpan(
                        text: 'youremail@outlook.com',
                        style: AppTextStyles.kSmall12RegularTextStyle
                            .copyWith(color: AppColors.white60),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Container(
                    width: 58,
                    height: 58,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: false,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFD0D5E8),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFF4B5EFC),
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (value) => _onChanged(value, index),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 36),

              PrimaryButton(
                title: "Continue",
                onTap: _isOtpComplete
                    ? () => Get.to(DashboardPage())
                    : null,
              ),

              const SizedBox(height: 20),

              Center(
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.kSmall10RegularTextStyle.copyWith(
                      color: const Color(0xFF8A8A8A),
                    ),
                    children: [
                      TextSpan(
                        text: "Didn't receive the code? ",
                        style: AppTextStyles.kSmall10RegularTextStyle,
                      ),
                      WidgetSpan(
                        child: GestureDetector(
                          onTap: _canResend ? _startCountdown : null,
                          child: Text(
                            _canResend
                                ? 'Send Again'
                                : 'Send Again (${_countdown}s)',
                            style: AppTextStyles.kSmall10SemiBoldTextStyle
                                .copyWith(
                              color: _canResend
                                  ? AppColors.info60
                                  : AppColors.white60,
                              decoration: _canResend
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Back to Login ──
              Center(
                child: GestureDetector(
                  onTap: () => Get.to(LoginPage()),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back,
                          size: 22, color: AppColors.white80),
                      Text(
                        'Back to log in?',
                        style: AppTextStyles.kSmall12SemiBoldTextStyle
                            .copyWith(color: AppColors.white80),
                      ),
                    ],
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

class _VerificationIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 180,
      child: CustomPaint(painter: _IllustrationPainter()),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blueColor = const Color(0xFF4B5EFC);
    final darkBlue = const Color(0xFF3A4EDB);
    final white = Colors.white;
    final skinColor = const Color(0xFFFFD5B0);
    final darkHair = const Color(0xFF2D2D4E);
    final gray = const Color(0xFFCCCCCC);

    final paint = Paint()..isAntiAlias = true;

    // Envelope body
    final envelopeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(20, 70, 130, 90),
      const Radius.circular(10),
    );
    paint.color = blueColor;
    canvas.drawRRect(envelopeRect, paint);

    // Envelope flap
    final flapPath = Path()
      ..moveTo(20, 70)
      ..lineTo(85, 120)
      ..lineTo(150, 70)
      ..close();
    paint.color = darkBlue;
    canvas.drawPath(flapPath, paint);

    // Envelope fold lines
    final leftFold = Path()
      ..moveTo(20, 160)
      ..lineTo(60, 125);
    paint.color = darkBlue.withOpacity(0.5);
    paint.strokeWidth = 1.5;
    paint.style = PaintingStyle.stroke;
    canvas.drawPath(leftFold, paint);

    final rightFold = Path()
      ..moveTo(150, 160)
      ..lineTo(110, 125);
    canvas.drawPath(rightFold, paint);
    paint.style = PaintingStyle.fill;

    // Document
    final docRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(45, 20, 80, 80),
      const Radius.circular(6),
    );
    paint.color = white;
    canvas.drawRRect(docRect, paint);

    // Document lines
    paint.color = gray;
    paint.strokeWidth = 3;
    paint.style = PaintingStyle.stroke;
    paint.strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(58, 42), const Offset(112, 42), paint);
    canvas.drawLine(const Offset(58, 55), const Offset(112, 55), paint);
    canvas.drawLine(const Offset(58, 68), const Offset(95, 68), paint);
    paint.style = PaintingStyle.fill;

    // Check badge
    paint.color = const Color(0xFF4FCE8A);
    canvas.drawCircle(const Offset(113, 25), 12, paint);
    paint.color = white;
    paint.strokeWidth = 2.5;
    paint.style = PaintingStyle.stroke;
    paint.strokeCap = StrokeCap.round;
    final checkPath = Path()
      ..moveTo(107, 25)
      ..lineTo(111, 30)
      ..lineTo(119, 20);
    canvas.drawPath(checkPath, paint);
    paint.style = PaintingStyle.fill;

    // Head
    paint.color = skinColor;
    canvas.drawCircle(const Offset(178, 72), 16, paint);

    // Hair
    paint.color = darkHair;
    final hairPath = Path()
      ..addOval(Rect.fromCenter(
          center: const Offset(178, 62), width: 32, height: 20));
    canvas.drawPath(hairPath, paint);

    // Body
    paint.color = blueColor;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(161, 90, 34, 50),
      const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, paint);

    // Left arm
    paint.color = skinColor;
    final armPath = Path()
      ..moveTo(161, 100)
      ..quadraticBezierTo(135, 100, 148, 112);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 8;
    paint.strokeCap = StrokeCap.round;
    canvas.drawPath(armPath, paint);
    paint.style = PaintingStyle.fill;

    // Right arm
    paint.color = skinColor;
    final rArmPath = Path()
      ..moveTo(195, 100)
      ..quadraticBezierTo(205, 108, 200, 118);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 8;
    paint.strokeCap = StrokeCap.round;
    canvas.drawPath(rArmPath, paint);
    paint.style = PaintingStyle.fill;

    // Legs
    paint.color = darkHair;
    paint.strokeWidth = 9;
    paint.style = PaintingStyle.stroke;
    paint.strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(170, 140), const Offset(168, 168), paint);
    canvas.drawLine(const Offset(186, 140), const Offset(188, 168), paint);
    paint.style = PaintingStyle.fill;

    // Shoes
    paint.color = darkHair;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(160, 165, 16, 7), const Radius.circular(4)),
        paint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(181, 165, 16, 7), const Radius.circular(4)),
        paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

