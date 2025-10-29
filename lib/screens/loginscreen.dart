// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:horeca_app/screens/forget_password.dart';
import 'package:horeca_app/screens/homepage.dart';
import 'package:horeca_app/screens/signupscreen.dart';
import 'package:horeca_app/widgets/custom_scaffold.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  String mobileNumber = "", password = "";

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _formLogInKey = GlobalKey<FormState>();
  bool rememberPassword = true;
  bool isLoading = false;

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    loadSavedCredentials();
  }

  /// Load saved credentials
  Future<void> loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool('remember_me') ?? false;

    if (remember) {
      setState(() {
        rememberPassword = true;
        phoneController.text = prefs.getString('mobile') ?? '';
        passwordController.text = prefs.getString('password') ?? '';
        mobileNumber = phoneController.text;
        password = passwordController.text;
      });
    }
  }

  /// Save credentials if Remember Me is checked
  Future<void> handleRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberPassword) {
      await prefs.setBool('remember_me', true);
      await prefs.setString('mobile', phoneController.text);
      await prefs.setString('password', passwordController.text);
    } else {
      await prefs.clear();
    }
  }

  /// Login using mobile number and password
  Future<void> userLogIn() async {
    if (!_formLogInKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // Fetch user by mobile number
      final user = await supabase
          .from('users')
          .select('id, email')
          .eq('phone', phoneController.text.trim())
          .maybeSingle();

      if (user == null) {
        throw Exception('No account found with this mobile number');
      }

      final email = user['email'];
      if (email == null || email.isEmpty) {
        throw Exception('This account has no email registered. Please contact support.');
      }

      // Sign in with Supabase using fetched email + password
      final authResponse = await supabase.auth.signInWithPassword(
        email: email,
        password: passwordController.text.trim(),
      );

      if (authResponse.user == null) {
        throw Exception('Invalid password');
      }

      await handleRememberMe();

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Homepage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFee7402),
          content: Text(
            "Login failed: ${e.toString()}",
            style: TextStyle(fontSize: 16.sp),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),
            Expanded(
              flex: 7,
              child: Container(
                padding: EdgeInsets.fromLTRB(25.w, 50.h, 25.w, 20.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(40.r)),
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formLogInKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        /// Title
                        Text(


                          
                          'Welcome!',
                          style: TextStyle(
                            fontSize: 30.sp,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF51AE33),
                          ),
                        ),
                        SizedBox(height: 50.h),

                        /// Mobile Number Field
                        TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your mobile number';
                            } else if (value.length < 10) {
                              return 'Please enter a valid mobile number';
                            }
                            return null;
                          },
                          onChanged: (value) => mobileNumber = value,
                          style: TextStyle(fontSize: 16.sp),
                          decoration: InputDecoration(
                            label: const Text('Mobile Number'),
                            hintText: 'Enter mobile number',
                            hintStyle:
                                TextStyle(color: Colors.black26, fontSize: 14.sp),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
                          ),
                        ),
                        SizedBox(height: 30.h),

                        /// Password Field
                        TextFormField(
                          controller: passwordController,
                          obscureText: true,
                          obscuringCharacter: '*',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            } else if (value.length < 8) {
                              return 'Password must be at least 8 characters';
                            }
                            return null;
                          },
                          onChanged: (value) => password = value,
                          style: TextStyle(fontSize: 16.sp),
                          decoration: InputDecoration(
                            label: const Text('Password'),
                            hintText: 'Enter your password',
                            hintStyle:
                                TextStyle(color: Colors.black26, fontSize: 14.sp),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        /// Remember Me checkbox
                        Row(
                          children: [
                            SizedBox(
                              width: 24.w,
                              height: 24.w,
                              child: Checkbox(
                                value: rememberPassword,
                                onChanged: (bool? value) {
                                  setState(() {
                                    rememberPassword = value ?? false;
                                  });
                                },
                                activeColor: const Color(0xFF51AE33),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Remember Me',
                              style: TextStyle(
                                color: const Color.fromARGB(255, 27, 59, 28),
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),

                        /// Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 55.h,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : userLogIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF51AE33),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text('Login', style: TextStyle(fontSize: 16.sp)),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        /// Forgot Password
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => ForgetPassword()),
                            );
                          },
                          child: Text(
                            "Forgot Password?",
                            style: TextStyle(
                              color: const Color(0xFF8c8e98),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        /// Divider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Divider(
                                thickness: 0.7.h,
                                color: Colors.grey.withOpacity(0.5),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              child: Text(
                                'Sign up with',
                                style: TextStyle(color: Colors.black45, fontSize: 14.sp),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                thickness: 0.7.h,
                                color: Colors.grey.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),

                        /// Social Icons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Icon(FontAwesomeIcons.google, size: 24.sp),
                            Icon(FontAwesomeIcons.facebook, size: 24.sp),
                            Icon(FontAwesomeIcons.twitter, size: 24.sp),
                          ],
                        ),
                        SizedBox(height: 20.h),

                        /// Sign Up Redirect
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Don\'t have an account?',
                              style: TextStyle(color: Colors.black45, fontSize: 14.sp),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (e) => const SignUpScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                ' Sign Up',
                                style: TextStyle(
                                  color: const Color(0xFF51ae33),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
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
          ],
        ),
      ),
    );
  }
}
