class UserDashboardModel {
  const UserDashboardModel({
    required this.welcomeTitle,
    required this.welcomeSubtitle,
    required this.weightProgressLabel,
    required this.weightProgressValue,
  });

  final String welcomeTitle;
  final String welcomeSubtitle;
  final String weightProgressLabel;
  final String weightProgressValue;

  static const UserDashboardModel dummy = UserDashboardModel(
    welcomeTitle: 'Welcome, Shamim.airclub!',
    welcomeSubtitle: 'Complete your setup to unlock future features',
    weightProgressLabel: 'Total Progress',
    weightProgressValue: '-8.0',
  );
}
