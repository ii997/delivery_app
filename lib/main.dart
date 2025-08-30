import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/supabase_service.dart';
import 'constants/app_colors.dart';
import 'providers/auth_provider.dart';
import 'providers/delivery_provider.dart';
import 'providers/location_provider.dart';
import 'providers/driver_provider.dart';
import 'utils/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseService.initialize();
  
  runApp(const DeliveryApp());
}

class DeliveryApp extends StatelessWidget {
  const DeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DeliveryProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => DriverProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp.router(
            title: 'Delivery App',
            theme: ThemeData(
              primarySwatch: MaterialColor(
                AppColors.primaryColor.value,
                {
                  50: const Color(0xFFE3F2FD),
                  100: const Color(0xFFBBDEFB),
                  200: const Color(0xFF90CAF9),
                  300: const Color(0xFF64B5F6),
                  400: const Color(0xFF42A5F5),
                  500: AppColors.primaryColor,
                  600: const Color(0xFF1E88E5),
                  700: AppColors.primaryDark,
                  800: const Color(0xFF1565C0),
                  900: const Color(0xFF0D47A1),
                },
              ),
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryColor,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
              scaffoldBackgroundColor: AppColors.backgroundColor,
              appBarTheme: const AppBarTheme(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.textWhite,
                elevation: 0,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.textWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}

