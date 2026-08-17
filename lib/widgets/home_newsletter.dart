import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
import '../../../utils/responsive.dart';

class HomeNewsletter
    extends StatefulWidget {
  const HomeNewsletter({
    super.key,
  });

  @override
  State<HomeNewsletter>
      createState() =>
          _HomeNewsletterState();
}

class _HomeNewsletterState
    extends State<HomeNewsletter> {
  final _formKey =
      GlobalKey<FormState>();

  final _emailController =
      TextEditingController();

  bool _subscribed = false;

  @override
  void dispose() {
    _emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          EdgeInsets.symmetric(
        horizontal:
            Responsive.value<double>(
          context: context,
          mobile: 24,
          tablet: 42,
          desktop: 64,
        ),
        vertical:
            Responsive.value<double>(
          context: context,
          mobile: 38,
          tablet: 48,
          desktop: 56,
        ),
      ),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),
      child: LayoutBuilder(
        builder: (
          context,
          constraints,
        ) {
          final stacked =
              constraints.maxWidth <
                  760;

          if (stacked) {
            return Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                _content(),

                const SizedBox(
                  height: 26,
                ),

                _form(),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: _content(),
              ),

              const SizedBox(
                width: 50,
              ),

              Expanded(
                child: _form(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'STAY IN THE LOOP',
          style: TextStyle(
            color:
                AppColors.gray300,
            fontSize: 11,
            fontWeight:
                FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            const Text(
              'Join the ',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 32,
                fontWeight: FontWeight.w600,
              ),
            ),
            Image.asset(
              'assets/images/nami_logo.png',
              height: 38,
              fit: BoxFit.contain,
              color: AppColors.white,
              colorBlendMode: BlendMode.srcIn,
            ),
            const Text(
              ' community.',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 32,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          'Get updates on new drops, '
          'limited releases and offers.',
          style:
              AppTextStyles.bodyMedium(
            color:
                AppColors.gray300,
          ),
        ),
      ],
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller:
                _emailController,
            keyboardType:
                TextInputType.emailAddress,
            textInputAction:
                TextInputAction.done,
            onFieldSubmitted: (_) {
              _subscribe();
            },
            style:
                const TextStyle(
              color:
                  AppColors.black,
            ),
            validator: (value) {
              final email =
                  value?.trim() ?? '';

              if (email.isEmpty) {
                return 'Enter your email.';
              }

              final validEmail =
                  RegExp(
                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
              ).hasMatch(email);

              if (!validEmail) {
                return 'Enter a valid email address.';
              }

              return null;
            },
            decoration:
                InputDecoration(
              hintText:
                  'Enter your email',
              filled: true,
              fillColor:
                  AppColors.white,
              prefixIcon:
                  const Icon(
                Icons
                    .mail_outline,
                color:
                    AppColors.gray600,
              ),
              hintStyle:
                  const TextStyle(
                color:
                    AppColors.gray500,
              ),
              border:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(
                  9,
                ),
                borderSide:
                    BorderSide.none,
              ),
              enabledBorder:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(
                  9,
                ),
                borderSide:
                    BorderSide.none,
              ),
              focusedBorder:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(
                  9,
                ),
                borderSide:
                    const BorderSide(
                  color:
                      AppColors.gray400,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          FilledButton(
            onPressed:
                _subscribed
                    ? null
                    : _subscribe,
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  AppColors.white,
              foregroundColor:
                  AppColors.black,
              disabledBackgroundColor:
                  AppColors.gray300,
              disabledForegroundColor:
                  AppColors.gray700,
            ),
            child: Text(
              _subscribed
                  ? 'SUBSCRIBED'
                  : 'SUBSCRIBE',
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'No spam. Only नाMI updates.',
            style:
                AppTextStyles.bodySmall(
              color:
                  AppColors.gray500,
            ),
          ),
        ],
      ),
    );
  }

  void _subscribe() {
    if (!(_formKey.currentState
            ?.validate() ??
        false)) {
      return;
    }

    setState(() {
      _subscribed = true;
    });

    FocusScope.of(context)
        .unfocus();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Thanks for subscribing to नाMI.',
          ),
        ),
      );
  }
}