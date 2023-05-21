import 'package:animate_do/animate_do.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../app_router.dart';
import '../../config/colors.dart';
import '../../config/endpoint.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/helper.dart';
import '../../widgets/button_loader.dart';
import '../../widgets/logo.dart';
import '../../widgets/widget_helper.dart';

enum SignUpStep { email, password }

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _fbKeySignUp = GlobalKey<FormBuilderState>();
  late SignUpStep _currentStep;

  late GestureRecognizer _termsOfUseOnTapRecognizer;
  late GestureRecognizer _privacyPolicyOnTapRecognizer;

  @override
  void initState() {
    _currentStep = SignUpStep.email;
    _termsOfUseOnTapRecognizer = TapGestureRecognizer()
      ..onTap = _openTermsOfUse;
    _privacyPolicyOnTapRecognizer = TapGestureRecognizer()
      ..onTap = _openPrivacyPolicy;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Logo(redirectToWebsite: true),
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
                  Text('Welcome to mTerminal',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium!
                          .copyWith(color: Colors.black)),
                  SizedBox(height: Device.margin(context) * 2),
                  _signUpForm(),
                  Divider(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      height: Device.margin(context) * 4),
                  ElevatedButton(
                      onPressed: () {
                        Get.toNamed(AppRouter.authLoginPageRoute);
                      },
                      child: const Text('SIGN IN'))
                ],
              ),
            )),
      ),
    );
  }

  Widget _signUpForm() {
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(
        listener: (context, state) {
      if (state is SigningUpState) {
        setState(() {
          _fbKeySignUp.currentState!.reset();
          Get.showSnackbar(const GetSnackBar(
            message: 'Account created successfully.',
            icon: Icon(Icons.done),
          ));
        });
      }
      if (state is SigningUpErrorState) {
        GetMterminal.snackBar(context, content: state.message);
      }
    }, builder: (context, state) {
      return FormBuilder(
        key: _fbKeySignUp,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormBuilderTextField(
              name: Keys.email,
              decoration: const InputDecoration(label: Text('EMAIL')),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(
                    errorText: 'Email is required to create your account.'),
                FormBuilderValidators.email(
                    errorText: 'Please enter a valid email address.'),
              ]),
              onSubmitted: (value) {
                _validateEmail();
              },
            ),
            if (_currentStep == SignUpStep.password)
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
                        helperText:
                            'This password encrypts your data. If you forget it, you might lose your data.'),
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(
                          errorText:
                              'Please enter a secure password to create your account.'),
                    ]),
                  ),
                ),
              ),
            SizedBox(height: Device.margin(context)),
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      style: state is SigningUpState
                          ? WidgetHelper.buttonStyleWhenLoading
                          : null,
                      onPressed: state is SigningUpState
                          ? null
                          : () {
                              if (_currentStep == SignUpStep.email) {
                                _validateEmail();
                              } else if (_currentStep == SignUpStep.password) {
                                _trySignUp();
                              }
                            },
                      child: const Text('CONTINUE')),
                ),
                if (state is SigningUpState) const ButtonLoader()
              ],
            ),
            Center(
                child: Padding(
              padding: EdgeInsets.symmetric(
                  vertical: Device.margin(context) * 2,
                  horizontal: Device.column(context)),
              child: RichText(
                text: TextSpan(
                    text: 'By signing up, you agree to the mTerminal\n',
                    style: Theme.of(context).textTheme.labelLarge,
                    children: [
                      TextSpan(
                          text: 'Term of Use',
                          style: const TextStyle(color: kPrimaryLight),
                          recognizer: _termsOfUseOnTapRecognizer),
                      const TextSpan(text: ' and '),
                      TextSpan(
                          text: 'Privacy Policy',
                          style: const TextStyle(color: kPrimaryLight),
                          recognizer: _privacyPolicyOnTapRecognizer),
                    ]),
                textAlign: TextAlign.center,
              ),
            ))
          ],
        ),
      );
    });
  }

  void _validateEmail() {
    if (_fbKeySignUp.currentState!.fields[Keys.email]?.validate() ?? false) {
      setState(() {
        _currentStep = SignUpStep.password;
      });
    }
  }

  void _trySignUp() {
    if (_fbKeySignUp.currentState!.saveAndValidate()) {
      final values = _fbKeySignUp.currentState!.value;
      BlocProvider.of<AuthenticationBloc>(context).add(SignUpEvent(
          email: values[Keys.email], password: values[Keys.password]));
    }
  }

  void _openTermsOfUse() {
    Helper.openUrl(
      url: '${Endpoint.website}/terms-of-use',
    );
  }

  void _openPrivacyPolicy() {
    Helper.openUrl(
      url: '${Endpoint.website}/privacy-policy',
    );
  }
}
