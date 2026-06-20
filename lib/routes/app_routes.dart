import 'package:biovue/features/User/presentation/goals/presentation/dashboard/habits_dashboard.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/screens/user_schedule_reminders_screen.dart';
import 'package:biovue/features/User/presentation/massges/presentation/user_conversationlist.dart';
import 'package:biovue/features/User/presentation/massges/presentation/user_massage.dart';
import 'package:biovue/features/authentication/presentation/screens/brand_setup.dart';
import 'package:biovue/features/authentication/controllers/login_controller.dart';
import 'package:biovue/features/authentication/controllers/recover_controller.dart';
import 'package:biovue/features/authentication/controllers/register_controller.dart';
import 'package:biovue/features/authentication/controllers/reset_password_controller.dart';
import 'package:biovue/features/authentication/presentation/screens/login.dart';
import 'package:biovue/features/authentication/presentation/screens/otp.dart';
import 'package:biovue/features/authentication/presentation/screens/recover.dart';
import 'package:biovue/features/authentication/presentation/screens/register.dart';
import 'package:biovue/features/authentication/presentation/screens/reset_password.dart';
import 'package:biovue/features/User/presentation/dashboard/presentation/user_dashboard.dart';
import 'package:biovue/features/User/presentation/dashboard/presentation/user_notification.dart';
import 'package:biovue/features/dashboard_screen/screen/supplier_notification_screen.dart';
import 'package:biovue/features/User/presentation/insights/presentation/current_insights.dart';
import 'package:biovue/features/User/presentation/insights/presentation/projection_insights.dart';
import 'package:biovue/features/User/presentation/projection/presentation/after_projection.dart';
import 'package:biovue/features/User/presentation/projection/presentation/before_projection.dart';
import 'package:biovue/features/User/presentation/projection/presentation/projection_gallery_screen.dart';
import 'package:biovue/features/User/presentation/programs/screens/assigned_programs_screen.dart';
import 'package:biovue/features/User/presentation/settings/presentation/subscription_billing.dart';
import 'package:biovue/features/User/presentation/settings/presentation/user_profile_information.dart';
import 'package:biovue/features/User/presentation/settings/presentation/user_settings.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:biovue/features/User/presentation/support/presentation/afterSupport/after_support_hub.dart';
import 'package:biovue/features/User/presentation/support/presentation/afterSupport/after_support_messages.dart';
import 'package:biovue/features/User/presentation/support/presentation/beforeSupport/support_connection_secured.dart';
import 'package:biovue/features/User/presentation/support/presentation/beforeSupport/support_hub.dart';
import 'package:biovue/features/User/presentation/support/presentation/beforeSupport/support_messages.dart';
import 'package:biovue/features/User/presentation/support/presentation/beforeSupport/support_profile.dart';
import 'package:biovue/features/bottom_nav/presentation/bottom_nav.dart';
import 'package:biovue/features/create_profile/camera_acces/presentation/camera_access_screen.dart';
import 'package:biovue/features/create_profile/complete_profile/presentation/complete_profile_screen.dart';
import 'package:biovue/features/create_profile/steps/presentation/step_five_screen.dart';
import 'package:biovue/features/create_profile/steps/presentation/step_four_screen.dart';
import 'package:biovue/features/create_profile/steps/presentation/step_one_screen.dart';
import 'package:biovue/features/create_profile/steps/presentation/step_three_screen.dart';
import 'package:biovue/features/create_profile/steps/presentation/step_two_screen.dart';
import 'package:biovue/features/create_profile/steps/presentation/welcome_screen.dart';
import 'package:biovue/features/dashboard_screen/screen/dashboard_screen.dart';
import 'package:biovue/features/My_product_screen/screen/my_product_screen.dart';
import 'package:biovue/features/supplier_client_hub/screen/supplier_client_hub_screen.dart';
import 'package:biovue/features/supplier_match_suggestion/screen/supplier_match_suggestion_screen.dart';
import 'package:biovue/features/addnew_product_screen/screen/addnew_product_screen.dart';
import 'package:biovue/features/profile_setting/screen/profile_setting_screen.dart';
import 'package:biovue/features/view_product/screen/view_product_screen.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/programs.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/calenders.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/clinets.dart';
import 'package:biovue/features/Landingpage/home/presentation/screens/landingpage/homepage.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/massges.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/overview.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/recommended_clients.dart';
import 'package:biovue/features/Landingpage/home/presentation/screens/landingpage/pricing_list.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/settings.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/viewallclients.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/indivual_client.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/need_attention_client.dart';
import 'package:biovue/features/Trainer/presentation/screens/notification/presentation/trainer_notification.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/activity_trends.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/nutrition_overview.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/weight_progress.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/sleep_patterns.dart';
import 'package:biovue/features/Trainer/presentation/screens/create_profile/presentation/trainer_create_profile_screen.dart';
import 'package:biovue/features/professional_subscription/presentation/professional_subscription_billing_screen.dart';
import 'package:biovue/features/splash/presentation/splash_screen.dart';
import 'package:biovue/features/create_profile/visualize/presentation/visualize_screen.dart';
import 'package:biovue/features/supplier_create_profile/screen/supplier_create_profile_screen.dart';
import 'package:biovue/core/common/legal/presentation/legal_policy_screen.dart';
import 'package:biovue/core/common/faq/presentation/faq_screen.dart';
import 'package:get/get.dart';

