import 'package:flutter/material.dart';

enum NamiButtonVariant {
  primary,
  secondary,
  text,
}

class NamiButton
    extends StatelessWidget {
  final String label;

  final VoidCallback? onPressed;

  final NamiButtonVariant variant;

  final IconData? icon;

  final bool isLoading;

  final bool fullWidth;

  const NamiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant =
        NamiButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final callback =
        isLoading ? null : onPressed;

    final child = _buildContent();

    Widget button;

    switch (variant) {
      case NamiButtonVariant.primary:
        button = FilledButton(
          onPressed: callback,
          child: child,
        );
        break;

      case NamiButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: callback,
          child: child,
        );
        break;

      case NamiButtonVariant.text:
        button = TextButton(
          onPressed: callback,
          child: child,
        );
        break;
    }

    if (!fullWidth) {
      return button;
    }

    return SizedBox(
      width: double.infinity,
      child: button,
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const SizedBox(
        width: 18,
        height: 18,
        child:
            CircularProgressIndicator(
          strokeWidth: 2,
        ),
      );
    }

    if (icon == null) {
      return Text(label);
    }

    return Row(
      mainAxisSize:
          MainAxisSize.min,
      mainAxisAlignment:
          MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 18,
        ),

        const SizedBox(width: 8),

        Text(label),
      ],
    );
  }
}