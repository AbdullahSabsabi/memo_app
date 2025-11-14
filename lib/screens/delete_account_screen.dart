import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:memo/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  DateTime? deletionRequestedDate;
  Timer? timer;
  int? daysRemaining;
  String? currentUserEmailKey;

  final int deletionPeriodDays = 15;

  @override
  void initState() {
    super.initState();
    _loadDeletionStatus();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _loadDeletionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    currentUserEmailKey = prefs.getString('current_user_email');

    if (currentUserEmailKey == null) return;

    final deletionDateStr = prefs.getString(
      'deletion_request_date_$currentUserEmailKey',
    );

    if (deletionDateStr != null) {
      setState(() {
        deletionRequestedDate = DateTime.parse(deletionDateStr);
      });
      _startCountdownTimer();
    } else {
      setState(() {
        deletionRequestedDate = null;
        daysRemaining = null;
      });
    }
  }

  void _startCountdownTimer() {
    if (deletionRequestedDate == null) return;

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final deadline = deletionRequestedDate!.add(
        Duration(days: deletionPeriodDays),
      );
      final difference = deadline.difference(now);

      if (difference.isNegative) {
        timer.cancel();
        _finalizeAccountDeletion();
        return;
      }

      setState(() {
        daysRemaining = difference.inDays;
      });
    });
  }

  Future<void> _requestDeletion() async {
    if (currentUserEmailKey == null) return;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    await prefs.setString(
      'deletion_request_date_$currentUserEmailKey',
      now.toIso8601String(),
    );

    setState(() {
      deletionRequestedDate = now;
    });
    _startCountdownTimer();

    _showMessage(
      'Deletion requested! You have 15 days to cancel.',
      isError: true,
    );
  }

  Future<void> _cancelDeletionRequest() async {
    if (currentUserEmailKey == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('deletion_request_date_$currentUserEmailKey');

    timer?.cancel();

    setState(() {
      deletionRequestedDate = null;
      daysRemaining = null;
    });

    _showMessage('Deletion request cancelled successfully.', isError: false);
  }

  Future<void> _finalizeAccountDeletion() async {
    if (currentUserEmailKey == null) return;

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users_map');

    if (usersJson != null) {
      Map<String, dynamic> usersMap = json.decode(usersJson);
      usersMap.remove(currentUserEmailKey!);
      await prefs.setString('users_map', json.encode(usersMap));
    }

    await prefs.remove('is_logged_in');
    await prefs.remove('current_user_email');
    await prefs.remove('deletion_request_date_$currentUserEmailKey');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Account permanently deleted.'),
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.red : Colors.green,
        content: Text(message),
      ),
    );
  }

  Widget _buildBaseLayout({required Widget content, required String title}) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Icon(Icons.more_vert, size: 25, color: Colors.black),
          SizedBox(width: 10),
        ],
        title: Text(
          title,
          style: const TextStyle(color: Colors.black, fontSize: 18),
        ),
        centerTitle: false,
      ),
      body: Center(
        child: Padding(padding: const EdgeInsets.all(24.0), child: content),
      ),
    );
  }

  Widget _buildDeleteRequestView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delete Account',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildBulletPoint('Your email will be permanently deleted.'),
            buildBulletPoint('All your memories on the app will be removed.'),
            buildBulletPoint('Your username will be erased from our database.'),
            buildBulletPoint('This action cannot be undone.'),
            buildBulletPoint(
              'You have 15 days to cancel this request if you change your mind.',
            ),
          ],
        ),
        const SizedBox(height: 25),
        ElevatedButton(
          onPressed: _requestDeletion,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            minimumSize: const Size(226, 39),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Delete Account',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildCancelRequestView() {
    final deadline = deletionRequestedDate!.add(
      Duration(days: deletionPeriodDays),
    );
    final formattedDeadline = DateFormat.yMMMMd().format(deadline);

    final remaining = daysRemaining ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delete Account',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildBulletPoint('Your email will be permanently deleted.'),
            buildBulletPoint('All your memories on the app will be removed.'),
            buildBulletPoint('Your username will be erased from our database.'),
            buildBulletPoint('This action cannot be undone.'),
            buildBulletPoint(
              'You have 15 days to cancel this request if you change your mind.',
            ),
          ],
        ),
        const SizedBox(height: 25),
        ElevatedButton(
          onPressed: _cancelDeletionRequest,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            minimumSize: const Size(226, 39),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Colors.black, width: 1.5),
            ),
          ),
          child: const Text('Cancel'),
        ),
        const SizedBox(height: 10),
        Text(
          '$remaining days left!',
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  static Widget buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4.0),
            child: Text(
              '• ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (deletionRequestedDate == null) {
      return _buildBaseLayout(
        title: 'Back',
        content: _buildDeleteRequestView(),
      );
    } else {
      return _buildBaseLayout(
        title: 'Back',
        content: _buildCancelRequestView(),
      );
    }
  }
}
