import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/digests/sha1.dart';
import 'package:pointycastle/random/fortuna_random.dart';

final _random = Random.secure();

BigInt _randomBigInt(int bitLength) {
  final rnd = FortunaRandom();
  rnd.seed(KeyParameter(_randomBytes(32)));
  final bytes = rnd.nextBytes((bitLength / 8).ceil());
  return BigInt.parse(bytesToHex(bytes), radix: 16);
}

Uint8List _randomBytes(int length) {
  final data = Uint8List(length);
  for (int i = 0; i < length; i++) {
    data[i] = _random.nextInt(256);
  }
  return data;
}

BigInt _hash(BigInt value) {
  final digest = SHA1Digest();
  final input = value.toRadixString(16).codeUnits;
  final output = digest.process(Uint8List.fromList(input));
  return BigInt.parse(bytesToHex(output), radix: 16);
}

String bytesToHex(Uint8List bytes) {
  return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

Uint8List hexToBytes(String hex) {
  final length = hex.length;
  final bytes = Uint8List(length ~/ 2);
  for (int i = 0; i < length; i += 2) {
    bytes[i ~/ 2] = int.parse(hex.substring(i, i + 2), radix: 16);
  }
  return bytes;
}

class SrpClient {
  String username;
  String password;
  BigInt salt;
  late BigInt privateKey;
  late BigInt publicKey;
  late BigInt sharedSecret;
  late BigInt sessionKey;

  SrpClient(this.username, this.password, this.salt) {
    privateKey = _randomBigInt(256);
  }

  BigInt computePublicKey(BigInt g, BigInt N) {
    publicKey = g.modPow(privateKey, N);
    return publicKey;
  }

  BigInt computeSharedSecret(BigInt serverPublicKey, BigInt N) {
    sharedSecret = serverPublicKey.modPow(privateKey, N);
    return sharedSecret;
  }

  BigInt computeSessionKey() {
    sessionKey = _hash(sharedSecret);
    return sessionKey;
  }

  BigInt computeClientProof(BigInt N, BigInt g, BigInt serverPublicKey) {
    final hN = _hash(N);
    final hg = _hash(g);
    final hI = _hash(BigInt.parse(utf8.encode(username).join(''), radix: 16));
    final hX = _hash(salt);
    final h = hN ^ hg;

    return _hash(h + hI + salt + publicKey + serverPublicKey + sessionKey);
  }
}
