import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:zalo_flutter/zalo_flutter.dart';
import 'package:flutter/material.dart';

class ZaloLoginPage extends StatefulWidget {
  const ZaloLoginPage({super.key});

  @override
  State<ZaloLoginPage> createState() => _ZaloLoginPageState();
}

class _ZaloLoginPageState extends State<ZaloLoginPage> {
  String _status = 'Not logged in';
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _userProfile;


  Future<void> printLocalIP() async {
    for (var interface in await NetworkInterface.list()) {
      for (var addr in interface.addresses) {
        if (addr.type == InternetAddressType.IPv4 &&
            !addr.isLoopback) {
          print('📡 Local IP Address: ${addr.address}');
        }
      }
    }
  }

  Future<void> printPublicIP() async {
    try {
      final response = await http.get(Uri.parse('https://api.ipify.org'));
      if (response.statusCode == 200) {
        print('🌍 Public IP Address: ${response.body}');
      } else {
        print('Failed to get public IP: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting public IP: $e');
    }
  }

  Future<void> _login() async {
    try {
      // Step 1: Login with Zalo (app or webview)
      printLocalIP();
      printPublicIP();
      final result = await ZaloFlutter.login();
      print("Result: $result");
      if (result == null) {
        setState(() => _status = 'Login canceled or failed');
        return;
      }

      _accessToken = result['data']['access_token'];
      _refreshToken = result['data']['refresh_token'];

      print("ACCESS TOKEN: $_accessToken");

      // Step 2: Fetch user profile
      if (_accessToken != null) {
        final user = await ZaloFlutter.getUserProfile(accessToken: _accessToken!);
        setState(() {
          _userProfile = Map<String, dynamic>.from(user ?? {});
          print("USER PROFILE: $_userProfile");
          _status = 'Login successful 🎉';
        });
      }
    } catch (e) {
      setState(() => _status = 'Login failed: $e');
      print('❌ Zalo login error: $e');
    }
  }

  Future<void> _logout() async {
    await ZaloFlutter.logout();
    setState(() {
      _status = 'Logged out';
      _accessToken = null;
      _refreshToken = null;
      _userProfile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zalo Login')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ZaloHashKeyAndroid(),
              Text(_status, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _login,
                child: const Text('Login with Zalo'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _logout,
                child: const Text('Logout'),
              ),
              const SizedBox(height: 20),
              if (_userProfile != null)
                Text(
                  'User: ${_userProfile!['data']['name'] ?? 'Unknown'}\n'
                      'ID: ${_userProfile!['data']['id'] ?? ''}',
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }

}
