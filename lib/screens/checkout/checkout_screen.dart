import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../models/address.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_layout.dart';
import 'widgets/checkout_step_indicator.dart';
import 'widgets/checkout_totals.dart';
import 'widgets/order_confirmation.dart';
import 'widgets/payment_method_selector.dart';
import 'widgets/shipping_form.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
  });

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState
    extends State<CheckoutScreen> {
  final GlobalKey<FormState>
      _shippingFormKey =
      GlobalKey<FormState>();

  int _currentStep = 0;

  bool _initializing = true;

  bool _placingOrder = false;

  Address _shippingAddress =
      const Address();

  CheckoutPaymentMethod _paymentMethod =
      CheckoutPaymentMethod.cashOnDelivery;

  Order? _confirmedOrder;

  // ===========================================================================
  // INITIALIZATION
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        _loadDefaults();
      },
    );
  }

  Future<void> _loadDefaults() async {
    try {
      final storage =
          context.read<StorageService>();

      final auth =
          context.read<AuthProvider>();

      final saved =
          await storage
              .loadShippingAddress();

      final user =
          auth.currentUser;

      Address initial;

      // Prefer previously used checkout address.
      if (saved != null) {
        initial = saved;
      }

      // Otherwise use address from authenticated user.
      else if (user?.address != null) {
        initial =
            user!.address!;
      }

      // Otherwise pre-fill known account fields.
      else {
        initial = Address(
          fullName:
              user?.fullName ?? '',
          phone:
              user?.phone ?? '',
          email:
              user?.email ?? '',
          country: 'Nepal',
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _shippingAddress =
            initial;

        _initializing =
            false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _initializing =
            false;
      });
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final cart =
        context.watch<CartProvider>();

    if (_initializing) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    // After successful checkout the cart has been
    // cleared, but confirmation still needs to remain.
    if (_confirmedOrder == null &&
        cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title:
              const Text(
            'Checkout',
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 600,
            ),
            child: NamiEmptyState(
              icon:
                  Icons.shopping_bag_outlined,
              title:
                  'Your cart is empty',
              message:
                  'Add products before '
                  'starting checkout.',
              actionLabel:
                  'Go to Shop',
              onAction: () {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(
                  AppRoutes.shop,
                  (route) =>
                      route.isFirst,
                );
              },
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading:
            _currentStep != 4,
        title: Text(
          _currentStep == 4
              ? 'Order Confirmation'
              : 'Secure Checkout',
        ),
        leading: _currentStep > 0 &&
                _currentStep < 4
            ? IconButton(
                tooltip:
                    'Previous step',
                onPressed:
                    _previousStep,
                icon: const Icon(
                  Icons.arrow_back,
                ),
              )
            : null,
      ),
      body: SingleChildScrollView(
        child: ResponsiveContent(
          maxWidth: 1100,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(
              vertical: 30,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                CheckoutStepIndicator(
                  currentStep:
                      _currentStep,
                ),

                const SizedBox(
                  height: 42,
                ),

                AnimatedSwitcher(
                  duration:
                      const Duration(
                    milliseconds: 220,
                  ),
                  child:
                      _buildStep(
                    cart,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // STEP ROUTER
  // ===========================================================================

  Widget _buildStep(
    CartProvider cart,
  ) {
    switch (_currentStep) {
      case 0:
        return _cartReview(
          cart,
        );

      case 1:
        return _shippingStep();

      case 2:
        return _paymentStep();

      case 3:
        return _reviewStep(
          cart,
        );

      case 4:
        final order =
            _confirmedOrder;

        if (order == null) {
          return const SizedBox();
        }

        return OrderConfirmation(
          order: order,

          // ---------------------------------------------------------------
          // CONTINUE SHOPPING
          // ---------------------------------------------------------------
          onContinueShopping: () {
            Navigator.of(context)
                .pushNamedAndRemoveUntil(
              AppRoutes.shop,
              (route) =>
                  route.isFirst,
            );
          },

          // ---------------------------------------------------------------
          // CHECKOUT CONFIRMATION -> ORDERS
          // ---------------------------------------------------------------
          onViewOrders: () {
            Navigator.of(context)
                .pushNamedAndRemoveUntil(
              AppRoutes.orders,
              (route) =>
                  route.isFirst,
            );
          },
        );

      default:
        return const SizedBox();
    }
  }

  // ===========================================================================
  // STEP 1 - CART REVIEW
  // ===========================================================================

  Widget _cartReview(
    CartProvider cart,
  ) {
    return Column(
      key:
          const ValueKey(
        'cart',
      ),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Review Your Cart',
          style: AppTextStyles
              .headingLarge(),
        ),

        const SizedBox(
          height: 8,
        ),

        Text(
          'Confirm your products before '
          'entering delivery information.',
          style: AppTextStyles
              .bodyMedium(),
        ),

        const SizedBox(
          height: 28,
        ),

        // ---------------------------------------------------------------------
        // CART PRODUCTS
        // ---------------------------------------------------------------------
        ...cart.items.map(
          (item) {
            return Padding(
              padding:
                  const EdgeInsets.only(
                bottom: 12,
              ),
              child: Container(
                padding:
                    const EdgeInsets.all(
                  14,
                ),
                decoration:
                    BoxDecoration(
                  border:
                      Border.all(
                    color:
                        AppColors.gray200,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child: Row(
                  children: [
                    // Product Image
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(
                        8,
                      ),
                      child: SizedBox(
                        width: 74,
                        height: 82,
                        child:
                            CachedNetworkImage(
                          imageUrl:
                              item.product.thumbnail,
                          fit:
                              BoxFit.cover,
                          placeholder: (
                            context,
                            url,
                          ) {
                            return Container(
                              color:
                                  AppColors.gray100,
                            );
                          },
                          errorWidget: (
                            context,
                            url,
                            error,
                          ) {
                            return Container(
                              color:
                                  AppColors.gray100,
                              alignment:
                                  Alignment.center,
                              child:
                                  const Icon(
                                Icons.image_outlined,
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 14,
                    ),

                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.title,
                            maxLines: 2,
                            overflow:
                                TextOverflow.ellipsis,
                            style:
                                AppTextStyles.title(),
                          ),

                          const SizedBox(
                            height: 6,
                          ),

                          Text(
                            'Quantity: '
                            '${item.quantity}',
                            style:
                                AppTextStyles
                                    .bodySmall(),
                          ),

                          if (item.selectedSize !=
                              null)
                            Text(
                              'Size: '
                              '${item.selectedSize}',
                              style:
                                  AppTextStyles
                                      .bodySmall(),
                            ),

                          if (item.selectedColor !=
                              null)
                            Text(
                              'Color: '
                              '${item.selectedColor}',
                              style:
                                  AppTextStyles
                                      .bodySmall(),
                            ),

                          if (!item
                              .product
                              .isInStock) ...[
                            const SizedBox(
                              height: 5,
                            ),

                            Text(
                              'Currently unavailable',
                              style:
                                  AppTextStyles
                                      .bodySmall(
                                color:
                                    AppColors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(
                      width: 14,
                    ),

                    Text(
                      AppConstants.formatNpr(
                        item.subtotal,
                      ),
                      style:
                          AppTextStyles.price(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(
          height: 20,
        ),

        // ---------------------------------------------------------------------
        // TOTALS
        // ---------------------------------------------------------------------
        CheckoutTotals(
          summary:
              cart.summary,
        ),

        if (cart.hasUnavailableItems) ...[
          const SizedBox(
            height: 18,
          ),

          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.all(
              13,
            ),
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFFFEEEE,
              ),
              borderRadius:
                  BorderRadius.circular(
                8,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber,
                  color:
                      AppColors.error,
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: Text(
                    'Remove unavailable products '
                    'before continuing checkout.',
                    style:
                        AppTextStyles
                            .bodySmall(
                      color:
                          AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(
          height: 26,
        ),

        _nextButton(
          'CONTINUE TO SHIPPING',
          cart.hasUnavailableItems
              ? null
              : _nextStep,
        ),

        const SizedBox(
          height: 10,
        ),

        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () {
              Navigator.of(context)
                  .pushNamed(
                AppRoutes.cart,
              );
            },
            child: const Text(
              'BACK TO CART',
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // STEP 2 - SHIPPING
  // ===========================================================================

  Widget _shippingStep() {
    return Column(
      key:
          const ValueKey(
        'shipping',
      ),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Shipping Information',
          style: AppTextStyles
              .headingLarge(),
        ),

        const SizedBox(
          height: 8,
        ),

        Text(
          'Enter the address where '
          'you want your order delivered.',
          style: AppTextStyles
              .bodyMedium(),
        ),

        const SizedBox(
          height: 28,
        ),

        ShippingForm(
          formKey:
              _shippingFormKey,
          initialAddress:
              _shippingAddress,
          onChanged: (
            address,
          ) {
            _shippingAddress =
                address;
          },
        ),

        const SizedBox(
          height: 28,
        ),

        _nextButton(
          'CONTINUE TO PAYMENT',
          _validateShipping,
        ),
      ],
    );
  }

  // ===========================================================================
  // STEP 3 - PAYMENT
  // ===========================================================================

  Widget _paymentStep() {
    return Column(
      key:
          const ValueKey(
        'payment',
      ),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: AppTextStyles
              .headingLarge(),
        ),

        const SizedBox(
          height: 8,
        ),

        Text(
          'Choose how you want to pay.',
          style: AppTextStyles
              .bodyMedium(),
        ),

        const SizedBox(
          height: 28,
        ),

        PaymentMethodSelector(
          selected:
              _paymentMethod,
          onChanged: (
            method,
          ) {
            setState(() {
              _paymentMethod =
                  method;
            });
          },
        ),

        // ---------------------------------------------------------------------
        // DEMO PAYMENT NOTICE
        // ---------------------------------------------------------------------
        if (_paymentMethod.simulated) ...[
          const SizedBox(
            height: 8,
          ),

          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.all(
              14,
            ),
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFFFF8E8,
              ),
              borderRadius:
                  BorderRadius.circular(
                9,
              ),
            ),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  color:
                      AppColors.warning,
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: Text(
                    '${_paymentMethod.label} is '
                    'simulated for this NAMI demo. '
                    'No real payment transaction '
                    'will be performed.',
                    style:
                        AppTextStyles
                            .bodySmall(),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(
          height: 28,
        ),

        _nextButton(
          'REVIEW ORDER',
          _nextStep,
        ),
      ],
    );
  }

  // ===========================================================================
  // STEP 4 - REVIEW ORDER
  // ===========================================================================

  Widget _reviewStep(
    CartProvider cart,
  ) {
    return Column(
      key:
          const ValueKey(
        'review',
      ),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Review Your Order',
          style: AppTextStyles
              .headingLarge(),
        ),

        const SizedBox(
          height: 8,
        ),

        Text(
          'Check your delivery, payment '
          'and products before placing '
          'the order.',
          style: AppTextStyles
              .bodyMedium(),
        ),

        const SizedBox(
          height: 28,
        ),

        // ---------------------------------------------------------------------
        // SHIPPING ADDRESS
        // ---------------------------------------------------------------------
        _reviewCard(
          title:
              'Shipping Address',
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                _shippingAddress
                    .fullName,
                style:
                    AppTextStyles.title(),
              ),

              const SizedBox(
                height: 5,
              ),

              Text(
                _shippingAddress
                    .formattedAddress,
              ),

              const SizedBox(
                height: 5,
              ),

              Text(
                _shippingAddress
                    .phone,
              ),

              Text(
                _shippingAddress
                    .email,
              ),

              const SizedBox(
                height: 10,
              ),

              TextButton(
                onPressed: () {
                  setState(() {
                    _currentStep = 1;
                  });
                },
                child:
                    const Text(
                  'Edit Shipping',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(
          height: 16,
        ),

        // ---------------------------------------------------------------------
        // PAYMENT METHOD
        // ---------------------------------------------------------------------
        _reviewCard(
          title:
              'Payment Method',
          child: Row(
            children: [
              Icon(
                _paymentMethod.icon,
              ),

              const SizedBox(
                width: 10,
              ),

              Expanded(
                child: Text(
                  _paymentMethod.label,
                  style:
                      AppTextStyles.title(),
                ),
              ),

              if (_paymentMethod
                  .simulated)
                Text(
                  'DEMO',
                  style:
                      AppTextStyles.label(
                    color:
                        AppColors.warning,
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(
          height: 16,
        ),

        // ---------------------------------------------------------------------
        // ITEMS
        // ---------------------------------------------------------------------
        _reviewCard(
          title: 'Items',
          child: Column(
            children:
                cart.items.map(
              (item) {
                return Padding(
                  padding:
                      const EdgeInsets.only(
                    bottom: 14,
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.quantity} × '
                              '${item.product.title}',
                              style:
                                  AppTextStyles
                                      .bodyMedium()
                                      .copyWith(
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),

                            if (item.selectedSize !=
                                null)
                              Text(
                                'Size: '
                                '${item.selectedSize}',
                                style:
                                    AppTextStyles
                                        .bodySmall(),
                              ),

                            if (item.selectedColor !=
                                null)
                              Text(
                                'Color: '
                                '${item.selectedColor}',
                                style:
                                    AppTextStyles
                                        .bodySmall(),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Text(
                        AppConstants.formatNpr(
                          item.subtotal,
                        ),
                        style:
                            AppTextStyles
                                .bodyMedium()
                                .copyWith(
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ).toList(),
          ),
        ),

        const SizedBox(
          height: 16,
        ),

        CheckoutTotals(
          summary:
              cart.summary,
        ),

        const SizedBox(
          height: 30,
        ),

        SizedBox(
          width:
              double.infinity,
          child:
              FilledButton.icon(
            onPressed:
                _placingOrder
                    ? null
                    : _placeOrder,
            icon: _placingOrder
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.lock_outline,
                  ),
            label: Text(
              _placingOrder
                  ? 'PLACING ORDER...'
                  : 'PLACE ORDER',
            ),
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        Center(
          child: Text(
            _paymentMethod.simulated
                ? 'Demo checkout — no real payment is processed.'
                : 'Cash will be collected when your order arrives.',
            textAlign:
                TextAlign.center,
            style: AppTextStyles
                .bodySmall(
              color:
                  AppColors.gray500,
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // CREATE ORDER
  // ===========================================================================

  Future<void> _placeOrder() async {
    final cart =
        context.read<CartProvider>();

    if (_placingOrder) {
      return;
    }

    if (cart.isEmpty) {
      _message(
        'Your cart is empty.',
      );

      return;
    }

    if (cart.hasUnavailableItems) {
      _message(
        'Remove unavailable products '
        'before placing the order.',
      );

      return;
    }

    // Capture dependencies before async operations.
    final auth =
        context.read<AuthProvider>();

    final storage =
        context.read<StorageService>();

    // -------------------------------------------------------------------------
    // PHASE 9 -> PHASE 10 SYNCHRONIZATION
    // -------------------------------------------------------------------------
    final orderProvider =
        context.read<OrderProvider>();

    setState(() {
      _placingOrder = true;
    });

    try {
      // -----------------------------------------------------------------------
      // SAVE SHIPPING ADDRESS
      // -----------------------------------------------------------------------
      await storage.saveShippingAddress(
        _shippingAddress,
      );

      // Capture cart values before clearing it.
      final summary =
          cart.summary;

      final orderItems =
          List.of(
        cart.items,
      );

      final now =
          DateTime.now();

      // -----------------------------------------------------------------------
      // CREATE ORDER
      // -----------------------------------------------------------------------
      final order = Order(
        id:
            'NAMI-${now.millisecondsSinceEpoch}',

        userId:
            auth.currentUser?.id,

        items:
            orderItems,

        shippingAddress:
            _shippingAddress,

        paymentMethod:
            _paymentMethod.label,

        subtotal:
            summary.subtotal,

        discount:
            summary.discount,

        deliveryFee:
            summary.deliveryFee,

        tax:
            summary.tax,

        total:
            summary.total,

        currency:
            AppConstants.currencyCode,

        status:
            OrderStatus.processing,

        createdAt:
            now,

        estimatedDelivery:
            now.add(
          const Duration(
            days: 5,
          ),
        ),
      );

      // -----------------------------------------------------------------------
      // IMPORTANT:
      //
      // OLD PHASE 9:
      //
      // await storage.addOrder(order);
      //
      // NEW PHASE 10:
      //
      // OrderProvider stores the order AND immediately updates
      // My Orders in memory.
      // -----------------------------------------------------------------------
      await orderProvider.addOrder(
        order,
      );

      // -----------------------------------------------------------------------
      // CLEAR CART AFTER ORDER IS SAFELY SAVED
      // -----------------------------------------------------------------------
      await cart.clearCart();

      if (!mounted) {
        return;
      }

      // -----------------------------------------------------------------------
      // SHOW CONFIRMATION
      // -----------------------------------------------------------------------
      setState(() {
        _confirmedOrder =
            order;

        _currentStep = 4;

        _placingOrder = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _placingOrder =
            false;
      });

      _message(
        'Could not place order. '
        'Please try again.',
      );
    }
  }

  // ===========================================================================
  // VALIDATE SHIPPING
  // ===========================================================================

  Future<void> _validateShipping() async {
    FocusScope.of(context)
        .unfocus();

    final valid =
        _shippingFormKey
                .currentState
                ?.validate() ??
            false;

    if (!valid) {
      _message(
        'Please complete all required '
        'shipping information.',
      );

      return;
    }

    try {
      await context
          .read<StorageService>()
          .saveShippingAddress(
            _shippingAddress,
          );

      if (!mounted) {
        return;
      }

      _nextStep();
    } catch (_) {
      if (!mounted) {
        return;
      }

      _message(
        'Could not save shipping '
        'information.',
      );
    }
  }

  // ===========================================================================
  // NAVIGATION
  // ===========================================================================

  void _nextStep() {
    if (_currentStep >= 4) {
      return;
    }

    setState(() {
      _currentStep++;
    });
  }

  void _previousStep() {
    if (_currentStep <= 0) {
      return;
    }

    setState(() {
      _currentStep--;
    });
  }

  // ===========================================================================
  // NEXT BUTTON
  // ===========================================================================

  Widget _nextButton(
    String label,
    VoidCallback? onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed:
            onPressed,
        iconAlignment:
            IconAlignment.end,
        icon:
            const Icon(
          Icons.arrow_forward,
        ),
        label:
            Text(label),
      ),
    );
  }

  // ===========================================================================
  // REVIEW CARD
  // ===========================================================================

  Widget _reviewCard({
    required String title,
    required Widget child,
  }) {
    final darkMode =
        Theme.of(context)
                .brightness ==
            Brightness.dark;

    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.all(
        18,
      ),
      decoration:
          BoxDecoration(
        color: darkMode
            ? AppColors.darkSurface
            : AppColors.white,
        border:
            Border.all(
          color: darkMode
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
        borderRadius:
            BorderRadius.circular(
          12,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style:
                AppTextStyles.label(),
          ),

          const SizedBox(
            height: 14,
          ),

          child,
        ],
      ),
    );
  }

  // ===========================================================================
  // MESSAGE
  // ===========================================================================

  void _message(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content:
              Text(message),
        ),
      );
  }
}