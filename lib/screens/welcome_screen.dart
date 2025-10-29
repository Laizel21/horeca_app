import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:horeca_app/screens/loginscreen.dart';
import 'package:horeca_app/screens/signupscreen.dart';
import 'package:horeca_app/widgets/custom_scaffold.dart';
import 'package:horeca_app/widgets/welcome_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure ScreenUtil is initialized higher up (in main.dart)
    return CustomScaffold(
      child: Column(
        children: [
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: EdgeInsets.only(top: 50.h),
              child: ShaderMask(
                shaderCallback: (bounds) {
                  return const RadialGradient(
                    center: Alignment.center,
                    radius: 1.8,
                    colors: [
                      Color(0xFFee7402),
                      Color(0xFFee7402),
                      Color(0xFFee7402),
                      Colors.transparent,
                    ],
                    stops: [0.10, 0.8, 0.8, 0.10],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.dstIn,
                child: Container(
                  width: 300.w,
                  height: 162.h,
                  decoration: const BoxDecoration(
                    color: Color(0xFFee7402),
                  ),
                  child: Image.asset(
                    'assets/images/Colche.jpeg',
                    width: 300.w,
                    height: 162.h,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          Flexible(
            flex: 8,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 40.w),
              child: Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "Welcome to Horeca!\n",
                        style: TextStyle(
                          fontSize: 30.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      TextSpan(
                        text:
                            '\nYour gateway to seamless restaurant management and exceptional dining experiences.',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Flexible(
            flex: 1,
            child: Align(
              alignment: Alignment.bottomRight,
              child: Row(
                children: [
                  Expanded(
                    child: WelcomeButton(
                      buttonText: 'Log In',
                      onTap: const Loginscreen(),
                      color: const Color(0xFF51AE33),
                    ),
                  ),
                  Expanded(
                    child: WelcomeButton(
                      buttonText: 'Sign Up',
                      onTap: const SignUpScreen(),
                      color: const Color(0xFF51AE33),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