import '../features/authentication/presentation/screens/role_selection.dart';
import 'package:biovue/features/nutritionist/presentation/screens/nutritionist_dashboard.dart';
import 'package:biovue/features/nutritionist/presentation/screens/food_log_screen.dart';
import 'app_access_middleware.dart';

class AppRoute {
  static String roleSelection = "/RoleSelection";
  static String splashScreen = "/splashScreen";
  static String loginScreen = "/loginScreen";
  static String registerScreen = "/registerScreen";
  static String brandSetupScreen = "/brandSetupScreen";
  static String recoverScreen = "/recoverScreen";
  static String otpScreen = "/otpScreen";
  static String resetPasswordScreen = "/resetPasswordScreen";
  static String homepage = "/homepage";
  static String bottomnavbar = "/bottomnavbar";
  static String pricinglist = "/pricinglist";
  static String overview = "/overview";
  static String clients = "/clients";
  static String programs = "/programs";
  static String massages = "/massages";
  static String calenders = "/calenders";
  static String settings = "/settings";
  static String viewAllClients = "/viewAllClients";
  static String recommendedClients = "/recommendedClients";
  static String indivualClient = "/indivualClient";
  static String needAttentionClient = "/needAttentionClient";
  static String activityTrends = "/activityTrends";
  static String nutritionOverview = "/nutritionOverview";
  static String weightProgress = "/weightProgress";
  static String sleepPatterns = "/sleepPatterns";
  static String userMenubar = "/userMenubar";
  static String userDashboard = "/userDashboard";
  static String dashboardScreenModuleRoute = "/dashboardScreenModuleRoute";
  static String myProductScreenModuleRoute = "/myProductScreenModuleRoute";
  static String supplierClientHubRoute = "/supplierClientHubRoute";
  static String supplierMatchSuggestionRoute = "/supplierMatchSuggestionRoute";
  static String nutritionistDashboard = "/nutritionistDashboard";
  static String addNewProductScreenModuleRoute =
      "/addNewProductScreenModuleRoute";
  static String viewProductScreenModuleRoute = "/viewProductScreenModuleRoute";
  static String userNotification = "/userNotification";
  static String trainerNotification = "/trainerNotification";
  static String supplierNotification = "/supplierNotification";
  static String beforeProjection = "/beforeProjection";
  static String afterProjection = "/afterProjection";
  static String projectionGallery = "/projectionGallery";
  static String assignedPrograms = "/assignedPrograms";
  static String projectionInsights = "/projectionInsights";
  static String currentInsights = "/currentInsights";
  static String habitsdashboard = "/habitsdashboard";
  static String scheduleReminders = "/scheduleReminders";
  static String usersupportHub = "/usersupportHub";
  static String usersupportProfile = "/usersupportProfile";
  static String usersupportConnectionSecured = "/usersupportConnectionSecured";
  static String usersupportMessages = "/usersupportMessages";
  static String userAfterSupportHub = "/userAfterSupportHub";
  static String userAfterSupportMessages = "/userAfterSupportMessages";
  static String userSettings = "/userSettings";
  static String userProfileInformation = "/userProfileInformation";
  static String userSubscriptionBilling = "/userSubscriptionBilling";
  static String foodLogScreen = "/foodLogScreen";
  static String profileSetting = "/profileSetting";
  static String termsAndConditions = "/termsAndConditions";
  static String faq = "/faq";

