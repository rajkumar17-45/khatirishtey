import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/config/app_config.dart';
import 'app/routing/app_router.dart';
import 'app/theme/app_theme.dart';
import 'core/services/notification_service.dart';
import 'core/services/preferences_service.dart';
import 'app/localization/app_localizations.dart';
import 'app/localization/locale_controller.dart';
import 'app/theme/theme_controller.dart';
import 'core/services/api_client.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/discovery/data/profile_repository.dart';
import 'features/interests/data/interests_repository.dart';
import 'features/notifications/data/notifications_repository.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/registration/data/registration_repository.dart';
import 'features/onboarding/data/onboarding_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  await Future.wait([
    LocaleController.instance.load(),
    ThemeController.instance.load(),
  ]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: LocaleController.instance),
        ChangeNotifierProvider.value(value: ThemeController.instance),
        Provider<ApiClient>(create: (_) => ApiClient()),
        ProxyProvider<ApiClient, AuthRepository>(
          update: (_, api, _) => AppConfig.useOfflineRepositories
              ? const StaticAuthRepository()
              : ApiAuthRepository(api),
        ),
        ProxyProvider<ApiClient, MatchRepository>(
          update: (_, api, _) => AppConfig.useOfflineRepositories
              ? const StaticMatchRepository()
              : ApiMatchRepository(api),
        ),
        ProxyProvider<ApiClient, InterestsRepository>(
          update: (_, api, _) => AppConfig.useOfflineRepositories
              ? const StaticInterestsRepository()
              : ApiInterestsRepository(api),
        ),
        ProxyProvider<ApiClient, NotificationsRepository>(
          update: (_, api, _) => AppConfig.useOfflineRepositories
              ? const StaticNotificationsRepository()
              : ApiNotificationsRepository(api),
        ),
        ProxyProvider<ApiClient, ProfileRepository>(
          update: (_, api, _) => AppConfig.useOfflineRepositories
              ? const StaticProfileRepository()
              : ApiProfileRepository(api),
        ),
        ProxyProvider<ApiClient, RegistrationRepository>(
          update: (_, api, _) => AppConfig.useOfflineRepositories
              ? const StaticRegistrationRepository()
              : ApiRegistrationRepository(api),
        ),
        ProxyProvider<ApiClient, OnboardingRepository>(
          update: (_, api, _) => AppConfig.useOfflineRepositories
              ? const StaticOnboardingRepository()
              : ApiOnboardingRepository(api),
        ),
      ],
      child: const KhatiRishteyApp(),
    ),
  );
}

class KhatiRishteyApp extends StatelessWidget {
  const KhatiRishteyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>().locale;
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeController>().themeMode,
      routerConfig: AppRouter.router,
    );
  }
}

class AppServices {
  AppServices._();

  static PreferencesService preferences = PreferencesService(
    SharedPreferencesAsync(),
  );
}
