import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'theme/app_theme.dart';
import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/manage_gallery_page.dart';
import 'pages/gallery_screen.dart';
import 'pages/google_map_page.dart';
import 'pages/image_edit_page.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FlutterGalleryApp());
}

class FlutterGalleryApp extends StatelessWidget {
  const FlutterGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Gallery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: SplashPage.routeName,
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          case SplashPage.routeName:
            page = const SplashPage();
            break;
          case LoginPage.routeName:
            page = const LoginPage();
            break;
          case RegisterPage.routeName:
            page = const RegisterPage();
            break;
          case DashboardPage.routeName:
            if (!AuthService.isLoggedIn) {
              return MaterialPageRoute(builder: (_) => const LoginPage());
            }
            page = const DashboardPage();
            break;
          case ManageGalleryPage.routeName:
            if (!AuthService.isLoggedIn) {
              return MaterialPageRoute(builder: (_) => const LoginPage());
            }
            page = const ManageGalleryPage();
            break;
          case GalleryScreen.routeName:
            page = const GalleryScreen();
            break;
          case GoogleMapPage.routeName:
            page = const GoogleMapPage();
            break;
          case '/image-edit':
            final args = settings.arguments as Map<String, dynamic>?;
            page = ImageEditPage(initialImage: args?['image']);
            break;
          default:
            page = const SplashPage();
        }
        return MaterialPageRoute(builder: (_) => page, settings: settings);
      },
    );
  }
}
