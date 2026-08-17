import 'address.dart';

class AppUser {
  final int id;

  final String firstName;
  final String lastName;

  final String? maidenName;

  final int? age;

  final String? gender;

  final String email;
  final String phone;
  final String username;

  final String? birthDate;

  final String? image;

  final Address? address;

  final String role;

  const AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.maidenName,
    this.age,
    this.gender,
    required this.email,
    required this.phone,
    required this.username,
    this.birthDate,
    this.image,
    this.address,
    this.role = 'user',
  });

  String get fullName {
    return '$firstName $lastName'.trim();
  }

  bool get isAdmin {
    return role.toLowerCase() == 'admin';
  }

  bool get isModerator {
    return role.toLowerCase() == 'moderator';
  }

  factory AppUser.fromJson(
    Map<String, dynamic> json,
  ) {
    final firstName =
        json['firstName']?.toString() ?? '';

    final lastName =
        json['lastName']?.toString() ?? '';

    Address? address;

    final rawAddress = json['address'];

    if (rawAddress is Map) {
      final map =
          Map<String, dynamic>.from(
        rawAddress,
      );

      address = Address(
        fullName:
            '$firstName $lastName'.trim(),
        phone:
            json['phone']?.toString() ?? '',
        email:
            json['email']?.toString() ?? '',
        province:
            map['province']?.toString() ??
                map['state']?.toString() ??
                '',
        district:
            map['district']?.toString() ??
                '',
        city:
            map['city']?.toString() ?? '',
        street:
            map['street']?.toString() ??
                map['address']?.toString() ??
                '',
        landmark:
            map['landmark']?.toString() ??
                '',
        postalCode:
            map['postalCode']?.toString() ??
                '',
        country:
            map['country']?.toString() ??
                'Nepal',
      );
    }

    return AppUser(
      id: _asInt(
        json['id'],
      ),
      firstName: firstName,
      lastName: lastName,
      maidenName:
          _nullableString(
        json['maidenName'],
      ),
      age: _asNullableInt(
        json['age'],
      ),
      gender:
          _nullableString(
        json['gender'],
      ),
      email:
          json['email']?.toString() ?? '',
      phone:
          json['phone']?.toString() ?? '',
      username:
          json['username']?.toString() ?? '',
      birthDate:
          _nullableString(
        json['birthDate'],
      ),
      image:
          _nullableString(
        json['image'],
      ),
      address: address,
      role:
          json['role']?.toString() ??
              'user',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'maidenName': maidenName,
      'age': age,
      'gender': gender,
      'email': email,
      'phone': phone,
      'username': username,
      'birthDate': birthDate,
      'image': image,
      'address':
          address?.toJson(),
      'role': role,
    };
  }

  AppUser copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? maidenName,
    int? age,
    String? gender,
    String? email,
    String? phone,
    String? username,
    String? birthDate,
    String? image,
    Address? address,
    String? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      firstName:
          firstName ?? this.firstName,
      lastName:
          lastName ?? this.lastName,
      maidenName:
          maidenName ?? this.maidenName,
      age: age ?? this.age,
      gender:
          gender ?? this.gender,
      email:
          email ?? this.email,
      phone:
          phone ?? this.phone,
      username:
          username ?? this.username,
      birthDate:
          birthDate ?? this.birthDate,
      image:
          image ?? this.image,
      address:
          address ?? this.address,
      role:
          role ?? this.role,
    );
  }
}

int _asInt(
  dynamic value,
) {
  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
        value?.toString() ?? '',
      ) ??
      0;
}

int? _asNullableInt(
  dynamic value,
) {
  if (value == null) {
    return null;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
    value.toString(),
  );
}

String? _nullableString(
  dynamic value,
) {
  if (value == null) {
    return null;
  }

  final text =
      value.toString().trim();

  return text.isEmpty
      ? null
      : text;
}