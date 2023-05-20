import 'dart:math';

import 'package:connect/utilities/srp/client.dart' as client;
import 'package:connect/utilities/srp/server.dart' as server;
import 'package:connect/utilities/srp/types.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/srp/srp6_client.dart';
import 'package:pointycastle/srp/srp6_standard_groups.dart';

void main() {
  test('srp test', () {
    const username = 'ravi.piplani@getmelon.app';
    const password = '123456';
    const salt = 'daa4cf9b';
    final privateKey = client.derivePrivateKey(salt, username, password);

    // final salt = client.generateSalt();
    final verifier = client.deriveVerifier(privateKey);
    // final clientEphemeral = client.generateEphemeral(); // s, A
    // final serverEphemeral = server.generateEphemeral(verifier); // s, B

    // s, A
    final clientEphemeral = Ephemeral(
        public:
            '75ec56a7e1978eeb415e6f474f9785ab555f91b86bdc4ca47f14c3d2c0816c622bca4ee33f587c221e9f60e94966a5d4ba939a66efa8728306d2ffd6258ca036ec7b896855b3d4e14e30560b7f69a7129c3706c489b8bae97d174d1965e992153c98a4441eed30efe1b9cfc3359759cbf80ff2f188168c6928ed2d364f030a3a6f5120c8e779e921419acb404bf61f0fe268a448176612f72a925b3319f7189bf4cc52fc0136524af36483db2c15e298e192d258590810b85460fee43aba254a30943b53948d22bad2634abbebe09b61e5db2535df9dfbcdb79ffef05cbb2688bb6aaf75042d9231e507021da07426f66ca73b3384322d7a0ede60b01482bbc4',
        secret:
            '5880c68b5f096627f4391b31d134e4f9fbc934838c94f0bb69d04a3b204ebf4b');

    // s, B
    final serverEphemeral = Ephemeral(
        secret:
            'daa4cf9b',
        public:
            '53ab9dec5554328f115710340fe835955c6606721f3bf904d69dcfc57c34158250fc702fb2f7aea5b7729efeb22c86c75693ad4e899f93b40c88c815a9f433575ec26c3e1fb44a0c26dae5ffabaa38ccedbfb40eac5e7b69586a613806a4671673c609517b6b4888a1c15f9d0609d8ae91b6b2c4b6fe97d6535e7de5c6ef3c8076b890c7a28179686f17c53f5bf16f312b6274b47ee754d9dedfd9fd558ae8cf5c887d416716aab0c503e7b3d50389effc13cd29e8c48947e0525be3a24b27d8222dcd51bb60d7fcfe3ae8d42644adccbd469b086523d4675dc47650870c75082365e9761b59ec835d741dfbd34516b3f93a858f46553c711d5d5cdb50a9064a');

    // key, M
    final clientSession = client.deriveSession(clientEphemeral.secret,
        serverEphemeral.public, salt, username, privateKey);
    print(clientSession);
    final serverSession = server.deriveSession(serverEphemeral.secret,
        clientEphemeral.public, salt, username, verifier, clientSession.proof);
    print(serverSession);
    //
    // client.verifySession(
    //     clientEphemeral.public, clientSession, serverSession.proof);
    //
    // expect(clientSession.key, serverSession.key);
  });

  test('pointycastle srp test', () {
    OpaqueClient
    Uint8List hexToUint8List(String hex) {
      // Parse the hex string into an integer
      BigInt bigInt = BigInt.parse(hex, radix: 16);

      // Convert the BigInt into bytes and create a Uint8List
      List<int> byteList = bigInt.toRadixString(16).padLeft(64, '0').split('').map((c) => int.parse(c, radix: 16)).toList();
      Uint8List bytes = Uint8List.fromList(byteList);

      return bytes;
    }

    final sha256 = Digest("SHA-256");
    var keyParams = RSAKeyGeneratorParameters(BigInt.from(65537), 2048, 64);

    var secureRandom = FortunaRandom();
    var random = Random.secure();

    const int seedLength = 32;
    const int randomMax = 255;
    final uint8list = Uint8List(seedLength);
    for (int i=0; i < seedLength; i++) {
      uint8list[i] = random.nextInt(randomMax);
    }
    final KeyParameter keyParameter = KeyParameter(uint8list);
    secureRandom.seed(keyParameter);

    var keyGen = RSAKeyGenerator()
      ..init(ParametersWithRandom(keyParams, secureRandom));
    var pair = keyGen.generateKeyPair();
    final publicKey = pair.publicKey as RSAAsymmetricKey;

    var N = publicKey.modulus!;
    var g = BigInt.from(2);

    const username = 'ravi.piplani@getmelon.app';
    const password = '123456';
    const salt = 'daa4cf9b';
    final srpClient = SRP6Client(group: SRP6GroupParameters(N: N, g: g), digest: sha256, random: secureRandom);
    srpClient.generateClientCredentials(hexToUint8List(salt), hexToUint8List(username), hexToUint8List(password));
  });
}
