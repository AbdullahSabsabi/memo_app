import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:memo/forms/login_form.dart';
import 'package:memo/functions/custom_input_decoration.dart';
import 'package:memo/screens/forgot_password_sent_screen.dart';
import 'package:memo/screens/login_screen.dart';
import 'package:memo/widgets/logo_widget.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ForgotPassScreen extends StatelessWidget {
  const ForgotPassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsetsGeometry.all(24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                LogoWidget(),
                const SizedBox(height: 25),
                Text(
                  'FORGOT PASSWORD?',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 25),
                ReactiveForm(
                  formGroup: formForgot,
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
                      const SizedBox(height: 30),
                      ReactiveFormConsumer(
                        builder: (context, form, child) {
                          return ElevatedButton(
                            onPressed: () {
                              forgotSubmit(context, form);
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                            child: const Text(
                              'Submit',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return LoginScreen();
                              },
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Colors.white,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            side: const BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Back',
                          style: TextStyle(color: Colors.black, fontSize: 18),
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

  void forgotSubmit(BuildContext context, FormGroup form) async {
    if (form.valid) {
      final email = form.control('email').value;

      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final usersJson = prefs.getString('users_map');
      Map<String, dynamic> usersMap = usersJson != null
          ? json.decode(usersJson)
          : {};

      if (usersMap.containsKey(email)) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ForgotPasswordSentScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text('the Email is not found'),
          ),
        );
      }
    } else {
      form.markAllAsTouched();
    }
  }
}
