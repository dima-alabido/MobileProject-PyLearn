import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PasswordService {
  static final _algorithm = Argon2id(
    memory: 19456,
    parallelism: 1,
    iterations: 2,
    hashLength: 32,
  );

  static Future<Map<String, String>> hashPassword(String password) async {
    // Generate a unique 16-byte salt.
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));

    // Hash the password using Argon2id.
    final secretKey = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final hash = await secretKey.extractBytes();

    return {'hash': base64Encode(hash), 'salt': base64Encode(salt)};
  }

  static Future<bool> verifyPassword({
    required String password,
    required String storedHash,
    required String storedSalt,
  }) async {
    final salt = base64Decode(storedSalt);
    final originalHash = base64Decode(storedHash);

    final secretKey = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final newHash = await secretKey.extractBytes();

    if (newHash.length != originalHash.length) {
      return false;
    }

    int difference = 0;

    for (int i = 0; i < newHash.length; i++) {
      difference |= newHash[i] ^ originalHash[i];
    }

    return difference == 0;
  }
}
