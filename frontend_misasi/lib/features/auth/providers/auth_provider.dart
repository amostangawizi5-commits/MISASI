import 'package:flutter/foundation.dart';

import '../models/auth_models.dart';

class AuthProvider extends ChangeNotifier {
  AuthUser? _user;
  final bool _loading = false;

  AuthUser? get user => _user;
  bool get loading => _loading;
  bool get isSignedIn => _user != null;

  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }
}
