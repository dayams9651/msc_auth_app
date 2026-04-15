import 'package:flutter/material.dart';
import '../../../theme/text_style.dart';
import '../../../theme/theme.dart';

class NotificationDrawerOverlay extends StatelessWidget {
  final Animation<Offset> slideAnimation;
  final Animation<double> fadeAnimation;
  final ValueNotifier<List<Map<String, dynamic>>> notificationsNotifier;
  final VoidCallback onClose;
  final VoidCallback onMarkAllRead;
  final ValueChanged<int> onMarkRead;

  const NotificationDrawerOverlay({
    required this.slideAnimation,
    required this.fadeAnimation,
    required this.notificationsNotifier,
    required this.onClose,
    required this.onMarkAllRead,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    final drawerWidth = MediaQuery.of(context).size.width * 0.82;

    return SafeArea(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            FadeTransition(
              opacity: fadeAnimation,
              child: GestureDetector(
                onTap: onClose,
                child: Container(color: Colors.black.withOpacity(0.45)),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: SlideTransition(
                position: slideAnimation,
                child: Container(
                  width: drawerWidth,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 24,
                        offset: Offset(6, 0), // Adjust shadow for left-side drawer
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
                          decoration: BoxDecoration(
                            color: AppColors.info60,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(20), // Adjust for left-side drawer
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.notifications,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Notifications',
                                style: AppTextStyles.kCaption14SemiBoldTextStyle
                                    .copyWith(color: AppColors.white),
                              ),
                              const Spacer(),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: onClose,
                                child: const Icon(Icons.close,
                                    color: Colors.white, size: 22),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ValueListenableBuilder<
                              List<Map<String, dynamic>>>(
                            valueListenable: notificationsNotifier,
                            builder: (_, notifications, __) {
                              if (notifications.isEmpty) {
                                return const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.notifications_none,
                                          size: 56, color: Colors.grey),
                                      SizedBox(height: 12),
                                      Text('No notifications',
                                          style: TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                                );
                              }
                              return ListView.separated(
                                padding:
                                const EdgeInsets.symmetric(vertical: 8),
                                itemCount: notifications.length,
                                separatorBuilder: (_, __) => const Divider(
                                    height: 1, indent: 16, endIndent: 16),
                                itemBuilder: (context, index) {
                                  final n = notifications[index];
                                  final bool isUnread = !n['isRead'];
                                  return InkWell(
                                    onTap: () => onMarkRead(index),
                                    child: AnimatedContainer(
                                      duration:
                                      const Duration(milliseconds: 200),
                                      color: isUnread
                                          ? AppColors.info60.withOpacity(0.07)
                                          : Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      child: Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: (n['color'] as Color)
                                                  .withOpacity(0.12),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              n['icon'] as IconData,
                                              color: n['color'] as Color,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        n['title'],
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          fontWeight: isUnread
                                                              ? FontWeight.w700
                                                              : FontWeight.w500,
                                                          color: Colors.black87,
                                                        ),
                                                      ),
                                                    ),
                                                    if (isUnread)
                                                      Container(
                                                        width: 8,
                                                        height: 8,
                                                        decoration:
                                                        const BoxDecoration(
                                                          color:
                                                          AppColors.info60,
                                                          shape:
                                                          BoxShape.circle,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  n['message'],
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  n['time'],
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            border: Border(
                                top: BorderSide(color: Color(0xFFEEEEEE))),
                          ),
                          child: TextButton(
                            onPressed: onClose,
                            style: TextButton.styleFrom(
                              backgroundColor:
                              AppColors.info60.withOpacity(0.1),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text(
                              'Close',
                              style: AppTextStyles.kSmall12SemiBoldTextStyle
                                  .copyWith(color: AppColors.info60),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}