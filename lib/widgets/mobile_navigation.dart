import 'package:flutter/material.dart';

import '../config/app_colors.dart';

class NamiMobileNavigation
    extends StatelessWidget {
  final int currentIndex;

  final ValueChanged<int> onTap;

  final int cartCount;

  final int wishlistCount;

  const NamiMobileNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartCount = 0,
    this.wishlistCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      height: 68,
      destinations: [
        const NavigationDestination(
          icon: Icon(
            Icons.home_outlined,
          ),
          selectedIcon: Icon(
            Icons.home,
          ),
          label: 'Home',
        ),

        const NavigationDestination(
          icon: Icon(
            Icons
                .grid_view_outlined,
          ),
          selectedIcon: Icon(
            Icons.grid_view,
          ),
          label: 'Shop',
        ),

        NavigationDestination(
          icon: _BadgeIcon(
            icon:
                Icons.favorite_border,
            count: wishlistCount,
          ),
          selectedIcon: _BadgeIcon(
            icon: Icons.favorite,
            count: wishlistCount,
          ),
          label: 'Wishlist',
        ),

        NavigationDestination(
          icon: _BadgeIcon(
            icon: Icons
                .shopping_bag_outlined,
            count: cartCount,
          ),
          selectedIcon: _BadgeIcon(
            icon:
                Icons.shopping_bag,
            count: cartCount,
          ),
          label: 'Cart',
        ),

        const NavigationDestination(
          icon: Icon(
            Icons.person_outline,
          ),
          selectedIcon: Icon(
            Icons.person,
          ),
          label: 'Profile',
        ),
      ],
    );
  }
}

class _BadgeIcon
    extends StatelessWidget {
  final IconData icon;

  final int count;

  const _BadgeIcon({
    required this.icon,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),

        if (count > 0)
          Positioned(
            right: -8,
            top: -6,
            child: Container(
              constraints:
                  const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              alignment:
                  Alignment.center,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 3,
              ),
              decoration:
                  const BoxDecoration(
                color:
                    AppColors.black,
                shape:
                    BoxShape.circle,
              ),
              child: Text(
                count > 99
                    ? '99+'
                    : count.toString(),
                style:
                    const TextStyle(
                  color:
                      AppColors.white,
                  fontSize: 8,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}