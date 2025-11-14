import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:memo/forms/create_account_form.dart';
import 'package:memo/functions/custom_input_decoration.dart';
import 'package:memo/navigation_bar.dart';
import 'package:memo/screens/login_screen.dart';
import 'package:memo/screens/maintinance_screen.dart';
import 'package:memo/screens/web_view_screen.dart';
import 'package:memo/widgets/logo_widget.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                LogoWidget(),
                SizedBox(height: 40),
                ReactiveForm(
                  formGroup: formCreateAccount,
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
                      SizedBox(height: 10),
                      ReactiveTextField<String>(
                        formControlName: 'userName',
                        decoration: inputDecoration(
                          hint: 'Enter your username',
                          icon: Icons.person,
                        ),
                        validationMessages: {
                          ValidationMessage.required: (error) =>
                              'username is required',
                          ValidationMessage.minLength: (error) =>
                              'username must be at least 3 characters',
                        },
                      ),
                      SizedBox(height: 10),
                      ReactiveTextField<String>(
                        obscureText: true,
                        formControlName: 'password',
                        decoration: inputDecoration(
                          hint: 'Enter your password',
                          icon: Icons.lock_outline,
                        ),
                        validationMessages: {
                          ValidationMessage.required: (error) =>
                              'password is required',
                          ValidationMessage.minLength: (error) =>
                              'Password must be at least 6 characters',
                        },
                      ),
                      SizedBox(height: 10),
                      ReactiveTextField<String>(
                        obscureText: true,
                        formControlName: 'confirmPassword',
                        decoration: inputDecoration(
                          hint: 'confirm password',
                          icon: Icons.lock_outline,
                        ),
                        validationMessages: {
                          ValidationMessage.required: (error) =>
                              'confirm password is required',
                          ValidationMessage.mustMatch: (error) =>
                              'confirm password must be such as a password',
                        },
                      ),
                      SizedBox(height: 10),
                      ReactiveFormField(
                        formControlName: 'check',

                        builder:
                            (ReactiveFormFieldState<dynamic, dynamic> field) {
                              return ReactiveCheckboxListTile(
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,

                                activeColor: field.control.invalid
                                    ? Colors.redAccent
                                    : null,

                                formControlName: 'check',
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Iaccept ',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                WebViewScreenTerms(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'Terms and Conditions ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'and ',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                MaintenanceScreen(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'Privacy Policy',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                      ),

                      ReactiveFormConsumer(
                        builder: (context, form, child) {
                          return ElevatedButton(
                            onPressed: () {
                              createAccountSubmit(context, form);
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                            child: const Text(
                              'Create Account',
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
                              builder: (context) => LoginScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Login',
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

  void createAccountSubmit(BuildContext context, FormGroup form) async {
    if (form.valid) {
      final email = form.control('email').value;
      final password = form.control('password').value;
      final username = form.control('userName').value;

      final SharedPreferences prefs = await SharedPreferences.getInstance();

      // قراءة المستخدمين المسجلين مسبقًا
      final usersJson = prefs.getString('users_map');
      Map<String, dynamic> usersMap = usersJson != null
          ? json.decode(usersJson)
          : {};

      // حفظ المستخدم الجديد داخل الخريطة
      usersMap[email] = {
        'email': email,
        'password': password,
        'username': username,
      };

      // إعادة حفظ الخريطة كلها
      await prefs.setString('users_map', json.encode(usersMap));

      // تعيين المستخدم الحالي كمسجل دخول
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('current_user_email', email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Create account success'),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainNavigationWrapper()),
      );
    } else {
      form.markAllAsTouched();
    }
  }
}
