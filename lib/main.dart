import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/view/portofolio/blog/blog_screen.dart';
import 'package:veterinary_principles/view/portofolio/contact/contact_screen.dart';
import 'package:veterinary_principles/view/portofolio/home/home_screen.dart';
import 'package:veterinary_principles/view/portofolio/services/services_screen.dart';
import 'compnanet/app_colors.dart';
import 'compnanet/app_localizations.dart';
import 'prov/auth_provider.dart';
import 'prov/lab_provider.dart';
import 'prov/language_provider.dart';
import 'prov/veterinary_provider.dart';
import 'prov/financial_provider.dart';
import 'prov/accounting_provider.dart';
import 'prov/analytic_provider.dart';
import 'prov/currency_provider.dart';
import 'prov/website_settings_provider.dart';
import 'services/app_storage_service.dart';
import 'services/erp_workspace.dart';
import 'view/auth/login.dart';
import 'view/portofolio/about/about_screen.dart';
import 'view/portofolio/profile/profile_screen.dart';
import 'view/erp/erp_layout.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorageService.instance.init();
  runApp(AppStorageService.instance.isInitialized
      ? const MyApp()
      : const _StorageRecoveryApp());
}

class _StorageRecoveryApp extends StatefulWidget {
  const _StorageRecoveryApp();

  @override
  State<_StorageRecoveryApp> createState() => _StorageRecoveryAppState();
}

class _StorageRecoveryAppState extends State<_StorageRecoveryApp> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    await AppStorageService.instance.init();
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    if (AppStorageService.instance.isInitialized) return const MyApp();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('تعذّر فتح بيانات النظام على هذا الجهاز'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _retrying ? null : _retry,
                    child: Text(_retrying ? 'جارٍ فتح البيانات' : 'إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => VeterinaryProvider()),
        ChangeNotifierProvider(create: (context) =>
            LabProvider(veterinary: context.read<VeterinaryProvider>())),
        ChangeNotifierProvider(create: (_) => FinancialProvider()),
        ChangeNotifierProvider(create: (_) => AccountingProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticProvider()),
        ChangeNotifierProvider(create: (_) => CurrencyProvider()),
        ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
        ChangeNotifierProvider(create: ErpWorkspace.create),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            title: 'المبادئ البيطرية',
            debugShowCheckedModeBanner: false,
            locale: languageProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
            ],
            theme: ThemeData(
              useMaterial3: true,
              fontFamily: 'TajawalR',
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                primary: AppColors.primary,
                secondary: AppColors.secondary,
              ),
              inputDecorationTheme: const InputDecorationTheme(
                border: InputBorder.none,
              ),
              textTheme: const TextTheme(
                bodyLarge: TextStyle(fontFamily: 'TajawalR'),
                bodyMedium: TextStyle(fontFamily: 'TajawalR'),
                bodySmall: TextStyle(fontFamily: 'TajawalL'),
                titleLarge: TextStyle(fontFamily: 'TajawalM'),
                titleMedium: TextStyle(fontFamily: 'TajawalM'),
                titleSmall: TextStyle(fontFamily: 'TajawalM'),
                labelLarge: TextStyle(fontFamily: 'TajawalM'),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  textStyle: const TextStyle(fontFamily: 'TajawalM'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              snackBarTheme: const SnackBarThemeData(
                backgroundColor: AppColors.primary,
                contentTextStyle: TextStyle(
                  fontFamily: 'TajawalM',
                  color: AppColors.white,
                ),
              ),
            ),
            home: const  HomeScreen(),
            routes: {
              '/home': (context) => const HomeScreen(),
              '/about': (context) => const AboutScreen(),
              '/services': (context) => const ServicesScreen(),
              '/blog': (context) => const BlogScreen(),
              '/contact': (context) => const ContactScreen(),
              '/login': (context) => const Login(),
              '/profile': (context) => context.watch<AuthProvider>().isAuthenticated
                  ? const ProfileScreen()
                  : const Login(),
              '/erp': (context) {
                final auth = context.watch<AuthProvider>();
                if (!auth.isAuthenticated) {
                  return const Login();
                }
                if (auth.currentUserRole == 'عميل') {
                  return const ProfileScreen();
                }
                return const ErpLayout();
              },
            },
          );
        },
      ),
    );
  }
}
