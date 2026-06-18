import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum HabitStatusType {
  onTrack,
  needAttention,
}

class HabitDashboardItemModel {
  const HabitDashboardItemModel({
    required this.title,
    required this.weeklyAverage,
    required this.consistencyDays,
    required this.ratioLabel,
    required this.icon,
    required this.status,
  });

  final String title;
  final String weeklyAverage;
  final int consistencyDays;
  final String ratioLabel;
  final IconData icon;
  final HabitStatusType status;

  HabitDashboardItemModel copyWith({
    String? title,
    String? weeklyAverage,
    int? consistencyDays,
    String? ratioLabel,
    IconData? icon,
    HabitStatusType? status,
  }) {
    return HabitDashboardItemModel(
      title: title ?? this.title,
      weeklyAverage: weeklyAverage ?? this.weeklyAverage,
      consistencyDays: consistencyDays ?? this.consistencyDays,
      ratioLabel: ratioLabel ?? this.ratioLabel,
      icon: icon ?? this.icon,
      status: status ?? this.status,
    );
  }
}

class HabitLogFieldModel {
  const HabitLogFieldModel({
    required this.keyName,
    required this.label,
    required this.icon,
    this.placeholder = '',
    this.keyboardType = TextInputType.text,
    this.iconBackgroundColor = const Color(0xFFE6E4FB),
    this.iconColor = const Color(0xFF2563EB),
  });

  final String keyName;
  final String label;
  final IconData icon;
  final String placeholder;
  final TextInputType keyboardType;
  final Color iconBackgroundColor;
  final Color iconColor;
}

class HabitMetricModel {
  const HabitMetricModel({
    required this.title,
    required this.value,
    this.valueColor = const Color(0xFF1F2C3E),
  });

  final String title;
  final String value;
  final Color valueColor;
}

class HabitProfessionNoteModel {
  const HabitProfessionNoteModel({
    required this.note,
    this.providerName = '',
    this.createdAt = '',
  });

  final String note;
  final String providerName;
  final String createdAt;
}

class HabitInsightModel {
  const HabitInsightModel({
    required this.title,
    required this.description,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
    this.footer,
    this.titleColor = const Color(0xFF1F2C3E),
    this.footerColor = const Color(0xFF1F2C3E),
  });

  final String title;
  final String description;
  final Color backgroundColor;
  final Color borderColor;
  final IconData icon;
  final String? footer;
  final Color titleColor;
  final Color footerColor;

  HabitInsightModel copyWith({
    String? title,
    String? description,
    Color? backgroundColor,
    Color? borderColor,
    IconData? icon,
    String? footer,
    Color? titleColor,
    Color? footerColor,
  }) {
    return HabitInsightModel(
      title: title ?? this.title,
      description: description ?? this.description,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      icon: icon ?? this.icon,
      footer: footer ?? this.footer,
      titleColor: titleColor ?? this.titleColor,
      footerColor: footerColor ?? this.footerColor,
    );
  }
}

class HabitDetailModel {
  const HabitDetailModel({
    required this.title,
    required this.icon,
    required this.progressTitle,
    required this.progressSubtitle,
    required this.reportPeriod,
    required this.trendTitle,
    required this.trendSubtitle,
    required this.progressLegend,
    required this.progressMaxY,
    required this.progressPoints,
    required this.targetValue,
    required this.targetNote,
    required this.whyText,
    required this.weeklyAverage,
    required this.consistency,
    required this.daysLogged,
    required this.bestStreak,
    required this.currentTrend,
    required this.logTitle,
    required this.logButtonText,
    required this.detailsActionText,
    required this.progressActionText,
    required this.insight,
    required this.logFields,
    this.coachNote,
    this.proteinPercentages,
    this.carbsPercentages,
    this.fatsPercentages,
    this.professionNotes = const [],
    this.chartLabels = const [],
  });

  final String title;
  final IconData icon;
  final String progressTitle;
  final String progressSubtitle;
  final String reportPeriod;
  final String trendTitle;
  final String trendSubtitle;
  final String progressLegend;
  final double progressMaxY;
  final List<double> progressPoints;
  final String targetValue;
  final String targetNote;
  final String whyText;
  final String weeklyAverage;
  final String consistency;
  final String daysLogged;
  final String bestStreak;
  final String currentTrend;
  final String logTitle;
  final String logButtonText;
  final String detailsActionText;
  final String progressActionText;
  final HabitInsightModel insight;
  final HabitInsightModel? coachNote;
  final List<HabitLogFieldModel> logFields;
  final List<double>? proteinPercentages;
  final List<double>? carbsPercentages;
  final List<double>? fatsPercentages;
  final List<HabitProfessionNoteModel> professionNotes;
  final List<String> chartLabels;

