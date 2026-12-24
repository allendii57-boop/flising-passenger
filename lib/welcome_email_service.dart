import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class WelcomeEmailService {
  static bool _inFlight = false;

  static Future<void> sendIfNeeded(User user) async {
    if (!user.emailVerified || _inFlight) return;
    _inFlight = true;
    try {
      final ref = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: 'https://flising-default-rtdb.asia-southeast1.firebasedatabase.app',
      ).ref('users/passengers/${user.uid}');

      final snap = await ref.get().timeout(const Duration(seconds: 8));
      if (!snap.exists || snap.value is! Map) return;
      final data = snap.value as Map;

      // Only send to newly registered accounts awaiting post-verification welcome
      if (data['welcomeEmailSent'] != false) return;

      final email = (data['email'] ?? user.email ?? '').toString().trim();
      final name = (data['fullName'] ?? user.displayName ?? '').toString().trim();
      if (email.isEmpty) return;

      final res = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'https://flisingtechnologies.com',
        },
        body: jsonEncode({
          'service_id': 'service_jb6hh4q',
          'template_id': 'template_hoea2ii',
          'user_id': 'tOGsH_WSEa8_Bwyav',
          'template_params': {
            'email': email,
            'passenger_name': name.isEmpty ? 'Rider' : name,
          },
        }),
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        await ref.update({'welcomeEmailSent': true}).timeout(const Duration(seconds: 8));
      } else {
        debugPrint('EmailJS passenger welcome failed (${res.statusCode}): ${res.body}');
      }
    } catch (e) {
      debugPrint('EmailJS passenger welcome error: $e');
    } finally {
      _inFlight = false;
    }
  }
}