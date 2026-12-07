import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'syaqil_tokens.dart';

/// Header biru Syaqil Laundry dengan ikon status bar terang untuk edge-to-edge Android.
class SyaqilBlueHeader extends StatelessWidget {
  const SyaqilBlueHeader({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        color: SyaqilTokens.colorPrimary,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SyaqilTokens.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
