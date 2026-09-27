import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

/// Comprehensive cryptographic service adhering to college project and industry standards:
/// 1. Data Encryption: AES-256-GCM (Authenticated Encryption with Associated Data).
///    - 256-bit secret key.
///    - Fresh, cryptographically secure 12-byte (96-bit) IV / Nonce per operation.
///    - 128-bit MAC (Message Authentication Code) tag checked upon decryption.
///    - Guarantees both Confidentiality and Integrity / Authenticity.
/// 2. Password Security: One-Way Cryptographic Hashing with Salt.
///    - Unique per-user random salt.
///    - Salted SHA-256 hash.
///    - Reversible AES is NEVER used for passwords.
class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  final AesGcm _aesGcm = AesGcm.with256bits();
  SecretKey? _masterKey;

  /// Initializes the 256-bit vault master key.
  /// If [rawKeyBytes] is provided (e.g., retrieved from secure local storage), it uses that.
  /// Otherwise, it generates a cryptographically secure random 256-bit key.
  Future<List<int>> initializeKey({List<int>? existingKeyBytes}) async {
    List<int> keyBytes;
    if (existingKeyBytes != null && existingKeyBytes.length == 32) {
      keyBytes = existingKeyBytes;
    } else {
      final random = Random.secure();
      keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
    }
    _masterKey = await _aesGcm.newSecretKeyFromBytes(keyBytes);
    return keyBytes;
  }

  /// Encrypts plain text string using AES-256-GCM.
  /// Generates a fresh random 12-byte nonce for each call.
  /// Returns a JSON-formatted string storing:
  /// - nonce: Base64
  /// - mac: Base64 (16-byte authentication tag)
  /// - ciphertext: Base64
  Future<String> encrypt(String plaintext) async {
    if (_masterKey == null) {
      await initializeKey();
    }

    final clearTextBytes = utf8.encode(plaintext);

    // Generate fresh cryptographically secure random 12-byte nonce (96 bits)
    final nonce = _aesGcm.newNonce();

    // Perform AES-256-GCM Authenticated Encryption
    final secretBox = await _aesGcm.encrypt(
      clearTextBytes,
      secretKey: _masterKey!,
      nonce: nonce,
    );

    final payload = {
      'nonce': base64Encode(secretBox.nonce),
      'mac': base64Encode(secretBox.mac.bytes),
      'ciphertext': base64Encode(secretBox.cipherText),
      'algorithm': 'AES-256-GCM',
    };

    return jsonEncode(payload);
  }

  /// Decrypts AES-256-GCM encrypted payload string.
  /// Verifies the 128-bit authentication tag before releasing decrypted plaintext.
  /// Throws [Exception] if ciphertext or authentication tag has been tampered with.
  Future<String> decrypt(String encryptedJson) async {
    if (_masterKey == null) {
      await initializeKey();
    }

    try {
      final Map<String, dynamic> payload = jsonDecode(encryptedJson);
      final nonceBytes = base64Decode(payload['nonce'] as String);
      final macBytes = base64Decode(payload['mac'] as String);
      final cipherBytes = base64Decode(payload['ciphertext'] as String);

      final secretBox = SecretBox(
        cipherBytes,
        nonce: nonceBytes,
        mac: Mac(macBytes),
      );

      final decryptedBytes = await _aesGcm.decrypt(
        secretBox,
        secretKey: _masterKey!,
      );

      return utf8.decode(decryptedBytes);
    } catch (e) {
      throw Exception(
        'Decryption integrity verification failed! Ciphertext or authentication tag was corrupted or tampered.',
      );
    }
  }

  /// Generates a cryptographically secure random 16-byte salt as a hex string.
  String generateSalt() {
    final random = Random.secure();
    final saltBytes = List<int>.generate(16, (_) => random.nextInt(256));
    return saltBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Hashes a password using SHA-256 and the given unique salt.
  /// Password hashing is strictly one-way and cannot be decrypted back.
  String hashPassword(String password, String salt) {
    final bytes = utf8.encode(salt + password);
    final digest = crypto.sha256.convert(bytes);
    return digest.toString();
  }

  /// Verifies a user password against the stored salt and hash.
  bool verifyPassword(String enteredPassword, String storedSalt, String storedHash) {
    final computedHash = hashPassword(enteredPassword, storedSalt);
    return computedHash == storedHash;
  }
}

