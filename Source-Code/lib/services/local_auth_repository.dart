import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  static const _accountsKey = 'wordiva_local_accounts';
  static const _currentUserKey = 'wordiva_local_current_user';

  final _changes = StreamController<AuthUser?>.broadcast();

  static const _guest = AuthUser(
    id: 'guest',
    email: AuthRepository.guestEmail,
    displayName: 'Guest',
  );

  @override
  Stream<AuthUser?> get authStateChanges async* {
    final preferences = await SharedPreferences.getInstance();
    final currentId = preferences.getString(_currentUserKey);
    if (currentId == null || currentId == 'guest') {
      yield _guest;
    } else {
      final accounts = _decodeAccounts(
        preferences.getString(_accountsKey),
      );
      final account = accounts[currentId];
      if (account == null ||
          !account.containsKey('email') ||
          !account.containsKey('name')) {
        yield _guest;
      } else {
        yield AuthUser(
          id: currentId,
          email: account['email']!,
          displayName: account['name'],
        );
      }
    }
    yield* _changes.stream;
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    if (trimmedEmail == AuthRepository.guestEmail) {
      await _setCurrentUser('guest');
      _changes.add(_guest);
      return;
    }

    final preferences = await SharedPreferences.getInstance();
    final accounts = _decodeAccounts(preferences.getString(_accountsKey));
    final accountId = accounts.keys.cast<String?>().firstWhere(
      (id) {
        final account = id == null ? null : accounts[id];
        if (account == null ||
            !account.containsKey('email') ||
            !account.containsKey('passwordHash')) {
          return false;
        }
        return account['email']!.toLowerCase() == trimmedEmail &&
            account['passwordHash'] ==
                _hashPassword(password, account['salt'] ?? '');
      },
      orElse: () => null,
    );
    if (accountId == null) {
      throw const AuthFailure('The email or password is incorrect.');
    }

    await _setCurrentUser(accountId);
    final account = accounts[accountId]!;
    _changes.add(
      AuthUser(
        id: accountId,
        email: account['email']!,
        displayName: account['name'] ?? '',
      ),
    );
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim().toLowerCase();
    if (trimmedName.isEmpty ||
        trimmedEmail.isEmpty ||
        password.length < 8 ||
        trimmedEmail == AuthRepository.guestEmail) {
      throw const AuthFailure('Enter valid account details.');
    }

    final preferences = await SharedPreferences.getInstance();
    final accounts = _decodeAccounts(preferences.getString(_accountsKey));
    final exists = accounts.values.any(
      (account) => account['email']?.toLowerCase() == trimmedEmail,
    );
    if (exists) {
      throw const AuthFailure('An account already exists for this email.');
    }

    final salt = _generateSalt();
    final id = 'local-${DateTime.now().millisecondsSinceEpoch}';
    accounts[id] = {
      'name': trimmedName,
      'email': trimmedEmail,
      'salt': salt,
      'passwordHash': _hashPassword(password, salt),
    };
    await preferences.setString(_accountsKey, jsonEncode(accounts));
    await _setCurrentUser(id);
    _changes.add(
      AuthUser(id: id, email: trimmedEmail, displayName: trimmedName),
    );
  }

  @override
  Future<void> signOut() async {
    await _setCurrentUser(null);
    _changes.add(null);
  }

  Future<void> _setCurrentUser(String? id) async {
    final preferences = await SharedPreferences.getInstance();
    if (id == null) {
      await preferences.remove(_currentUserKey);
    } else {
      await preferences.setString(_currentUserKey, id);
    }
  }

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    return base64Url.encode(bytes);
  }

  String _hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Map<String, Map<String, String>> _decodeAccounts(String? encoded) {
    if (encoded == null || encoded.isEmpty) {
      return <String, Map<String, String>>{};
    }
    final decoded = jsonDecode(encoded);
    if (decoded is! Map) return <String, Map<String, String>>{};

    return decoded.map(
      (key, value) => MapEntry(
        key.toString(),
        value is Map
            ? value.map(
                (field, data) =>
                    MapEntry(field.toString(), data?.toString() ?? ''),
              )
            : <String, String>{},
      ),
    );
  }
}
