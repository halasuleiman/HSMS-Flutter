import 'package:flutter/material.dart';

class RecentActivity extends StatelessWidget {
  const RecentActivity({super.key});

  final List<ActivityData> activities = const [
    ActivityData(
      title: 'Patient record updated',
      description: 'Sarah Johnson\'s lab results have been added',
      time: '10 minutes ago',
      icon: Icons.assignment_turned_in,
      color: Color(0xFF10B981),
    ),
    ActivityData(
      title: 'Appointment scheduled',
      description: 'New appointment with Michael Chen for tomorrow at 2:00 PM',
      time: '1 hour ago',
      icon: Icons.calendar_today,
      color: Color(0xFF3BC1A8),
    ),
    ActivityData(
      title: 'Message received',
      description: 'Emma Williams sent a message about medication',
      time: '3 hours ago',
      icon: Icons.message,
      color: Color(0xFFF59E0B),
    ),
    ActivityData(
      title: 'Prescription renewed',
      description: 'Prescription for Robert Brown has been renewed',
      time: '5 hours ago',
      icon: Icons.medication,
      color: Color(0xFF005461),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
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
            itemCount: activities.length,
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
                      child: _buildActivityItem(activities[index]),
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

  Widget _buildActivityItem(ActivityData activity) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: activity.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              activity.icon,
              size: 20,
              color: activity.color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.time,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityData {
  final String title;
  final String description;
  final String time;
  final IconData icon;
  final Color color;

  const ActivityData({
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    required this.color,
  });
}