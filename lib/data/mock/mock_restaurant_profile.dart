import 'package:flutter/material.dart';

import '../../features/profile/models/restaurant_profile.dart';

RestaurantProfile buildMockProfile() => const RestaurantProfile(
      id: 'KIT-10458',
      name: 'Annapurna Home Kitchen',
      ownerName: 'Suresh Kulkarni',
      phone: '+91 99887 76655',
      email: 'annapurna.kitchen@burrfy.in',
      address: '12, 2nd Main Road, Indiranagar, Bengaluru - 560038',
      openTime: TimeOfDay(hour: 8, minute: 0),
      closeTime: TimeOfDay(hour: 22, minute: 30),
      workingDays: [1, 2, 3, 4, 5, 6],
      avgPrepMinutes: 25,
      isOpen: true,
    );
