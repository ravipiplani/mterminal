import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../app_router.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../utilities/get_melon.dart';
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
  bool _isPasswordObscure = true;
  final _fbKeyLogIn = GlobalKey<FormBuilderState>();
  late LoginStep _currentStep;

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
        title: const Logo(isDense: true),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        heightFactor: 1.0,
        child: SizedBox(
          width: Device.isDesktop(context) ? Device.width(context) / 3 : Device.width(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: Device.column(context)),
              Text('Sign In to mConnect', style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: Colors.black)),
              SizedBox(height: Device.margin(context) * 2),
              _loginForm(),
              SizedBox(height: Device.margin(context) * 2),
              TextButton(onPressed: () {}, child: const Text('RESET YOUR PASSWORD')),
              Divider(color: Theme.of(context).colorScheme.surfaceVariant, height: Device.margin(context) * 4),
              ElevatedButton(onPressed: () {
                Get.toNamed(AppRouter.authSignupPageRoute);
              }, child: const Text('CREATE ACCOUNT'))
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginForm() {
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(listener: (context, state) {
      if (state is LoggedInState) {
        Get.offAllNamed(AppRouter.homePageRoute);
      }
      if (state is LoggingInErrorState) {
        GetMelon.snackBar(context, content: state.message);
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
                    obscureText: _isPasswordObscure,
                    obscuringCharacter: '*',
                    decoration: const InputDecoration(
                      label: Text('PASSWORD'),
                      // suffix: IconButton(
                      //     visualDensity: const VisualDensity(horizontal: VisualDensity.minimumDensity, vertical: VisualDensity.minimumDensity),
                      //     isSelected: !_isPasswordObscure,
                      //     iconSize: kSmallIconSize,
                      //     onPressed: () {
                      //       setState(() {
                      //         _isPasswordObscure = !_isPasswordObscure;
                      //       });
                      //     },
                      //     icon: const Icon(Icons.remove_red_eye))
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
                      style: state is LoggingInState ? WidgetHelper.buttonStyleWhenLoading : null,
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
    if (_fbKeyLogIn.currentState!.fields[Keys.email]?.validate() ?? false) {
      setState(() {
        _currentStep = LoginStep.password;
      });
    }
  }

  void _tryLogin() {
    if (_fbKeyLogIn.currentState!.saveAndValidate()) {
      final values = _fbKeyLogIn.currentState!.value;
      BlocProvider.of<AuthenticationBloc>(context).add(LogInEvent(email: values[Keys.email], password: values[Keys.password]));
    }
  }
}
