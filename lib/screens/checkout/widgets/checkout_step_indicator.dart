import 'package:flutter/material.dart';

class CheckoutStepIndicator extends StatelessWidget {
  final int currentStep;

  const CheckoutStepIndicator({
    super.key,
    required this.currentStep,
  });

  static const _labels = [
    'Cart',
    'Shipping',
    'Payment',
    'Review',
    'Done',
  ];

  @override
  Widget build(BuildContext context) {
    final safeStep = currentStep.clamp(0, _labels.length - 1).toInt();

    if (MediaQuery.sizeOf(context).width < 650) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Step ${safeStep + 1} of ${_labels.length}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (safeStep + 1) / _labels.length,
          ),
          const SizedBox(height: 8),
          Text(
            _labels[safeStep],
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      );
    }

    return Row(
      children: List.generate(
        _labels.length,
        (index) {
          final active = index <= safeStep;
          return Expanded(
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                  ),
                  child: index < safeStep
                      ? Icon(
                          Icons.check,
                          size: 17,
                          color: Theme.of(context).colorScheme.onPrimary,
                        )
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: active
                                ? Theme.of(context).colorScheme.onPrimary
                                : null,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  _labels[index],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
