
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_auth/screens/auth/login_screen.dart';
import 'package:flutter_firebase_auth/screens/auth/verify_email_screen.dart';
import 'package:flutter_firebase_auth/screens/home/home_screen.dart';
import 'package:flutter_firebase_auth/screens/home/main_screen.dart';
import 'package:flutter_firebase_auth/services/auth_service.dart';
import 'package:flutter_firebase_auth/services/twostep_service.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      //stream builder keeps track of change in stream and rebuilds the widget when there is a change in the stream
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        //context is exact location of the widget in the widget tree and snapshot is the latest data that we get from the stream
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        if (!snapshot.data!.emailVerified) {
          final isGoogleUser = snapshot.data!.providerData.any(
            (element) => element.providerId == 'google.com',
          );

          if (!isGoogleUser) {
            return const VerifyEmailScreen();
          }
        }

        return TwoStep(uid: snapshot.data!.uid);
      },
    );
  }
}

class TwoStep extends StatefulWidget {
  final String uid;
  const TwoStep({super.key, required this.uid});

  @override
  State<TwoStep> createState() => _TwoStepState();
}

class _TwoStepState extends State<TwoStep> {
  final _authService = AuthService();
  final _twoStepService = TwoStepService();
  bool _authenticated = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkTwoStep();
  }

  Future<void> _checkTwoStep() async {
    final user = await _authService.getUserData();

    // If user document doesn't exist in Firestore, create it with default values
    if (user == null) {
      setState(() {
        _authenticated = true; // Allow access for new users
        _loading = false;
      });
      return;
    }

    // If two-step verification is not enabled, allow access
    if (!user.twoStepVerification) {
      setState(() {
        _authenticated = true;
        _loading = false;
      });
      return;
    }

    // Two-step is enabled, authenticate using device lock (fingerprint/PIN/face)
    final result = await _twoStepService.authenticate();

    setState(() {
      _authenticated = result;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_authenticated) {
      return const MainScreen();
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64),
            const SizedBox(height: 16),
            const Text('Authentication required'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _checkTwoStep,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
