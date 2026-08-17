class Address {
  final String id;

  final String fullName;
  final String phone;
  final String email;

  final String province;
  final String district;
  final String city;

  final String street;
  final String landmark;
  final String postalCode;

  final String country;

  const Address({
    this.id = '',
    this.fullName = '',
    this.phone = '',
    this.email = '',
    this.province = '',
    this.district = '',
    this.city = '',
    this.street = '',
    this.landmark = '',
    this.postalCode = '',
    this.country = 'Nepal',
  });

  bool get isComplete {
    return fullName.trim().isNotEmpty &&
        phone.trim().isNotEmpty &&
        province.trim().isNotEmpty &&
        city.trim().isNotEmpty &&
        street.trim().isNotEmpty;
  }

  String get formattedAddress {
    final values = [
      street,
      landmark,
      city,
      district,
      province,
      postalCode,
      country,
    ].where(
      (value) => value.trim().isNotEmpty,
    );

    return values.join(', ');
  }

  factory Address.fromJson(
    Map<String, dynamic> json,
  ) {
    return Address(
      id: json['id']?.toString() ?? '',
      fullName:
          json['fullName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',

      // Supports both our Nepal checkout
      // format and DummyJSON address data.
      province:
          json['province']?.toString() ??
              json['state']?.toString() ??
              '',
      district:
          json['district']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      street:
          json['street']?.toString() ??
              json['address']?.toString() ??
              '',
      landmark:
          json['landmark']?.toString() ?? '',
      postalCode:
          json['postalCode']?.toString() ?? '',
      country:
          json['country']?.toString() ??
              'Nepal',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'province': province,
      'district': district,
      'city': city,
      'street': street,
      'landmark': landmark,
      'postalCode': postalCode,
      'country': country,
    };
  }

  Address copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? email,
    String? province,
    String? district,
    String? city,
    String? street,
    String? landmark,
    String? postalCode,
    String? country,
  }) {
    return Address(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      province: province ?? this.province,
      district: district ?? this.district,
      city: city ?? this.city,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      postalCode:
          postalCode ?? this.postalCode,
      country: country ?? this.country,
    );
  }
}