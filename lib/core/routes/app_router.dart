import 'package:go_router/go_router.dart';
import 'package:drone/features/splash/splash_screen.dart';
import 'package:drone/features/showcase/showcase_screen.dart';
import 'package:drone/features/home/main_layout.dart';
import 'package:drone/features/auth/login_screen.dart';
import 'package:drone/features/auth/register_screen.dart';
import 'package:drone/features/dashboard/pilot_dashboard_screen.dart';

import 'package:drone/features/profile/settings_screen.dart';

// Drone Modülü
import 'package:drone/features/inventory/drone_list_screen.dart';
import 'package:drone/features/inventory/drone_form_screen.dart';

// Batarya Modülü
import 'package:drone/features/inventory/battery_list_screen.dart';
import 'package:drone/features/inventory/battery_form_screen.dart';

// Lokasyon Modülü
import 'package:drone/features/inventory/location_list_screen.dart';
import 'package:drone/features/inventory/location_form_screen.dart';

// Kalkış ve İniş Noktaları Modülü
import 'package:drone/features/inventory/takeoff_point_list_screen.dart';
import 'package:drone/features/inventory/takeoff_point_form_screen.dart';

// Tehlikeler Modülü
import 'package:drone/features/inventory/hazard_list_screen.dart';
import 'package:drone/features/inventory/hazard_form_screen.dart';

// Risk Değerlendirmeleri Modülü
import 'package:drone/features/inventory/risk_list_screen.dart';
import 'package:drone/features/inventory/risk_form_screen.dart';

// Hava Sahası Modülü
import 'package:drone/features/inventory/airspace_list_screen.dart';
import 'package:drone/features/inventory/airspace_form_screen.dart';

// Hava Durumu Modülü
import 'package:drone/features/inventory/weather_list_screen.dart';
import 'package:drone/features/inventory/weather_form_screen.dart';

// Uçuş Planı Modülü
import 'package:drone/features/inventory/flight_plan_list_screen.dart';
import 'package:drone/features/inventory/flight_plan_form_screen.dart';
import 'package:drone/features/inventory/flight_log_list_screen.dart';
import 'package:drone/features/inventory/flight_log_form_screen.dart';
import 'package:drone/features/inventory/shot_list_screen.dart';
import 'package:drone/features/inventory/shot_list_form_screen.dart';
import 'package:drone/features/inventory/shot_detail_screen.dart';
import 'package:drone/features/inventory/media_gallery_screen.dart';
import 'package:drone/features/inventory/media_upload_screen.dart';
import 'package:drone/features/inventory/portfolio_list_screen.dart';
import 'package:drone/features/inventory/portfolio_form_screen.dart';
import 'package:drone/features/inventory/portfolio_detail_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/showcase', builder: (context, state) => const ShowcaseScreen()),
    GoRoute(path: '/home', builder: (context, state) => const MainLayout()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
    GoRoute(path: '/pilot_dashboard', builder: (context, state) => const PilotDashboardScreen()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
    
    // Drone Rotaları
    GoRoute(path: '/add_drone', builder: (context, state) => const DroneListScreen()),
    GoRoute(
      path: '/drone_form',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return DroneFormScreen(drone: extra);
      },
    ),
    
    // Batarya Rotaları
    GoRoute(path: '/add_battery', builder: (context, state) => const BatteryListScreen()),
    GoRoute(
      path: '/battery_form',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return BatteryFormScreen(battery: extra);
      },
    ),
    
    // Lokasyon Rotaları
    GoRoute(path: '/add_location', builder: (context, state) => const LocationListScreen()),
    GoRoute(
      path: '/location_form',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return LocationFormScreen(location: extra);
      },
    ),
    
    // Kalkış / İniş Noktaları Rotaları
    GoRoute(path: '/add_takeoff_point', builder: (context, state) => const TakeoffPointListScreen()),
    GoRoute(
      path: '/takeoff_point_form',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return TakeoffPointFormScreen(point: extra);
      },
    ),
    
    // Tehlikeler Modülü Rotaları
    GoRoute(path: '/add_hazard', builder: (context, state) => const HazardListScreen()),
    GoRoute(
      path: '/hazard_form',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return HazardFormScreen(hazard: extra);
      },
    ),
    
    // Risk Değerlendirme Rotaları
    GoRoute(path: '/add_risk', builder: (context, state) => const RiskListScreen()),
    GoRoute(path: '/risk_form', builder: (context, state) => const RiskFormScreen()),
    
    // Hava Sahası (NOTAM) Rotaları
    GoRoute(path: '/add_airspace', builder: (context, state) => const AirspaceListScreen()),
    GoRoute(path: '/airspace_form', builder: (context, state) => const AirspaceFormScreen()),
    
    // Hava Durumu Rotaları
    GoRoute(path: '/add_weather', builder: (context, state) => const WeatherListScreen()),
    GoRoute(path: '/weather_form', builder: (context, state) => const WeatherFormScreen()),
    
    // Uçuş Planı Rotaları
    GoRoute(path: '/add_flight_plan', builder: (context, state) => const FlightPlanListScreen()),
    GoRoute(path: '/flight_plan_form', builder: (context, state) => const FlightPlanFormScreen()),
    
    // Uçuş Kayıtları (Logbook) Rotaları
    GoRoute(path: '/add_flight', builder: (context, state) => const FlightLogListScreen()),
    GoRoute(
      path: '/flight_log_form', 
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return FlightLogFormScreen(initialPlan: extra);
      }
    ),
    // Çekim Listeleri (Shot List) Rotaları
    GoRoute(path: '/add_shot_list', builder: (context, state) => const ShotListScreen()),
    GoRoute(path: '/shot_list_form', builder: (context, state) => const ShotListFormScreen()),
    GoRoute(
      path: '/shot_detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return ShotDetailScreen(shotList: extra);
      }
    ),
    
    // Medya Rotaları
    GoRoute(path: '/add_media', builder: (context, state) => const MediaGalleryScreen()),
    GoRoute(path: '/media_upload', builder: (context, state) => const MediaUploadScreen()),
    
    // Portföy Rotaları
    GoRoute(path: '/portfolio_list', builder: (context, state) => const PortfolioListScreen()),
    GoRoute(path: '/portfolio_form', builder: (context, state) => const PortfolioFormScreen()),
    GoRoute(
      path: '/portfolio_detail', 
      builder: (context, state) {
        final portfolio = state.extra as Map<String, dynamic>? ?? {};
        return PortfolioDetailScreen(portfolio: portfolio);
      }
    ),
  ],
);
