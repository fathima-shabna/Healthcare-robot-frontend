import 'dart:convert';
import 'package:carepulseapp/home.dart';
import 'package:carepulseapp/loginApi.dart';
import 'package:carepulseapp/fcmtoken.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

int? lid;

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ValueNotifier<bool> _obscurePassword = ValueNotifier(true);
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  Future<void> loginUser(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    _isLoading.value = true;

    String username = emailController.text.trim();
    String password = passwordController.text.trim();

    try {
      // Get FCM token (with error handling)
      String? fcmToken;
      try {
        fcmToken = FCMService.getCurrentToken();
        print("Using FCM Token: $fcmToken");
      } catch (e) {
        print("Error getting FCM token: $e");
        // Continue login even if FCM token fails
      }

      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ));

      final response = await dio.post(
        "$baseUrl/api/login/",
        data: jsonEncode({
          "username": username,
          "password": password,
          "fcm_token": fcmToken,
        }),
        options: Options(
          headers: {"Content-Type": "application/json"},
        ),
      );

      final data = response.data;
      print("Login response: $data");

      if (data['error'] != null) {
        // Show error
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['error']),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        // Login successful
        lid = data['user_id'];
        
        // Send FCM token to backend (non-blocking)
        if (fcmToken != null && lid != null) {
          FCMService.sendFcmTokenToBackend(lid.toString()).then((success) {
            if (success) {
              print('FCM token sent to backend successfully');
            } else {
              print('Failed to send FCM token - will retry later');
            }
          });
        }

        // Navigate to Dashboard
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => DashboardPage()),
          );
        }
      }
    } catch (e) {
      print("Login error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Login failed: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themePrimary = const Color(0xFF47B5FF);
    final themeSecondary = const Color(0xFF1C215D);

    return Scaffold(
      backgroundColor: themeSecondary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Determine whether the device is tablet or not based on width
          double deviceWidth = constraints.maxWidth;
          bool isTablet = deviceWidth > 600;

          double containerMaxWidth = isTablet ? 560 : 420;
          double containerMinHeight = isTablet ? 680 : 520;
          double horizontalPadding = isTablet ? 80 : 28;
          double verticalPadding = isTablet ? 60 : 32;
          double containerHorizontal = isTablet ? 48 : 30;
          double containerVertical = isTablet ? 60 : 40;

          double logoSize = isTablet ? 120 : 82;
          double iconSize = isTablet ? 72 : 48;
          double h1Size = isTablet ? 36 : 26;
          double h1Spacing = isTablet ? 36 : 24;
          double hintSize = isTablet ? 26 : 17;
          double inputFontSize = isTablet ? 22 : 16;
          double inputPaddingVertical = isTablet ? 28 : 20;
          double inputPaddingHorizontal = isTablet ? 26 : 18;
          double buttonHeight = isTablet ? 70 : 55;
          double buttonFontSize = isTablet ? 26 : 19;
          double formSpacing = isTablet ? 38 : 32;
          double smallSpace = isTablet ? 34 : 24;
          double logoTopSpace = isTablet ? 36 : 24;
          double welcomeBottom = isTablet ? 20 : 11;
          double buttonIconSize = isTablet ? 36 : 22;
          double buttonGap = isTablet ? 16 : 10;

          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxWidth: containerMaxWidth,
                  minHeight: containerMinHeight,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: containerHorizontal,
                  vertical: containerVertical,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: themePrimary.withOpacity(0.18),
                      blurRadius: 25,
                      spreadRadius: 2,
                    )
                  ],
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      Colors.blueGrey.shade50,
                      Colors.white,
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // App icon with gradient
                    Container(
                      height: logoSize,
                      width: logoSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            themePrimary,
                            themePrimary.withOpacity(0.7),
                            Colors.white.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: themePrimary.withOpacity(0.12),
                            blurRadius: isTablet ? 24 : 16,
                            offset: Offset(0, isTablet ? 9 : 6),
                          )
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.health_and_safety_rounded,
                          color: const Color(0xFF0077B6),
                          size: iconSize,
                        ),
                      ),
                    ),
                    SizedBox(height: logoTopSpace),
                    Text(
                      "Welcome to HealthcareRobot 👋",
                      style: TextStyle(
                        fontSize: h1Size,
                        fontWeight: FontWeight.bold,
                        color: themeSecondary,
                        fontFamily: 'Montserrat',
                        letterSpacing: isTablet ? 1.7 : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: welcomeBottom),
                    Text(
                      "Login to continue",
                      style: TextStyle(
                        color: Colors.teal,
                        fontSize: hintSize,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: isTablet ? 48 : 35),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Username field
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(
                              color: themeSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: inputFontSize,
                            ),
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                vertical: inputPaddingVertical,
                                horizontal: inputPaddingHorizontal,
                              ),
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: Color(0xFF0077B6),
                                size: isTablet ? 32 : 24,
                              ),
                              labelText: "Username",
                              labelStyle: TextStyle(
                                color: themeSecondary.withOpacity(0.75),
                                fontWeight: FontWeight.w500,
                                fontSize: isTablet ? 19 : null,
                              ),
                              filled: true,
                              fillColor: Colors.blueGrey.shade50,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                  color: themePrimary.withOpacity(0.13),
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                  color: themePrimary,
                                  width: 2,
                                ),
                              ),
                            ),
                            validator: (value) =>
                                value!.isEmpty ? "Enter your username" : null,
                          ),
                          SizedBox(height: smallSpace),
                          // Password field
                          ValueListenableBuilder(
                            valueListenable: _obscurePassword,
                            builder: (context, value, _) {
                              return TextFormField(
                                controller: passwordController,
                                obscureText: value,
                                style: TextStyle(
                                  color: themeSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: inputFontSize,
                                ),
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: inputPaddingVertical,
                                    horizontal: inputPaddingHorizontal,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.lock_outline_rounded,
                                    color: Color(0xFF0077B6),
                                    size: isTablet ? 32 : 24,
                                  ),
                                  labelText: "Password",
                                  labelStyle: TextStyle(
                                    color: themeSecondary.withOpacity(0.75),
                                    fontWeight: FontWeight.w500,
                                    fontSize: isTablet ? 19 : null,
                                  ),
                                  filled: true,
                                  fillColor: Colors.blueGrey.shade50,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide(
                                      color: themePrimary.withOpacity(0.13),
                                      width: 1,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide(
                                      color: themePrimary,
                                      width: 2,
                                    ),
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      value
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: themePrimary,
                                      size: isTablet ? 32 : 24,
                                    ),
                                    onPressed: () =>
                                        _obscurePassword.value = !_obscurePassword.value,
                                  ),
                                ),
                                validator: (value) =>
                                    value!.isEmpty ? "Enter your password" : null,
                              );
                            },
                          ),
                          SizedBox(height: formSpacing),
                          // Login button
                          ValueListenableBuilder(
                            valueListenable: _isLoading,
                            builder: (context, isLoading, _) {
                              return SizedBox(
                                width: double.infinity,
                                height: buttonHeight,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: themePrimary,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    shadowColor: Colors.transparent,
                                    padding: EdgeInsets.zero,
                                  ),
                                  onPressed: isLoading
                                      ? null
                                      : () => loginUser(context),
                                  child: isLoading
                                      ? SizedBox(
                                          width: buttonIconSize,
                                          height: buttonIconSize,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 3,
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.lock_open_rounded,
                                              color: Colors.white,
                                              size: buttonIconSize,
                                            ),
                                            SizedBox(width: buttonGap),
                                            Text(
                                              "Login",
                                              style: TextStyle(
                                                fontFamily: 'Montserrat',
                                                fontSize: buttonFontSize,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                letterSpacing: 0.7,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: isTablet ? 33 : 22),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}