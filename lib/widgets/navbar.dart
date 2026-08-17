import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../config/routes.dart';

class NamiNavbar
    extends StatelessWidget {
  final int cartCount;

  final int wishlistCount;

  final bool isAuthenticated;

  final String? currentRoute;

  final VoidCallback? onSearchPressed;

  final ValueChanged<String>?
      onRouteSelected;

  const NamiNavbar({
    super.key,
    this.cartCount = 0,
    this.wishlistCount = 0,
    this.isAuthenticated = false,
    this.currentRoute,
    this.onSearchPressed,
    this.onRouteSelected,
  });

  static const List<_NavItem>
      _navigationItems = [
    _NavItem(
      label: 'Home',
      route: AppRoutes.home,
    ),
    _NavItem(
      label: 'Shop',
      route: AppRoutes.shop,
    ),
    _NavItem(
      label: 'Men',
      route: AppRoutes.men,
    ),
    _NavItem(
      label: 'Women',
      route: AppRoutes.women,
    ),
    _NavItem(
      label: 'Unisex',
      route: AppRoutes.unisex,
    ),
    _NavItem(
      label: 'Categories',
      route:
          AppRoutes.categories,
    ),
    _NavItem(
      label: 'New Arrivals',
      route:
          AppRoutes.newArrivals,
    ),
    _NavItem(
      label: 'About',
      route: AppRoutes.about,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Material(
      color: darkMode
          ? AppColors.darkSurface
          : AppColors.white,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: darkMode
                  ? AppColors.darkDivider
                  : AppColors.gray200,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: AppConstants
                    .maxContentWidth,
              ),
              child: LayoutBuilder(
                builder: (
                  context,
                  constraints,
                ) {
                  final compact =
                      constraints.maxWidth <=
                          AppConstants
                              .desktopBreakpoint;

                  return Padding(
                    padding:
                        EdgeInsets.symmetric(
                      horizontal: compact
                          ? 16
                          : AppConstants
                              .desktopContentPadding,
                    ),
                    child: SizedBox(
                      height: compact
                          ? 68
                          : 78,
                      child: compact
                          ? _buildCompact(
                              context,
                            )
                          : _buildDesktop(
                              context,
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktop(
    BuildContext context,
  ) {
    return Row(
      children: [
        _buildLogo(context),

        const SizedBox(width: 32),

        Expanded(
          child:
              SingleChildScrollView(
            scrollDirection:
                Axis.horizontal,
            child: Row(
              children:
                  _navigationItems.map(
                (item) {
                  return _NavButton(
                    item: item,
                    active:
                        _isActive(
                      context,
                      item.route,
                    ),
                    onPressed: () {
                      _navigate(
                        context,
                        item.route,
                      );
                    },
                  );
                },
              ).toList(),
            ),
          ),
        ),

        const SizedBox(width: 16),

        _ActionButton(
          icon: Icons.search,
          tooltip: 'Search',
          onPressed: () {
            if (onSearchPressed !=
                null) {
              onSearchPressed!();

              return;
            }

            _navigate(
              context,
              AppRoutes.search,
            );
          },
        ),

        _ActionButton(
          icon:
              Icons.favorite_border,
          tooltip: 'Wishlist',
          badge: wishlistCount,
          onPressed: () {
            _navigate(
              context,
              AppRoutes.wishlist,
            );
          },
        ),

        _ActionButton(
          icon: Icons
              .shopping_bag_outlined,
          tooltip: 'Cart',
          badge: cartCount,
          onPressed: () {
            _navigate(
              context,
              AppRoutes.cart,
            );
          },
        ),

        const SizedBox(width: 8),

        if (isAuthenticated)
          _ActionButton(
            icon:
                Icons.person_outline,
            tooltip: 'Profile',
            onPressed: () {
              _navigate(
                context,
                AppRoutes.profile,
              );
            },
          )
        else ...[
          TextButton(
            onPressed: () {
              _navigate(
                context,
                AppRoutes.login,
              );
            },
            child:
                const Text(
              'Login',
            ),
          ),

          const SizedBox(width: 4),

          OutlinedButton(
            onPressed: () {
              _navigate(
                context,
                AppRoutes.register,
              );
            },
            style:
                OutlinedButton.styleFrom(
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            child:
                const Text(
              'Register',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCompact(
    BuildContext context,
  ) {
    return Row(
      children: [
        _buildLogo(context),

        const Spacer(),

        _ActionButton(
          icon: Icons.search,
          tooltip: 'Search',
          onPressed: () {
            if (onSearchPressed !=
                null) {
              onSearchPressed!();

              return;
            }

            _navigate(
              context,
              AppRoutes.search,
            );
          },
        ),

        _ActionButton(
          icon:
              Icons.favorite_border,
          tooltip: 'Wishlist',
          badge: wishlistCount,
          onPressed: () {
            _navigate(
              context,
              AppRoutes.wishlist,
            );
          },
        ),

        _ActionButton(
          icon: Icons
              .shopping_bag_outlined,
          tooltip: 'Cart',
          badge: cartCount,
          onPressed: () {
            _navigate(
              context,
              AppRoutes.cart,
            );
          },
        ),

        PopupMenuButton<String>(
          tooltip: 'Menu',
          icon:
              const Icon(
            Icons.menu,
          ),
          onSelected: (
            route,
          ) {
            _navigate(
              context,
              route,
            );
          },
          itemBuilder: (
            context,
          ) {
            return [
              ..._navigationItems.map(
                (item) {
                  return PopupMenuItem(
                    value:
                        item.route,
                    child: Text(
                      item.label,
                    ),
                  );
                },
              ),

              const PopupMenuDivider(),

              PopupMenuItem(
                value: isAuthenticated
                    ? AppRoutes.profile
                    : AppRoutes.login,
                child: Text(
                  isAuthenticated
                      ? 'Profile'
                      : 'Login',
                ),
              ),

              if (!isAuthenticated)
                const PopupMenuItem(
                  value:
                      AppRoutes
                          .register,
                  child:
                      Text(
                    'Register',
                  ),
                ),
            ];
          },
        ),
      ],
    );
  }

  Widget _buildLogo(
    BuildContext context,
  ) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Semantics(
      button: true,
      label: 'नाMI Store home',
      child: InkWell(
        mouseCursor:
            SystemMouseCursors.click,
        onTap: () {
          _navigate(
            context,
            AppRoutes.home,
          );
        },
        child: Padding(
          padding:
              const EdgeInsets
                  .symmetric(
            vertical: 8,
          ),
          child: Image.asset(
            'assets/images/nami_logo.png',
            height: 60,
            fit: BoxFit.contain,
            color: darkMode
                ? AppColors.white
                : null,
            colorBlendMode: darkMode
                ? BlendMode.srcIn
                : null,
          ),
        ),
      ),
    );
  }

  bool _isActive(
    BuildContext context,
    String route,
  ) {
    final activeRoute =
        currentRoute ??
            ModalRoute.of(context)
                ?.settings
                .name;

    return activeRoute == route;
  }

  void _navigate(
    BuildContext context,
    String route,
  ) {
    if (onRouteSelected != null) {
      onRouteSelected!(route);

      return;
    }

    if (ModalRoute.of(context)
            ?.settings
            .name ==
        route) {
      return;
    }

    Navigator.of(context)
        .pushNamed(route);
  }
}

class _NavItem {
  final String label;
  final String route;

  const _NavItem({
    required this.label,
    required this.route,
  });
}

class _NavButton
    extends StatelessWidget {
  final _NavItem item;

  final bool active;

  final VoidCallback onPressed;

  const _NavButton({
    required this.item,
    required this.active,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 2,
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: darkMode
              ? AppColors.white
              : AppColors.black,
          padding:
              const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 18,
          ),
        ),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Text(
              item.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),

            const SizedBox(
              height: 5,
            ),

            AnimatedContainer(
              duration:
                  const Duration(
                milliseconds: 180,
              ),
              height: 1.5,
              width:
                  active ? 20 : 0,
              color: darkMode
                  ? AppColors.white
                  : AppColors.black,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton
    extends StatelessWidget {
  final IconData icon;

  final String tooltip;

  final int badge;

  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: tooltip,
            onPressed: onPressed,
            icon: Icon(icon),
          ),

          if (badge > 0)
            Positioned(
              right: 1,
              top: 1,
              child: Container(
                constraints:
                    const BoxConstraints(
                  minWidth: 17,
                  minHeight: 17,
                ),
                padding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 4,
                ),
                decoration:
                    const BoxDecoration(
                  color:
                      AppColors.black,
                  shape:
                      BoxShape.circle,
                ),
                alignment:
                    Alignment.center,
                child: Text(
                  badge > 99
                      ? '99+'
                      : badge.toString(),
                  style:
                      const TextStyle(
                    color:
                        AppColors.white,
                    fontSize: 9,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}