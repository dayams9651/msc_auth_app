import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:get/get.dart';

class QrLoginPage extends StatefulWidget {
  final void Function(String issuer, String email, String secret)? onAccountAdded;

  const QrLoginPage({super.key, this.onAccountAdded});

  @override
  State<QrLoginPage> createState() => _QrLoginPageState();
}

class _QrLoginPageState extends State<QrLoginPage>
    with TickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
    formats: [BarcodeFormat.qrCode],
  );

  _ScanState _scanState = _ScanState.scanning;
  bool _isTorchOn = false;
  bool _isFrontCamera = false;

  String? _errorMessage;

  late final AnimationController _laserController;
  late final AnimationController _pulseController;
  late final AnimationController _successController;
  late final AnimationController _cornerController;

  late final Animation<double> _laserAnim;
  late final Animation<double> _pulseAnim;
  late final Animation<double> _successScaleAnim;
  late final Animation<double> _successFadeAnim;
  late final Animation<double> _cornerAnim;

  @override
  void initState() {
    super.initState();

    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _laserAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _laserController, curve: Curves.easeInOut),
    );

    _cornerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _cornerAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _cornerController, curve: Curves.easeInOut),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _successScaleAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );

    _successFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _successController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _laserController.dispose();
    _pulseController.dispose();
    _successController.dispose();
    _cornerController.dispose();
    super.dispose();
  }

  ({String issuer, String email, String secret})? _parseOtpAuth(String raw) {
    try {
      final uri = Uri.parse(raw);

      if (uri.scheme != 'otpauth' || uri.host != 'totp') return null;

      // Path is /ISSUER:EMAIL  or just /LABEL
      final label = Uri.decodeComponent(uri.path.replaceFirst('/', ''));
      String issuer;
      String email;

      if (label.contains(':')) {
        final parts = label.split(':');
        issuer = parts[0].trim();
        email = parts[1].trim();
      } else {
        issuer = label.trim();
        email = '';
      }

      if (issuer.isEmpty) {
        issuer = uri.queryParameters['issuer'] ?? '';
      }

      final secret = uri.queryParameters['secret'] ?? '';
      if (secret.isEmpty) return null;

      return (issuer: issuer, email: email, secret: secret);
    } catch (_) {
      return null;
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanState != _ScanState.scanning) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    final raw = barcode.rawValue!;

    if (widget.onAccountAdded != null) {
      final parsed = _parseOtpAuth(raw);

      if (parsed == null) {
        HapticFeedback.heavyImpact();
        setState(() => _errorMessage = "Not a valid TOTP QR code.\nPlease scan an authenticator QR.");
        Future.delayed(const Duration(seconds: 3), () {
          if (!mounted) return;
          setState(() => _errorMessage = null);
        });
        return;
      }

      HapticFeedback.mediumImpact();
      _scannerController.stop();
      setState(() {
        _scanState = _ScanState.success;
        _errorMessage = null;
      });
      _successController.forward();

      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        widget.onAccountAdded!(parsed.issuer, parsed.email, parsed.secret);
        Get.back();
      });
      return;
    }

    HapticFeedback.mediumImpact();
    _scannerController.stop();
    setState(() => _scanState = _ScanState.success);
    _successController.forward();

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      Get.back(result: raw);
    });
  }

  Future<void> _toggleTorch() async {
    await _scannerController.toggleTorch();
    setState(() => _isTorchOn = !_isTorchOn);
  }

  Future<void> _switchCamera() async {
    await _scannerController.switchCamera();
    setState(() => _isFrontCamera = !_isFrontCamera);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final Size screen = mq.size;
    final double cutout = (screen.width * 0.70).clamp(230.0, 300.0);
    const double shiftUp = 85.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A14),
        body: Stack(
          children: [
            Positioned.fill(
              child: MobileScanner(
                controller: _scannerController,
                onDetect: _onDetect,
              ),
            ),
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, __) => CustomPaint(
                  painter: _OverlayPainter(
                    scanState: _scanState,
                    pulseValue: _pulseAnim.value,
                    cutoutSize: cutout,
                    verticalShift: -shiftUp,
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: _buildTopBar(),
            ),
            Center(
              child: Transform.translate(
                offset: const Offset(0, -shiftUp),
                child: _buildViewfinder(cutout, screen),
              ),
            ),
            if (_scanState == _ScanState.success)
              Center(
                child: Transform.translate(
                  offset: const Offset(0, -shiftUp),
                  child: SizedBox(
                    width: cutout,
                    height: cutout,
                    child: _buildSuccessBadge(),
                  ),
                ),
              ),
            if (_errorMessage != null)
              Positioned(
                bottom: 120,
                left: 24,
                right: 24,
                child: _buildErrorToast(_errorMessage!),
              ),
            if (_scanState == _ScanState.scanning)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  top: false,
                  child: _buildBottomHint(screen),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorToast(String message) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 16),
          child: child,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFE53935).withOpacity(0.92),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE53935).withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _GlassButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'QR LOGIN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3.5,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 28,
                height: 2,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B85FF), Color(0xFF4ADEDB)],
                  ),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
          const Spacer(),
          _GlassButton(
            icon: _isTorchOn
                ? Icons.flash_on_rounded
                : Icons.flash_off_rounded,
            onTap: _toggleTorch,
            isActive: _isTorchOn,
          ),
        ],
      ),
    );
  }

  Widget _buildViewfinder(double cutout, Size screen) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: cutout,
          height: cutout,
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _cornerAnim,
                builder: (_, __) => CustomPaint(
                  size: Size(cutout, cutout),
                  painter: _CornerPainter(
                    progress: _cornerAnim.value,
                    color: _scanState == _ScanState.success
                        ? const Color(0xFF4ADE80)
                        : _errorMessage != null
                        ? const Color(0xFFE53935)
                        : const Color(0xFF8B85FF),
                  ),
                ),
              ),
              if (_scanState == _ScanState.scanning)
                AnimatedBuilder(
                  animation: _laserAnim,
                  builder: (_, __) => Positioned(
                    top: _laserAnim.value * (cutout - 2),
                    left: 18,
                    right: 18,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            const Color(0xFF8B85FF).withOpacity(0.9),
                            const Color(0xFF4ADEDB),
                            const Color(0xFF8B85FF).withOpacity(0.9),
                            Colors.transparent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8B85FF).withOpacity(0.6),
                            blurRadius: 10,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        if (_scanState == _ScanState.scanning) _buildStatusPill(),
      ],
    );
  }

  Widget _buildStatusPill() {
    return GestureDetector(
      onTap: _switchCamera,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flip_camera_ios_rounded,
                color: Colors.white54, size: 15),
            const SizedBox(width: 6),
            Text(
              _isFrontCamera ? 'Front Camera' : 'Rear Camera',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessBadge() {
    return Center(
      child: AnimatedBuilder(
        animation: _successController,
        builder: (_, __) => Opacity(
          opacity: _successFadeAnim.value,
          child: Transform.scale(
            scale: _successScaleAnim.value,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF4ADE80).withOpacity(0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF4ADE80).withOpacity(0.65),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4ADE80).withOpacity(0.35),
                    blurRadius: 48,
                    spreadRadius: 12,
                  ),
                ],
              ),
              child: const Icon(Icons.check_rounded,
                  color: Color(0xFF4ADE80), size: 52),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomHint(Size screen) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        screen.width * 0.08,
        0,
        screen.width * 0.08,
        20,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(20),
          border:
          Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shield_rounded,
                    color: Color(0xFF4ADEDB), size: 13),
                const SizedBox(width: 6),
                Text(
                  'Encrypted · Secure · Private',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Scan the QR code shown on your\ndesktop browser to log in instantly.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.32),
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ScanState { scanning, success }

class _OverlayPainter extends CustomPainter {
  final _ScanState scanState;
  final double pulseValue;
  final double cutoutSize;
  final double verticalShift;

  const _OverlayPainter({
    required this.scanState,
    required this.pulseValue,
    required this.cutoutSize,
    this.verticalShift = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(
      size.width / 2,
      size.height / 2.08 + verticalShift,
    );

    final Rect cutout = Rect.fromCenter(
      center: center,
      width: cutoutSize,
      height: cutoutSize,
    );
    const double radius = 20;

    final Path path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(cutout, const Radius.circular(radius)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFF0A0A14).withOpacity(0.6),
    );

    if (scanState == _ScanState.scanning) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          cutout.inflate(pulseValue * 7),
          const Radius.circular(radius + 5),
        ),
        Paint()
          ..color = const Color(0xFF8B85FF).withOpacity(pulseValue * 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    if (scanState == _ScanState.success) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            cutout.inflate(10), const Radius.circular(radius + 6)),
        Paint()
          ..color = const Color(0xFF4ADE80).withOpacity(0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_OverlayPainter old) =>
      old.scanState != scanState ||
          old.pulseValue != pulseValue ||
          old.cutoutSize != cutoutSize ||
          old.verticalShift != verticalShift;
}

class _CornerPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _CornerPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const double len = 28;
    const double stroke = 3.5;
    const double r = 10.0;

    final Paint paint = Paint()
      ..color = color.withOpacity(progress)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint glowPaint = Paint()
      ..color = color.withOpacity(progress * 0.38)
      ..strokeWidth = stroke + 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    void drawCorner(Offset origin, double xDir, double yDir) {
      final Path p = Path();
      p.moveTo(origin.dx + xDir * len, origin.dy);
      p.lineTo(origin.dx + xDir * r, origin.dy);
      p.arcToPoint(
        Offset(origin.dx, origin.dy + yDir * r),
        radius: const Radius.circular(r),
        clockwise: xDir == 1 ? yDir == 1 : yDir == -1,
      );
      p.lineTo(origin.dx, origin.dy + yDir * len);
      canvas.drawPath(p, glowPaint);
      canvas.drawPath(p, paint);
    }

    drawCorner(Offset.zero, 1, 1);
    drawCorner(Offset(size.width, 0), -1, 1);
    drawCorner(Offset(0, size.height), 1, -1);
    drawCorner(Offset(size.width, size.height), -1, -1);
  }

  @override
  bool shouldRepaint(_CornerPainter old) =>
      old.progress != progress || old.color != color;
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  const _GlassButton({
    required this.icon,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF8B85FF).withOpacity(0.28)
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isActive
                ? const Color(0xFF8B85FF).withOpacity(0.6)
                : Colors.white.withOpacity(0.14),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          color: isActive ? const Color(0xFF8B85FF) : Colors.white70,
          size: 18,
        ),
      ),
    );
  }
}