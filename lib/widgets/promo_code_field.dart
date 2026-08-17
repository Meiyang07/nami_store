import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';

class PromoCodeField
    extends StatefulWidget {
  final String? appliedCode;

  final Future<bool> Function(
    String code,
  ) onApply;

  final Future<void> Function()
      onRemove;

  const PromoCodeField({
    super.key,
    required this.appliedCode,
    required this.onApply,
    required this.onRemove,
  });

  @override
  State<PromoCodeField>
      createState() =>
          _PromoCodeFieldState();
}

class _PromoCodeFieldState
    extends State<PromoCodeField> {
  late final TextEditingController
      _controller;

  bool _loading = false;

  String? _message;

  bool _error = false;

  @override
  void initState() {
    super.initState();

    _controller =
        TextEditingController(
      text:
          widget.appliedCode ?? '',
    );
  }

  @override
  void didUpdateWidget(
    covariant PromoCodeField
        oldWidget,
  ) {
    super.didUpdateWidget(
      oldWidget,
    );

    if (widget.appliedCode !=
        oldWidget.appliedCode) {
      _controller.text =
          widget.appliedCode ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appliedCode !=
        null) {
      return Container(
        padding:
            const EdgeInsets.all(
          12,
        ),
        decoration: BoxDecoration(
          color: const Color(
            0xFFEDF7F1,
          ),
          borderRadius:
              BorderRadius.circular(
            9,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons
                  .check_circle_outline,
              color:
                  AppColors.success,
              size: 21,
            ),

            const SizedBox(width: 9),

            Expanded(
              child: Text(
                '${widget.appliedCode} applied',
                style:
                    AppTextStyles.bodyMedium(
                  color:
                      AppColors.success,
                ).copyWith(
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),

            TextButton(
              onPressed:
                  _loading
                      ? null
                      : _remove,
              child:
                  const Text(
                'Remove',
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller:
                    _controller,
                textCapitalization:
                    TextCapitalization
                        .characters,
                textInputAction:
                    TextInputAction.done,
                onSubmitted: (_) {
                  _apply();
                },
                decoration:
                    const InputDecoration(
                  hintText:
                      'Promo code',
                  prefixIcon: Icon(
                    Icons
                        .local_offer_outlined,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 9),

            FilledButton(
              onPressed:
                  _loading
                      ? null
                      : _apply,
              child: _loading
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'APPLY',
                    ),
            ),
          ],
        ),

        if (_message != null) ...[
          const SizedBox(height: 8),

          Text(
            _message!,
            style:
                AppTextStyles.bodySmall(
              color: _error
                  ? AppColors.error
                  : AppColors.success,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _apply() async {
    final code =
        _controller.text
            .trim();

    if (code.isEmpty) {
      setState(() {
        _message =
            'Enter a promo code.';
        _error = true;
      });

      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    final success =
        await widget.onApply(
      code,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _loading = false;

      _error = !success;

      _message = success
          ? 'Promo code applied.'
          : 'Invalid promo code.';
    });
  }

  Future<void> _remove() async {
    setState(() {
      _loading = true;
    });

    await widget.onRemove();

    if (!mounted) {
      return;
    }

    _controller.clear();

    setState(() {
      _loading = false;
      _message = null;
      _error = false;
    });
  }
}