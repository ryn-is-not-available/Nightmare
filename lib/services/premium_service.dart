import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PremiumService {
  // 🚨 Put your Whop Developer API Key here
  static const String _whopApiKey = "YOUR_WHOP_API_KEY"; 

  // Check if the user is premium
  static Future<bool> isUserPremium() async {
    final prefs = await SharedPreferences.getInstance();
    final licenseKey = prefs.getString('whop_license_key');
    
    if (licenseKey == null || licenseKey.isEmpty) {
      return false; // No key saved, definitely a free user
    }

    try {
      // Call Whop API to validate the exact license key
      final url = Uri.parse('https://api.whop.com/api/v2/memberships/$licenseKey/validate_license');
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_whopApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"metadata": {}}),
      );

      // Whop returns 201 or 200 if the license is active and valid
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true; 
      } else {
        // If they cancelled or payment failed, the key becomes invalid
        // Optionally, we could wipe the key from storage here
        return false;
      }
    } catch (e) {
      print("Whop API Error: $e");
      return false; // Default to blocking access if something goes wrong
    }
  }

  // Save the key when they type it into the app
  static Future<void> saveLicenseKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('whop_license_key', key.trim());
  }
}