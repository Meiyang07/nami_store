import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import 'widgets/admin_dashboard.dart';
import 'widgets/admin_orders_section.dart';
import 'widgets/admin_products_section.dart';
import 'widgets/admin_users_section.dart';

enum AdminSection {
  dashboard,
  products,
  orders,
  users,
}

class AdminScreen
    extends StatefulWidget {
  const AdminScreen({
    super.key,
  });

  @override
  State<AdminScreen>
      createState() =>
          _AdminScreenState();
}

class _AdminScreenState
    extends State<AdminScreen> {
  AdminSection _section =
      AdminSection.dashboard;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback(
      (_) {
        _loadAdmin();
      },
    );
  }

  void _loadAdmin() {
    final auth =
        context.read<AuthProvider>();

    if (auth.currentUser
            ?.isAdmin ==
        true) {
      context
          .read<AdminProvider>()
          .loadAdminData();

      context
          .read<OrderProvider>()
          .loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth =
        context.watch<AuthProvider>();

    if (!auth.sessionChecked) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    if (!auth.isAuthenticated ||
        auth.currentUser == null) {
      WidgetsBinding.instance
          .addPostFrameCallback(
        (_) {
          if (!mounted) {
            return;
          }

          Navigator.of(context)
              .pushReplacementNamed(
            AppRoutes.login,
          );
        },
      );

      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    if (!auth.currentUser!
        .isAdmin) {
      return _AccessDenied(
        onHome: () {
          Navigator.of(context)
              .pushNamedAndRemoveUntil(
            AppRoutes.home,
            (route) =>
                false,
          );
        },
      );
    }

    final admin =
        context.watch<
            AdminProvider>();

    final orders =
        context.watch<
            OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppConstants.brandName} ADMIN',
        ),
        actions: [
          IconButton(
            tooltip:
                'Storefront',
            onPressed: () {
              Navigator.of(context)
                  .pushNamed(
                AppRoutes.home,
              );
            },
            icon: const Icon(
              Icons.storefront_outlined,
            ),
          ),

          IconButton(
            tooltip:
                'Refresh',
            onPressed:
                admin.isLoading
                    ? null
                    : () {
                        admin
                            .loadAdminData();

                        orders
                            .loadOrders();
                      },
            icon: const Icon(
              Icons.refresh,
            ),
          ),

          const SizedBox(
            width: 8,
          ),
        ],
      ),

      drawer:
          MediaQuery.sizeOf(
                    context,
                  ).width <
                  950
              ? Drawer(
                  child: SafeArea(
                    child:
                        _navigation(
                      closeDrawer:
                          true,
                    ),
                  ),
                )
              : null,

      body: Row(
        children: [
          if (MediaQuery.sizeOf(
                    context,
                  ).width >=
              950)
            SizedBox(
              width: 240,
              child:
                  _navigation(),
            ),

          Expanded(
            child:
                _content(
              admin,
              orders,
              auth.currentUser!.id,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navigation({
    bool closeDrawer = false,
  }) {
    return Container(
      color:
          Theme.of(context)
                      .brightness ==
                  Brightness.dark
              ? AppColors.darkSurface
              : AppColors.white,
      child: Column(
        children: [
          const SizedBox(
            height: 16,
          ),

          _NavTile(
            icon:
                Icons.dashboard_outlined,
            label:
                'Dashboard',
            selected:
                _section ==
                    AdminSection
                        .dashboard,
            onTap: () {
              _select(
                AdminSection.dashboard,
                closeDrawer,
              );
            },
          ),

          _NavTile(
            icon:
                Icons.inventory_2_outlined,
            label:
                'Products',
            selected:
                _section ==
                    AdminSection
                        .products,
            onTap: () {
              _select(
                AdminSection.products,
                closeDrawer,
              );
            },
          ),

          _NavTile(
            icon:
                Icons.receipt_long_outlined,
            label:
                'Orders',
            selected:
                _section ==
                    AdminSection.orders,
            onTap: () {
              _select(
                AdminSection.orders,
                closeDrawer,
              );
            },
          ),

          _NavTile(
            icon:
                Icons.people_outline,
            label:
                'Users',
            selected:
                _section ==
                    AdminSection.users,
            onTap: () {
              _select(
                AdminSection.users,
                closeDrawer,
              );
            },
          ),

          const Spacer(),

          ListTile(
            leading:
                const Icon(
              Icons.home_outlined,
            ),
            title:
                const Text(
              'Back to Store',
            ),
            onTap: () {
              Navigator.of(context)
                  .pushNamed(
                AppRoutes.home,
              );
            },
          ),

          const SizedBox(
            height: 16,
          ),
        ],
      ),
    );
  }

  Widget _content(
    AdminProvider admin,
    OrderProvider orders,
    int currentUserId,
  ) {
    if (admin.isLoading &&
        !admin.isLoaded) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    if (admin.errorMessage !=
            null &&
        !admin.isLoaded) {
      return Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 500,
          ),
          child: Padding(
            padding:
                const EdgeInsets.all(
              30,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                ),

                const SizedBox(
                  height: 16,
                ),

                Text(
                  admin.errorMessage!,
                  textAlign:
                      TextAlign.center,
                ),

                const SizedBox(
                  height: 18,
                ),

                FilledButton(
                  onPressed:
                      admin
                          .loadAdminData,
                  child:
                      const Text(
                    'Retry',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    switch (_section) {
      case AdminSection.dashboard:
        return AdminDashboard(
          admin: admin,
          orders:
              orders.orders,
        );

      case AdminSection.products:
        return AdminProductsSection(
          provider: admin,
        );

      case AdminSection.orders:
        return AdminOrdersSection(
          provider:
              orders,
        );

      case AdminSection.users:
        return AdminUsersSection(
          provider: admin,
          currentUserId:
              currentUserId,
        );
    }
  }

  void _select(
    AdminSection section,
    bool closeDrawer,
  ) {
    setState(() {
      _section =
          section;
    });

    if (closeDrawer) {
      Navigator.of(context)
          .pop();
    }
  }
}

class _NavTile
    extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      child: ListTile(
        selected:
            selected,
        leading:
            Icon(icon),
        title:
            Text(label),
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            10,
          ),
        ),
        onTap:
            onTap,
      ),
    );
  }
}

class _AccessDenied
    extends StatelessWidget {
  final VoidCallback onHome;

  const _AccessDenied({
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 520,
          ),
          child: Padding(
            padding:
                const EdgeInsets.all(
              30,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                const Icon(
                  Icons
                      .admin_panel_settings_outlined,
                  size: 70,
                ),

                const SizedBox(
                  height: 20,
                ),

                Text(
                  'Admin Access Required',
                  textAlign:
                      TextAlign.center,
                  style:
                      AppTextStyles
                          .headingLarge(),
                ),

                const SizedBox(
                  height: 12,
                ),

                Text(
                  'Your account does not '
                  'have permission to open '
                  'the NAMI admin dashboard.',
                  textAlign:
                      TextAlign.center,
                  style:
                      AppTextStyles
                          .bodyMedium(),
                ),

                const SizedBox(
                  height: 24,
                ),

                FilledButton(
                  onPressed:
                      onHome,
                  child:
                      const Text(
                    'BACK TO STORE',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}