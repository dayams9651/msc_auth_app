
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:base32/base32.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/modules/loginQR/view/login_with_qr_page.dart';
import 'package:msc_auth_app/modules/totop/view/manual_passkey_page.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:otp/otp.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:get_storage/get_storage.dart';


class TotpAccount {
  final String issuer;
  final String email;
  final String secret;

  const TotpAccount({
    required this.issuer,
    required this.email,
    required this.secret,
  });

  String get otpUrl =>
      'otpauth://totp/$issuer:$email?secret=$secret&issuer=$issuer';

  String encode() => '$issuer\x00$email\x00$secret';

  factory TotpAccount.decode(String raw) {
    final parts = raw.split('\x00');
    if (parts.length < 3) throw const FormatException('bad account encoding');
    return TotpAccount(issuer: parts[0], email: parts[1], secret: parts[2]);
  }
}

// ─── RFC 6238 helpers (pure functions, no state) ─────────────────────────────

/// Returns a 6-digit TOTP code string for [secret] at the current time.
String totpCode(String secret) {
  return OTP.generateTOTPCodeString(
    secret,
    DateTime.now().millisecondsSinceEpoch,
    length: 6,
    interval: 30,
    algorithm: Algorithm.SHA1,
    isGoogle: true,
  );
}

/// Formats a 6-char code as "XXX XXX".
String formatCode(String code) {
  if (code.length == 6) return '${code.substring(0, 3)} ${code.substring(3)}';
  return code;
}

/// Seconds remaining in the current 30-second window (1–30).
int secondsLeft() {
  final epoch = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final rem = 30 - (epoch % 30);
  return rem == 0 ? 30 : rem;
}

/// Fraction of the 30-second window remaining (0.0–1.0).
double windowFraction() => secondsLeft() / 30.0;

// ─── Persistence ─────────────────────────────────────────────────────────────
//
// GetStorage is synchronous and is already initialised by calling
//   await GetStorage.init();
// once in main() before runApp().  No async needed at the call sites.

const _kStorageKey = 'totp_accounts_v1';
final _box = GetStorage();

List<TotpAccount> loadAccounts() {
  final raw = _box.read<List>(_kStorageKey);
  if (raw == null) return [];
  return raw
      .map((s) {
    try {
      return TotpAccount.decode(s as String);
    } catch (_) {
      return null;
    }
  })
      .whereType<TotpAccount>()
      .toList();
}

void saveAccounts(List<TotpAccount> accounts) {
  _box.write(_kStorageKey, accounts.map((a) => a.encode()).toList());
}

// ─── Page ────────────────────────────────────────────────────────────────────

class TotpPage extends StatefulWidget {
  const TotpPage({super.key});

  @override
  State<TotpPage> createState() => _TotpPageState();
}

