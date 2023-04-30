import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../app_router.dart';
import '../../config/constants.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../widgets/logo.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _fbKeySignUp = GlobalKey<FormBuilderState>();
  bool _isPasswordObscure = true;
  bool _isConfirmPasswordObscure = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Logo(),
          SizedBox(height: Device.margin(context)),
          Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(Device.margin(context) * 2),
                child: _view(),
              )),
        ],
      )),
    );
  }

  Widget _view() {
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(listener: (context, state) {
      if (state is SigningUpState) {
        setState(() {
          _fbKeySignUp.currentState!.reset();
          Get.showSnackbar(const GetSnackBar(
            message: 'Account created successfully.',
            icon: Icon(Icons.done),
          ));
        });
      }
    }, builder: (context, state) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.person_add),
              SizedBox(width: Device.margin(context)),
              const Text('Sign Up'),
              const Spacer(),
              FilledButton.tonal(
                  onPressed: () {
                    Get.toNamed(AppRouter.authLoginPageRoute);
                  },
                  child: const Text('LOG IN')),
            ],
          ),
          SizedBox(height: Device.margin(context)),
          FormBuilder(
            key: _fbKeySignUp,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormBuilderTextField(
                  name: 'email',
                  decoration: const InputDecoration(label: Text('EMAIL')),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.email(),
                  ]),
                ),
                SizedBox(height: Device.margin(context)),
                FormBuilderTextField(
                  name: 'password',
                  obscureText: _isPasswordObscure,
                  obscuringCharacter: '*',
                  decoration: InputDecoration(
                      label: const Text('PASSWORD'),
                      suffix: IconButton(
                          visualDensity: const VisualDensity(horizontal: VisualDensity.minimumDensity, vertical: VisualDensity.minimumDensity),
                          isSelected: !_isPasswordObscure,
                          iconSize: kSmallIconSize,
                          onPressed: () {
                            setState(() {
                              _isPasswordObscure = !_isPasswordObscure;
                            });
                          },
                          icon: const Icon(Icons.remove_red_eye))),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                  ]),
                ),
                SizedBox(height: Device.margin(context)),
                FormBuilderTextField(
                  name: 'confirm_password',
                  obscureText: _isConfirmPasswordObscure,
                  obscuringCharacter: '*',
                  decoration: InputDecoration(
                      label: const Text('CONFIRM PASSWORD'),
                      suffix: IconButton(
                          visualDensity: const VisualDensity(horizontal: VisualDensity.minimumDensity, vertical: VisualDensity.minimumDensity),
                          isSelected: !_isConfirmPasswordObscure,
                          iconSize: kSmallIconSize,
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordObscure = !_isConfirmPasswordObscure;
                            });
                          },
                          icon: const Icon(Icons.remove_red_eye))),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    (confirmPassword) {
                      if (confirmPassword == null) {
                        return null;
                      }
                      _fbKeySignUp.currentState!.save();
                      final values = _fbKeySignUp.currentState!.value;
                      if (values.containsKey(Keys.password)) {
                        final password = values[Keys.password];
                        if (password != confirmPassword) {
                          return 'Passwords do not match.';
                        }
                      }
                      return null;
                    }
                  ]),
                ),
              ],
            ),
          ),
          SizedBox(height: Device.margin(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (state is SigningUpState) ...[const CircularProgressIndicator(), const Spacer()],
              FilledButton(
                  onPressed: state is SigningUpState
                      ? null
                      : () {
                          if (_fbKeySignUp.currentState!.saveAndValidate()) {
                            final values = _fbKeySignUp.currentState!.value;
                            BlocProvider.of<AuthenticationBloc>(context).add(SignUpEvent(email: values[Keys.email], password: values[Keys.password]));
                          }
                        },
                  child: const Text('CONTINUE')),
            ],
          )
        ],
      );
    });
  }
}
