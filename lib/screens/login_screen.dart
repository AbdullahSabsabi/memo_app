import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:memo/forms/login_form.dart';
import 'package:memo/functions/custom_input_decoration.dart';
import 'package:memo/navigation_bar.dart';
import 'package:memo/screens/create_account_screen.dart';
import 'package:memo/screens/forgot_password_screen.dart';
import 'package:memo/widgets/logo_widget.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                LogoWidget(),

                const SizedBox(height: 40),

                ReactiveForm(
                  formGroup: formLogin,
                  child: Column(
                    children: [
                      ReactiveTextField<String>(
                        keyboardType: TextInputType.emailAddress,

                        formControlName: 'email',
                        decoration: inputDecoration(
                          hint: 'Enter your email',
                          icon: Icons.email_outlined,
                        ),
                        validationMessages: {
                          ValidationMessage.required: (error) =>
                              'Email is required',
                          ValidationMessage.email: (error) =>
                              'Enter a valid email address',
                        },
                      ),
                      const SizedBox(height: 10),

                      ReactiveTextField<String>(
                        formControlName: 'password',
                        obscureText: true,
                        decoration: inputDecoration(
                          hint: 'Enter your password',
                          icon: Icons.lock_outline,
                        ),
                        validationMessages: {
                          ValidationMessage.required: (error) =>
                              'Password is required',
                          ValidationMessage.minLength: (error) =>
                              'Password must be at least 6 characters',
                        },
                      ),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ForgotPassScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),

                      ReactiveFormConsumer(
                        builder: (context, form, child) {
                          return ElevatedButton(
                            onPressed: () {
                              loginSubmit(context, form);
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                            child: const Text(
                              'Sign in',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 5),

                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateAccountScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Create Account',
                          style: TextStyle(color: Color(0xff1272CA)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void loginSubmit(BuildContext context, FormGroup form) async {
    if (form.valid) {
      final enteredEmail = form.control('email').value as String;
      final enteredPassword = form.control('password').value as String;

      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final usersJson = prefs.getString('users_map');
      if (usersJson == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No users found, please create an account'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final Map<String, dynamic> usersMap = json.decode(usersJson);

      if (usersMap.containsKey(enteredEmail)) {
        final userData = usersMap[enteredEmail];
        final savedPassword = userData['password'];

        if (enteredPassword == savedPassword) {
          await prefs.setBool('is_logged_in', true);
          await prefs.setString('current_user_email', enteredEmail);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text('Login success'),
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MainNavigationWrapper()),
          );
          return;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email or password incorrect'),
          backgroundColor: Colors.red,
        ),
      );
      form.control('password').reset();
    } else {
      form.markAllAsTouched();
    }
  }
}
