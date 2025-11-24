
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as fa;
import '../env.dart';

class AuthService extends ChangeNotifier {
  fa.User? user;
  bool initialized = false;

  Future<void> init() async {
    if (Env.enableFirebase) {
      try {
        user = fa.FirebaseAuth.instance.currentUser;
        fa.FirebaseAuth.instance.authStateChanges().listen((u) {
          user = u;
          notifyListeners();
        });
      } catch (_) {}
    }
    initialized = true;
    notifyListeners();
  }

  Future<String?> signInEmail(String email, String password) async {
    if (!Env.enableFirebase) return null;
    try {
      await fa.FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on fa.FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> registerEmail(String email, String password) async {
    if (!Env.enableFirebase) return null;
    try {
      await fa.FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      return null;
    } on fa.FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> signOut() async {
    if (!Env.enableFirebase) return;
    await fa.FirebaseAuth.instance.signOut();
  }
}
