import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'sign_in_with_apple.dart';
import 'sign_in_with_google.dart';

class SocialSignIn extends StatelessWidget {
  const SocialSignIn({super.key});

  @override
  Widget build(BuildContext context) {
    final isIOS = (defaultTargetPlatform == TargetPlatform.iOS);
    return Row(
      children: [
        Expanded(
          child: SignInWithGoogle(),
        ),
        if (isIOS) const SizedBox(width: 16),
        if (isIOS)
          Expanded(
            child: SignInWithApple(),
          ),
      ],
    );
  }
}