  static String trainerDashboard = "/trainerDashboard";
  static String trainerCreateProfile = "/trainerCreateProfile";
  static String trainerSubscriptionBilling = "/trainerSubscriptionBilling";
  static String supplierCreateProfile = "/supplierCreateProfile";
  static String supplierSubscriptionBilling = "/supplierSubscriptionBilling";

  static String cameraAccess = "/cameraAccess";
  static String userconversationlist = "/userconversationlist";
  static String usermassage = "/usermassage";
  static String visualizeScreen = "/visualizeScreen";
  static String completeProfileScreen = "/completeProfileScreen";
  static String stepOneScreen = "/stepOneScreen";
  static String stepTwoScreen = "/stepTwoScreen";
  static String stepThreeScreen = "/stepThreeScreen";
  static String stepFourScreen = "/stepFourScreen";
  static String stepFiveScreen = "/stepFiveScreen";
  static String wellcomeScreen = "/wellcomeScreen";
  static String visualizeTwoScreen = "/visualizeTwoScreen";

  static String getVisualizeTwoScreen() => visualizeTwoScreen;
  static String getWellcomeScreen() => wellcomeScreen;
  static String getStepFiveScreen() => stepFiveScreen;
  static String getStepFourScreen() => stepFourScreen;
  static String getStepThreeScreen() => stepThreeScreen;
  static String getStepTwoScreen() => stepTwoScreen;
  static String getStepOneScreen() => stepOneScreen;
  static String getCompleteProfileScreen() => completeProfileScreen;
  static String getRoleselection() => roleSelection;
  static String getVisualizeScreen() => visualizeScreen;
  static String getSplashScreen() => splashScreen;
  static String getLoginscreen() => loginScreen;
  static String getRegisterScreen() => registerScreen;
  static String getBrandSetupScreen() => brandSetupScreen;
  static String getRecoverScreen() => recoverScreen;
  static String getOtpScreen() => otpScreen;
  static String getResetPasswordScreen() => resetPasswordScreen;
  static String getHomepage() => homepage;
  static String getBottomNavbar() => bottomnavbar;
  static String getPricingList() => pricinglist;
  static String getOverview() => overview;
  static String getclients() => clients;
  static String getprograms() => programs;
  static String getmassages() => massages;
  static String getcalenders() => calenders;
  static String getsettings() => settings;
  static String getViewAllClients() => viewAllClients;
  static String getRecommendedClients() => recommendedClients;
  static String getIndivualClient() => indivualClient;
  static String getNeedAttentionClient() => needAttentionClient;
  static String getActivityTrends() => activityTrends;
  static String getNutritionOverview() => nutritionOverview;
  static String getWeightProgress() => weightProgress;
  static String getSleepPatterns() => sleepPatterns;
  static String getUserMenubar() => userMenubar;
  static String getUserDashboard() => userDashboard;
  static String getDashboardScreenModuleRoute() => dashboardScreenModuleRoute;
  static String getMyProductScreenModuleRoute() => myProductScreenModuleRoute;
  static String getSupplierClientHubRoute() => supplierClientHubRoute;
  static String getSupplierMatchSuggestionRoute() =>
      supplierMatchSuggestionRoute;
  static String getNutritionistDashboard() => nutritionistDashboard;
  static String getAddNewProductScreenModuleRoute() =>
      addNewProductScreenModuleRoute;
  static String getViewProductScreenModuleRoute() =>
      viewProductScreenModuleRoute;
  static String getUserNotification() => userNotification;
  static String getTrainerNotification() => trainerNotification;
  static String getSupplierNotification() => supplierNotification;
  static String getBeforeProjection() => beforeProjection;
  static String getAfterProjection() => afterProjection;
  static String getProjectionGallery() => projectionGallery;
  static String getAssignedPrograms() => assignedPrograms;
  static String getProjectionInsights() => projectionInsights;
  static String getCurrentInsights() => currentInsights;
  static String getHabitsdashboard() => habitsdashboard;
  static String getScheduleReminders() => scheduleReminders;
  static String getuserSupportHub() => usersupportHub;
  static String getuserSupportProfile() => usersupportProfile;
  static String getuserSupportConnectionSecured() =>
      usersupportConnectionSecured;
  static String getuserSupportMessages() => usersupportMessages;
  static String getUserAfterSupportHub() => userAfterSupportHub;
  static String getUserAfterSupportMessages() => userAfterSupportMessages;
  static String getUserSettings() => userSettings;
  static String getusersettings() => userSettings;
  static String getUserProfileInformation() => userProfileInformation;
  static String getuserProfileInformation() => userProfileInformation;
  static String getUserSubscriptionBilling() => userSubscriptionBilling;
  static String getuserSubscriptionBilling() => userSubscriptionBilling;
  static String getFoodLogScreen() => foodLogScreen;
  static String getProfileSetting() => profileSetting;
  static String getTermsAndConditions() => termsAndConditions;
  static String getFaq() => faq;
  static String getuserconversationlist() => userconversationlist;
  static String getusermassage() => usermassage;
  static String getCameraAccess() => cameraAccess;

