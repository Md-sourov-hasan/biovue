List<String> normalizeChartLabels(List<String> labels, int targetLength) {
  if (targetLength <= 0) return const [];
  if (labels.isEmpty) {
    return List<String>.generate(targetLength, (index) => '${index + 1}');
  }
  if (labels.length >= targetLength) {
    return labels.take(targetLength).toList();
  }
  final padded = List<String>.from(labels);
  while (padded.length < targetLength) {
    padded.add('${padded.length + 1}');
  }
  return padded;
}

String compactAxisLabel({
  required int index,
  required List<String> labels,
}) {
  if (index < 0 || index >= labels.length) {
    return '';
  }

  final total = labels.length;
  if (total <= 7) {
    return _shortWeekdayLabel(labels[index], fallback: labels[index]);
  }

  if (total <= 31) {
    return '${index + 1}';
  }

  if (total <= 90) {
    if (index == 0 || index == total - 1) {
      return '${index + 1}';
    }

    return ((index + 1) % 5 == 0) ? '${index + 1}' : '';
  }

  if (index == 0 || index == total - 1) {
    return '${index + 1}';
  }

  return ((index + 1) % 10 == 0) ? '${index + 1}' : '';
}

double compactBarWidth(int count) {
  if (count <= 7) return 30;
  if (count <= 14) return 18;
  if (count <= 30) return 8;
  if (count <= 90) return 4;
  return 3;
}

double compactAxisLabelWidth(int count) {
  if (count <= 7) return 36;
  if (count <= 31) return 16;
  if (count <= 90) return 24;
  return 28;
}

String _shortWeekdayLabel(String rawLabel, {required String fallback}) {
  final normalized = rawLabel.trim();
  if (normalized.isEmpty) {
    return fallback;
  }

  final lower = normalized.toLowerCase();
  const weekdayMap = <String, String>{
    'sunday': 'Sun',
    'sun': 'Sun',
    'monday': 'Mon',
    'mon': 'Mon',
    'tuesday': 'Tue',
    'tue': 'Tue',
    'tues': 'Tue',
    'wednesday': 'Wed',
    'wed': 'Wed',
    'thursday': 'Thu',
    'thu': 'Thu',
    'thur': 'Thu',
    'thurs': 'Thu',
    'friday': 'Fri',
    'fri': 'Fri',
    'saturday': 'Sat',
    'sat': 'Sat',
  };

  if (weekdayMap.containsKey(lower)) {
    return weekdayMap[lower]!;
  }

  if (normalized.length <= 3) {
    return normalized;
  }

  return normalized.substring(0, 3);
}
