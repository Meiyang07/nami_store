import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'widgets/public_page_shell.dart';

class ContactScreen
    extends StatefulWidget {
  const ContactScreen({
    super.key,
  });

  @override
  State<ContactScreen>
      createState() =>
          _ContactScreenState();
}

class _ContactScreenState
    extends State<ContactScreen> {
  final _formKey =
      GlobalKey<FormState>();

  final _nameController =
      TextEditingController();

  final _emailController =
      TextEditingController();

  final _subjectController =
      TextEditingController();

  final _messageController =
      TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PublicPageShell(
      currentRoute:
          AppRoutes.contact,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'HOME  /  CONTACT',
            style:
                AppTextStyles.label(
              color:
                  AppColors.gray500,
            ),
          ),

          const SizedBox(
            height: 28,
          ),

          Text(
            'Contact Us',
            style:
                AppTextStyles.displayMedium(
              color:
                  _primaryColor(),
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            'Questions about products, '
            'orders or your account? '
            'Send us a message.',
            style:
                AppTextStyles.bodyLarge(),
          ),

          const SizedBox(
            height: 35,
          ),

          LayoutBuilder(
            builder: (
              context,
              constraints,
            ) {
              if (constraints.maxWidth >=
                  850) {
                return Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child:
                          _contactInfo(),
                    ),

                    const SizedBox(
                      width: 45,
                    ),

                    Expanded(
                      flex: 3,
                      child:
                          _form(),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _contactInfo(),

                  const SizedBox(
                    height: 35,
                  ),

                  _form(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _contactInfo() {
    return Column(
      children: const [
        _ContactCard(
          icon:
              Icons.mail_outline,
          title:
              'Email Support',
          description:
              'For general questions and order support.',
        ),

        SizedBox(
          height: 12,
        ),

        _ContactCard(
          icon:
              Icons.schedule_outlined,
          title:
              'Support Hours',
          description:
              'Messages are reviewed during normal business hours.',
        ),

        SizedBox(
          height: 12,
        ),

        _ContactCard(
          icon:
              Icons.location_on_outlined,
          title:
              'Nepal',
          description:
              'नाMI Store serves customers across Nepal.',
        ),
      ],
    );
  }

  Widget _form() {
    return Container(
      padding:
          const EdgeInsets.all(
        24,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color:
              AppColors.gray200,
        ),
        borderRadius:
            BorderRadius.circular(
          14,
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            NamiTextField(
              controller:
                  _nameController,
              label: 'Full Name',
              prefixIcon:
                  Icons.person_outline,
              validator:
                  Validators.name,
            ),

            const SizedBox(
              height: 15,
            ),

            NamiTextField(
              controller:
                  _emailController,
              label: 'Email',
              prefixIcon:
                  Icons.mail_outline,
              keyboardType:
                  TextInputType.emailAddress,
              validator:
                  Validators.email,
            ),

            const SizedBox(
              height: 15,
            ),

            NamiTextField(
              controller:
                  _subjectController,
              label: 'Subject',
              validator: (value) {
                return Validators.requiredField(
                  value,
                  fieldName:
                      'Subject',
                );
              },
            ),

            const SizedBox(
              height: 15,
            ),

            NamiTextField(
              controller:
                  _messageController,
              label: 'Message',
              maxLines: 5,
              validator: (value) {
                return Validators.requiredField(
                  value,
                  fieldName:
                      'Message',
                );
              },
            ),

            const SizedBox(
              height: 22,
            ),

            NamiButton(
              label:
                  'SEND MESSAGE',
              fullWidth: true,
              isLoading:
                  _submitting,
              onPressed:
                  _submitting
                      ? null
                      : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context)
        .unfocus();

    if (!(_formKey.currentState
            ?.validate() ??
        false)) {
      return;
    }

    setState(() {
      _submitting = true;
    });

    await Future<void>.delayed(
      const Duration(
        milliseconds: 500,
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _submitting = false;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Message received in this demo.',
          ),
        ),
      );

    _formKey.currentState
        ?.reset();

    _nameController.clear();
    _emailController.clear();
    _subjectController.clear();
    _messageController.clear();
  }

  Color _primaryColor() {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }
}

class _ContactCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _ContactCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.all(
        20,
      ),
      decoration:
          BoxDecoration(
        color: Theme.of(context)
                    .brightness ==
                Brightness.dark
            ? AppColors.darkSurface
            : AppColors.gray50,
        borderRadius:
            BorderRadius.circular(
          12,
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 25,
          ),

          const SizedBox(
            width: 15,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      AppTextStyles.title(),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  description,
                  style:
                      AppTextStyles.bodySmall(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}