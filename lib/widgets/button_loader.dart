import 'package:flutter/material.dart';

import '../config/constants.dart';

class ButtonLoader extends StatelessWidget {
  const ButtonLoader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        clipBehavior: Clip.hardEdge,
        decoration: const BoxDecoration(
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(kButtonRadius), bottomRight: Radius.circular(kButtonRadius))),
        child: const LinearProgressIndicator());
  }
}
