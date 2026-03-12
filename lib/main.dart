import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_auth/constants/app_routes.dart';
import 'package:flutter_firebase_auth/models/user_model.dart';
import 'package:flutter_firebase_auth/screens/auth/forgot_password_screen.dart';
import 'package:flutter_firebase_auth/screens/auth/login_screen.dart';
import 'package:flutter_firebase_auth/screens/auth/register_screen.dart';
import 'package:flutter_firebase_auth/screens/auth/wrapper.dart';
import 'package:flutter_firebase_auth/screens/home/home_screen.dart';
import 'package:flutter_firebase_auth/screens/home/profile_screen.dart';
import 'package:flutter_firebase_auth/screens/home/search_screen.dart';
import 'package:flutter_firebase_auth/screens/home/video_screen.dart';
import 'package:flutter_firebase_auth/screens/setting/edit_profile_screen.dart';
import 'package:flutter_firebase_auth/screens/setting/twostep_screen.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const Wrapper()),
        GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
        GetPage(name: AppRoutes.register, page: () => const RegisterScreen()),
        GetPage(
          name: AppRoutes.forgotPassword,
          page: () => const ForgotPasswordScreen(),
        ),
        GetPage(name: AppRoutes.home, page: () => const HomeScreen()),
        GetPage(name: AppRoutes.search, page: () => const SearchScreen()),
        GetPage(name: AppRoutes.video, page: () => const VideoScreen()),
        GetPage(name: AppRoutes.profile, page: () => const ProfileScreen()),
        GetPage(name: AppRoutes.twostep, page: () => const TwostepScreen()),
        GetPage(
          name: AppRoutes.editProfile,
          page: () {
            // Get.arguments gives us whatever we passed when navigating
            final user = Get.arguments as UserModel;
            return EditProfileScreen(currentUser: user);
          },
        ),
      ],
    );
  }
}