  HabitDetailModel copyWith({
    String? title,
    IconData? icon,
    String? progressTitle,
    String? progressSubtitle,
    String? reportPeriod,
    String? trendTitle,
    String? trendSubtitle,
    String? progressLegend,
    double? progressMaxY,
    List<double>? progressPoints,
    String? targetValue,
    String? targetNote,
    String? whyText,
    String? weeklyAverage,
    String? consistency,
    String? daysLogged,
    String? bestStreak,
    String? currentTrend,
    String? logTitle,
    String? logButtonText,
    String? detailsActionText,
    String? progressActionText,
    HabitInsightModel? insight,
    HabitInsightModel? coachNote,
    List<HabitLogFieldModel>? logFields,
    List<double>? proteinPercentages,
    List<double>? carbsPercentages,
    List<double>? fatsPercentages,
    List<HabitProfessionNoteModel>? professionNotes,
    List<String>? chartLabels,
  }) {
    return HabitDetailModel(
      title: title ?? this.title,
      icon: icon ?? this.icon,
      progressTitle: progressTitle ?? this.progressTitle,
      progressSubtitle: progressSubtitle ?? this.progressSubtitle,
      reportPeriod: reportPeriod ?? this.reportPeriod,
      trendTitle: trendTitle ?? this.trendTitle,
      trendSubtitle: trendSubtitle ?? this.trendSubtitle,
      progressLegend: progressLegend ?? this.progressLegend,
      progressMaxY: progressMaxY ?? this.progressMaxY,
      progressPoints: progressPoints ?? this.progressPoints,
      targetValue: targetValue ?? this.targetValue,
      targetNote: targetNote ?? this.targetNote,
      whyText: whyText ?? this.whyText,
      weeklyAverage: weeklyAverage ?? this.weeklyAverage,
      consistency: consistency ?? this.consistency,
      daysLogged: daysLogged ?? this.daysLogged,
      bestStreak: bestStreak ?? this.bestStreak,
      currentTrend: currentTrend ?? this.currentTrend,
      logTitle: logTitle ?? this.logTitle,
      logButtonText: logButtonText ?? this.logButtonText,
      detailsActionText: detailsActionText ?? this.detailsActionText,
      progressActionText: progressActionText ?? this.progressActionText,
      insight: insight ?? this.insight,
      coachNote: coachNote ?? this.coachNote,
      logFields: logFields ?? this.logFields,
      proteinPercentages: proteinPercentages ?? this.proteinPercentages,
      carbsPercentages: carbsPercentages ?? this.carbsPercentages,
      fatsPercentages: fatsPercentages ?? this.fatsPercentages,
      professionNotes: professionNotes ?? this.professionNotes,
      chartLabels: chartLabels ?? this.chartLabels,
    );
  }
}

class HabitsViewModel {
  const HabitsViewModel({
    required this.habitItems,
    required this.focusTrendText,
    required this.habitDetails,
  });

  final List<HabitDashboardItemModel> habitItems;
  final String focusTrendText;
  final Map<String, HabitDetailModel> habitDetails;

  HabitDetailModel get defaultDetail => habitDetails['Sleep']!;

  String get defaultTarget => defaultDetail.targetValue;
  String get defaultWhyText => defaultDetail.whyText;
  String get weeklyAverage => defaultDetail.weeklyAverage;
  String get consistency => defaultDetail.consistency;
  String get daysLogged => defaultDetail.daysLogged;
  String get bestStreak => defaultDetail.bestStreak;
  String get currentTrend => defaultDetail.currentTrend;
  List<double> get progressPoints => defaultDetail.progressPoints;
  HabitInsightModel get insight => defaultDetail.insight;
  HabitInsightModel? get coachNote => defaultDetail.coachNote;
  List<HabitLogFieldModel> get logFields => defaultDetail.logFields;

