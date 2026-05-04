import 'package:flutter/material.dart';
import 'package:strinkit/core/utils/auth_helper.dart';
import 'dart:async';
import '../../common/app_colors.dart';
import '../../common/app_strings.dart';
import '../../core/utils/internet_service.dart';
import '../home/main_screen.dart';
import '../auth/login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool isOffline = false;
  StreamSubscription<bool>? _internetSub;

  @override
  void initState() {
    super.initState();
    InternetService.startListening();

    _internetSub = InternetService.internetStatusStream.listen((hasInternet) {
      if (!mounted) return;
      setState(() {
        isOffline = !hasInternet;
      });
      if (!hasInternet) {
        _showNoInternetDialog();
      }
    });

    _startNavigationTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: double.infinity, // adjust based on your design
              height: 200,
            ),
            SizedBox(
              width: double.infinity,
              child: Text(
                AppStrings.companyName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 45,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),


          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _internetSub?.cancel();

    InternetService.stopListening();
    super.dispose();
  }


  void _startNavigationTimer() {
    Timer(const Duration(seconds: 3), () async {
      if (!mounted) return;
      if (isOffline) return;

      if (await AuthHelper.decodedToken() != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }
  void _showNoInternetDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("No Internet"),
          content: const Text(
              "Internet connection is not available. Please check your connection."),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();

                bool hasInternet = await InternetService.checkConnection();

                if (hasInternet) {
                  setState(() {
                    isOffline = false;
                  });
                  _startNavigationTimer();
                } else {
                  _showNoInternetDialog(); // show again if still offline
                }
              },
              child: const Text("Retry"),
            ),
          ],
        );
      },
    );
  }
}
