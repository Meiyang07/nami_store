import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';

class CheckoutStepIndicator
    extends StatelessWidget {
  final int currentStep;

  const CheckoutStepIndicator({
    super.key,
    required this.currentStep,
  });

  static const _steps = [
    'Cart',
    'Shipping',
    'Payment',
    'Review',
    'Done',
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final compact =
            constraints.maxWidth <
                700;

        if (compact) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  'Step ${currentStep + 1} of ${_steps.length}',
                  style:
                      AppTextStyles
                          .bodyMedium(),
                ),
              ),

              Text(
                _steps[currentStep],
                style:
                    AppTextStyles
                        .title(),
              ),
            ],
          );
        }

        return Row(
          children: [
            for (var i = 0;
                i < _steps.length;
                i++) ...[
              Expanded(
                child: _Step(
                  number: i + 1,
                  label: _steps[i],
                  active:
                      currentStep == i,
                  completed:
                      currentStep > i,
                ),
              ),

              if (i !=
                  _steps.length - 1)
                Expanded(
                  child: Container(
                    height: 1,
                    color: currentStep > i
                        ? AppColors.black
                        : AppColors.gray300,
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _Step extends StatelessWidget {
  final int number;
  final String label;
  final bool active;
  final bool completed;

  const _Step({
    required this.number,
    required this.label,
    required this.active,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final selected =
        active || completed;

    return Column(
      children: [
        AnimatedContainer(
          duration:
              const Duration(
            milliseconds: 180,
          ),
          width: 34,
          height: 34,
          alignment:
              Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.black
                : AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? AppColors.black
                  : AppColors.gray300,
            ),
          ),
          child: completed
              ? const Icon(
                  Icons.check,
                  size: 17,
                  color:
                      AppColors.white,
                )
              : Text(
                  number.toString(),
                  style: TextStyle(
                    color: selected
                        ? AppColors.white
                        : AppColors.gray600,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
        ),

        const SizedBox(height: 8),

        Text(
          label,
          style:
              AppTextStyles.bodySmall(
            color: active
                ? AppColors.black
                : AppColors.gray500,
          ).copyWith(
            fontWeight: active
                ? FontWeight.w700
                : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}