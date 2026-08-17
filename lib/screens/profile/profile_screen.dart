import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../models/address.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/storage_service.dart';
import '../../utils/responsive.dart';
import '../../widgets/footer.dart';
import '../../widgets/mobile_navigation.dart';
import '../../widgets/navbar.dart';
import '../../widgets/responsive_layout.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
  });

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Address? _savedShippingAddress;

  bool _loadingAddress = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        _loadShippingAddress();
      },
    );
  }

  // ===========================================================================
  // LOAD SAVED SHIPPING ADDRESS
  // ===========================================================================

  Future<void> _loadShippingAddress() async {
    try {
      final address = await context
          .read<StorageService>()
          .loadShippingAddress();

      if (!mounted) {
        return;
      }

      setState(() {
        _savedShippingAddress = address;
        _loadingAddress = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadingAddress = false;
      });
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // -------------------------------------------------------------------------
    // WAIT FOR SESSION CHECK
    // -------------------------------------------------------------------------

    if (!auth.sessionChecked) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // -------------------------------------------------------------------------
    // PROTECT PROFILE
    // -------------------------------------------------------------------------

    if (!auth.isAuthenticated ||
        auth.currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          if (!mounted) {
            return;
          }

          Navigator.of(context).pushReplacementNamed(
            AppRoutes.login,
          );
        },
      );

      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final user = auth.currentUser!;

    final cart = context.watch<CartProvider>();

    final wishlist =
        context.watch<WishlistProvider>();

    final orders = context.watch<OrderProvider>();

    final mobile = Responsive.isMobile(
      context,
    );

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 4,
              cartCount: cart.itemCount,
              wishlistCount: wishlist.count,
              onTap: _handleMobileNav,
            )
          : null,
      body: Column(
        children: [
          // -------------------------------------------------------------------
          // NAVBAR
          // -------------------------------------------------------------------

          NamiNavbar(
            cartCount: cart.itemCount,
            wishlistCount: wishlist.count,
            isAuthenticated: true,
            currentRoute: AppRoutes.profile,
          ),

          // -------------------------------------------------------------------
          // PROFILE BODY
          // -------------------------------------------------------------------

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ResponsiveContent(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 42,
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          // ---------------------------------------------------
                          // PAGE TITLE
                          // ---------------------------------------------------

                          Text(
                            'My Account',
                            style:
                                AppTextStyles.displayMedium(
                              color: _primaryColor(),
                            ),
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          const Text(
                            'Manage your नाMI account, orders, wishlist and preferences.',
                          ),

                          const SizedBox(
                            height: 30,
                          ),

                          // ---------------------------------------------------
                          // PROFILE HEADER
                          // ---------------------------------------------------

                          _profileHeader(
                            user,
                          ),

                          const SizedBox(
                            height: 28,
                          ),

                          // ---------------------------------------------------
                          // ACCOUNT + SHIPPING
                          // ---------------------------------------------------

                          if (Responsive.isDesktop(
                            context,
                          ))
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _accountDetails(
                                    user,
                                  ),
                                ),
                                const SizedBox(
                                  width: 20,
                                ),
                                Expanded(
                                  child: _shippingDetails(
                                    user,
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            _accountDetails(
                              user,
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            _shippingDetails(
                              user,
                            ),
                          ],

                          const SizedBox(
                            height: 20,
                          ),

                          // ---------------------------------------------------
                          // ACCOUNT MENU
                          // ---------------------------------------------------

                          _accountMenu(
                            user: user,
                            wishlistCount:
                                wishlist.count,
                            cartCount:
                                cart.itemCount,
                            orderCount:
                                orders.orderCount,
                            activeOrderCount:
                                orders.activeOrderCount,
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          // ---------------------------------------------------
                          // SETTINGS
                          // ---------------------------------------------------

                          _settings(),

                          const SizedBox(
                            height: 28,
                          ),

                          // ---------------------------------------------------
                          // LOGOUT
                          // ---------------------------------------------------

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _logout,
                              icon: const Icon(
                                Icons.logout,
                              ),
                              label: const Text(
                                'LOGOUT',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  const NamiFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // PROFILE HEADER
  // ===========================================================================

  Widget _profileHeader(
    AppUser user,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        24,
      ),
      decoration: _cardDecoration(),
      child: Wrap(
        crossAxisAlignment:
            WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 18,
        children: [
          _avatar(
            user,
          ),

          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                user.fullName,
                style:
                    AppTextStyles.headingMedium(
                  color: _primaryColor(),
                ),
              ),

              const SizedBox(
                height: 5,
              ),

              Text(
                '@${user.username}',
                style:
                    AppTextStyles.bodyMedium(),
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                user.email,
                style:
                    AppTextStyles.bodySmall(),
              ),

              // ---------------------------------------------------------------
              // ADMIN BADGE
              // ---------------------------------------------------------------

              if (user.isAdmin) ...[
                const SizedBox(
                  height: 12,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.black,
                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),
                  ),
                  child: Text(
                    'ADMIN',
                    style: AppTextStyles.label(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // AVATAR
  // ===========================================================================

  Widget _avatar(
    AppUser user,
  ) {
    final image = user.image;

    if (image == null ||
        image.trim().isEmpty) {
      return CircleAvatar(
        radius: 42,
        backgroundColor:
            AppColors.gray200,
        child: Text(
          user.firstName.isEmpty
              ? 'N'
              : user.firstName[0]
                  .toUpperCase(),
          style:
              AppTextStyles.headingLarge(
            color: AppColors.black,
          ),
        ),
      );
    }

    return ClipOval(
      child: SizedBox(
        width: 84,
        height: 84,
        child: CachedNetworkImage(
          imageUrl: image,
          fit: BoxFit.cover,
          placeholder: (
            context,
            url,
          ) {
            return Container(
              color: AppColors.gray100,
            );
          },
          errorWidget: (
            context,
            url,
            error,
          ) {
            return Container(
              color: AppColors.gray200,
              alignment: Alignment.center,
              child: const Icon(
                Icons.person,
                size: 38,
              ),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // ACCOUNT INFORMATION
  // ===========================================================================

  Widget _accountDetails(
    AppUser user,
  ) {
    return _SectionCard(
      title: 'Account Information',
      children: [
        _InfoRow(
          label: 'Full Name',
          value: user.fullName,
        ),

        _InfoRow(
          label: 'Email',
          value: user.email,
        ),

        _InfoRow(
          label: 'Phone',
          value: user.phone.isEmpty
              ? 'Not provided'
              : user.phone,
        ),

        _InfoRow(
          label: 'Username',
          value: '@${user.username}',
        ),

        if (user.gender != null &&
            user.gender!.trim().isNotEmpty)
          _InfoRow(
            label: 'Gender',
            value: user.gender!,
          ),

        _InfoRow(
          label: 'Role',
          value: _humanizeRole(
            user.role,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // SHIPPING DETAILS
  // ===========================================================================

  Widget _shippingDetails(
    AppUser user,
  ) {
    if (_loadingAddress) {
      return _SectionCard(
        title: 'Shipping Address',
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: 20,
            ),
            child: Center(
              child:
                  CircularProgressIndicator(),
            ),
          ),
        ],
      );
    }

    final address =
        _savedShippingAddress ??
            user.address;

    return _SectionCard(
      title: 'Shipping Address',
      children: [
        if (address != null &&
            address.formattedAddress
                .trim()
                .isNotEmpty) ...[
          _InfoRow(
            label: 'Name',
            value: address.fullName
                    .trim()
                    .isNotEmpty
                ? address.fullName
                : user.fullName,
          ),

          _InfoRow(
            label: 'Address',
            value:
                address.formattedAddress,
          ),

          if (address.phone
              .trim()
              .isNotEmpty)
            _InfoRow(
              label: 'Phone',
              value: address.phone,
            ),

          if (address.email
              .trim()
              .isNotEmpty)
            _InfoRow(
              label: 'Email',
              value: address.email,
            ),

          Align(
            alignment:
                Alignment.centerLeft,
            child: TextButton.icon(
              onPressed:
                  _showAddressDialog,
              icon: const Icon(
                Icons.visibility_outlined,
                size: 18,
              ),
              label: const Text(
                'View Address',
              ),
            ),
          ),
        ] else
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'No shipping address saved yet.',
                style:
                    AppTextStyles.bodyMedium(),
              ),

              const SizedBox(
                height: 8,
              ),

              Text(
                'Complete checkout once and '
                'your delivery information '
                'will appear here.',
                style:
                    AppTextStyles.bodySmall(),
              ),
            ],
          ),
      ],
    );
  }

  // ===========================================================================
  // ACCOUNT MENU
  // ===========================================================================

  Widget _accountMenu({
    required AppUser user,
    required int wishlistCount,
    required int cartCount,
    required int orderCount,
    required int activeOrderCount,
  }) {
    return _SectionCard(
      title: 'Account',
      children: [
        // ---------------------------------------------------------------------
        // WISHLIST
        // ---------------------------------------------------------------------

        _MenuRow(
          icon:
              Icons.favorite_border,
          title: 'Wishlist',
          subtitle:
              '$wishlistCount '
              '${wishlistCount == 1 ? 'saved product' : 'saved products'}',
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.wishlist,
            );
          },
        ),

        const Divider(),

        // ---------------------------------------------------------------------
        // CART
        // ---------------------------------------------------------------------

        _MenuRow(
          icon:
              Icons.shopping_bag_outlined,
          title: 'Cart',
          subtitle:
              '$cartCount '
              '${cartCount == 1 ? 'item' : 'items'} in cart',
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.cart,
            );
          },
        ),

        const Divider(),

        // ---------------------------------------------------------------------
        // ORDERS
        // ---------------------------------------------------------------------

        _MenuRow(
          icon:
              Icons.receipt_long_outlined,
          title: 'Orders',
          subtitle: orderCount == 0
              ? 'No orders yet'
              : activeOrderCount > 0
                  ? '$orderCount '
                      '${orderCount == 1 ? 'order' : 'orders'}'
                      ' • '
                      '$activeOrderCount active'
                  : '$orderCount '
                      '${orderCount == 1 ? 'order' : 'orders'}',
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.orders,
            );
          },
        ),

        // =====================================================================
        // ADMIN LINK
        //
        // ONLY DISPLAYED WHEN:
        //
        // user.role == 'admin'
        // =====================================================================

        if (user.isAdmin) ...[
          const Divider(),

          _AdminMenuRow(
            onTap: () {
              Navigator.of(context).pushNamed(
                AppRoutes.admin,
              );
            },
          ),
        ],

        const Divider(),

        // ---------------------------------------------------------------------
        // SHIPPING ADDRESS
        // ---------------------------------------------------------------------

        _MenuRow(
          icon:
              Icons.location_on_outlined,
          title:
              'Shipping Address',
          subtitle:
              _savedShippingAddress != null
                  ? 'Saved delivery address'
                  : 'Delivery information',
          onTap: () {
            if (_savedShippingAddress !=
                null) {
              _showAddressDialog();
            } else {
              _message(
                'Your shipping address will '
                'be saved during checkout.',
              );
            }
          },
        ),

        const Divider(),

        // ---------------------------------------------------------------------
        // SHOP
        // ---------------------------------------------------------------------

        _MenuRow(
          icon:
              Icons.storefront_outlined,
          title:
              'Continue Shopping',
          subtitle:
              'Explore the नाMI collection',
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.shop,
            );
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // SETTINGS
  // ===========================================================================

  Widget _settings() {
    final theme =
        context.watch<ThemeProvider>();

    return _SectionCard(
      title: 'Preferences',
      children: [
        SwitchListTile(
          contentPadding:
              EdgeInsets.zero,
          secondary: Icon(
            theme.isDarkMode
                ? Icons.dark_mode_outlined
                : Icons.light_mode_outlined,
          ),
          title: const Text(
            'Dark Mode',
          ),
          subtitle: Text(
            theme.isDarkMode
                ? 'Dark theme is enabled'
                : 'Light theme is enabled',
          ),
          value:
              theme.isDarkMode,
          onChanged: (_) {
            theme.toggleTheme();
          },
        ),

        const Divider(),

        ListTile(
          contentPadding:
              EdgeInsets.zero,
          leading: const Icon(
            Icons.settings_suggest_outlined,
          ),
          title: const Text(
            'Use System Theme',
          ),
          subtitle: const Text(
            'Match your device appearance',
          ),
          trailing:
              theme.isSystemMode
                  ? const Icon(
                      Icons.check_circle,
                      color:
                          AppColors.success,
                    )
                  : const Icon(
                      Icons.chevron_right,
                    ),
          onTap: () {
            theme.useSystemTheme();
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // SHIPPING ADDRESS DIALOG
  // ===========================================================================

  Future<void> _showAddressDialog() async {
    final auth =
        context.read<AuthProvider>();

    final address =
        _savedShippingAddress ??
            auth.currentUser?.address;

    if (address == null) {
      _message(
        'No shipping address saved.',
      );

      return;
    }

    await showDialog<void>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AlertDialog(
          icon: const Icon(
            Icons.location_on_outlined,
            size: 34,
          ),
          title: const Text(
            'Shipping Address',
          ),
          content: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 430,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                if (address.fullName
                    .trim()
                    .isNotEmpty) ...[
                  Text(
                    address.fullName,
                    style:
                        AppTextStyles.title(),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                ],

                Text(
                  address.formattedAddress,
                  style:
                      AppTextStyles.bodyMedium(),
                ),

                if (address.phone
                    .trim()
                    .isNotEmpty) ...[
                  const SizedBox(
                    height: 12,
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 18,
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      Expanded(
                        child: Text(
                          address.phone,
                        ),
                      ),
                    ],
                  ),
                ],

                if (address.email
                    .trim()
                    .isNotEmpty) ...[
                  const SizedBox(
                    height: 8,
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.mail_outline,
                        size: 18,
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      Expanded(
                        child: Text(
                          address.email,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'Close',
              ),
            ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // LOGOUT
  // ===========================================================================

  Future<void> _logout() async {
    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AlertDialog(
          icon: const Icon(
            Icons.logout,
          ),
          title: const Text(
            'Logout?',
          ),
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Are you sure you want to logout from your '),
              Image.asset(
                'assets/images/nami_logo.png',
                height: 14,
                fit: BoxFit.contain,
              ),
              const Text(' account?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),

            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  true,
                );
              },
              child: const Text(
                'Logout',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted) {
      return;
    }

    await context
        .read<AuthProvider>()
        .logout();

    if (!mounted) {
      return;
    }

    _message(
      'Logged out successfully.',
    );

    Navigator.of(context)
        .pushNamedAndRemoveUntil(
      AppRoutes.home,
      (route) => false,
    );
  }

  // ===========================================================================
  // MOBILE NAVIGATION
  // ===========================================================================

  void _handleMobileNav(
    int index,
  ) {
    switch (index) {
      case 0:
        Navigator.of(context).pushNamed(
          AppRoutes.home,
        );
        break;

      case 1:
        Navigator.of(context).pushNamed(
          AppRoutes.shop,
        );
        break;

      case 2:
        Navigator.of(context).pushNamed(
          AppRoutes.wishlist,
        );
        break;

      case 3:
        Navigator.of(context).pushNamed(
          AppRoutes.cart,
        );
        break;

      case 4:
        // Already on Profile.
        break;
    }
  }

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  String _humanizeRole(
    String role,
  ) {
    if (role.trim().isEmpty) {
      return 'User';
    }

    return '${role[0].toUpperCase()}'
        '${role.substring(1)}';
  }

  void _message(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
          ),
        ),
      );
  }

  BoxDecoration _cardDecoration() {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return BoxDecoration(
      color: darkMode
          ? AppColors.darkSurface
          : AppColors.white,
      borderRadius:
          BorderRadius.circular(
        14,
      ),
      border: Border.all(
        color: darkMode
            ? AppColors.darkDivider
            : AppColors.gray200,
      ),
    );
  }

  Color _primaryColor() {
    return Theme.of(context).brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }
}

// =============================================================================
// SECTION CARD
// =============================================================================

class _SectionCard extends StatelessWidget {
  final String title;

  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        22,
      ),
      decoration: BoxDecoration(
        color: darkMode
            ? AppColors.darkSurface
            : AppColors.white,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
        border: Border.all(
          color: darkMode
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style:
                AppTextStyles.headingSmall(),
          ),

          const SizedBox(
            height: 20,
          ),

          ...children,
        ],
      ),
    );
  }
}

// =============================================================================
// INFORMATION ROW
// =============================================================================

class _InfoRow extends StatelessWidget {
  final String label;

  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 16,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style:
                  AppTextStyles.bodySmall(),
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Text(
              value,
              style:
                  AppTextStyles.bodyMedium(),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// NORMAL MENU ROW
// =============================================================================

class _MenuRow extends StatelessWidget {
  final IconData icon;

  final String title;

  final String subtitle;

  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          EdgeInsets.zero,
      leading: Icon(
        icon,
      ),
      title: Text(
        title,
      ),
      subtitle: Text(
        subtitle,
      ),
      trailing: const Icon(
        Icons.chevron_right,
      ),
      onTap: onTap,
    );
  }
}

// =============================================================================
// ADMIN MENU ROW
// =============================================================================

class _AdminMenuRow extends StatelessWidget {
  final VoidCallback onTap;

  const _AdminMenuRow({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.darkSurfaceSecondary
            : AppColors.gray50,
        borderRadius:
            BorderRadius.circular(
          10,
        ),
        border: Border.all(
          color: dark
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.black,
            borderRadius:
                BorderRadius.circular(
              9,
            ),
          ),
          child: const Icon(
            Icons.admin_panel_settings_outlined,
            color: AppColors.white,
          ),
        ),
        title: Text(
          'Admin Dashboard',
          style:
              AppTextStyles.title(),
        ),
        subtitle: const Text(
          'Manage products, orders, users and inventory',
        ),
        trailing: const Icon(
          Icons.arrow_forward,
        ),
        onTap: onTap,
      ),
    );
  }
}