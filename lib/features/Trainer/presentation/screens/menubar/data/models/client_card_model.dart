import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';

class ClientCardResponseModel {
  const ClientCardResponseModel({
    required this.success,
    this.data,
  });

  final bool success;
  final ClientCardDataModel? data;

  factory ClientCardResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawSuccess = json['success'];
    final bool success = rawSuccess is bool
        ? rawSuccess
        : rawSuccess is num
            ? rawSuccess != 0
            : rawSuccess.toString().trim().toLowerCase() == 'true';
    final ClientCardDataModel? data = json['data'] != null
        ? ClientCardDataModel.fromJson(json['data'] as Map<String, dynamic>)
        : null;
    return ClientCardResponseModel(success: success, data: data);
  }
}

class ClientCardDataModel {
  const ClientCardDataModel({
    required this.programName,
    required this.duration,
    required this.primaryGoal,
    required this.intensity,
  });

  final String programName;
  final String duration;
  final String primaryGoal;
  final String intensity;

  factory ClientCardDataModel.fromJson(Map<String, dynamic> json) {
    return ClientCardDataModel(
      programName: (json['program_name'] ?? '').toString().trim(),
      duration: (json['duration'] ?? '').toString().trim(),
      primaryGoal: (json['primary_goal'] ?? '').toString().trim(),
      intensity: (json['intensity'] ?? '').toString().trim(),
    );
  }

  List<SummaryCardData> toSummaryCards() {
    return <SummaryCardData>[
      SummaryCardData(
        title: 'Primary Goal',
        value: primaryGoal.isNotEmpty ? primaryGoal : '--',
        subtitle: '',
      ),
      SummaryCardData(
        title: 'Program Name',
        value: programName.isNotEmpty ? programName : '--',
        subtitle: '',
      ),
      SummaryCardData(
        title: 'Duration',
        value: duration.isNotEmpty ? duration : '--',
        subtitle: '',
      ),
      SummaryCardData(
        title: 'Intensity',
        value: intensity.isNotEmpty ? intensity : '--',
        subtitle: '',
      ),
    ];
  }

  SummaryCardData toProjectionCard() {
    return const SummaryCardData(
      title: 'Projection Usage',
      value: '--',
      subtitle: '--',
    );
  }
}
