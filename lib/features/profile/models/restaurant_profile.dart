import 'package:flutter/material.dart';

class RestaurantProfile {
  const RestaurantProfile({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.openTime,
    required this.closeTime,
    required this.workingDays,
    required this.avgPrepMinutes,
    required this.isOpen,
    this.logoVariant = 0,
    this.coverVariant = 0,
  });

  final String id;
  final String name;
  final String ownerName;
  final String phone;
  final String email;
  final String address;
  final TimeOfDay openTime;
  final TimeOfDay closeTime;

  /// ISO weekdays: 1 = Monday ... 7 = Sunday.
  final List<int> workingDays;
  final int avgPrepMinutes;
  final bool isOpen;
  final int logoVariant;
  final int coverVariant;

  static const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  RestaurantProfile copyWith({
    String? name,
    String? ownerName,
    String? phone,
    String? email,
    String? address,
    TimeOfDay? openTime,
    TimeOfDay? closeTime,
    List<int>? workingDays,
    int? avgPrepMinutes,
    bool? isOpen,
    int? logoVariant,
    int? coverVariant,
  }) =>
      RestaurantProfile(
        id: id,
        name: name ?? this.name,
        ownerName: ownerName ?? this.ownerName,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        address: address ?? this.address,
        openTime: openTime ?? this.openTime,
        closeTime: closeTime ?? this.closeTime,
        workingDays: workingDays ?? this.workingDays,
        avgPrepMinutes: avgPrepMinutes ?? this.avgPrepMinutes,
        isOpen: isOpen ?? this.isOpen,
        logoVariant: logoVariant ?? this.logoVariant,
        coverVariant: coverVariant ?? this.coverVariant,
      );
}
