import 'dart:convert';
import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:pointycastle/digests/sha1.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/key_generators/rsa_key_generator.dart';
import 'package:pointycastle/pointycastle.dart' as pointycastle;
import 'package:pointycastle/srp/srp6_client.dart';
import 'package:pointycastle/srp/srp6_standard_groups.dart';

import '../../app_router.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../utilities/get_melon.dart';
import '../../utilities/srp/params.dart';
import '../../utilities/srp/types.dart';
import '../../widgets/button_loader.dart';
import '../../widgets/logo.dart';
import '../../widgets/widget_helper.dart';

enum LoginStep { email, password }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _fbKeyLogIn = GlobalKey<FormBuilderState>();
  late LoginStep _currentStep;
  late String _salt;

  // late String _verifier;
  late String _email;
  late String _password;

  // late String _privateKey;
  // late Ephemeral _clientEphemeral;
  // late Ephemeral _serverEphemeral;
  late SRP6Client _srpClient;

  @override
  void initState() {
    _currentStep = LoginStep.email;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Logo(link: 'https://getmelon.app'),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: EdgeInsets.all(
            Device.isDesktop(context) ? 0 : Device.margin(context)),
        child: Center(
          heightFactor: 1.0,
          child: SizedBox(
            width: Device.isDesktop(context)
                ? Device.width(context) / 3
                : Device.width(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: Device.column(context)),
                Text('Sign In to mConnect',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .copyWith(color: Colors.black)),
                SizedBox(height: Device.margin(context) * 2),
                _loginForm(),
                SizedBox(height: Device.margin(context) * 2),
                TextButton(
                    onPressed: () {}, child: const Text('RESET YOUR PASSWORD')),
                Divider(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    height: Device.margin(context) * 4),
                ElevatedButton(
                    onPressed: () {
                      Get.toNamed(AppRouter.authSignupPageRoute);
                    },
                    child: const Text('CREATE ACCOUNT'))
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginForm() {
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(
        listener: (context, state) {
      if (state is UserRetrievedState) {
        _salt = state.salt;
        setState(() {
          _currentStep = LoginStep.password;
        });
      }
      if (state is RetrievingUserErrorState) {
        GetMelon.snackBar(context, content: state.message);
      }

      if (state is UserAuthenticatedState) {
        _verify(state);
      }
    }, builder: (context, state) {
      return FormBuilder(
        key: _fbKeyLogIn,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormBuilderTextField(
              name: Keys.email,
              decoration: const InputDecoration(label: Text('EMAIL')),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(),
                FormBuilderValidators.email(),
              ]),
              onSubmitted: (value) {
                _validateEmail();
              },
            ),
            if (_currentStep == LoginStep.password)
              FadeIn(
                animate: true,
                child: Padding(
                  padding: EdgeInsets.only(top: Device.margin(context)),
                  child: FormBuilderTextField(
                    name: Keys.password,
                    obscureText: true,
                    obscuringCharacter: '*',
                    decoration: const InputDecoration(
                      label: Text('PASSWORD'),
                    ),
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                    onSubmitted: (value) {
                      _tryLogin();
                    },
                  ),
                ),
              ),
            SizedBox(height: Device.margin(context) * 2),
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      style: state is LoggingInState
                          ? WidgetHelper.buttonStyleWhenLoading
                          : null,
                      onPressed: state is LoggingInState
                          ? null
                          : () {
                              if (_currentStep == LoginStep.email) {
                                _validateEmail();
                              } else if (_currentStep == LoginStep.password) {
                                _tryLogin();
                              }
                            },
                      child: const Text('CONTINUE')),
                ),
                if (state is LoggingInState) const ButtonLoader()
              ],
            )
          ],
        ),
      );
    });
  }

  void _validateEmail() {
    if (_fbKeyLogIn.currentState!.saveAndValidate()) {
      BlocProvider.of<AuthenticationBloc>(context).add(
          GetUserEvent(email: _fbKeyLogIn.currentState!.value[Keys.email]));
    }
  }

  void _tryLogin() {
    if (_fbKeyLogIn.currentState!.saveAndValidate()) {
      final values = _fbKeyLogIn.currentState!.value;
      _email = values[Keys.email];
      _password = values[Keys.password];

      final sha256 = SHA256Digest();
      // var keyParams =
      //     pointycastle.RSAKeyGeneratorParameters(BigInt.from(65537), 2048, 5);
      var secureRandom = pointycastle.SecureRandom('Fortuna');
      var random = Random.secure();
      const int seedLength = 32;
      const int randomMax = 255;
      final uint8list = Uint8List(seedLength);
      for (int i = 0; i < seedLength; i++) {
        uint8list[i] = random.nextInt(randomMax);
      }
      final keyParameter = pointycastle.KeyParameter(uint8list);
      secureRandom.seed(keyParameter);

      // var keyGen = RSAKeyGenerator()
      //   ..init(pointycastle.ParametersWithRandom(keyParams, secureRandom));
      // var pair = keyGen.generateKeyPair();
      // final publicKey = pair.publicKey as pointycastle.RSAAsymmetricKey;

      var N = BigInt.parse('AC6BDB41324A9A9BF166DE5E1389582FAF72B6651987EE07FC3192943DB56050A37329CBB4A099ED8193E0757767A13DD52312AB4B03310DCD7F48A9DA04FD50E8083969EDB767B0CF6095179A163AB3661A05FBD5FAAAE82918A9962F0B93B855F97993EC975EEAA80D740ADBF4FF747359D041D5C33EA71D281E446B14773BCA97B43A23FB801676BD207A436C6481F1D2B9078717461A5B9D32E688F87748544523B524B0D57D5EA77A2775D2ECFA032CFBDBF52FB3786160279004E57AE6AF874E7303CE53299CCC041C7BC308D82A5698F3A8D0C38271AE35F8E9DBFBB694B5C803D89F7AE435DE236D525F54759B65E372FCD68EF20FA7111F9E4AFF73', radix: 16);
      var g = BigInt.from(2);

      _srpClient = SRP6Client(
          group: SRP6GroupParameters(N: N, g: g),
          digest: sha256,
          random: secureRandom);
      _srpClient.generateClientCredentials(convertHexToUint8List(_salt),
          convertStringToUint8List(_email), convertStringToUint8List(_password));
      BlocProvider.of<AuthenticationBloc>(context).add(AuthenticateUserEvent(
          email: _email, A: _srpClient.A!.toRadixString(16)));

      // _privateKey = client.derivePrivateKey(_salt, _email, _password);
      // _clientEphemeral = client.generateEphemeral(); // s, A
      // print('_clientEphemeral $_clientEphemeral');
      // BlocProvider.of<AuthenticationBloc>(context).add(
      //     AuthenticateUserEvent(email: _email, A: _clientEphemeral.public));
    }
  }

  void _verify(UserAuthenticatedState state) {
    _srpClient.calculateSecret(BigInt.parse(state.B, radix: 16));
    _srpClient.calculateClientEvidenceMessage();
    BlocProvider.of<AuthenticationBloc>(context).add(VerifySessionEvent(
        email: _email,
        A: _srpClient.A!.toRadixString(16),
        M: _srpClient.M1!.toRadixString(16)));

    // _serverEphemeral = Ephemeral(public: state.B, secret: state.s);
    // print('_serverEphemeral $_serverEphemeral');
    // final clientSession = client.deriveSession(_clientEphemeral.secret,
    //     _serverEphemeral.public, _salt, _email, _privateKey);
    // print('clientSession $clientSession');
    // BlocProvider.of<AuthenticationBloc>(context).add(VerifySessionEvent(
    //     email: _email, A: _clientEphemeral.public, M: state.M));
  }

  Uint8List convertHexToUint8List(String hex) {
    if (hex.length % 2 != 0) {
      throw 'Odd number of hex digits';
    }
    var l = hex.length ~/ 2;
    var result = Uint8List(l);
    for (var i = 0; i < l; ++i) {
      var x = int.parse(hex.substring(2 * i, 2 * (i + 1)), radix: 16);
      if (x.isNaN) {
        throw 'Expected hex string';
      }
      result[i] = x;
    }
    return result;
  }

  Uint8List convertStringToUint8List(String str) {
    final List<int> codeUnits = str.codeUnits;
    final Uint8List unit8List = Uint8List.fromList(codeUnits);
    return unit8List;
  }
}
