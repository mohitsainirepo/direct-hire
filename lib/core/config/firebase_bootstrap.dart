import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase gracefully.
///
/// When `flutterfire configure` / `google-services.json` is added, Firebase
/// connects automatically and the app runs in **Live Firebase Mode**.
/// Until then, the app runs seamlessly in **Local Demo Mode** so every
/// employer and job seeker flow can be explored immediately.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isInitialized = false;
  static String? _lastError;
  static bool skipFirebaseForTests = false;

  static bool get isReady => _isInitialized;
  static String? get lastError => _lastError;

  static Future<bool> tryInitialize() async {
    if (skipFirebaseForTests) return false;
    if (_isInitialized) return true;
    try {
      await Firebase.initializeApp().timeout(const Duration(seconds: 3));
      _isInitialized = true;
      _lastError = null;
      return true;
    } catch (e) {
      _isInitialized = false;
      _lastError = e.toString();
      if (kDebugMode) {
        debugPrint('DirectHire: Firebase not configured yet — running in Demo Mode ($e)');
      }
      return false;
    }
  }
}