  factory HabitsViewModel.empty() {
    return HabitsViewModel(
      habitItems: const [
        HabitDashboardItemModel(
          title: 'Sleep',
          weeklyAverage: '',
          consistencyDays: 0,
          ratioLabel: '',
          icon: Icons.bed_outlined,
          status: HabitStatusType.onTrack,
        ),
        HabitDashboardItemModel(
          title: 'Activity',
          weeklyAverage: '',
          consistencyDays: 0,
          ratioLabel: '',
          icon: LucideIcons.activity,
          status: HabitStatusType.onTrack,
        ),
        HabitDashboardItemModel(
          title: 'Hydration',
          weeklyAverage: '',
          consistencyDays: 0,
          ratioLabel: '',
          icon: Icons.water_drop_outlined,
          status: HabitStatusType.onTrack,
        ),
        HabitDashboardItemModel(
          title: 'Nutrition',
          weeklyAverage: '',
          consistencyDays: 0,
          ratioLabel: '',
          icon: LucideIcons.apple,
          status: HabitStatusType.onTrack,
        ),
        HabitDashboardItemModel(
          title: 'Stress',
          weeklyAverage: '',
          consistencyDays: 0,
          ratioLabel: '',
          icon: Icons.sentiment_neutral,
          status: HabitStatusType.onTrack,
        ),
      ],
      focusTrendText: '',
      habitDetails: {
        'Sleep': _detail(
          title: 'Sleep',
          icon: Icons.bed_outlined,
          progressLegend: 'Hours',
          progressMaxY: 10,
          logFields: const [
            HabitLogFieldModel(
              keyName: 'weight',
              label: 'Weight',
              icon: Icons.monitor_weight_outlined,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'daily_steps',
              label: 'Daily Steps',
              icon: Icons.bolt,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'sleep_hours',
              label: 'Sleep Hours',
              icon: Icons.bed_outlined,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            HabitLogFieldModel(
              keyName: 'water_glasses',
              label: 'Water Ounces',
              icon: Icons.water_drop_outlined,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        'Activity': _detail(
          title: 'Activity',
          icon: LucideIcons.activity,
          progressLegend: 'Steps',
          progressMaxY: 10000,
          logFields: const [
            HabitLogFieldModel(
              keyName: 'daily_steps',
              label: 'Daily Steps',
              icon: Icons.bolt,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'weight',
              label: 'Weight',
              icon: Icons.monitor_weight_outlined,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'sleep_hours',
              label: 'Sleep Hours',
              icon: Icons.bed_outlined,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            HabitLogFieldModel(
              keyName: 'water_glasses',
              label: 'Water Glasses',
              icon: Icons.water_drop_outlined,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        'Hydration': _detail(
          title: 'Hydration',
          icon: Icons.water_drop_outlined,
          progressLegend: 'Glasses',
          progressMaxY: 12,
          logFields: const [
            HabitLogFieldModel(
              keyName: 'daily_steps',
              label: 'Daily Steps',
              icon: Icons.bolt,
              keyboardType: TextInputType.number,
              iconBackgroundColor: Color(0xFFEDE9FE),
              iconColor: Color(0xFF9333EA),
            ),
            HabitLogFieldModel(
              keyName: 'weight',
              label: 'Weight',
              icon: Icons.monitor_weight_outlined,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'sleep_hours',
              label: 'Sleep Hours',
              icon: Icons.bed_outlined,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            HabitLogFieldModel(
              keyName: 'water_glasses',
              label: 'Water Glasses',
              icon: Icons.water_drop_outlined,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        'Nutrition': _detail(
          title: 'Nutrition',
          icon: LucideIcons.apple,
          progressLegend: 'Score',
          progressMaxY: 10,
          proteinPercentages: const [],
          carbsPercentages: const [],
          fatsPercentages: const [],
          logFields: const [
            HabitLogFieldModel(
              keyName: 'meal_balance',
              label: 'Meal Balance',
              icon: Icons.restaurant,
            ),
            HabitLogFieldModel(
              keyName: 'protein_servings',
              label: 'Protein Servings',
              icon: Icons.fitness_center_outlined,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'vegetable_servings',
              label: 'Vegetable Servings',
              icon: Icons.eco_outlined,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'carb_quality',
              label: 'Carb Quality',
              icon: Icons.grain_outlined,
            ),
            HabitLogFieldModel(
              keyName: 'fat_sources',
              label: 'Fat Sources',
              icon: Icons.opacity_outlined,
            ),
          ],
        ),
        'Stress': _detail(
          title: 'Stress',
          icon: Icons.sentiment_neutral,
          progressLegend: 'Score',
          progressMaxY: 10,
          logFields: const [
            HabitLogFieldModel(
              keyName: 'stress_level',
              label: 'Stress Level',
              icon: Icons.self_improvement,
              keyboardType: TextInputType.number,
            ),
            HabitLogFieldModel(
              keyName: 'mood',
              label: 'Mood',
              icon: Icons.sentiment_neutral_outlined,
            ),
            HabitLogFieldModel(
              keyName: 'description',
              label: 'Description',
              icon: Icons.notes_outlined,
            ),
          ],
        ),
      },
    );
  }

  static HabitDetailModel _detail({
    required String title,
    required IconData icon,
    required String progressLegend,
    required double progressMaxY,
    required List<HabitLogFieldModel> logFields,
    List<double>? proteinPercentages,
    List<double>? carbsPercentages,
    List<double>? fatsPercentages,
  }) {
    return HabitDetailModel(
      title: title,
      icon: icon,
      progressTitle: '$title Progress',
      progressSubtitle: '',
      reportPeriod: '',
      trendTitle: '$title Trends',
      trendSubtitle: '',
      progressLegend: progressLegend,
      progressMaxY: progressMaxY,
      progressPoints: const [],
      targetValue: '',
      targetNote: '',
      whyText: '',
      weeklyAverage: '',
      consistency: '',
      daysLogged: '',
      bestStreak: '',
      currentTrend: '',
      logTitle: 'Logging: $title',
      logButtonText: 'Save Today\'s $title',
      detailsActionText: 'Log Today\'s $title',
      progressActionText: 'Log Today\'s $title',
      insight: const HabitInsightModel(
        title: 'BIOVUE INSIGHT',
        description: '',
        backgroundColor: Color(0xFFDDF2F9),
        borderColor: Color(0xFFA7DBF2),
        icon: Icons.lightbulb_outline,
        titleColor: Color(0xFF1C5EF0),
      ),
      coachNote: null,
      logFields: logFields,
      proteinPercentages: proteinPercentages,
      carbsPercentages: carbsPercentages,
      fatsPercentages: fatsPercentages,
      professionNotes: const [],
      chartLabels: const [],
    );
  }
}
