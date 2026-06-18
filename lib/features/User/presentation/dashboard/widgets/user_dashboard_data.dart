import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class DashboardMiniStat {
  const DashboardMiniStat({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    this.valueColor = const Color(0xFF2A3342),
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color valueColor;
}

class DashboardHealthItem {
  const DashboardHealthItem({
    required this.title,
    required this.value,
    required this.status,
    required this.plan,
    required this.note,
    required this.valueColor,
  });

  final String title;
  final String value;
  final String status;
  final String plan;
  final String note;
  final Color valueColor;
}

class DashboardFocusItem {
  const DashboardFocusItem({
    required this.title,
    required this.description,
    required this.icon,
    this.priority = 'HIGH PRIORITY',
  });

  final String title;
  final String description;
  final IconData icon;
  final String priority;
}

const List<DashboardMiniStat> dashboardMiniStats = [
  DashboardMiniStat(
    title: 'DAYS ACTIVE',
    value: '3/7',
    subtitle: 'On track for your goal',
    icon: Iconsax.calendar_1,
    valueColor: Color(0xFF2A3342),
  ),
  DashboardMiniStat(
    title: 'DATA LOGGED',
    value: '12',
    subtitle: 'Entries this week',
    icon: Iconsax.calendar_1,
    valueColor: Color(0xFF2A3342),
  ),
];

const List<DashboardHealthItem> dashboardHealthItems = [
  DashboardHealthItem(
    title: 'Current Weight',
    value: '204.0',
    status: '+12 above ideal\nBased on standard wellness ranges',
    plan: 'Coach target: 190',
    note: '"Gradual fat loss prioritized over rapid weight drop."',
    valueColor: Color(0xFF22B455),
  ),
  DashboardHealthItem(
    title: 'BMI',
    value: '29.3',
    status:
        'Healthy range: 18.5 - 24.9\nYour BMI is higher than the recommended range',
    plan: 'Coach target: 26.0',
    note: '"Target set based on body composition goals."',
    valueColor: Color(0xFFC8A93C),
  ),
  DashboardHealthItem(
    title: 'Nutrition Quality',
    value: '80/100',
    status: 'Balanced\nyour meals are fueling  you well today',
    plan: '',
    note: '"Improve consistency on weekends"',
    valueColor: Color(0xFF22B455),
  ),
  DashboardHealthItem(
    title: 'Weekly Workouts',
    value: '2 session',
    status: 'Recommended 4-5 session',
    plan: 'Coach Plan : 3-4 session/week',
    note: '"Volume adjusted for recovery"',
    valueColor: Color(0xFFCB2D2D),
  ),
  DashboardHealthItem(
    title: 'Daily Steps',
    value: '2930',
    status: 'Based on current log data',
    plan: 'Coach Plan : 6500 steps',
    note: '"Increase gradually to avoid fatigue."',
    valueColor: Color(0xFFCB2D2D),
  ),
  DashboardHealthItem(
    title: 'Sleep Hours',
    value: '6.5 Hrs',
    status: 'Based on current log data',
    plan: 'Coach Plan : 7.5 - 8 Hrs',
    note: '',
    valueColor: Color(0xFFCB2D2D),
  ),
];

final List<DashboardFocusItem> dashboardFocusItems = [
  DashboardFocusItem(
    title: 'Improve Diet Quality',
    description: '"Based on logged meals and nutrition quality"',
    icon: Iconsax.global_edit,
  ),
  const DashboardFocusItem(
    title: 'Optimize Sleep Duration',
    description: '"Better recovery and mental clarity"',
    icon: Iconsax.calendar_1,
  ),
];
