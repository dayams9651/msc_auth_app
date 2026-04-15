import 'package:flutter/material.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // Future<void> _launchUrl(String url) async {
  //   final uri = Uri.parse(url);
  //   if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Could not open link')),
  //       );
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white10,
      appBar: AppBar(
        backgroundColor: AppColors.white10,
        elevation: 0,
        centerTitle: true,
        title:  Text(
          'About',
          style: AppTextStyles.kCaption13SemiBoldTextStyle
        ),
      ),
      body: SafeArea(
        top: false,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AppIdentityCard(),
        
                const SizedBox(height: 24),
        
                _SectionCard(
                  children: [
                    _SectionHeader(
                      icon: Icons.info_outline_rounded,
                      label: 'About This App',
                    ),
                    const SizedBox(height: 7),
                     Text(
                      'SecureAuth provides military-grade authentication using QR codes '
                          'and TOTP (Time-based One-Time Passwords). We make protecting your '
                          'accounts simple, fast, and reliable — without ever compromising on security.',
                      style: AppTextStyles.kSmall12RegularTextStyle.copyWith(color: AppColors.white60)
                    ),
                  ],
                ),
        
                const SizedBox(height: 10),
        
                _SectionCard(
                  children: [
                    _SectionHeader(
                      icon: Icons.bolt_rounded,
                      label: 'Key Features',
                    ),
                    const SizedBox(height: 14),
                    _FeatureRow(
                      icon: Icons.qr_code_scanner_rounded,
                      color: const Color(0xFF4361EE),
                      title: 'QR Code Authentication',
                      subtitle: 'Scan to log in instantly and securely',
                    ),
                    _FeatureRow(
                      icon: Icons.timer_rounded,
                      color: const Color(0xFF7209B7),
                      title: 'TOTP Support',
                      subtitle: '6-digit codes that refresh every 30 seconds',
                    ),
                    _FeatureRow(
                      icon: Icons.shield_rounded,
                      color: const Color(0xFF06D6A0),
                      title: 'End-to-End Encryption',
                      subtitle: 'Your data is always encrypted at rest',
                    ),
                    _FeatureRow(
                      icon: Icons.manage_accounts_rounded,
                      color: const Color(0xFFF77F00),
                      title: 'Profile Management',
                      subtitle: 'Update credentials and preferences easily',
                      isLast: true,
                    ),
                  ],
                ),
        
                const SizedBox(height: 16),
        
                // ── Legal & Support ────────────────────────────────────────
                _SectionCard(
                  children: [
                    _SectionHeader(
                      icon: Icons.support_agent_rounded,
                      label: 'Support & Legal',
                    ),
                    const SizedBox(height: 8),
                    _LinkTile(
                      icon: Icons.email_outlined,
                      iconColor: const Color(0xFF4361EE),
                      title: 'Contact Support',
                      subtitle: 'support@secureauth.app',
                      onTap: () => ('mailto:support@secureauth.app'),
                    ),
                    _Divider(),
                    _LinkTile(
                      icon: Icons.privacy_tip_outlined,
                      iconColor: const Color(0xFF7209B7),
                      title: 'Privacy Policy',
                      subtitle: 'How we handle your data',
                      onTap: () =>
                          ('https://secureauth.app/privacy'),
                    ),
                    _Divider(),
                    _LinkTile(
                      icon: Icons.description_outlined,
                      iconColor: const Color(0xFF06D6A0),
                      title: 'Terms & Conditions',
                      subtitle: 'Usage rules and agreements',
                      onTap: () =>
                          ('https://secureauth.app/terms'),
                      isLast: true,
                    ),
                  ],
                ),
        
                const SizedBox(height: 32),
        
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Version 1.0.0 ',
                        style: AppTextStyles.kSmall10SemiBoldTextStyle.copyWith(color: AppColors.white60)
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '© 2026 MsC Authentication App. All rights reserved.',
                        style: AppTextStyles.kSmall10SemiBoldTextStyle.copyWith(color: AppColors.white60)
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppIdentityCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        gradient:  LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F4C81),
            Color(0xFF1A6ABF),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4361EE).withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.lock_rounded,
              size: 34,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SecureAuth',
                  style: AppTextStyles.kBody18RegularTextStyle.copyWith(color: AppColors.white)
                ),
                SizedBox(height: 4),
                Text(
                  'Your trusted authentication companion',
                  style: AppTextStyles.kSmall10RegularTextStyle.copyWith(color: AppColors.white)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final List<Widget> children;
  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.info40),
        const SizedBox(width: 7),
        Text(
          label,
          style: AppTextStyles.kSmall10SemiBoldTextStyle
        ),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool isLast;

  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.kSmall12SemiBoldTextStyle
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.kSmall10RegularTextStyle.copyWith(color: AppColors.white60)
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, color: Colors.grey.shade100, thickness: 1),
      ],
    );
  }
}

class _LinkTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLast;

  const _LinkTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.kSmall12SemiBoldTextStyle
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.kSmall10RegularTextStyle.copyWith(color: AppColors.white60)
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 20, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, color: Colors.grey.shade100, thickness: 1);
  }
}