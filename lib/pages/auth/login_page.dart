import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../app_router.dart';
import '../../config/constants.dart';
import '../../layout/device.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../widgets/logo.dart';

enum Step { email, password }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordObscure = true;
  final _fbKeyLogIn = GlobalKey<FormBuilderState>();
  late AnimationController _passwordAnimationController;
  late Step _currentStep;

  @override
  void initState() {
    _currentStep = Step.email;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Logo(),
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
              Text('Sign In to Melon', style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: Colors.black)),
              SizedBox(height: Device.margin(context) * 2),
              _loginForm(),
              SizedBox(height: Device.margin(context) * 2),
              TextButton(onPressed: () {}, child: const Text('RESET YOUR PASSWORD')),
              Divider(color: Theme.of(context).colorScheme.surfaceVariant, height: Device.margin(context) * 4),
              ElevatedButton(onPressed: () {}, child: const Text('CREATE ACCOUNT'))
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
    }, builder: (context, state) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FormBuilder(
            key: _fbKeyLogIn,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                FormBuilderTextField(
                  name: 'email',
                  decoration: const InputDecoration(label: Text('EMAIL')),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.email(),
                  ]),
                ),
                if (_currentStep == Step.password)
                  FadeIn(
                    animate: true,
                    controller: (controller) {
                      _passwordAnimationController = controller;
                    },
                    child: Padding(
                      padding: EdgeInsets.only(top: Device.margin(context)),
                      child: FormBuilderTextField(
                        name: 'password',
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
                      ),
                    ),
                  ),
                if (state is LoggingInErrorState)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: Device.margin(context)),
                    child: Text(state.message),
                  )
              ],
            ),
          ),
          SizedBox(height: Device.margin(context) * 2),
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                    style: FilledButton.styleFrom(shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(kButtonRadius), topRight: Radius.circular(kButtonRadius)))),
                    onPressed: null,
                    // onPressed: state is LoggingInState
                    //     ? null
                    //     : () {
                    //         setState(() {
                    //           _currentStep = Step.password;
                    //         });
                    //         // if (_fbKeyLogIn.currentState!.saveAndValidate()) {
                    //         //   final values = _fbKeyLogIn.currentState!.value;
                    //         //   BlocProvider.of<AuthenticationBloc>(context).add(LogInEvent(email: values[Keys.email], password: values[Keys.password]));
                    //         // }
                    //       },
                    child: const Text('CONTINUE')),
              ),
              Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(kButtonRadius), bottomRight: Radius.circular(kButtonRadius))),
                  child: LinearProgressIndicator())
            ],
          )
        ],
      );
    });
  }
}
