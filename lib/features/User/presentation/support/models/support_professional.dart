class SupportProfessional {
  const SupportProfessional({
    required this.id,
    required this.name,
    required this.role,
    required this.imageAsset,
    required this.rating,
    required this.quote,
    required this.priorityLabel,
    required this.priorityIsHigh,
    required this.isConnected,
    required this.specialties,
    required this.coachActions,
  });

  final String id;
  final String name;
  final String role;
  final String imageAsset;
  final String rating;
  final String quote;
  final String priorityLabel;
  final bool priorityIsHigh;
  final bool isConnected;
  final List<String> specialties;
  final List<String> coachActions;
}

class SupportHabitPlan {
  const SupportHabitPlan({
    required this.title,
    required this.target,
    required this.timeframe,
    required this.trainerNote,
    required this.progressLabel,
    required this.progressValue,
    required this.loggedDaysText,
  });

  final String title;
  final String target;
  final String timeframe;
  final String trainerNote;
  final String progressLabel;
  final double progressValue;
  final String loggedDaysText;
}

class SupportData {
  static const List<SupportProfessional> recommended = <SupportProfessional>[
    SupportProfessional(
      id: 'sarah',
      name: 'Sarah Jenkins, RD',
      role: 'NUTRITION COACH',
      imageAsset: '',
      rating: '4.9',
      quote:
          'Suggested due to irregular micronutrient variety and energy spikes in your nutritional data.',
      priorityLabel: 'HIGH PRIORITY',
      priorityIsHigh: true,
      isConnected: true,
      specialties: <String>[
        'Fat loss',
        'Strength',
        'Habit building',
        'Nutrition guidance',
      ],
      coachActions: <String>[
        'Set personalized goals',
        'Monitor your progress',
        'Provide weekly guidance',
        'Adjust targets based on your data',
      ],
    ),
    SupportProfessional(
      id: 'david',
      name: 'David Aris',
      role: 'WELLNESS COACH',
      imageAsset: '',
      rating: '4.9',
      quote: 'Recommended based on decreased deep sleep markers.',
      priorityLabel: 'Medium PRIORITY',
      priorityIsHigh: false,
      isConnected: false,
      specialties: <String>[
        'Sleep hygiene',
        'Stress management',
        'Daily routine',
        'Recovery planning',
      ],
      coachActions: <String>[
        'Track sleep consistency',
        'Reduce stress triggers',
        'Design better routines',
        'Improve recovery quality',
      ],
    ),
    SupportProfessional(
      id: 'marcus',
      name: 'Marcus Chen',
      role: 'PERSONAL TRAINER',
      imageAsset: 'assets/images/banner2.jpg',
      rating: '4.9',
      quote: 'Suggested due to low activity levels and a rising weight trend.',
      priorityLabel: 'HIGH PRIORITY',
      priorityIsHigh: true,
      isConnected: false,
      specialties: <String>[
        'Activity planning',
        'Strength basics',
        'Mobility',
        'Body composition',
      ],
      coachActions: <String>[
        'Build safe weekly plan',
        'Monitor compliance',
        'Tune intensity levels',
        'Coordinate with your goals',
      ],
    ),
  ];

  static const List<SupportProfessional> browse = <SupportProfessional>[
    SupportProfessional(
      id: 'core-shop',
      name: 'Core Supplements',
      role: 'SUPPLEMENT SHOP',
      imageAsset: 'assets/images/banner3.jpg',
      rating: '4.9',
      quote: 'Quality products tailored to your wellness goals.',
      priorityLabel: '',
      priorityIsHigh: false,
      isConnected: false,
      specialties: <String>[],
      coachActions: <String>[],
    ),
    SupportProfessional(
      id: 'browse-sarah',
      name: 'Sarah Jenkins, RD',
      role: 'NUTRITION COACH',
      imageAsset: '',
      rating: '4.9',
      quote: 'Evidence-based nutrition support.',
      priorityLabel: '',
      priorityIsHigh: false,
      isConnected: false,
      specialties: <String>[
        'Fat loss',
        'Strength',
        'Habit building',
        'Nutrition guidance',
      ],
      coachActions: <String>[
        'Set personalized goals',
        'Monitor your progress',
        'Provide weekly guidance',
        'Adjust targets based on your data',
      ],
    ),
    SupportProfessional(
      id: 'browse-david',
      name: 'David Aris',
      role: 'WELLNESS COACH',
      imageAsset: '',
      rating: '4.9',
      quote: 'Long-term behavior coaching for sustainable progress.',
      priorityLabel: '',
      priorityIsHigh: false,
      isConnected: false,
      specialties: <String>[
        'Sleep hygiene',
        'Stress management',
        'Daily routine',
        'Recovery planning',
      ],
      coachActions: <String>[
        'Track sleep consistency',
        'Reduce stress triggers',
        'Design better routines',
        'Improve recovery quality',
      ],
    ),
  ];

  static const List<SupportProfessional> afterTrainerRecommended =
      <SupportProfessional>[
    SupportProfessional(
      id: 'after-sarah',
      name: 'Sarah Jenkins, RD',
      role: 'NUTRITION COACH',
      imageAsset: '',
      rating: '4.9',
      quote:
          'Suggested due to irregular micronutrient variety and energy spikes in your nutritional data.',
      priorityLabel: 'Already connected',
      priorityIsHigh: false,
      isConnected: true,
      specialties: <String>[
        'Fat loss',
        'Strength',
        'Habit building',
        'Nutrition guidance',
      ],
      coachActions: <String>[
        'Set personalized goals',
        'Monitor your progress',
        'Provide weekly guidance',
        'Adjust targets based on your data',
      ],
    ),
    SupportProfessional(
      id: 'after-david',
      name: 'David Aris',
      role: 'WELLNESS COACH',
      imageAsset: '',
      rating: '4.9',
      quote: 'Recommended based on decreased deep sleep markers.',
      priorityLabel: 'Medium PRIORITY',
      priorityIsHigh: false,
      isConnected: false,
      specialties: <String>[
        'Sleep hygiene',
        'Stress management',
        'Daily routine',
        'Recovery planning',
      ],
      coachActions: <String>[
        'Track sleep consistency',
        'Reduce stress triggers',
        'Design better routines',
        'Improve recovery quality',
      ],
    ),
    SupportProfessional(
      id: 'after-marcus',
      name: 'Marcus Chen',
      role: 'PERSONAL TRAINER',
      imageAsset: 'assets/images/banner2.jpg',
      rating: '4.9',
      quote: 'Suggested due to low activity levels and a rising weight trend.',
      priorityLabel: 'HIGH PRIORITY',
      priorityIsHigh: true,
      isConnected: false,
      specialties: <String>[
        'Activity planning',
        'Strength basics',
        'Mobility',
        'Body composition',
      ],
      coachActions: <String>[
        'Build safe weekly plan',
        'Monitor compliance',
        'Tune intensity levels',
        'Coordinate with your goals',
      ],
    ),
  ];

  static const SupportHabitPlan connectedHabitPlan = SupportHabitPlan(
    title: 'Increase Daily\nVegetable Intake',
    target: '3+ servings of leafy greens or cruciferous vegetables',
    timeframe: 'Ongoing',
    trainerNote:
        'Focus on consistent sleep timing before increasing total duration',
    progressLabel: '71%',
    progressValue: 0.71,
    loggedDaysText: '5/7 days logged this week',
  );
}
