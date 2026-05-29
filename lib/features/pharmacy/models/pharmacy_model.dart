import 'package:cloud_firestore/cloud_firestore.dart';

class PharmacyModel {
  final String id;
  final String name;
  final String ownerId;
  final String phone;
  final String email;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final String? photoUrl;
  final bool isOpen;
  final bool isOnDuty;
  final String openingTime;
  final String closingTime;
  final List<String> services;
  final bool validatedByAdmin;
  final DateTime createdAt;

  PharmacyModel({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    this.photoUrl,
    this.isOpen = true,
    this.isOnDuty = false,
    required this.openingTime,
    required this.closingTime,
    this.services = const [],
    this.validatedByAdmin = false,
    required this.createdAt,
  });

  factory PharmacyModel.fromMap(Map<String, dynamic> map, String id) {
    return PharmacyModel(
      id: id,
      name: map['name'] ?? '',
      ownerId: map['ownerId'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      photoUrl: map['photoUrl'],
      isOpen: map['isOpen'] ?? true,
      isOnDuty: map['isOnDuty'] ?? false,
      openingTime: map['openingTime'] ?? '',
      closingTime: map['closingTime'] ?? '',
      services: List<String>.from(map['services'] ?? []),
      validatedByAdmin: map['validatedByAdmin'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'ownerId': ownerId,
      'phone': phone,
      'email': email,
      'address': address,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'photoUrl': photoUrl,
      'isOpen': isOpen,
      'isOnDuty': isOnDuty,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'services': services,
      'validatedByAdmin': validatedByAdmin,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  PharmacyModel copyWith({
    String? name,
    String? phone,
    String? address,
    String? city,
    double? latitude,
    double? longitude,
    String? photoUrl,
    bool? isOpen,
    bool? isOnDuty,
    String? openingTime,
    String? closingTime,
    List<String>? services,
    bool? validatedByAdmin,
  }) {
    return PharmacyModel(
      id: id,
      name: name ?? this.name,
      ownerId: ownerId,
      phone: phone ?? this.phone,
      email: email,
      address: address ?? this.address,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoUrl: photoUrl ?? this.photoUrl,
      isOpen: isOpen ?? this.isOpen,
      isOnDuty: isOnDuty ?? this.isOnDuty,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      services: services ?? this.services,
      validatedByAdmin: validatedByAdmin ?? this.validatedByAdmin,
      createdAt: createdAt,
    );
  }
}
