class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = "https://api.biovuedigitalwellness.com/api/v1";

  static const String aiBaseUrl = "https://ai.biovuedigitalwellness.com/api/v1";
  static const String projectionAi = "https://ai.biovuedigitalwellness.com";

  // Fitbit
  static const String fitbitAuthBaseUrl = "https://www.fitbit.com/oauth2";
  static const String fitbitApiBaseUrl = "https://api.fitbit.com";
  static const String fitbitOAuthBaseUrl = "$fitbitApiBaseUrl/oauth2";
  static const String fitbitApiV1BaseUrl = "$fitbitApiBaseUrl/1";
  static const String fitbitApiV12BaseUrl = "$fitbitApiBaseUrl/1.2";
  static const String fitbitCallback = "$baseUrl/fitbit/callback";
  static const String fitbitAuthorize = "$fitbitAuthBaseUrl/authorize";
  static const String fitbitToken = "$fitbitOAuthBaseUrl/token";
  static const String fitbitRevoke = "$fitbitOAuthBaseUrl/revoke";

  static Uri fitbitAuthorizationUrl({
    required String clientId,
    required String redirectUri,
    required String scope,
    required String state,
    String expiresIn = '28800',
  }) {
    return Uri.parse(fitbitAuthorize).replace(
      queryParameters: {
        'response_type': 'code',
        'client_id': clientId,
        'redirect_uri': redirectUri,
        'scope': scope,
        'state': state,
        'expires_in': expiresIn,
      },
    );
  }

  static String fitbitActivityTimeseries({
    required String userId,
    required String resource,
    String date = 'today',
    String period = '1d',
  }) {
    return '$fitbitApiV1BaseUrl/user/${Uri.encodeComponent(userId)}/activities/$resource/date/$date/$period.json';
  }

  static String fitbitSleep({
    required String userId,
    String date = 'today',
  }) {
    return '$fitbitApiV12BaseUrl/user/${Uri.encodeComponent(userId)}/sleep/date/$date.json';
  }

  static String fitbitHeartRate({
    required String userId,
    String date = 'today',
    String period = '1d',
  }) {
    return '$fitbitApiV1BaseUrl/user/${Uri.encodeComponent(userId)}/activities/heart/date/$date/$period.json';
  }

  static String fitbitDevices(String userId) {
    return '$fitbitApiV1BaseUrl/user/${Uri.encodeComponent(userId)}/devices.json';
  }

  // Projection
  static const String createProjection = "$baseUrl/generate/projections";
  static String getProjectionGallery(String id) =>
      "$aiBaseUrl/projection/gallery/$id";
  static const String myProjectionGallery = "$baseUrl/my-projections";
  static const String projectionLimit = "$baseUrl/projections/limit-expired";

  static String resolveProjectionAssetUrl(String? path) {
    final String trimmed = (path ?? '').trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
      return '';
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final String base = projectionAi.trim();
    if (trimmed.startsWith('/')) {
      return '$base$trimmed';
    }
    return '$base/$trimmed';
  }

  // Support
  static String recommendSupport(String id) =>
      "$aiBaseUrl/recommend/professionals/$id/saved/";
  static String supportDetails(String supportId) =>
      "$baseUrl/professionals-data/$supportId";
  static const String getConnect = "$baseUrl/connect-profession";
  static const String getMyConnection = "$baseUrl/connected-professions";

  static String recommendClient(String id) =>
      "$aiBaseUrl/recommend/users/trainer/$id/saved/";

  static String recommendSupplierClient(String id) =>
      "$aiBaseUrl/recommend/users/supplier/$id/saved/";
  static const String recommendSupplierClientMatch =
      "$aiBaseUrl/recommend/users/find-match/saved/";
  // Auth
  static const String login = "$baseUrl/login";
  static const String register = '$baseUrl/register';
  static const String verifyOtp = '$baseUrl/verify-otp';
  static const String forgotPassword = '$baseUrl/forgot-password';
  static const String resetPassword = '$baseUrl/reset-password';
  static const String changePassword = '$baseUrl/change-password';

  // banner
  static const String banner = "$baseUrl/ads";
  static const String partners = "$baseUrl/partners";
  // About Us
  static const String privacyPolicy = "$baseUrl/privacy-policy";
  static const String faq = "$baseUrl/faqs";

  // Product
  static const String products = '$baseUrl/products';
  static const String supplierDashboard = '$baseUrl/supplyer-dashboard';
  static String productById(String id) => '$products/$id';
  static String productStatusById(String id) => '$products/status/$id';
  // Profile
  static const String profile = '$baseUrl/profile';
  static String getMyProfile(String id) => '$baseUrl/profile/$id';

  // Calendar
  static const String scheduleCheckin = '$baseUrl/schedule-checkin';
  static const String sendReminder = '$baseUrl/send-reminder';
  static const String calendarSchedules = '$baseUrl/calendar-schedules';
  static const String mySchedules = '$baseUrl/my-schedules';
  static const String myReminders = '$baseUrl/my-reminders';
  static const String programSets = '$baseUrl/program-sets';
  static const String userPrograms = '$baseUrl/user-programs';
  static const String programSetspost = '$baseUrl/program-sets';
  static String programSetById(int id) => '$programSets/$id';
  static const String trainerProgramSets = '$baseUrl/program-sets';
  static String trainerProgramSetById(int id) => '$trainerProgramSets/$id';
  static const String assignProgramUsers = '$baseUrl/program-sets/assign-users';

  // AI Observed Metrics
  static const String aiObservedMetrics = '$baseUrl/ai-observemetrics';

  // Habit Logs
  static const String nutritionLog = '$baseUrl/nutrition/calculate';
  static const String sleepLog = '$baseUrl/sleep-logs';
  static const String activityLog = '$baseUrl/activity-logs';
  static const String hydrationLog = '$baseUrl/hydration-logs';
  static const String stressLog = '$baseUrl/stress-logs';

  static const String showNutritionLogs = '$baseUrl/nutrition/show';
  static String aiSuggestNutritionTarget(String id) =>
      '$aiBaseUrl/habits/nutritions/ai-suggested-target/saved/?user_id=$id';
  static String deleteNutritionLog(String id) => '$baseUrl/nutrition-logs/$id';

  static const String dashboardMetrics = '$baseUrl/dashboard-metrics';
  static String dashboardMetricsByUserId(String id) =>
      '$baseUrl/dashboard-metrics/$id';
  static const String goals = '$baseUrl/goals';
  static String goalsByUserId(String id) => '$baseUrl/get-goal/$id';
  static String programContextByUserId(String id) =>
      '$baseUrl/program-context/$id';
  static String deleteTrainerNoteById(String id) =>
      '$baseUrl/trainer-notes/$id';

  static String viewLogAiSuggest(String id) =>
      '$aiBaseUrl/habits/update/saved/?user_id=$id';

  // Clients
  static const String individualClients = '$baseUrl/users/individuals';
  static const String allClients = '$baseUrl/connected-professions';
  static const String allUsersForSupplier = '$baseUrl/all-users-for-supplyer';
  static const String getClient = '$baseUrl/professional-client-card';

  // Messaging
  static const String sendMessage = '$baseUrl/messages/send';
  static const String allUsers = '$baseUrl/users';
  static const String getConversations = '$baseUrl/conversations';
  static String messagesByUserId(int userId) => '$baseUrl/messages/$userId';
  static const String broadcastAuth =
      'https://api.biovuedigitalwellness.com/api/broadcasting/auth';

  // Adjust Program
  static const String adjustProgram = '$baseUrl/adjust-program';
  static String adjustProgramById(int id) => '$baseUrl/adjust-program/$id';

  // Price
  static const String pricePlans = '$baseUrl/plans';
  static const String subscribe = '$baseUrl/payment/process';
  static String paymentCancel = '$baseUrl/payment/cancel';
  static String showPaymentHistory = '$baseUrl/payment/show';
  static String individualPlan(String id) => '$baseUrl/plans/$id';

  // trainer
  static const String trainerDashboard = '$baseUrl/trainer-overview';
  static const String trainerNotes = '$baseUrl/trainer-notes';
  static String getTrainerNotes(String id) => '$baseUrl/trainer-notes/$id';
  static const String giftCredit = '$baseUrl/gift-credit';
  static const String cancelConnectedUser = '$baseUrl/cancel-connected-user';

  // Insights
  static const String insights = '$baseUrl/insights';
  static const String futureInsights = '$baseUrl/future-insights';
  static const String insightsFetch = '$baseUrl/insights/fetch';
  static const String futureInsightsFetch = '$baseUrl/future-insights/saved/';
  // Contact Sales
  static const String contactSales = '$baseUrl/contact';

  // Dashboard API
  static const String userDashboardOverview = '$baseUrl/user-overview';
  static const String userDashboardChart = '$baseUrl/user-overview-chart';

  // individual
  static String individualProgress(String id) =>
      '$baseUrl/user-overview-chart/$id';

  // Card Data / Habits
  static const String cardData = '$baseUrl/get-card-data';

  // Sleep Report
  static const String sleepReport = '$baseUrl/sleep-report';

  // Activity Report
  static const String activityReport = '$baseUrl/activity-report';

  // Hydration Report
  static const String hydrationReport = '$baseUrl/hydration-report';

  // Nutrition Report
  static const String nutritionReport = '$baseUrl/nutrition-report';

  // Stress Report
  static const String stressReport = '$baseUrl/stress-report';

  // Notification
  static const String userNotificationList =
      "$baseUrl/notification-list-by-user";
  static const String allNotificationMarkAsRead =
      "$baseUrl/all-notification-mark-as-read";
  static const String markSingleNotificationAsRead =
      "$baseUrl/mark-single-as-read";
  static const String deleteNotification =
      "$baseUrl/delete-single-notification";

  // Settings
  static const String postSettings = "$baseUrl/user/notification-settings";
  static const String getSettings = "$baseUrl/user/notification";
  static const String deleteAllNotifications =
      "$baseUrl/delete-all-notification";
  static const String changedPassword = "$baseUrl/change-password";

  // sign out
  static const String signOut = "$baseUrl/logout";

  //health report
  static const String healthReport = "$baseUrl/health-report";

  // push notification
  static const String pushNotification = "$baseUrl/update-fcm-token";
}
