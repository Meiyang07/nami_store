import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/order.dart';
import '../../../providers/admin_provider.dart';

class AdminDashboard
    extends StatelessWidget {
  final AdminProvider admin;

  final List<Order> orders;

  const AdminDashboard({
    super.key,
    required this.admin,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    final activeOrders =
        orders.where(
      (order) =>
          order.isActive,
    );

    final orderValue =
        orders
            .where(
              (order) =>
                  !order.isCancelled,
            )
            .fold<double>(
      0,
      (
        total,
        order,
      ) {
        return total +
            order.total;
      },
    );

    return SingleChildScrollView(
      padding:
          const EdgeInsets.all(
        28,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style:
                AppTextStyles
                    .displayMedium(),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            'Overview of NAMI Store.',
            style:
                AppTextStyles
                    .bodyMedium(),
          ),

          const SizedBox(
            height: 28,
          ),

          LayoutBuilder(
            builder: (
              context,
              constraints,
            ) {
              final columns =
                  constraints.maxWidth >=
                          1000
                      ? 4
                      : constraints
                                  .maxWidth >=
                              600
                          ? 2
                          : 1;

              return GridView.count(
                crossAxisCount:
                    columns,
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                crossAxisSpacing:
                    14,
                mainAxisSpacing:
                    14,
                childAspectRatio:
                    1.9,
                children: [
                  _StatCard(
                    icon: Icons
                        .inventory_2_outlined,
                    title:
                        'Products',
                    value: admin
                        .productCount
                        .toString(),
                  ),

                  _StatCard(
                    icon:
                        Icons.people_outline,
                    title:
                        'Users',
                    value: admin
                        .userCount
                        .toString(),
                  ),

                  _StatCard(
                    icon:
                        Icons.receipt_long_outlined,
                    title:
                        'Orders',
                    value: orders
                        .length
                        .toString(),
                  ),

                  _StatCard(
                    icon:
                        Icons.payments_outlined,
                    title:
                        'Order Value',
                    value:
                        AppConstants
                            .formatNpr(
                      orderValue,
                    ),
                  ),

                  _StatCard(
                    icon:
                        Icons.local_shipping_outlined,
                    title:
                        'Active Orders',
                    value: activeOrders
                        .length
                        .toString(),
                  ),

                  _StatCard(
                    icon:
                        Icons.warning_amber_outlined,
                    title:
                        'Low Stock',
                    value: admin
                        .lowStockProducts
                        .length
                        .toString(),
                  ),

                  _StatCard(
                    icon:
                        Icons.admin_panel_settings_outlined,
                    title:
                        'Admins',
                    value: admin
                        .adminCount
                        .toString(),
                  ),
                ],
              );
            },
          ),

          const SizedBox(
            height: 30,
          ),

          Text(
            'Inventory Warnings',
            style:
                AppTextStyles
                    .headingMedium(),
          ),

          const SizedBox(
            height: 16,
          ),

          if (admin.lowStockProducts
              .isEmpty)
            const _InfoBox(
              text:
                  'No low-stock products.',
            )
          else
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color:
                      AppColors.gray200,
                ),
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),
              child: Column(
                children: admin
                    .lowStockProducts
                    .take(8)
                    .map(
                  (product) {
                    return ListTile(
                      leading:
                          const Icon(
                        Icons
                            .warning_amber,
                        color:
                            AppColors.warning,
                      ),
                      title: Text(
                        product.title,
                      ),
                      subtitle: Text(
                        product.category,
                      ),
                      trailing: Text(
                        '${product.stock} left',
                        style:
                            AppTextStyles
                                .bodyMedium()
                                .copyWith(
                          fontWeight:
                              FontWeight
                                  .w700,
                        ),
                      ),
                    );
                  },
                ).toList(),
              ),
            ),

          const SizedBox(
            height: 30,
          ),

          Text(
            'Recent Orders',
            style:
                AppTextStyles
                    .headingMedium(),
          ),

          const SizedBox(
            height: 16,
          ),

          if (orders.isEmpty)
            const _InfoBox(
              text:
                  'No orders have been placed yet.',
            )
          else
            Container(
              decoration:
                  BoxDecoration(
                border:
                    Border.all(
                  color:
                      AppColors
                          .gray200,
                ),
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),
              child: Column(
                children: orders
                    .take(5)
                    .map(
                  (order) {
                    return ListTile(
                      title: Text(
                        order.id,
                      ),
                      subtitle: Text(
                        '${order.itemCount} items • '
                        '${order.status.label}',
                      ),
                      trailing: Text(
                        AppConstants
                            .formatNpr(
                          order.total,
                        ),
                      ),
                    );
                  },
                ).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context)
                .brightness ==
            Brightness.dark;

    return Container(
      padding:
          const EdgeInsets.all(
        18,
      ),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.darkSurface
            : AppColors.white,
        borderRadius:
            BorderRadius.circular(
          12,
        ),
        border: Border.all(
          color: dark
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 28,
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      AppTextStyles
                          .headingSmall(),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  title,
                  style:
                      AppTextStyles
                          .bodySmall(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox
    extends StatelessWidget {
  final String text;

  const _InfoBox({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(
        20,
      ),
      decoration: BoxDecoration(
        color:
            AppColors.gray50,
        borderRadius:
            BorderRadius.circular(
          10,
        ),
      ),
      child: Text(
        text,
        style:
            AppTextStyles.bodyMedium(
          color:
              AppColors.gray700,
        ),
      ),
    );
  }
}