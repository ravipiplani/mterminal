import 'package:connect/utilities/srp/client.dart' as client;
import 'package:connect/utilities/srp/server.dart' as server;
import 'package:connect/utilities/srp/types.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('srp test', () {
    const username = 'ravi.piplani@getmelon.app';
    const password = '123456';

    // final salt = client.generateSalt();
    // final verifier = client.deriveVerifier(privateKey);
    // final clientEphemeral = client.generateEphemeral(); // s, A
    // final serverEphemeral = server.generateEphemeral(verifier); // s, B

    const salt =
        'bce024ff4559c1b584826e7d6a166776aa4b3b0504c232128cd62d1096d2806f';
    final privateKey = client.derivePrivateKey(salt, username, password);
    const verifier =
        '127fca8cd6fab8da6ecb0d95ec7d46a71ac66a36cebd3e7926706552570e0c9785638b5fc6e4fd0aa59dea058cb493fb9f7f911347c8c6bed5dad0a4d3c430fec2e77467423e4d916fcc5c0b0269173227375c6e49a4a00df6dfa9ca891b11369311a20e8fba33427fa354f369d5c6eb558dd387c4e48da3c0e2dc384aed8993ab25cb64dac2504085bb07653ff77e3953eb7abef75c23926f1696f8505d304e2b93b082ae42ea288ffef93dea1ba8584cf9bdb3e098a6cecf80d6f917ea015eb6a0688896e582cef04916e03fbe57d299ca35979e705ad97464bea7a641a039e453a2646d2b1d774c096c72588490ef8dfc4f3daae8303de6e1ba755ef0e9f7';

    // s, A
    final clientEphemeral = Ephemeral(
        public:
            '939a18b9c2f9293e1fc104fd4adb2a295ab38e134da5de928a8fa2521d998d610e3b1ea76a4a3a50038fc550646263a06cf4d7da40db1638d03b784c2ce84c72c4da9282d9a47c08d7c0318825473625d88a9921ffd1cda11f4675c55e4d38eb17eb92a50c72eec952732926b63c3f4045f6669d79bf941f91cdd7ec64e1af2020f77cebfef74c5422e312c3cdf3d4165d2b9830380a5bc9b7a029599a31b0e9f4b51aeeb0ffc2a4e4516c73b62e1bc407b12e4f3b876b61aef86b531f31c6eecb5d2db07451ace7bedb4b79399e4c66ec2b1a1cc816486d261855087743f3a48d64241e4fa51e6418037f90238b34a234e3e8f7a391dfa375d2f28fb25e9f55',
        secret:
            '6e1ef9df8c51e629943de04eb85c3f4107e45be6aa9fb57b113bc85a675afd4f');

    // s, B
    final serverEphemeral = Ephemeral(
        secret:
            '127fca8cd6fab8da6ecb0d95ec7d46a71ac66a36cebd3e7926706552570e0c9785638b5fc6e4fd0aa59dea058cb493fb9f7f911347c8c6bed5dad0a4d3c430fec2e77467423e4d916fcc5c0b0269173227375c6e49a4a00df6dfa9ca891b11369311a20e8fba33427fa354f369d5c6eb558dd387c4e48da3c0e2dc384aed8993ab25cb64dac2504085bb07653ff77e3953eb7abef75c23926f1696f8505d304e2b93b082ae42ea288ffef93dea1ba8584cf9bdb3e098a6cecf80d6f917ea015eb6a0688896e582cef04916e03fbe57d299ca35979e705ad97464bea7a641a039e453a2646d2b1d774c096c72588490ef8dfc4f3daae8303de6e1ba755ef0e9f7',
        public:
            '92d2c597776320e692bf6d2da2147d80c95b43ff7c5abc6a88ec9be2cac1054bcde1802051b7508969c51f965379032785b5636be00af2db9e4784e89753faa769d2b3a5af6fffb701d9b980aac6579d57870342eb56f357f3acc9c3e95b1d4a9b32e874b99106901e621954a859b352aa75cffec0bf4e8f8b1995993f3d08479099083fba67112ce0fb09c5c24b6dd7137a703c79c0f59d574366f44f94eaa09dfdcab85f0701eef7d378ad314377ae86f3337ac3b7e9a00b8f41218422980051823fb448bd0db9bf3e3d06f6226c26ea8049ad7722a6a8fa2b5078a10b482bbb4e6ae0635e6b1e6f707f59c17f9f6a014062862977ab993fa07b062592a422');

    // key, M
    final clientSession = client.deriveSession(clientEphemeral.secret,
        serverEphemeral.public, salt, username, privateKey);
    print(clientSession);
    // final serverSession = server.deriveSession(serverEphemeral.secret,
    //     clientEphemeral.public, salt, username, verifier, clientSession.proof);
    //
    // client.verifySession(
    //     clientEphemeral.public, clientSession, serverSession.proof);
    //
    // expect(clientSession.key, serverSession.key);
  });
}
