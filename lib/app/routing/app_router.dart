import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/registration_flow_screen.dart';
import '../../features/registration/presentation/category_payment_screens.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/registration/presentation/registration_screen.dart';
import '../../features/discovery/presentation/profile_detail_screen.dart';
import '../../features/profile/presentation/profile_edit_screen.dart';
import '../../features/profile/presentation/blocklist_screen.dart';
import '../../features/profile/presentation/settings_screens.dart';
import '../../features/profile/presentation/payment_history_screen.dart';
import '../../core/business/gotra_verification.dart';
import '../../core/models/location_master_data.dart';
import '../../app/config/app_config.dart';
import '../localization/localization_extension.dart';

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/registration-flow',
        builder: (_, _) => RegistrationFlowScreen(
          gotraConfiguration: AppConfig.useOfflineRepositories
              ? const GotraVerificationConfiguration.demo()
              : null,
        ),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/otp',
        builder: (_, state) =>
            OtpScreen(mobile: state.uri.queryParameters['mobile'] ?? ''),
      ),
      GoRoute(path: '/home', builder: (_, _) => const AppShell()),
      GoRoute(
        path: '/profile-detail/:id',
        builder: (_, state) =>
            ProfileDetailScreen(profileId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/registration',
        builder: (_, _) => RegistrationScreen(
          allowOfflineDemo: AppConfig.useOfflineRepositories,
          ageConfiguration: null,
          locationMasterData: AppConfig.useOfflineRepositories
              ? const LocationMasterData(
                  states: ['Madhya Pradesh'],
                  districtsByState: {
                    'Madhya Pradesh': ['Indore'],
                  },
                  tehsilsByDistrict: {
                    'Indore': ['Sanwer'],
                  },
                  citiesByDistrict: {
                    'Indore': ['Indore', 'Sanwer'],
                  },
                  villagesByCity: {
                    'Indore': ['Sanwer', 'Bherugarh'],
                    'Sanwer': ['Sanwer'],
                  },
                )
              : LocationMasterData.empty,
        ),
      ),
      GoRoute(
        path: '/profile-edit',
        builder: (_, _) => const ProfileEditScreen(),
      ),
      GoRoute(path: '/blocklist', builder: (_, _) => const BlocklistScreen()),
      GoRoute(path: '/privacy-policy', builder: (_, _) => const PolicyScreen()),
      GoRoute(
        path: '/disclaimer',
        builder: (_, _) => const PolicyScreen(disclaimerOnly: true),
      ),
      GoRoute(path: '/membership', builder: (_, _) => const MembershipScreen()),
      GoRoute(
        path: '/payment-history',
        builder: (_, _) => const PaymentHistoryScreen(),
      ),
      GoRoute(
        path: '/partner-preferences',
        builder: (_, _) => const PartnerPreferencesScreen(),
      ),
      GoRoute(path: '/category', builder: (_, _) => const CategoryScreen()),
      GoRoute(path: '/payment', builder: (_, _) => const PaymentScreen()),
      GoRoute(
        path: '/payment-success',
        redirect: (_, state) => state.extra == true ? null : '/payment',
        builder: (_, _) => const PaymentSuccessScreen(),
      ),
      GoRoute(
        path: '/profile-success',
        builder: (_, _) => const SuccessfulProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('${context.tr('page_not_found')}: ${state.uri}'),
      ),
    ),
  );
}
