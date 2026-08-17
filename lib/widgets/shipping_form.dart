import 'package:flutter/material.dart';

import '../../../config/app_constants.dart';
import '../../../models/address.dart';
import '../../../utils/validators.dart';
import '../../../widgets/custom_text_field.dart';

class ShippingForm
    extends StatefulWidget {
  final Address initialAddress;

  final ValueChanged<Address>
      onChanged;

  final GlobalKey<FormState> formKey;

  const ShippingForm({
    super.key,
    required this.initialAddress,
    required this.onChanged,
    required this.formKey,
  });

  @override
  State<ShippingForm>
      createState() =>
          _ShippingFormState();
}

class _ShippingFormState
    extends State<ShippingForm> {
  late final TextEditingController
      _fullNameController;

  late final TextEditingController
      _phoneController;

  late final TextEditingController
      _emailController;

  late final TextEditingController
      _districtController;

  late final TextEditingController
      _cityController;

  late final TextEditingController
      _streetController;

  late final TextEditingController
      _landmarkController;

  late final TextEditingController
      _postalController;

  late String _province;

  @override
  void initState() {
    super.initState();

    final address =
        widget.initialAddress;

    _fullNameController =
        TextEditingController(
      text: address.fullName,
    );

    _phoneController =
        TextEditingController(
      text: address.phone,
    );

    _emailController =
        TextEditingController(
      text: address.email,
    );

    _districtController =
        TextEditingController(
      text: address.district,
    );

    _cityController =
        TextEditingController(
      text: address.city,
    );

    _streetController =
        TextEditingController(
      text: address.street,
    );

    _landmarkController =
        TextEditingController(
      text: address.landmark,
    );

    _postalController =
        TextEditingController(
      text: address.postalCode,
    );

    _province =
        AppConstants.nepalProvinces
                .contains(
          address.province,
        )
            ? address.province
            : '';
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _districtController.dispose();
    _cityController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _postalController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      onChanged: _emit,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: NamiTextField(
                  controller:
                      _fullNameController,
                  label:
                      'Full Name',
                  prefixIcon:
                      Icons.person_outline,
                  validator: (value) {
                    return Validators
                        .requiredField(
                      value,
                      fieldName:
                          'Full name',
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: NamiTextField(
                  controller:
                      _phoneController,
                  label:
                      'Phone Number',
                  prefixIcon:
                      Icons.phone_outlined,
                  keyboardType:
                      TextInputType.phone,
                  validator: (value) {
                    return Validators.phone(
                      value,
                      required: true,
                    );
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: NamiTextField(
                  controller:
                      _emailController,
                  label: 'Email',
                  prefixIcon:
                      Icons.mail_outline,
                  keyboardType:
                      TextInputType
                          .emailAddress,
                  validator:
                      Validators.email,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue:
                _province.isEmpty
                    ? null
                    : _province,
            decoration:
                const InputDecoration(
              labelText: 'Province',
              prefixIcon: Icon(
                Icons.map_outlined,
              ),
            ),
            items: AppConstants
                .nepalProvinces
                .map(
                  (province) =>
                      DropdownMenuItem(
                    value: province,
                    child: Text(
                      province,
                    ),
                  ),
                )
                .toList(),
            validator: (value) {
              if (value == null ||
                  value.isEmpty) {
                return 'Province is required.';
              }

              return null;
            },
            onChanged: (value) {
              setState(() {
                _province =
                    value ?? '';
              });

              _emit();
            },
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: NamiTextField(
                  controller:
                      _districtController,
                  label: 'District',
                  validator: (value) {
                    return Validators
                        .requiredField(
                      value,
                      fieldName:
                          'District',
                    );
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: NamiTextField(
                  controller:
                      _cityController,
                  label: 'City',
                  validator: (value) {
                    return Validators
                        .requiredField(
                      value,
                      fieldName:
                          'City',
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          NamiTextField(
            controller:
                _streetController,
            label:
                'Street / Area',
            prefixIcon:
                Icons.home_outlined,
            validator: (value) {
              return Validators
                  .requiredField(
                value,
                fieldName:
                    'Street',
              );
            },
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: NamiTextField(
                  controller:
                      _landmarkController,
                  label:
                      'Landmark (Optional)',
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: NamiTextField(
                  controller:
                      _postalController,
                  label:
                      'Postal Code',
                  keyboardType:
                      TextInputType.number,
                  validator:
                      Validators.postalCode,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _emit() {
    widget.onChanged(
      Address(
        fullName:
            _fullNameController
                .text
                .trim(),
        phone:
            _phoneController
                .text
                .trim(),
        email:
            _emailController
                .text
                .trim(),
        province:
            _province,
        district:
            _districtController
                .text
                .trim(),
        city:
            _cityController
                .text
                .trim(),
        street:
            _streetController
                .text
                .trim(),
        landmark:
            _landmarkController
                .text
                .trim(),
        postalCode:
            _postalController
                .text
                .trim(),
        country: 'Nepal',
      ),
    );
  }
}