  static String getTrainerDashboard() => trainerDashboard;
  static String getTrainerCreateProfile() => trainerCreateProfile;
  static String getTrainerSubscriptionBilling() => trainerSubscriptionBilling;
  static String getSupplierCreateProfile() => supplierCreateProfile;
  static String getSupplierSubscriptionBilling() => supplierSubscriptionBilling;

  static List<GetPage> routes = [
    GetPage(name: splashScreen, page: () => const SplashScreen()),
    GetPage(name: stepFiveScreen, page: () => const StepFiveScreen()),
    GetPage(name: stepFourScreen, page: () => const StepFourScreen()),
    GetPage(name: stepThreeScreen, page: () => const StepThreeScreen()),
    GetPage(name: stepOneScreen, page: () => const StepOneScreen()),
    GetPage(name: stepTwoScreen, page: () => const StepTwoScreen()),
    GetPage(name: wellcomeScreen, page: () => const WelcomeScreen()),
    GetPage(name: visualizeScreen, page: () => const VisualizeScreen()),
    GetPage(name: roleSelection, page: () => const RoleSelection()),
    GetPage(
      name: loginScreen,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
    ),
    GetPage(
      name: registerScreen,
      page: () => const RegisterScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<RegisterController>(() => RegisterController());
      }),
    ),
    GetPage(name: brandSetupScreen, page: () => const BrandSetupScreen()),
    GetPage(
      name: recoverScreen,
      page: () => const RecoverScreen(),
      binding: BindingsBuilder(() {
        final String emailFromArgs = (Get.arguments is Map<String, dynamic>)
            ? ((Get.arguments as Map<String, dynamic>)['email'] ?? '')
                .toString()
                .trim()
            : '';
        Get.lazyPut<RecoverController>(
          () => RecoverController(initialEmail: emailFromArgs),
        );
      }),
    ),
    GetPage(name: otpScreen, page: () => const OtpScreen()),
    GetPage(
      name: resetPasswordScreen,
      page: () => const ResetPasswordScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ResetPasswordController>(() => ResetPasswordController());
      }),
    ),
    GetPage(name: homepage, page: () => const Homepage()),
    GetPage(
      name: bottomnavbar,
      page: () => const BottomNav(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(name: pricinglist, page: () => const PricingList()),
    GetPage(name: overview, page: () => const Overview()),
    GetPage(name: clients, page: () => const Clinets()),
    GetPage(name: programs, page: () => const Programs()),
    GetPage(name: massages, page: () => const Massges()),
    GetPage(name: calenders, page: () => const Calenders()),
    GetPage(name: settings, page: () => const Settings()),
    GetPage(name: viewAllClients, page: () => const Viewallclients()),
    GetPage(
      name: recommendedClients,
      page: () => const TrainerRecommendedClientsScreen(),
    ),
    GetPage(name: indivualClient, page: () => const IndivualClient()),
    GetPage(name: needAttentionClient, page: () => const NeedAttentionClient()),
    GetPage(name: activityTrends, page: () => const ActivityTrendsScreen()),
    GetPage(
        name: nutritionOverview, page: () => const NutritionOverviewScreen()),
    GetPage(name: weightProgress, page: () => const WeightProgressScreen()),
    GetPage(name: sleepPatterns, page: () => const SleepPatternsScreen()),
    GetPage(
      name: userDashboard,
      page: () => const UserDashboard(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(
      name: nutritionistDashboard,
      page: () => const NutritionistDashboard(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(
      name: dashboardScreenModuleRoute,
      page: () => const DashboardScreen(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(
      name: myProductScreenModuleRoute,
      page: () => const MyProductScreen(),
    ),
    GetPage(
      name: supplierClientHubRoute,
      page: () => const SupplierClientHubScreen(),
    ),
    GetPage(
      name: supplierMatchSuggestionRoute,
      page: () => const SupplierMatchSuggestionScreen(),
    ),
    GetPage(
      name: trainerDashboard,
      page: () => const Overview(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(
      name: trainerCreateProfile,
      page: () => const TrainerCreateProfileScreen(),
    ),
    GetPage(
      name: trainerSubscriptionBilling,
      page: () => const ProfessionalSubscriptionBillingScreen(),
    ),
    GetPage(
      name: supplierCreateProfile,
      page: () => const SupplierCreateProfileScreen(),
    ),
    GetPage(
      name: supplierSubscriptionBilling,
      page: () => const ProfessionalSubscriptionBillingScreen(),
    ),
    GetPage(
      name: addNewProductScreenModuleRoute,
      page: () => const AddNewProductScreen(),
    ),
    GetPage(
      name: viewProductScreenModuleRoute,
      page: () => const ViewProductScreen(),
    ),
    GetPage(
        name: completeProfileScreen, page: () => const CompleteProfileScreen()),
    GetPage(name: cameraAccess, page: () => const CameraAccessScreen()),
    GetPage(
      name: userMenubar,
      page: () => const UserDashboard(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(
      name: userNotification,
      page: () => const UserNotificationScreen(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(
      name: trainerNotification,
      page: () => const TrainerNotificationScreen(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(
      name: supplierNotification,
      page: () => const SupplierNotificationScreen(),
      middlewares: [AppAccessMiddleware()],
    ),
    GetPage(name: beforeProjection, page: () => const BeforeProjectionScreen()),
    GetPage(name: afterProjection, page: () => const AfterProjectionScreen()),
    GetPage(
      name: projectionGallery,
      page: () => const ProjectionGalleryScreen(),
    ),
    GetPage(
      name: assignedPrograms,
      page: () => const AssignedProgramsScreen(),
    ),
    GetPage(
      name: projectionInsights,
      page: () => const ProjectionInsightsScreen(),
    ),
    GetPage(name: currentInsights, page: () => const CurrentInsightsScreen()),
    GetPage(name: habitsdashboard, page: () => const HabitsDashboardScreen()),
    GetPage(name: scheduleReminders, page: () => const UserScheduleRemindersScreen()),
    GetPage(name: usersupportHub, page: () => const UserSupportHubScreen()),
    GetPage(
      name: usersupportProfile,
      page: () => SupportProfileScreen(coach: SupportData.recommended.first),
    ),
    GetPage(
      name: usersupportConnectionSecured,
      page: () => SupportConnectionSecuredScreen(
        coach: SupportData.recommended.first,
      ),
    ),
    GetPage(
      name: usersupportMessages,
      page: () => SupportMessagesScreen(coach: SupportData.recommended.first),
    ),
    GetPage(
      name: userAfterSupportHub,
      page: () => const UserAfterSupportHubScreen(),
    ),
    GetPage(
      name: userAfterSupportMessages,
      page: () => AfterSupportMessagesScreen(
        coach: SupportData.afterTrainerRecommended.first,
      ),
    ),
    GetPage(name: userSettings, page: () => const UserSettingsScreen()),
    GetPage(
      name: userProfileInformation,
      page: () => const UserProfileInformationScreen(),
    ),
    GetPage(
      name: userSubscriptionBilling,
      page: () => const UserSubscriptionBillingScreen(),
    ),
    GetPage(
      name: profileSetting,
      page: () => const ProfileSettingScreen(),
    ),
    GetPage(
      name: userconversationlist,
      page: () => const UserConversationlist(),
    ),
    GetPage(
      name: usermassage,
      page: () => const UserMassage(),
    ),
    GetPage(
      name: foodLogScreen,
      page: () => const FoodLogScreen(),
    ),
    GetPage(
      name: termsAndConditions,
      page: () => const LegalPolicyScreen(),
    ),
    GetPage(
      name: faq,
      page: () => const FaqScreen(),
    ),
  ];
}
