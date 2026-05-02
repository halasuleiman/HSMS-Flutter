import 'package:flutter/material.dart';

class PatientsSection extends StatelessWidget {
  const PatientsSection({super.key});

  final List<PatientData> patients = const [
    PatientData(
      name: 'Sarah Johnson',
      age: 45,
      lastVisit: '2 days ago',
      status: 'Critical',
      statusColor: Color(0xFFEF4444),
      condition: 'Post-surgery follow-up',
      avatarColor: Color(0xFF005461),
    ),
    PatientData(
      name: 'Michael Chen',
      age: 62,
      lastVisit: '5 days ago',
      status: 'Stable',
      statusColor: Color(0xFF10B981),
      condition: 'Routine check-up',
      avatarColor: Color(0xFF0C7779),
    ),
    PatientData(
      name: 'Emma Williams',
      age: 34,
      lastVisit: '1 week ago',
      status: 'Improving',
      statusColor: Color(0xFF3BC1A8),
      condition: 'Physical therapy',
      avatarColor: Color(0xFF249E94),
    ),
    PatientData(
      name: 'Robert Brown',
      age: 78,
      lastVisit: 'Yesterday',
      status: 'Under Observation',
      statusColor: Color(0xFFF59E0B),
      condition: 'Cardiac evaluation',
      avatarColor: Color(0xFF005461),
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
              'Recent Patients',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            Text(
              'View All',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF3BC1A8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: patients.length,
          itemBuilder: (context, index) {
            return TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: Duration(milliseconds: 300 + (index * 100)),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(-20 * (1 - value), 0),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildPatientCard(patients[index]),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPatientCard(PatientData patient) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: patient.avatarColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                patient.name[0],
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: patient.avatarColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      patient.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: patient.statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        patient.status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: patient.statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  patient.condition,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 12, color: Color(0xFF9CA3AF)),
                    const SizedBox(width: 4),
                    Text(
                      '${patient.age} years • Last visit: ${patient.lastVisit}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF3BC1A8).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Color(0xFF3BC1A8),
            ),
          ),
        ],
      ),
    );
  }
}

class PatientData {
  final String name;
  final int age;
  final String lastVisit;
  final String status;
  final Color statusColor;
  final String condition;
  final Color avatarColor;

  const PatientData({
    required this.name,
    required this.age,
    required this.lastVisit,
    required this.status,
    required this.statusColor,
    required this.condition,
    required this.avatarColor,
  });
}