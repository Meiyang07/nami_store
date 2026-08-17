import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../config/app_text_styles.dart';
import '../config/routes.dart';
import 'responsive_layout.dart';

class NamiFooter
    extends StatelessWidget {
  final ValueChanged<String>?
      onRouteSelected;

  final VoidCallback? onInstagram;

  final VoidCallback? onTikTok;

  final VoidCallback? onFacebook;

  const NamiFooter({
    super.key,
    this.onRouteSelected,
    this.onInstagram,
    this.onTikTok,
    this.onFacebook,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      width: double.infinity,
      color: darkMode
          ? AppColors.darkSurface
          : AppColors.gray900,
      child: ResponsiveContent(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(
            vertical: 56,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (
                  context,
                  constraints,
                ) {
                  if (constraints.maxWidth >
                      800) {
                    return Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Expanded(
                          flex: 2,
                          child:
                              _brand(),
                        ),

                        const SizedBox(
                          width: 50,
                        ),

                        Expanded(
                          child:
                              _shopLinks(
                            context,
                          ),
                        ),

                        Expanded(
                          child:
                              _companyLinks(
                            context,
                          ),
                        ),

                        Expanded(
                          child:
                              _supportLinks(
                            context,
                          ),
                        ),

                        Expanded(
                          child:
                              _socialLinks(),
                        ),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      _brand(),

                      const SizedBox(
                        height: 36,
                      ),

                      Wrap(
                        spacing: 50,
                        runSpacing: 36,
                        children: [
                          SizedBox(
                            width: 150,
                            child:
                                _shopLinks(
                              context,
                            ),
                          ),

                          SizedBox(
                            width: 150,
                            child:
                                _companyLinks(
                              context,
                            ),
                          ),

                          SizedBox(
                            width: 170,
                            child:
                                _supportLinks(
                              context,
                            ),
                          ),

                          SizedBox(
                            width: 150,
                            child:
                                _socialLinks(),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(
                height: 48,
              ),

              Divider(
                color: AppColors.white
                    .withValues(
                  alpha: 0.15,
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              Wrap(
                alignment:
                    WrapAlignment
                        .spaceBetween,
                runSpacing: 10,
                spacing: 30,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '© ${DateTime.now().year} ',
                        style: _footerTextStyle(),
                      ),
                      Image.asset(
                        'assets/images/nami_logo.png',
                        height: 12,
                        fit: BoxFit.contain,
                        color: AppColors.gray500,
                        colorBlendMode: BlendMode.srcIn,
                      ),
                      Text(
                        '. All rights reserved.',
                        style: _footerTextStyle(),
                      ),
                    ],
                  ),

                  Text(
                    'Premium essentials • '
                    'Nepal-wide delivery',
                    style:
                        _footerTextStyle(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brand() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/images/nami_logo.png',
          height: 55,
          fit: BoxFit.contain,
          color: AppColors.white,
          colorBlendMode: BlendMode.srcIn,
        ),

        const SizedBox(height: 16),

        Text(
          AppConstants.tagline,
          style: AppTextStyles
              .bodyLarge(
            color:
                AppColors.gray300,
          ),
        ),

        const SizedBox(height: 8),

        ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 280,
          ),
          child: Text(
            'Modern streetwear and '
            'premium everyday essentials.',
            style:
                _footerTextStyle(),
          ),
        ),
      ],
    );
  }

  Widget _shopLinks(
    BuildContext context,
  ) {
    return _FooterColumn(
      title: 'SHOP',
      children: [
        _FooterLink(
          label: 'Shop All',
          onTap: () {
            _navigate(
              context,
              AppRoutes.shop,
            );
          },
        ),
        _FooterLink(
          label: 'New Arrivals',
          onTap: () {
            _navigate(
              context,
              AppRoutes.newArrivals,
            );
          },
        ),
        _FooterLink(
          label: 'Categories',
          onTap: () {
            _navigate(
              context,
              AppRoutes.categories,
            );
          },
        ),
        _FooterLink(
          label: 'Wishlist',
          onTap: () {
            _navigate(
              context,
              AppRoutes.wishlist,
            );
          },
        ),
      ],
    );
  }

  Widget _companyLinks(
    BuildContext context,
  ) {
    return _FooterColumn(
      title: 'नाMI',
      children: [
        _FooterLink(
          label: 'About',
          onTap: () {
            _navigate(
              context,
              AppRoutes.about,
            );
          },
        ),
        _FooterLink(
          label: 'Contact',
          onTap: () {
            _navigate(
              context,
              AppRoutes.contact,
            );
          },
        ),
      ],
    );
  }

  Widget _supportLinks(
    BuildContext context,
  ) {
    return _FooterColumn(
      title: 'CUSTOMER SERVICE',
      children: [
        _FooterLink(
          label: 'Orders',
          onTap: () {
            _navigate(
              context,
              AppRoutes.orders,
            );
          },
        ),
        _FooterLink(
          label: 'Privacy Policy',
          onTap: () {
            _navigate(
              context,
              AppRoutes
                  .privacyPolicy,
            );
          },
        ),
        _FooterLink(
          label: 'Terms',
          onTap: () {
            _navigate(
              context,
              AppRoutes.terms,
            );
          },
        ),
      ],
    );
  }

  Widget _socialLinks() {
    return _FooterColumn(
      title: 'FOLLOW',
      children: [
        _FooterLink(
          label: 'Instagram',
          onTap: onInstagram,
        ),
        _FooterLink(
          label: 'TikTok',
          onTap: onTikTok,
        ),
        _FooterLink(
          label: 'Facebook',
          onTap: onFacebook,
        ),
      ],
    );
  }

  void _navigate(
    BuildContext context,
    String route,
  ) {
    if (onRouteSelected != null) {
      onRouteSelected!(route);
      return;
    }

    Navigator.of(context).pushNamed(
      route,
    );
  }

  TextStyle _footerTextStyle() {
    return AppTextStyles.bodySmall(
      color: AppColors.gray400,
    );
  }
}

class _FooterColumn
    extends StatelessWidget {
  final String title;

  final List<Widget> children;

  const _FooterColumn({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
              const TextStyle(
            color: AppColors.white,
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight:
                FontWeight.w700,
          ),
        ),

        const SizedBox(height: 16),

        ...children,
      ],
    );
  }
}

class _FooterLink
    extends StatelessWidget {
  final String label;

  final VoidCallback? onTap;

  const _FooterLink({
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 10,
      ),
      child: InkWell(
        onTap: onTap,
        mouseCursor: onTap == null
            ? MouseCursor.defer
            : SystemMouseCursors
                .click,
        child: Text(
          label,
          style:
              AppTextStyles.bodySmall(
            color:
                AppColors.gray400,
          ),
        ),
      ),
    );
  }
}