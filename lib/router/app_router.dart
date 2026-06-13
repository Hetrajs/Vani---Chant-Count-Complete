import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/preferences_provider.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/mantra/add_edit_mantra_screen.dart';
import '../screens/session/pre_session_screen.dart';
import '../screens/session/active_session_screen.dart';
import '../screens/session/pause_screen.dart';
import '../screens/session/completion_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/settings/privacy_policy_screen.dart';
import '../screens/settings/contact_us_screen.dart';
import '../data/models/mantra.dart';
import '../data/models/session.dart';

// Route path constants
class AppRoutes {
  static const onboarding    = '/onboarding';
  static const home          = '/';
  static const addMantra     = '/mantra/add';
  static const editMantra    = '/mantra/edit';
  static const preSession    = '/session/pre';
  static const activeSession = '/session/active';
  static const pauseSession  = '/session/pause';
  static const completion    = '/session/completion';
  static const history       = '/history';
  static const settings      = '/settings';
  static const privacyPolicy = '/settings/privacy';
  static const contactUs     = '/settings/contact';
}

final routerProvider = Provider<GoRouter>((ref) {
  final onboardingComplete = ref.read(onboardingCompleteProvider);

  return GoRouter(
    initialLocation: onboardingComplete ? AppRoutes.home : AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (ctx, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (ctx, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.addMantra,
        builder: (ctx, state) => const AddEditMantraScreen(),
      ),
      GoRoute(
        path: AppRoutes.editMantra,
        builder: (ctx, state) {
          final mantra = state.extra as Mantra;
          return AddEditMantraScreen(mantra: mantra);
        },
      ),
      GoRoute(
        path: AppRoutes.preSession,
        builder: (ctx, state) {
          // extra is the mantra ID (String) — screen reads live data from provider
          final mantraId = state.extra as String;
          return PreSessionScreen(mantraId: mantraId);
        },
      ),
      GoRoute(
        path: AppRoutes.activeSession,
        builder: (ctx, state) {
          final mantra = state.extra as Mantra;
          return ActiveSessionScreen(mantra: mantra);
        },
      ),
      GoRoute(
        path: AppRoutes.pauseSession,
        builder: (ctx, state) => const PauseScreen(),
      ),
      GoRoute(
        path: AppRoutes.completion,
        builder: (ctx, state) {
          final session = state.extra as Session;
          return CompletionScreen(session: session);
        },
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (ctx, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (ctx, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacyPolicy,
        builder: (ctx, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.contactUs,
        builder: (ctx, state) => const ContactUsScreen(),
      ),
    ],
  );
});
