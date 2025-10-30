import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:horeca_app/screens/homepage.dart';
import 'package:horeca_app/screens/loginscreen.dart';
import 'package:horeca_app/widgets/custom_scaffold.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formSignupKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool agreePersonalData = true;
  bool isLoading = false;

  final supabase = Supabase.instance.client;

  /// 🔹 Register User and Save Data to Supabase
  Future<void> registerUser() async {
    final fullName = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;

    if (!_formSignupKey.currentState!.validate()) return;

    if (!agreePersonalData) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to processing of personal data')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // ✅ Sign up using email/password
      final AuthResponse response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Sign up failed — invalid response from Supabase');
      }

      // ✅ Save extra user info in "users" table
      await supabase.from('users').upsert({
        'id': response.user!.id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Account created successfully! Please check your email for verification.',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      );

      // ✅ Navigate to homepage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Homepage()),
      );
    } catch (e, stackTrace) {
      // ignore: avoid_print
      print("Sign up error: $e");
      // ignore: avoid_print
      print(stackTrace);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'Registration failed: ${e.toString()}',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const Expanded(flex: 1, child: SizedBox(height: 10)),
                      Expanded(
                        flex: 8,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(25, 50, 25, 40),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(40)),
                          ),
                          child: Form(
                            key: _formSignupKey,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Text(
                                  'Get Started',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF51AE33),
                                  ),
                                ),

                                Column(
                                  children: [
                                    const SizedBox(height: 10),
                                    // Full Name
                                    TextFormField(
                                      controller: nameController,
                                      validator: (value) => value == null || value.trim().isEmpty
                                          ? 'Full Name is required'
                                          : null,
                                      decoration: InputDecoration(
                                        label: const Text('Full Name'),
                                        hintText: 'Enter Full Name',
                                        hintStyle: const TextStyle(color: Colors.black26),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Email
                                    TextFormField(
                                      controller: emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return 'Email is required';
                                        } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                                          return 'Enter a valid email';
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                        label: const Text('Email'),
                                        hintText: 'Enter Email',
                                        hintStyle: const TextStyle(color: Colors.black26),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Mobile Number
                                    TextFormField(
                                      controller: phoneController,
                                      keyboardType: TextInputType.phone,
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return 'Mobile Number is required';
                                        } else if (value.trim().length < 7) {
                                          return 'Enter a valid Mobile Number';
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                        label: const Text('Mobile Number'),
                                        hintText: 'Enter Mobile Number',
                                        hintStyle: const TextStyle(color: Colors.black26),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Password
                                    TextFormField(
                                      controller: passwordController,
                                      obscureText: true,
                                      obscuringCharacter: '*',
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Password is required';
                                        } else if (value.length < 8) {
                                          return 'Password must be at least 8 characters';
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                        label: const Text('Password'),
                                        hintText: 'Enter Password',
                                        hintStyle: const TextStyle(color: Colors.black26),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Personal Data Checkbox
                                    Row(
                                      children: [
                                        Checkbox(
                                          value: agreePersonalData,
                                          onChanged: (bool? value) {
                                            setState(() => agreePersonalData = value!);
                                          },
                                          activeColor: const Color(0xFF51AE33),
                                        ),
                                        const Text(
                                          'I agree to processing of ',
                                          style: TextStyle(color: Colors.black45, fontSize: 13),
                                        ),
                                        const Text(
                                          'personal data',
                                          style: TextStyle(
                                            color: Color(0xFF51AE33),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                // 🔹 Signup Button
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: isLoading ? null : registerUser,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF51AE33),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: isLoading
                                        ? const CircularProgressIndicator(color: Colors.white)
                                        : const Text('Sign Up', style: TextStyle(fontSize: 16)),
                                  ),
                                ),

                                // Footer
                                Column(
                                  children: [
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Expanded(child: Divider(thickness: 0.7, color: Colors.grey)),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 10),
                                          child: Text('Sign up with', style: TextStyle(color: Colors.black45)),
                                        ),
                                        const Expanded(child: Divider(thickness: 0.7, color: Colors.grey)),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Icon(FontAwesomeIcons.google),
                                        Icon(FontAwesomeIcons.facebook),
                                        Icon(FontAwesomeIcons.twitter),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text('Already have an account? ',
                                            style: TextStyle(color: Colors.black45)),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(builder: (e) => const Loginscreen()),
                                            );
                                          },
                                          child: const Text(
                                            'Sign in',
                                            style: TextStyle(
                                              color: Color(0xFF51AE33),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
