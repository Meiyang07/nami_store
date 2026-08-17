import 'package:flutter/material.dart';

import '../../../config/app_constants.dart';
import '../../../models/product.dart';
import '../../../utils/validators.dart';
import '../../../widgets/custom_text_field.dart';

class AdminProductInput {
  final String title;
  final String description;
  final String category;

  final double priceNpr;

  final int stock;

  final double discountPercentage;

  final String imageUrl;

  const AdminProductInput({
    required this.title,
    required this.description,
    required this.category,
    required this.priceNpr,
    required this.stock,
    required this.discountPercentage,
    required this.imageUrl,
  });
}

class AdminProductDialog
    extends StatefulWidget {
  final Product? product;

  final List<String> categories;

  const AdminProductDialog({
    super.key,
    this.product,
    required this.categories,
  });

  @override
  State<AdminProductDialog>
      createState() =>
          _AdminProductDialogState();
}

class _AdminProductDialogState
    extends State<AdminProductDialog> {
  final _formKey =
      GlobalKey<FormState>();

  late final TextEditingController
      _titleController;

  late final TextEditingController
      _descriptionController;

  late final TextEditingController
      _categoryController;

  late final TextEditingController
      _priceController;

  late final TextEditingController
      _stockController;

  late final TextEditingController
      _discountController;

  late final TextEditingController
      _imageController;

  @override
  void initState() {
    super.initState();

    final product =
        widget.product;

    _titleController =
        TextEditingController(
      text:
          product?.title ?? '',
    );

    _descriptionController =
        TextEditingController(
      text:
          product?.description ?? '',
    );

    _categoryController =
        TextEditingController(
      text:
          product?.category ?? '',
    );

    _priceController =
        TextEditingController(
      text: product == null
          ? ''
          : AppConstants
              .usdToNprAmount(
                product.price,
              )
              .toString(),
    );

    _stockController =
        TextEditingController(
      text:
          product?.stock
              .toString() ??
          '',
    );

    _discountController =
        TextEditingController(
      text: product
              ?.discountPercentage
              .toStringAsFixed(
                0,
              ) ??
          '0',
    );

    _imageController =
        TextEditingController(
      text:
          product?.thumbnail ??
              '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _discountController.dispose();
    _imageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.product == null
            ? 'Add Product'
            : 'Edit Product',
      ),
      content: SizedBox(
        width: 620,
        child:
            SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                NamiTextField(
                  controller:
                      _titleController,
                  label:
                      'Product Title',
                  validator: (value) {
                    return Validators
                        .requiredField(
                      value,
                      fieldName:
                          'Product title',
                    );
                  },
                ),

                const SizedBox(
                  height: 14,
                ),

                NamiTextField(
                  controller:
                      _descriptionController,
                  label:
                      'Description',
                  maxLines: 3,
                  validator: (value) {
                    return Validators
                        .requiredField(
                      value,
                      fieldName:
                          'Description',
                    );
                  },
                ),

                const SizedBox(
                  height: 14,
                ),

                NamiTextField(
                  controller:
                      _categoryController,
                  label: 'Category',
                  hint:
                      'mens-shirts',
                  validator: (value) {
                    return Validators
                        .requiredField(
                      value,
                      fieldName:
                          'Category',
                    );
                  },
                ),

                const SizedBox(
                  height: 14,
                ),

                Row(
                  children: [
                    Expanded(
                      child:
                          NamiTextField(
                        controller:
                            _priceController,
                        label:
                            'Price (NPR)',
                        keyboardType:
                            TextInputType.number,
                        validator:
                            _positiveNumber,
                      ),
                    ),

                    const SizedBox(
                      width: 12,
                    ),

                    Expanded(
                      child:
                          NamiTextField(
                        controller:
                            _stockController,
                        label:
                            'Stock',
                        keyboardType:
                            TextInputType.number,
                        validator:
                            _stockValidator,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 14,
                ),

                NamiTextField(
                  controller:
                      _discountController,
                  label:
                      'Discount %',
                  keyboardType:
                      TextInputType.number,
                  validator:
                      _discountValidator,
                ),

                const SizedBox(
                  height: 14,
                ),

                NamiTextField(
                  controller:
                      _imageController,
                  label:
                      'Image URL',
                  hint:
                      'https://...',
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context)
                .pop();
          },
          child:
              const Text(
            'Cancel',
          ),
        ),

        FilledButton(
          onPressed:
              _submit,
          child: Text(
            widget.product ==
                    null
                ? 'ADD PRODUCT'
                : 'SAVE CHANGES',
          ),
        ),
      ],
    );
  }

  String? _positiveNumber(
    String? value,
  ) {
    final number =
        double.tryParse(
      value?.trim() ?? '',
    );

    if (number == null ||
        number <= 0) {
      return 'Enter a valid price.';
    }

    return null;
  }

  String? _stockValidator(
    String? value,
  ) {
    final stock =
        int.tryParse(
      value?.trim() ?? '',
    );

    if (stock == null ||
        stock < 0) {
      return 'Invalid stock.';
    }

    return null;
  }

  String? _discountValidator(
    String? value,
  ) {
    final discount =
        double.tryParse(
      value?.trim() ?? '',
    );

    if (discount == null ||
        discount < 0 ||
        discount > 100) {
      return 'Use 0–100.';
    }

    return null;
  }

  void _submit() {
    if (!(_formKey.currentState
            ?.validate() ??
        false)) {
      return;
    }

    Navigator.of(context).pop(
      AdminProductInput(
        title:
            _titleController
                .text
                .trim(),
        description:
            _descriptionController
                .text
                .trim(),
        category:
            _categoryController
                .text
                .trim(),
        priceNpr:
            double.parse(
          _priceController.text,
        ),
        stock:
            int.parse(
          _stockController.text,
        ),
        discountPercentage:
            double.parse(
          _discountController.text,
        ),
        imageUrl:
            _imageController
                .text
                .trim(),
      ),
    );
  }
}