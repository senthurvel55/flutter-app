import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';
import '../../common/app_colors.dart';
import '../../common/common_background.dart';
import '../../core/utils/storage_service.dart';
import '../../http/api_client.dart';
import '../../config/endpoints.dart';
import '../home/main_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<StatefulWidget> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController pinController = TextEditingController();

  bool _obscurePin = true;
  final _formKey = GlobalKey<FormState>();
  bool _isLoggingIn = false;
  Future<void> _autoLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoggingIn = true);

    String mobile = mobileController.text.trim();
    String pin = pinController.text.trim();

    var response = await ApiClient.request(
      context: context,
      endpoint: APIs.LOGIN,
      method: "POST",
      body: {"phoneNumber": mobile, "pin": pin},
    );

    setState(() => _isLoggingIn = false);

    if (response["status"] == "SUCCESS") {
      await StorageService.saveToken(response["token"]);


      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      pinController.clear();

      Fluttertoast.showToast(
        msg: response["message"] ?? "Invalid PIN",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CommonBackground(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/pms_logo_no_bg.png',
                          width: MediaQuery.of(context).size.width * 0.7,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                    Text(
                      'Sign In to continue',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.normal,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 26),
                    TextFormField(
                      controller: mobileController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: 'Mobile Number',
                        counterText: "",
                        prefixIcon: const Icon(
                          Icons.phone_android,
                          color: Colors.white70,
                        ),

                        prefixStyle: const TextStyle(color: Colors.white),
                        labelStyle: const TextStyle(color: Colors.white70),
                        floatingLabelStyle: const TextStyle(
                          color: Colors.white,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.white54),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Mobile number is required";
                        }
                        if (value.length != 10) {
                          return "Enter valid 10-digit mobile number";
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16),
                    TextFormField(
                      controller: pinController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: _obscurePin,
                      obscuringCharacter: '●',
                      enableSuggestions: false,
                      autocorrect: false,
                      showCursor: false,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        letterSpacing: 12,
                        fontWeight: FontWeight.bold,
                      ),

                      decoration: InputDecoration(
                        labelText: 'Enter PIN',
                        counterText: "",
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Colors.white70,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePin
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.white70,
                          ),
                          onPressed: () {
                            setState(() => _obscurePin = !_obscurePin);
                          },
                        ),
                      ),

                      onChanged: (value) {
                        if (value.length == 4 && !_isLoggingIn) {
                          FocusScope.of(context).unfocus();
                          _autoLogin();
                        }
                      },

                      validator: (value) {
                        if (value == null || value.length != 4) {
                          return "Enter 4-digit PIN";
                        }
                        return null;
                      },
                    ),

                    // SizedBox(height: 26),
                    // SizedBox(
                    //   width: double.infinity,
                    //   height: 49,
                    //   child: ElevatedButton(
                    //     onPressed: () async {
                    //       String un = "";
                    //       String pwd = "";
                    //
                    //       if (!_formKey.currentState!.validate()) {
                    //         return; // show field errors
                    //       }
                    //
                    //       var jsonBody = {"email": un, "password": pwd};
                    //
                    //       var response = await ApiClient.request(
                    //         context: context,
                    //         endpoint: APIs.LOGIN,
                    //         method: "POST",
                    //         body: jsonBody,
                    //       );
                    //
                    //       if (response["status"] == 'SUCCESS') {
                    //         String token = response["token"];
                    //
                    //         Fluttertoast.showToast(
                    //           msg: "Login Successful",
                    //           toastLength: Toast.LENGTH_SHORT,
                    //           gravity: ToastGravity.BOTTOM,
                    //           fontSize: 16.0,
                    //         );
                    //
                    //         await StorageService.saveToken(token);
                    //
                    //         Navigator.pushReplacement(
                    //           context,
                    //           MaterialPageRoute(
                    //             builder: (context) => const HomeScreen(),
                    //           ),
                    //         );
                    //       } else {
                    //         // Display failure message
                    //         Fluttertoast.showToast(
                    //           msg: response["message"] ?? "Login Failed",
                    //           toastLength: Toast.LENGTH_SHORT,
                    //           gravity: ToastGravity.BOTTOM,
                    //           backgroundColor: Colors.red,
                    //           textColor: Colors.white,
                    //           fontSize: 16.0,
                    //         );
                    //       }
                    //     },
                    //     style: ElevatedButton.styleFrom(
                    //       backgroundColor: AppColors.secondary,
                    //       shape: RoundedRectangleBorder(
                    //         borderRadius: BorderRadius.circular(10),
                    //       ),
                    //     ),
                    //     child: Text(
                    //       'Login',
                    //       style: TextStyle(
                    //         color: Colors.white,
                    //         fontSize: 16,
                    //         fontWeight: FontWeight.bold,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have account?",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Navigate to signup
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Text(
                              "SignUp",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