class _TotpPageState extends State<TotpPage>
    with SingleTickerProviderStateMixin {
  // ── state ──
  List<TotpAccount> _accounts = [];
  bool _showOptions = false;
  bool _loading = true;

  // ── animation ──
  // One AnimationController drives the countdown ring smoothly at 60 fps.
  // It runs from 1.0 → 0.0 over the remaining window, then loops.
  late final AnimationController _ringController;

  // ── periodic code refresh ──
  // Codes themselves only change every 30 s, so we just setState once per
  // second to update the display string (cheap).
  Timer? _codeTimer;

  @override
  void initState() {
    super.initState();

    // Ring animation – sync to the real clock window
    _ringController = AnimationController(vsync: this);
    _syncRingToWindow();

    // Refresh codes every second
    _codeTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });

    _loadAccounts();
  }

  /// Restart the ring animation so it is always in phase with the TOTP window.
  void _syncRingToWindow() {
    final frac = windowFraction();
    final remaining = Duration(milliseconds: (frac * 30000).round());
    _ringController.value = frac;
    _ringController.animateTo(
      0.0,
      duration: remaining,
      curve: Curves.linear,
    ).whenComplete(() {
      if (mounted) {
        // Window just rolled over → new code → re-sync
        _ringController.value = 1.0;
        _syncRingToWindow();
      }
    });
  }

  void _loadAccounts() {
    // GetStorage is synchronous — no Future, no loading spinner needed.
    setState(() {
      _accounts = loadAccounts();
      _loading = false;
    });
  }

  // ── account management ──────────────────────────────────────────────────

  void _addAccount({
    required String issuer,
    String email = '',
    String? secret,
  }) {
    final account = TotpAccount(
      issuer: issuer,
      email: email,
      secret: secret ?? _generateSecret(),
    );
    setState(() {
      _accounts.add(account);
      _showOptions = false;
    });
    saveAccounts(_accounts);
  }

  void _removeAccount(int index) {
    setState(() => _accounts.removeAt(index));
    saveAccounts(_accounts);
  }

  String _generateSecret() {
    final rng = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(20, (_) => rng.nextInt(256)),
    );
    return base32.encode(bytes);
  }

  // ── copy ────────────────────────────────────────────────────────────────

  void _copyCode(String formattedCode) {
    final raw = formattedCode.replaceAll(' ', '');
    Clipboard.setData(ClipboardData(text: raw));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Code copied to clipboard'),
          backgroundColor: const Color(0xFF1E88E5),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  // ── bottom sheets ────────────────────────────────────────────────────────

  void _showDeleteConfirmation(int index) {
    final account = _accounts[index];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.delete_outline_rounded,
                      color: Color(0xFFE53935), size: 28),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Remove Account?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 8),
              Text(
                '"${account.issuer}" will be removed from your authenticator.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black45),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _removeAccount(index);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Remove', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQrCode(TotpAccount account) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                account.issuer,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17),
              ),
              if (account.email.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  account.email,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black45),
                ),
              ],
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: QrImageView(
                    data: account.otpUrl,
                    version: QrVersions.auto,
                    size: double.infinity,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Scan this QR code to add the account\nto another authenticator app.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black38),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ── build ────────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _ringController.dispose();
    _codeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('TOTP', style: AppTextStyles.kBody18SemiBoldTextStyle,),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_accounts.isEmpty)
            _buildEmptyState()
          else
            _buildAccountList(),
          if (_showOptions) _buildOptionsOverlay(),
        ],
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.shield_outlined,
                  size: 40, color: Color(0xFF1E88E5)),
            ),
            const SizedBox(height: 24),
            const Text(
              'No accounts yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to scan a QR code or enter\na setup key from any service.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountList() {
    return AnimatedBuilder(
      animation: _ringController,
      builder: (context, _) {
        final sLeft = secondsLeft();
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _accounts.length,
          itemBuilder: (_, i) {
            final acc = _accounts[i];
            final code = formatCode(totpCode(acc.secret));
            return _AccountCard(
              account: acc,
              code: code,
              secondsLeft: sLeft,
              ringProgress: _ringController.value,
              onCopy: () => _copyCode(code),
              onLongPress: () => _showDeleteConfirmation(i),
              onShowQr: () => _showQrCode(acc),
            );
          },
        );
      },
    );
  }

  Widget _buildOptionsOverlay() {
    return GestureDetector(
      onTap: () => setState(() => _showOptions = false),
      child: Container(
        color: Colors.black.withOpacity(0.15),
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 84, right: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _FABOption(
                  icon: Icons.qr_code_scanner,
                  label: 'Scan a QR code',
                  onTap: () {
                    setState(() => _showOptions = false);
                    Get.to(() => QrLoginPage(
                      onAccountAdded: (issuer, email, secret) =>
                          _addAccount(issuer: issuer, email: email, secret: secret),
                    ));
                  },
                ),
                const SizedBox(height: 12),
                _FABOption(
                  icon: Icons.keyboard_alt_outlined,
                  label: 'Enter a setup key',
                  onTap: () {
                    setState(() => _showOptions = false);
                    Get.to(() => ManualPasskeyPage(
                      onAccountAdded: (issuer, secret) =>
                          _addAccount(issuer: issuer, secret: secret),
                    ));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: () => setState(() => _showOptions = !_showOptions),
      backgroundColor: const Color(0xFF1E88E5),
      child: AnimatedRotation(
        turns: _showOptions ? 0.125 : 0,
        duration: const Duration(milliseconds: 200),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}


class _AccountCard extends StatelessWidget {
  final TotpAccount account;
  final String code;
  final int secondsLeft;

  final double ringProgress;
  final VoidCallback onCopy;
  final VoidCallback onLongPress;
  final VoidCallback onShowQr;

  const _AccountCard({
    required this.account,
    required this.code,
    required this.secondsLeft,
    required this.ringProgress,
    required this.onCopy,
    required this.onLongPress,
    required this.onShowQr,
  });

  Color get _timerColor {
    if (secondsLeft <= 5) return const Color(0xFFE53935);
    if (secondsLeft <= 10) return const Color(0xFFFFA726);
    return const Color(0xFF1E88E5);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200, width: 1.5),
        ),
        child: InkWell(
          onTap: onCopy,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                _IssuerAvatar(issuer: account.issuer),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.issuer,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      if (account.email.isNotEmpty)
                        Text(
                          account.email,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 2),
                      Text(
                        code,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          color: _timerColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onShowQr,
                  icon: const Icon(Icons.qr_code_rounded),
                  color: Colors.grey.shade400,
                  iconSize: 22,
                  tooltip: 'Show QR code',
                  splashRadius: 20,
                ),
                const SizedBox(width: 4),
                _CountdownRing(
                  progress: ringProgress,
                  secondsLeft: secondsLeft,
                  color: _timerColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Countdown Ring ───────────────────────────────────────────────────────────

class _CountdownRing extends StatelessWidget {
  final double progress;   // 1.0 → 0.0, drives the arc sweep
  final int secondsLeft;
  final Color color;

  const _CountdownRing({
    required this.progress,
    required this.secondsLeft,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44, height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(44, 44),
            painter: _RingPainter(
              progress: progress,
              color: color,
              trackColor: Colors.grey.shade100,
            ),
          ),
          Text(
            '$secondsLeft',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = (size.width - 5) / 2;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: radius);
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final arcPaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2, 2 * pi, false, trackPaint);
    canvas.drawArc(rect, -pi / 2, 2 * pi * progress, false, arcPaint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

// ─── Issuer Avatar ────────────────────────────────────────────────────────────

class _IssuerAvatar extends StatelessWidget {
  final String issuer;
  const _IssuerAvatar({required this.issuer});

  Color _colorFor(String name) {
    const colors = [
      Color(0xFF1E88E5),
      Color(0xFF43A047),
      Color(0xFFE53935),
      Color(0xFF8E24AA),
      Color(0xFFF4511E),
      Color(0xFF00ACC1),
    ];
    return colors[name.codeUnitAt(0) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(issuer);
    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          issuer.isNotEmpty ? issuer[0].toUpperCase() : '?',
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ─── FAB Option ───────────────────────────────────────────────────────────────

class _FABOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FABOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF1E88E5), size: 20),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}