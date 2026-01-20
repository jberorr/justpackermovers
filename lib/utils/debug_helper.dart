import 'package:flutter/material.dart';

/// Debug helper for Google Sign-In configuration
class DebugHelper {
  /// Display SHA-1 fingerprint setup guide
  static void showSHA1SetupGuide(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Google Sign-In Setup Guide'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'If you see "Error 10" or SHA-1 fingerprint errors:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text('1. Get your app\'s SHA-1 fingerprint by running:'),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const SelectableText(
                  'keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
              const Text('2. Copy the SHA1 value (without colons)'),
              const SizedBox(height: 12),
              const Text(
                '3. Go to Firebase Console:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('   • Select "Just Packer Movers" project'),
              const Text('   • Go to Project Settings'),
              const Text('   • Under "Your apps", select Android app'),
              const Text(
                  '   • Add your SHA-1 fingerprint in "SHA certificate fingerprints"'),
              const SizedBox(height: 12),
              const Text(
                '4. Go to Google Cloud Console:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('   • Select your project'),
              const Text('   • Go to Credentials'),
              const Text('   • Edit the Web OAuth 2.0 client ID'),
              const Text(
                  '   • Ensure authorized redirect URIs include your domain'),
              const SizedBox(height: 12),
              const Text(
                '5. Rebuild and run:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const SelectableText(
                  'flutter clean\nflutter pub get\nflutter run',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Log configuration status
  static void logConfigStatus() {
    print('''
    ╔════════════════════════════════════════════════╗
    ║     Google Sign-In Configuration Check        ║
    ╚════════════════════════════════════════════════╝
    
    Package: com.justpackermover.app
    Firebase Project: just-packer-movers
    
    To verify setup:
    1. Check SHA-1 fingerprint matches Firebase Console
    2. Verify google-services.json is in android/app/
    3. Ensure firebase_core is initialized in main.dart
    4. Check internet permission in AndroidManifest.xml
    
    Common fixes:
    • Run: keytool -list -v -keystore ~/.android/debug.keystore
    • Update Firebase Console with correct SHA-1
    • Run: flutter clean && flutter pub get
    ''');
  }
}
