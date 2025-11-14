import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:memo/constant.dart';
import 'package:memo/screens/delete_account_screen.dart';
import 'package:memo/screens/login_screen.dart';
import 'package:memo/screens/maintinance_screen.dart';
import 'package:memo/screens/web_view_screen.dart';
import 'package:memo/widgets/logo_appbar_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? username;
  String? email;
  String? password;
  String? currentUserEmailKey;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final currentEmail = prefs.getString('current_user_email');

    final usersJson = prefs.getString('users_map');

    if (currentEmail != null && usersJson != null) {
      final Map<String, dynamic> usersMap = json.decode(usersJson);

      final userData = usersMap[currentEmail];

      if (userData != null) {
        setState(() {
          currentUserEmailKey = currentEmail;
          username = userData['username'];
          email = userData['email'];
          password = userData['password'];
        });
        return;
      }
    }
    setState(() {
      username = null;
      email = null;
      currentUserEmailKey = null;
      password = null;
    });
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.remove('current_user_email');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  Future<void> _updateUserField(String field, String newValue) async {
    if (currentUserEmailKey == null) return;

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users_map');

    if (usersJson == null) return;

    Map<String, dynamic> usersMap = json.decode(usersJson);

    final userData = usersMap[currentUserEmailKey!];

    if (userData == null) return;

    userData[field] = newValue;

    if (field == 'email') {
      final oldEmail = currentUserEmailKey!;
      final newEmail = newValue;

      usersMap.remove(oldEmail);
      usersMap[newEmail] = userData;

      await prefs.setString('current_user_email', newEmail);
    } else {
      usersMap[currentUserEmailKey!] = userData;
    }

    await prefs.setString('users_map', json.encode(usersMap));

    await loadUserData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text('$field updated successfully!'),
      ),
    );
  }

  Future<void> updateUsername(String newUsername) async {
    await _updateUserField('username', newUsername);
  }

  Future<void> updateEmail(String newEmail) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users_map');
    if (usersJson != null) {
      final Map<String, dynamic> usersMap = json.decode(usersJson);
      if (usersMap.containsKey(newEmail) && newEmail != currentUserEmailKey) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text('Email already in use by another account.'),
          ),
        );
        return;
      }
    }

    await _updateUserField('email', newEmail);
  }

  Future<void> updatePassword(String newPassword) async {
    await _updateUserField('password', newPassword);
  }

  Future<void> deleteAccount() async {
    if (currentUserEmailKey == null) return;

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users_map');

    if (usersJson == null) return;

    Map<String, dynamic> usersMap = json.decode(usersJson);

    usersMap.remove(currentUserEmailKey!);

    await prefs.setString('users_map', json.encode(usersMap));

    await prefs.remove('is_logged_in');
    await prefs.remove('current_user_email');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.blueGrey,
        content: Text('Account deleted successfully!'),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void showEditDialog({
    required String title,
    required String hint,
    required Function(String) onSave,
    bool isPassword = false,
  }) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: SizedBox(
          height: 150,
          width: 400,
          child: Padding(
            padding: const EdgeInsets.only(top: 40),
            child: TextField(
              controller: controller,
              obscureText: isPassword,
              keyboardType: isPassword
                  ? TextInputType.text
                  : (title.contains('Email')
                        ? TextInputType.emailAddress
                        : TextInputType.text),

              decoration: InputDecoration(
                hintStyle: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                hintText: hint,

                filled: true,
                fillColor: KprimaryColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              if (controller.text.isNotEmpty) {
                onSave(controller.text);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.red,
                    content: Text('Input field cannot be empty.'),
                  ),
                );
              }
            },
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void showEditPasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Update Password',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Builder(
          builder: (context) {
            return SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: oldPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintStyle: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      hintText: 'Input Old Password',

                      filled: true,
                      fillColor: KprimaryColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: newPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintStyle: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      hintText: 'Input New Password',

                      filled: true,
                      fillColor: KprimaryColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintStyle: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      hintText: 'Match New Password',

                      filled: true,
                      fillColor: KprimaryColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          GestureDetector(
            onTap: () async {
              final oldPass = oldPasswordController.text;
              final newPass = newPasswordController.text;
              final confirmPass = confirmPasswordController.text;
              final actualOldPass = password;

              if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
                _showErrorSnackBar('Please fill all fields.');
                return;
              }

              if (actualOldPass == null || oldPass != actualOldPass) {
                _showErrorSnackBar('Current password is incorrect.');
                return;
              }

              if (newPass != confirmPass) {
                _showErrorSnackBar('New passwords do not match.');
                return;
              }

              if (newPass.length < 6) {
                _showErrorSnackBar('Password must be at least 6 characters.');
                return;
              }

              await updatePassword(newPass);
              Navigator.pop(context);
            },
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,

        centerTitle: true,
        title: LogoAppbarWidget(),
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Image(
                  height: 120,
                  width: 120,
                  image: AssetImage('assets/images/user.png'),
                ),
                const SizedBox(height: 20),

                Text(
                  username ?? 'Loading...',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  email ?? 'Loading...',
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                _buildProfileButton(
                  text: 'Update Username',
                  onPressed: () => showEditDialog(
                    title: 'Update Username',
                    hint: 'Enter new username',
                    onSave: updateUsername,
                  ),
                ),

                _buildProfileButton(
                  text: 'Update Email',
                  onPressed: () => showEditDialog(
                    title: 'Update Email',
                    hint: 'Enter new email',
                    onSave: updateEmail,
                    isPassword: false,
                  ),
                ),

                _buildProfileButton(
                  text: 'Update Password',
                  onPressed: () => showEditPasswordDialog(),
                ),

                _buildProfileButton(
                  text: 'Delete Account',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DeleteAccountScreen(),
                      ),
                    );
                  },
                ),

                _buildProfileButton(text: 'Logout', onPressed: logout),

                const SizedBox(height: 30),
                const Text('Read'),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WebViewScreenTerms(),
                          ),
                        );
                      },
                      child: const Text(
                        'Terms and Condition ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Text('and '),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MaintenanceScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Privacy Policy',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(226, 39),
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
