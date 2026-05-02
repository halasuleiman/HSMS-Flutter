import 'package:flutter/material.dart';

class RecentNotifications extends StatelessWidget {
  const RecentNotifications({super.key});

  final List<NotificationData> notifications = const [
    NotificationData(
      title: 'Appointment Reminder',
      message: 'You have a virtual consultation with Dr. Smith in 30 minutes',
      time: '30 minutes ago',
      type: 'reminder',
      isUrgent: false,
    ),
    NotificationData(
      title: 'Lab Results Available',
      message: 'New lab results for patient Michael Chen are ready for review',
      time: '2 hours ago',
      type: 'lab',
      isUrgent: true,
    ),
    NotificationData(
      title: 'System Update',
      message: 'New security features have been deployed',
      time: 'Yesterday',
      type: 'system',
      isUrgent: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Notifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            Text(
              'Mark all as read',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF3BC1A8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(milliseconds: 300 + (index * 100)),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(-20 * (1 - value), 0),
                      child: _buildNotificationItem(notifications[index]),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationItem(NotificationData notification) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: notification.isUrgent
                  ? const Color(0xFFEF4444).withOpacity(0.1)
                  : const Color(0xFF3BC1A8).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getIconForType(notification.type),
              size: 18,
              color: notification.isUrgent ? const Color(0xFFEF4444) : const Color(0xFF3BC1A8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: notification.isUrgent ? FontWeight.w700 : FontWeight.w600,
                          color: notification.isUrgent ? const Color(0xFFEF4444) : const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    Text(
                      notification.time,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          if (notification.isUrgent)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'reminder':
        return Icons.alarm;
      case 'lab':
        return Icons.science;
      case 'system':
        return Icons.system_update;
      default:
        return Icons.notifications;
    }
  }
}

class NotificationData {
  final String title;
  final String message;
  final String time;
  final String type;
  final bool isUrgent;

  const NotificationData({
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.isUrgent,
  });
}