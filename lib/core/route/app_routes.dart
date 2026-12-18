
import 'package:calling_app/features/audio_verification/screens/audio_verification_survey_list.dart';
import 'package:get/get.dart';

// Existing imports
import '../../features/bottom_nav/nav_screen.dart';
import '../../features/call_verify/call_log/call_log.dart';
import '../../features/call_verify/post_calling/screen/post_call_form_screen.dart';
import '../../features/call_verify/project/screen/project_detail_screen.dart';
import '../../features/call_verify/project/screen/project_screen.dart';
import '../../features/login/model/login_model.dart';
import '../../features/login/screen/login_screen.dart';
import '../../features/login/screen/otp_verify_screen.dart';
import '../../features/login/screen/signup_screen.dart';

// Audio Verification imports
import '../../features/audio_verification/controllers/audio_verification_controller.dart';
import '../../features/audio_verification/services/audio_event_sync_service.dart';
import '../../features/audio_verification/screens/audio_verification_audio_list.dart';
import '../../features/audio_verification/screens/audio_verification_detail.dart';
import '../../features/audio_verification/screens/verification_submit_screen.dart';

// =============================================================
// ROUTE NAMES
// =============================================================

class AppRoutes {
  AppRoutes._();

  static const String LOGIN = '/login';
  static const String SIGNUP = '/signup';
  static const String OTP = '/otp';
  static const String BOTTOMNAV = '/bottomnav';
  static const String PROJECT = '/project';
  static const String PROJECT_DETAIL = '/project-detail';
  static const String POST_CALL = '/post-call';

  // Audio Verification routes
  static const String AUDIO_VERIFICATION_SURVEYLIST =
      '/audio-verification/survey-list';
  static const String AUDIO_VERIFICATION_LIST =
      '/audio-verification/audio-list';

  static const String AUDIO_VERIFICATION_DETAIL =
      '/audio-verification/audio-detail';

  static const String AUDIO_VERIFICATION_SUBMIT =
      '/audio-verification/submit';
}

// =============================================================
// APP BINDING
// =============================================================

class AppBinding extends Bindings {
  @override
  void dependencies() {

    // Existing CallLog controller
    if (!Get.isRegistered<CallLog>()) {
      Get.put(
        CallLog(),
        permanent: true,
      );
    }

    // Audio Verification controller
    if (!Get.isRegistered<AudioVerificationController>()) {
      Get.put(
        AudioVerificationController(),
        permanent: true,
      );
    }

    // Audio Event Sync Service
    if (!Get.isRegistered<AudioEventSyncService>()) {
      final syncService = AudioEventSyncService();

      Get.put<AudioEventSyncService>(
        syncService,
        permanent: true,
      );

      syncService.init();
    }
  }
}

// =============================================================
// APP PAGES
// =============================================================

class AppPages {
  AppPages._();

  static final List<GetPage> pages = [

    // ---------------------------------------------------------
    // LOGIN
    // ---------------------------------------------------------

    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
    ),

    // ---------------------------------------------------------
    // SIGNUP
    // ---------------------------------------------------------

    GetPage(
      name: AppRoutes.SIGNUP,
      page: () => const SignupScreen(),
      transition: Transition.rightToLeft,
    ),

    // ---------------------------------------------------------
    // OTP
    // ---------------------------------------------------------

    GetPage(
      name: AppRoutes.OTP,
      page: () {
        final args = (Get.arguments as Map?) ?? {};

        return OtpVerifyScreen(
          flow: args['flow'] as OtpFlow,
          mobile: args['mobile'] as String,
          signupRequest: args['signupRequest'],
        );
      },
      transition: Transition.rightToLeft,
    ),

    // ---------------------------------------------------------
    // HOME / BOTTOM NAVIGATION
    // ---------------------------------------------------------

    GetPage(
      name: AppRoutes.BOTTOMNAV,
      page: () => const BottomNavScreen(),
      transition: Transition.fadeIn,
    ),

    // ---------------------------------------------------------
    // PROJECT
    // ---------------------------------------------------------

    GetPage(
      name: AppRoutes.PROJECT,
      page: () => const ProjectScreen(),
      transition: Transition.rightToLeft,
    ),

    // ---------------------------------------------------------
    // PROJECT DETAIL
    // ---------------------------------------------------------

    GetPage(
      name: AppRoutes.PROJECT_DETAIL,
      page: () => const ProjectDetailScreen(),
      transition: Transition.rightToLeft,
    ),

    // ---------------------------------------------------------
    // POST CALL
    // ---------------------------------------------------------

    GetPage(
      name: AppRoutes.POST_CALL,
      page: () => const PostCallFormScreen(),
      transition: Transition.rightToLeft,
    ),

    // =========================================================
    // AUDIO VERIFICATION
    // =========================================================

    GetPage(
      name: AppRoutes.AUDIO_VERIFICATION_SURVEYLIST,
      page: () => const AudioVerificationSurveyList(),
      transition: Transition.rightToLeft,
    ),


    // AUDIO LIST
    GetPage(
      name: AppRoutes.AUDIO_VERIFICATION_LIST,
      page: () => const AudioVerificationAudioList(),
      transition: Transition.rightToLeft,
    ),

    // AUDIO DETAIL / PLAYER
    GetPage(
      name: AppRoutes.AUDIO_VERIFICATION_DETAIL,
      page: () => const AudioVerificationDetail(),
      transition: Transition.rightToLeft,
    ),

    // VERIFICATION SUBMIT
    GetPage(
      name: AppRoutes.AUDIO_VERIFICATION_SUBMIT,
      page: () => const VerificationSubmitScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
