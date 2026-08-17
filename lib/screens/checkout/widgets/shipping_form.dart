import 'package:flutter/material.dart';

import '../../../config/app_constants.dart';
import '../../../models/address.dart';

class ShippingForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Address initialAddress;
  final ValueChanged<Address> onChanged;

  const ShippingForm({
    super.key,
    required this.formKey,
    required this.initialAddress,
    required this.onChanged,
  });

  @override
  State<ShippingForm> createState() => _ShippingFormState();
}

class _ShippingFormState extends State<ShippingForm> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _district;
  late final TextEditingController _city;
  late final TextEditingController _street;
  late final TextEditingController _landmark;
  late final TextEditingController _postalCode;

  String? _province;

  @override
  void initState() {
    super.initState();

    final address = widget.initialAddress;

    _name = TextEditingController(text: address.fullName);
    _phone = TextEditingController(text: address.phone);
    _email = TextEditingController(text: address.email);
    _district = TextEditingController(text: address.district);
    _city = TextEditingController(text: address.city);
    _street = TextEditingController(text: address.street);
    _landmark = TextEditingController(text: address.landmark);
    _postalCode = TextEditingController(text: address.postalCode);

    _province = AppConstants.nepalProvinces.contains(address.province)
        ? address.province
        : null;

    for (final controller in [
      _name,
      _phone,
      _email,
      _district,
      _city,
      _street,
      _landmark,
      _postalCode,
    ]) {
      controller.addListener(_emit);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _emit());
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _district.dispose();
    _city.dispose();
    _street.dispose();
    _landmark.dispose();
    _postalCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: _required,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: _required,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty || !text.contains('@')) {
                      return 'Enter a valid email.';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _province,
            decoration: const InputDecoration(
              labelText: 'Province',
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: AppConstants.nepalProvinces
                .map(
                  (province) => DropdownMenuItem(
                    value: province,
                    child: Text(province),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _province = value;
              });
              _emit();
            },
            validator: (value) =>
                value == null || value.isEmpty ? 'Select province.' : null,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _district,
                  decoration: const InputDecoration(
                    labelText: 'District',
                  ),
                  validator: _required,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _city,
                  decoration: const InputDecoration(
                    labelText: 'City',
                  ),
                  validator: _required,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _street,
            decoration: const InputDecoration(
              labelText: 'Street / Tole',
              prefixIcon: Icon(Icons.home_outlined),
            ),
            validator: _required,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _landmark,
                  decoration: const InputDecoration(
                    labelText: 'Landmark (optional)',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _postalCode,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Postal Code (optional)',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required.';
    }
    return null;
  }

  void _emit() {
    widget.onChanged(
      Address(
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        province: _province ?? '',
        district: _district.text.trim(),
        city: _city.text.trim(),
        street: _street.text.trim(),
        landmark: _landmark.text.trim(),
        postalCode: _postalCode.text.trim(),
        country: 'Nepal',
      ),
    );
  }
}
