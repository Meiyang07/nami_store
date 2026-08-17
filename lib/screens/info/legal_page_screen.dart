import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import 'widgets/public_page_shell.dart';

enum LegalDocumentType {
  privacy,
  terms,
}

class LegalPageScreen
    extends StatelessWidget {
  final LegalDocumentType type;

  const LegalPageScreen({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final privacy =
        type ==
            LegalDocumentType.privacy;

    final route = privacy
        ? AppRoutes.privacyPolicy
        : AppRoutes.terms;

    final title = privacy
        ? 'Privacy Policy'
        : 'Terms & Conditions';

    final sections = privacy
        ? _privacySections
        : _termsSections;

    return PublicPageShell(
      currentRoute:
          route,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(
          maxWidth: 900,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              privacy
                  ? 'HOME  /  PRIVACY POLICY'
                  : 'HOME  /  TERMS',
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
              title,
              style:
                  AppTextStyles.displayMedium(
                color:
                    _primary(
                  context,
                ),
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              'Last updated: August 2026',
              style:
                  AppTextStyles.bodySmall(),
            ),

            const SizedBox(
              height: 35,
            ),

            ...sections.asMap().entries.map(
              (entry) {
                return Padding(
                  padding:
                      const EdgeInsets.only(
                    bottom: 30,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.key + 1}. '
                        '${entry.value.title}',
                        style:
                            AppTextStyles.headingSmall(
                          color:
                              _primary(
                            context,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Text(
                        entry.value.body,
                        style:
                            AppTextStyles.bodyLarge(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _primary(
    BuildContext context,
  ) {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }
}

class _LegalSection {
  final String title;
  final String body;

  const _LegalSection(
    this.title,
    this.body,
  );
}

const _privacySections =
    <_LegalSection>[
  _LegalSection(
    'Information We Collect',
    'The demo application may store information '
        'you provide during authentication, checkout '
        'and shopping activities. This can include '
        'account information, shipping addresses, '
        'cart products, wishlist products and orders.',
  ),
  _LegalSection(
    'Local Storage',
    'This demonstration application uses local '
        'device or browser storage to preserve '
        'selected application data such as sessions, '
        'cart contents, wishlist products, theme '
        'preferences, addresses and order history.',
  ),
  _LegalSection(
    'Payments',
    'eSewa, Khalti, Fonepay and card payment '
        'interfaces in this demonstration are '
        'simulated. The application does not process '
        'or store real banking credentials.',
  ),
  _LegalSection(
    'Third-Party Services',
    'Product and demonstration account information '
        'may come from external development APIs. '
        'Those services may have their own privacy '
        'and data handling practices.',
  ),
  _LegalSection(
    'Data Control',
    'Because this is a demonstration project, '
        'locally stored application data can be '
        'removed by clearing application or browser '
        'storage.',
  ),
];

const _termsSections =
    <_LegalSection>[
  _LegalSection(
    'Use of the Store',
    'Users should provide accurate information when '
        'using account, shipping and checkout forms.',
  ),
  _LegalSection(
    'Products and Availability',
    'Product availability, pricing and stock shown '
        'in this demonstration may originate from '
        'sample API data and should not be treated '
        'as a real commercial inventory commitment.',
  ),
  _LegalSection(
    'Orders',
    'Orders created through the application are '
        'stored locally for demonstration purposes. '
        'They do not represent a legally completed '
        'commercial transaction unless connected to '
        'a real production backend.',
  ),
  _LegalSection(
    'Payments',
    'Digital wallet and card payment options are '
        'demonstration interfaces only. No real '
        'payment is processed by this project.',
  ),
  _LegalSection(
    'Changes',
    'The application structure, features, sample '
        'products and policies may change as the '
        'project is developed further.',
  ),
];