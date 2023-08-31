import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app_router.dart';
import '../../config/lottie_files.dart';
import '../../widgets/logo.dart';
import '../partials/status_view.dart';

class EmailVerifiedPage extends StatelessWidget {
  const EmailVerifiedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Logo(),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: StatusView(
        lottie: LottieFiles.success,
        title: 'Email verified successfully.',
        buttonText: 'Go to Home',
        onPressed: () {
          Get.offAllNamed(AppRouter.homePageRoute);
        },
      ),
    );
  }
}
