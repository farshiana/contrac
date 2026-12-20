import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

const secureJournalKeyName = 'contraction.journal.key.v1';
const secureJournalFileName = 'journal.v1.enc';
const secureJournalFormatVersion = 1;
const secureJournalNonceLength = 12;

abstract class JournalPersistence {
  Future<String?> read();
  Future<void> write(String plaintext);

  /// True when ciphertext exists but the keystore key is gone — [wipe] is required
  /// before a new key can be minted safely.
  Future<bool> needsWipeForRewrite();

  /// Deletes the on-disk journal (and backup) and drops the encryption key so a
  /// fresh key can be minted. Used by Erase / Import after a missing-key load.
  Future<void> wipe();
}

typedef JournalKeyReader = Future<String?> Function();
typedef JournalKeyWriter = Future<void> Function(String value);
typedef JournalKeyDeleter = Future<void> Function();

/// AES-GCM seal/open for the journal JSON blob.
class SecureJournalCodec {
  SecureJournalCodec({AesGcm? algorithm}) : _algorithm = algorithm ?? AesGcm.with256bits();

  final AesGcm _algorithm;

  Future<SecretKey> newKey() => _algorithm.newSecretKey();

  Future<SecretKey> keyFromBytes(List<int> bytes) async => SecretKey(bytes);

  Future<Uint8List> seal(String plaintext, SecretKey key) async {
    final box = await _algorithm.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
    );
    if (box.nonce.length != secureJournalNonceLength) {
      throw StateError('Unexpected AES-GCM nonce length ${box.nonce.length}');
    }
    final mac = box.mac.bytes;
    final out = Uint8List(1 + box.nonce.length + box.cipherText.length + mac.length);
    out[0] = secureJournalFormatVersion;
    out.setRange(1, 1 + box.nonce.length, box.nonce);
    final cipherStart = 1 + box.nonce.length;
    out.setRange(cipherStart, cipherStart + box.cipherText.length, box.cipherText);
    out.setRange(cipherStart + box.cipherText.length, out.length, mac);
    return out;
  }

  Future<String> open(Uint8List blob, SecretKey key) async {
    if (blob.isEmpty) {
      throw const FormatException('Encrypted journal is empty.');
    }
    if (blob[0] != secureJournalFormatVersion) {
      throw FormatException('Unsupported journal format ${blob[0]}.');
    }
    final minLength = 1 + secureJournalNonceLength + 16;
    if (blob.length < minLength) {
      throw const FormatException('Encrypted journal is truncated.');
    }
    final nonce = blob.sublist(1, 1 + secureJournalNonceLength);
    final rest = blob.sublist(1 + secureJournalNonceLength);
    if (rest.length < 16) {
      throw const FormatException('Encrypted journal is truncated.');
    }
    final cipherText = rest.sublist(0, rest.length - 16);
    final macBytes = rest.sublist(rest.length - 16);
    final clear = await _algorithm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
      secretKey: key,
    );
    return utf8.decode(clear);
  }
}

/// Loads and saves the journal as an encrypted file; key lives in the platform keystore.
class SecureJournalFile implements JournalPersistence {
  SecureJournalFile({
    FlutterSecureStorage? storage,
    Future<Directory> Function()? supportDirectory,
    SecureJournalCodec? codec,
    JournalKeyReader? readKey,
    JournalKeyWriter? writeKey,
    JournalKeyDeleter? deleteKey,
  })  : _codec = codec ?? SecureJournalCodec(),
        _supportDirectory = supportDirectory ?? getApplicationSupportDirectory {
    final vault = storage ??
        const FlutterSecureStorage(
          // Never wipe the journal AES key on Keystore glitches.
          aOptions: AndroidOptions(resetOnError: false),
        );
    _readKey = readKey ?? () => vault.read(key: secureJournalKeyName);
    _writeKey = writeKey ?? (value) => vault.write(key: secureJournalKeyName, value: value);
    _deleteKey = deleteKey ?? () => vault.delete(key: secureJournalKeyName);
  }

  final Future<Directory> Function() _supportDirectory;
  final SecureJournalCodec _codec;
  late final JournalKeyReader _readKey;
  late final JournalKeyWriter _writeKey;
  late final JournalKeyDeleter _deleteKey;

  Future<File> _file() async {
    final root = await _supportDirectory();
    final dir = Directory('${root.path}${Platform.pathSeparator}contraction');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}${Platform.pathSeparator}$secureJournalFileName');
  }

  Future<SecretKey?> _existingKey() async {
    final existing = await _readKey();
    if (existing == null || existing.isEmpty) return null;
    return _codec.keyFromBytes(base64Decode(existing));
  }

  Future<SecretKey> _createKey() async {
    final key = await _codec.newKey();
    final bytes = await key.extractBytes();
    await _writeKey(base64Encode(bytes));
    return key;
  }

  /// Returns plaintext JSON, or null when the encrypted file is missing.
  ///
  /// Fails closed if a blob exists but the keystore key is gone — never mints a
  /// replacement key that would permanently orphan the ciphertext.
  @override
  Future<String?> read() async {
    final file = await _file();
    final bak = File('${file.path}.bak');
    if (!await file.exists() && await bak.exists()) {
      await bak.rename(file.path);
    }
    if (!await file.exists()) return null;
    final key = await _existingKey();
    if (key == null) {
      throw const FormatException('Journal encryption key is missing.');
    }
    final blob = await file.readAsBytes();
    return _codec.open(blob, key);
  }

  @override
  Future<void> write(String plaintext) async {
    final file = await _file();
    final bak = File('${file.path}.bak');
    final hasBlob = await file.exists() || await bak.exists();
    final existing = await _existingKey();
    if (existing == null && hasBlob) {
      throw const FormatException('Journal encryption key is missing.');
    }
    final key = existing ?? await _createKey();
    final blob = await _codec.seal(plaintext, key);
    await replaceFileAtomically(file, blob);
  }

  @override
  Future<bool> needsWipeForRewrite() async {
    final file = await _file();
    final bak = File('${file.path}.bak');
    final hasBlob = await file.exists() || await bak.exists();
    if (!hasBlob) return false;
    return await _existingKey() == null;
  }

  @override
  Future<void> wipe() async {
    final file = await _file();
    for (final path in [file.path, '${file.path}.bak', '${file.path}.tmp']) {
      final candidate = File(path);
      if (await candidate.exists()) {
        await candidate.delete();
      }
    }
    await _deleteKey();
  }
}

/// Writes [bytes] to [file] without a window where the live file is missing.
///
/// Order: write `.tmp` → move live to `.bak` → move `.tmp` to live → delete `.bak`.
Future<void> replaceFileAtomically(File file, List<int> bytes) async {
  final tmp = File('${file.path}.tmp');
  final bak = File('${file.path}.bak');
  await tmp.writeAsBytes(bytes, flush: true);
  if (await bak.exists()) {
    await bak.delete();
  }
  if (await file.exists()) {
    await file.rename(bak.path);
  }
  await tmp.rename(file.path);
  if (await bak.exists()) {
    await bak.delete();
  }
}
