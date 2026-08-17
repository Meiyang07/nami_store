import 'package:flutter/material.dart';

import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../config/routes.dart';
import '../../../models/order.dart';
import '../../../providers/order_provider.dart';

class AdminOrdersSection
    extends StatefulWidget {
  final OrderProvider provider;

  const AdminOrdersSection({
    super.key,
    required this.provider,
  });

  @override
  State<AdminOrdersSection>
      createState() =>
          _AdminOrdersSectionState();
}

class _AdminOrdersSectionState
    extends State<AdminOrdersSection> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final orders =
        widget.provider.orders.where(
      (order) {
        return _filter == null ||
            order.status ==
                _filter;
      },
    ).toList();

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
            'Orders',
            style:
                AppTextStyles
                    .displayMedium(),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            '${widget.provider.orderCount} orders',
          ),

          const SizedBox(
            height: 24,
          ),

          DropdownButtonFormField<
              OrderStatus?>(
            initialValue:
                _filter,
            decoration:
                const InputDecoration(
              labelText:
                  'Filter Status',
            ),
            items: [
              const DropdownMenuItem<
                  OrderStatus?>(
                value: null,
                child:
                    Text(
                  'All Orders',
                ),
              ),
              ...OrderStatus.values.map(
                (status) {
                  return DropdownMenuItem<
                      OrderStatus?>(
                    value:
                        status,
                    child: Text(
                      status.label,
                    ),
                  );
                },
              ),
            ],
            onChanged: (value) {
              setState(() {
                _filter =
                    value;
              });
            },
          ),

          const SizedBox(
            height: 24,
          ),

          if (orders.isEmpty)
            const Text(
              'No matching orders.',
            )
          else
            ...orders.map(
              (order) {
                return Padding(
                  padding:
                      const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),
                    decoration:
                        BoxDecoration(
                      border:
                          Border.all(
                        color:
                            const Color(
                          0xFFE3E3E3,
                        ),
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                order.id,
                                style:
                                    AppTextStyles
                                        .title(),
                              ),

                              const SizedBox(
                                height: 5,
                              ),

                              Text(
                                '${order.itemCount} items • '
                                '${AppConstants.formatNpr(order.total)}',
                              ),
                            ],
                          ),
                        ),

                        SizedBox(
                          width: 190,
                          child:
                              DropdownButtonFormField<
                                  OrderStatus>(
                            initialValue:
                                order.status,
                            decoration:
                                const InputDecoration(
                              labelText:
                                  'Status',
                            ),
                            items:
                                OrderStatus
                                    .values
                                    .map(
                              (status) {
                                return DropdownMenuItem(
                                  value:
                                      status,
                                  child:
                                      Text(
                                    status
                                        .label,
                                  ),
                                );
                              },
                            ).toList(),
                            onChanged: (status) {
                              if (status !=
                                  null) {
                                _updateStatus(
                                  order,
                                  status,
                                );
                              }
                            },
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        IconButton(
                          tooltip:
                              'View order',
                          onPressed: () {
                            Navigator.of(
                              context,
                            ).pushNamed(
                              AppRoutes
                                  .orderDetails(
                                order.id,
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons
                                .visibility_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(
    Order order,
    OrderStatus status,
  ) async {
    final success =
        await widget.provider
            .updateOrderStatus(
      order.id,
      status,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Order status updated.'
                : 'Could not update order.',
          ),
        ),
      );
  }
}