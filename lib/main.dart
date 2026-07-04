import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:food_delivery_app/screens/admin/admin_ad_control.dart';
import 'services/fcm_service.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/map_picker_screen.dart';
import 'providers/auth_provider.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'models/cart_model.dart';
import 'screens/admin/admin_orders_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/explore_menu_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_confirmation_screen.dart';
import 'screens/track_order_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/addresses_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/rate_order_screen.dart';
import 'screens/live_tracking_screen.dart';
import 'screens/settings_screen.dart';
import 'providers/ad_provider.dart'; //  ADD

// Global cart singleton
final CartModel globalCart = CartModel();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization with options file
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  //  Initialize Notification Service (for local notifications)
  await NotificationService.init();

  // 🔥 INITIALIZE FCM SERVICE (for push notifications)
  await FcmService.init();

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(const FoodRushApp());
}

class FoodRushApp extends StatelessWidget {
  const FoodRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AdProvider()), // ✅ ADD
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'FoodRush',
            debugShowCheckedModeBanner: false,

            // ── THEME ─────────────────────────────────────────────
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,

            // ── ROUTES ────────────────────────────────────────────
            initialRoute: '/',
            routes: {
              '/': (_) => const WelcomeScreen(),
              '/login': (_) => const LoginScreen(),
              '/signup': (_) => const SignupScreen(),
              '/home': (_) => const HomeScreen(),
              '/explore': (_) => const ExploreMenuScreen(),
              '/cart': (_) => const CartScreen(),
              '/checkout': (_) => const CheckoutScreen(),
              '/order-confirmation': (_) => const OrderConfirmationScreen(),
              '/track-order': (_) => const TrackOrderScreen(),
              '/orders': (_) => const OrdersScreen(),
              '/profile': (_) => const ProfileScreen(),
              '/favorites': (_) => const FavoritesScreen(),
              '/addresses': (_) => const AddressesScreen(),
              '/payment': (_) => const PaymentScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/map-picker': (context) => const MapPickerScreen(),
              '/admin-orders': (context) => const AdminOrdersScreen(),
              '/admin-ads': (context) => const AdminAdControlScreen(),
            },

            // ── DYNAMIC ROUTES ───────────────────────────────────
            onGenerateRoute: (settings) {
              if (settings.name == '/rate-order') {
                final orderId = settings.arguments as String? ?? '';
                return MaterialPageRoute(
                  builder: (_) => RateOrderScreen(orderId: orderId),
                );
              }

              if (settings.name == '/live-tracking') {
                final orderId = settings.arguments as String? ?? '';
                return MaterialPageRoute(
                  builder: (_) => LiveTrackingScreen(orderId: orderId),
                );
              }

              return null;
            },
          );
        },
      ),
    );
  }
}

// ── THEME PROVIDER ────────────────────────────────────────────────────────
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  void toggleTheme() {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setTheme(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
}
