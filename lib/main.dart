import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'constants/app_colors.dart';
import 'constants/app_text_styles.dart';
import 'constants/responsive_utils.dart';
import 'models/motor_state.dart' show AppLanguage;
import 'providers/motor_provider.dart';
import 'screens/main_scaffold.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.surfaceContainerLowest,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final savedLanguage = await MotorProvider.loadInitialLanguage();
  runApp(SmartMotorApp(initialLanguage: savedLanguage));
}

class SmartMotorApp extends StatelessWidget {
  final MotorProvider? motorProvider;
  final bool skipAuth;
  final AppLanguage initialLanguage;

  const SmartMotorApp({
    super.key,
    this.motorProvider,
    this.skipAuth = false,
    this.initialLanguage = AppLanguage.marathi,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: ResponsiveUtils.designSize,
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) {
        return ChangeNotifierProvider<MotorProvider>(
          create: (_) =>
              motorProvider ??
              (MotorProvider(initialLanguage: initialLanguage)..init()),
          child: MaterialApp(
            title: 'UNICON AGRO CONTROLS · Smart Motor',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              scaffoldBackgroundColor: AppColors.surface,
              textTheme: AppTextStyles.buildThemeTextTheme(
                ThemeData.light().textTheme,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
              ),
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                surface: AppColors.surface,
                primary: AppColors.primary,
                secondary: AppColors.activeGreen,
                tertiary: AppColors.alertAmber,
                error: AppColors.error,
              ),
              splashFactory: InkSparkle.splashFactory,
            ),
            builder: (context, child) {
              // Clamp OS font scaling so UI never overflows or becomes oversized
              final mq = MediaQuery.of(context);
              final clampedScaler = mq.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.12,
              );
              return MediaQuery(
                data: mq.copyWith(textScaler: clampedScaler),
                child: ResponsivePhoneFrame(
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: skipAuth ? const MainScaffold() : const SplashScreen(),
          ),
        );
      },
    );
  }
}
