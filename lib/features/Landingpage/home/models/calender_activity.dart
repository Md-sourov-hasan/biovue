class CalendarActivity {
  final String title;
  final String clientName;
  final int? clientId;
  final String type;
  final String status;
  final String dateLabel;
  final String timeLabel;
  final DateTime startAt;
  final String avatarAsset;

  const CalendarActivity({
    required this.title,
    required this.clientName,
    this.clientId,
    required this.type,
    required this.status,
    required this.dateLabel,
    required this.timeLabel,
    required this.startAt,
    required this.avatarAsset,
  });
}
