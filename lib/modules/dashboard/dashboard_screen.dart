import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/modules/about/view/about_page.dart';
import 'package:msc_auth_app/modules/location/controller/location_service_ctrl.dart';
import 'package:msc_auth_app/modules/location/view/loction_prms_dialog_view.dart';
import 'package:msc_auth_app/modules/loginQR/view/login_with_qr_page.dart';
import 'package:msc_auth_app/modules/profile/view/profile_home_screen.dart';
import 'package:msc_auth_app/modules/totop/view/totp_home.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/profile_card_dashboard.dart';
import '../notification/view/noti_drawer_page.dart';
import 'dart:async';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  OverlayEntry? _overlayEntry;
  bool _isDrawerOpen = false;

  final ValueNotifier<List<Map<String, dynamic>>> _notificationsNotifier =
  ValueNotifier([
    {
      'icon': Icons.security,
      'title': 'Security Alert',
      'message': 'New login detected from a new device.',
      'time': '2 min ago',
      'isRead': false,
      'color': Colors.red,
    },
    {
      'icon': Icons.verified_user,
      'title': 'TOTP Verified',
      'message': 'Your TOTP login was successful.',
      'time': '15 min ago',
      'isRead': false,
      'color': Colors.green,
    },
  ]);

  int get _unreadCount =>
      _notificationsNotifier.value.where((n) => !n['isRead']).length;

  StreamSubscription<bool>? _geofenceSubscription;

  bool _geofenceDialogShown = false;

  @override
  void initState() {
    super.initState();

    // Drawer animation setup
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initLocation();
      _startGeofenceListener();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _notificationsNotifier.dispose();
    _overlayEntry?.remove();
    _overlayEntry = null;

    _geofenceSubscription?.cancel();
    GeofenceService.stopMonitoring();

    super.dispose();
  }


  Future<void> _initLocation() async {
    final result = await LocationService.getCurrentLocation();
    if (!mounted) return;
    if (!result.success) {
      _handleLocationFailure(result.failureReason!);
    }
  }

  void _handleLocationFailure(LocationFailureReason reason) {
    switch (reason) {
      case LocationFailureReason.serviceDisabled:
        _showLocationDialog(openSettings: LocationService.openSettings);
        break;
      case LocationFailureReason.permissionDenied:
        _showLocationDialog(openSettings: LocationService.openSettings);
        break;
      case LocationFailureReason.permissionDeniedForever:
        _showLocationDialog(openSettings: LocationService.openAppSettings);
        break;
      case LocationFailureReason.unknown:
        break;
    }
  }

  void _showLocationDialog({required Future<void> Function() openSettings}) {
    LocationPermissionDialog.show(
      context,
      onEnable: () async {
        Navigator.of(context).pop();
        await openSettings();
        await _initLocation();
      },
    );
  }


  /// Subscribes to [GeofenceService.breachStream].
  void _startGeofenceListener() {
    _geofenceSubscription =
        GeofenceService.breachStream.listen((bool breached) {
          if (!mounted) return;

          if (breached && !_geofenceDialogShown) {
            _geofenceDialogShown = true;
            GeofenceBreachDialog.show(context).then((_) {
              if (mounted) setState(() => _geofenceDialogShown = false);
            });

          } else if (!breached && _geofenceDialogShown) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          }
        });
  }


  void _openDrawer() {
    if (_isDrawerOpen) return;
    _isDrawerOpen = true;

    _overlayEntry = OverlayEntry(
      builder: (_) => NotificationDrawerOverlay(
        slideAnimation: _slideAnimation,
        fadeAnimation: _fadeAnimation,
        notificationsNotifier: _notificationsNotifier,
        onClose: _closeDrawer,
        onMarkAllRead: _markAllRead,
        onMarkRead: _markRead,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    _animationController.forward();
  }

  Future<void> _closeDrawer() async {
    if (!_isDrawerOpen) return;
    await _animationController.reverse();
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isDrawerOpen = false;
    if (mounted) setState(() {});
  }

  void _markAllRead() {
    _notificationsNotifier.value = _notificationsNotifier.value
        .map((n) => {...n, 'isRead': true})
        .toList();
    if (mounted) setState(() {});
  }

  void _markRead(int index) {
    final list =
    List<Map<String, dynamic>>.from(_notificationsNotifier.value);
    list[index] = {...list[index], 'isRead': true};
    _notificationsNotifier.value = list;
    if (mounted) setState(() {});
  }


  void _showAuthBottomSheet(String scannedValue) {
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (ctx) => _AuthBottomSheet(
        scannedValue: scannedValue,
        onClose: () => Navigator.of(ctx).pop(),
        onScanAgain: () {
          Navigator.of(ctx).pop();
          _navigateToQrPage();
        },
        onDone: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  Future<void> _navigateToQrPage() async {
    final String? scannedValue = await Get.to(() => const QrLoginPage());
    if (scannedValue != null && scannedValue.isNotEmpty && mounted) {
      await Future.delayed(const Duration(milliseconds: 300));
      _showAuthBottomSheet(scannedValue);
    }
  }


  Future<bool?> showLogOutConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                height: 80,
                width: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.logout,
                      size: 55,
                      color: AppColors.white100,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Oh no! You're leaving...\nAre you sure?",
                textAlign: TextAlign.center,
                style: AppTextStyles.kCaption14RegularTextStyle,
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.info40,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    "Naah, Just Kidding",
                    style: AppTextStyles.kCaption13SemiBoldTextStyle,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.info40,
                    side: BorderSide(color: AppColors.info40, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    "Yes, Log Me Out",
                    style: AppTextStyles.kCaption13SemiBoldTextStyle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F4C81),
                  Color(0xFF1A6ABF),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    // Notification bell
                    GestureDetector(
                      onTap: _openDrawer,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                          if (_unreadCount > 0)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF6C63FF),
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$_unreadCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'DASHBOARD',
                      style: AppTextStyles.kBody18SemiBoldTextStyle
                          .copyWith(color: Colors.white),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () async {
                        final confirmed =
                        await showLogOutConfirmation(context);
                        if (confirmed == true && mounted) {
                          // TODO: perform logout
                        }
                      },
                      icon: const Icon(
                        Icons.logout,
                        size: 30,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Profile card hero area
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        height: 100,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF0F4C81),
                              Color(0xFF1A6ABF),
                            ],
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(24),
                            bottomRight: Radius.circular(24),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 16,
                        left: 20,
                        right: 20,
                        child: ProfileCard(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 80),

                  // Dashboard grid
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.1,
                      children: [
                        DashboardCard(
                          icon: Icons.qr_code,
                          label: 'LogIn with QR',
                          onTap: _navigateToQrPage,
                        ),
                        DashboardCard(
                          icon: Icons.lock_outline,
                          label: 'TOTP',
                          onTap: () => Get.to(TotpPage()),
                        ),
                        DashboardCard(
                          icon: Icons.person_outline,
                          label: 'Profile',
                          onTap: () => Get.to(ProfileHomeScreen()),
                        ),
                        DashboardCard(
                          icon: Icons.info_outline,
                          label: 'About',
                          onTap: () => Get.to(AboutPage()),
                        ),
                      ],
                    ),
                  ),


                  const _MscFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _MscFooter extends StatelessWidget {
  const _MscFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 45, bottom: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(
            indent: 40,
            endIndent: 40,
            color: Colors.grey.shade300,
            thickness: 1,
          ),
          const SizedBox(height: 10),
          Text(
            'Developed By MsCorpres Automation',
            textAlign: TextAlign.center,
            style: AppTextStyles.kSmall10SemiBoldTextStyle
                .copyWith(color: AppColors.white60),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
class _AuthBottomSheet extends StatefulWidget {
  final String? scannedValue;
  final VoidCallback onClose;
  final VoidCallback onScanAgain;
  final VoidCallback onDone;

  const _AuthBottomSheet({
    required this.scannedValue,
    required this.onClose,
    required this.onScanAgain,
    required this.onDone,
  });

  @override
  State<_AuthBottomSheet> createState() => _AuthBottomSheetState();
}

class _AuthBottomSheetState extends State<_AuthBottomSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _iconScaleAnim;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnim = CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
    ));

    _iconScaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
      ),
    );

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final Size screen = mq.size;
    final EdgeInsets safePadding = mq.padding;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          constraints: BoxConstraints(maxHeight: screen.height * 0.72),
          decoration: const BoxDecoration(
            color: Color(0xFF12121F),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle + close button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 16, 0),
                child: Row(
                  children: [
                    const SizedBox(width: 36),
                    Expanded(
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.onClose,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.12),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white.withOpacity(0.55),
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable content
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    screen.width * 0.06,
                    16,
                    screen.width * 0.06,
                    safePadding.bottom + 20,
                  ),
                  child: Column(
                    children: [
                      // Animated success icon
                      AnimatedBuilder(
                        animation: _iconScaleAnim,
                        builder: (_, __) => Transform.scale(
                          scale: _iconScaleAnim.value,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 112,
                                height: 112,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      const Color(0xFF4ADE80).withOpacity(0.22),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF4ADE80),
                                      Color(0xFF22C9A0),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4ADE80)
                                          .withOpacity(0.4),
                                      blurRadius: 32,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.verified_user_rounded,
                                  color: Colors.white,
                                  size: 38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Authentication\nSuccessful',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          height: 1.22,
                          letterSpacing: -0.4,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'You are now securely logged in to your account.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 22),

                      _InfoTile(
                        icon: Icons.qr_code_2_rounded,
                        iconColor: const Color(0xFF4ADEDB),
                        label: 'QR Token',
                        value: widget.scannedValue != null
                            ? (widget.scannedValue!.length > 34
                            ? '${widget.scannedValue!.substring(0, 34)}…'
                            : widget.scannedValue!)
                            : '—',
                        isMonospace: true,
                      ),

                      const SizedBox(height: 10),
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
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isMonospace;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.isMonospace = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.38),
                    fontSize: 10.5,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    fontFamily: isMonospace ? 'monospace' : null,
                    letterSpacing: isMonospace ? 0.3 : 0.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}