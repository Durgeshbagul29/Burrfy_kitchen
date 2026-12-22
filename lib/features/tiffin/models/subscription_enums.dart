import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'subscription_model.dart';

enum SubscriptionStatus { newRequest, active, paused, expired, cancelled, failed }

extension SubscriptionStatusX on SubscriptionStatus {
  String get label => switch (this) {
        SubscriptionStatus.newRequest => 'New Request',
        SubscriptionStatus.active => 'Active',
        SubscriptionStatus.paused => 'Paused',
        SubscriptionStatus.expired => 'Expired',
        SubscriptionStatus.cancelled => 'Cancelled',
        SubscriptionStatus.failed => 'Failed',
      };

  String get apiValue => switch (this) {
        SubscriptionStatus.newRequest => 'pending',
        SubscriptionStatus.active => 'active',
        SubscriptionStatus.paused => 'paused',
        SubscriptionStatus.expired => 'expired',
        SubscriptionStatus.cancelled => 'cancelled',
        SubscriptionStatus.failed => 'failed',
      };

  Color get color => switch (this) {
        SubscriptionStatus.newRequest => AppColors.primary,
        SubscriptionStatus.active => AppColors.success,
        SubscriptionStatus.paused => AppColors.warning,
        SubscriptionStatus.expired => AppColors.textSecondary,
        SubscriptionStatus.cancelled => AppColors.error,
        SubscriptionStatus.failed => AppColors.error,
      };

  IconData get icon => switch (this) {
        SubscriptionStatus.newRequest => Icons.fiber_new_rounded,
        SubscriptionStatus.active => Icons.check_circle_outline_rounded,
        SubscriptionStatus.paused => Icons.pause_circle_outline_rounded,
        SubscriptionStatus.expired => Icons.event_busy_rounded,
        SubscriptionStatus.cancelled => Icons.cancel_outlined,
        SubscriptionStatus.failed => Icons.error_outline_rounded,
      };
}

enum MealType { breakfast, lunch, dinner }

extension MealTypeX on MealType {
  String get label => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.lunch => 'Lunch',
        MealType.dinner => 'Dinner',
      };

  IconData get icon => switch (this) {
        MealType.breakfast => Icons.free_breakfast_rounded,
        MealType.lunch => Icons.lunch_dining_rounded,
        MealType.dinner => Icons.dinner_dining_rounded,
      };
}

enum DietType { veg, nonVeg }

extension DietTypeX on DietType {
  String get label => this == DietType.veg ? 'Veg' : 'Non-Veg';
  Color get color => this == DietType.veg ? AppColors.success : AppColors.error;
}

enum FulfilmentType { delivery, pickup }

extension FulfilmentTypeX on FulfilmentType {
  String get label => this == FulfilmentType.delivery ? 'Delivery' : 'Pickup';
  IconData get icon => this == FulfilmentType.delivery
      ? Icons.delivery_dining_rounded
      : Icons.storefront_rounded;
}

enum SubscriptionAction { pause, resume, renew, cancel }

extension SubscriptionActionX on SubscriptionAction {
  String get label => switch (this) {
        SubscriptionAction.pause => 'Pause',
        SubscriptionAction.resume => 'Resume',
        SubscriptionAction.renew => 'Renew',
        SubscriptionAction.cancel => 'Cancel Subscription',
      };

  IconData get icon => switch (this) {
        SubscriptionAction.pause => Icons.pause_rounded,
        SubscriptionAction.resume => Icons.play_arrow_rounded,
        SubscriptionAction.renew => Icons.autorenew_rounded,
        SubscriptionAction.cancel => Icons.block_rounded,
      };

  bool get destructive => this == SubscriptionAction.cancel;

  bool isAllowedFor(SubscriptionModel s) => switch (this) {
        SubscriptionAction.pause => s.status == SubscriptionStatus.active,
        SubscriptionAction.resume => s.status == SubscriptionStatus.paused,
        SubscriptionAction.renew => s.status == SubscriptionStatus.active ||
            s.status == SubscriptionStatus.expired,
        SubscriptionAction.cancel => s.status == SubscriptionStatus.active ||
            s.status == SubscriptionStatus.paused,
      };

  String confirmMessage(SubscriptionModel s) => switch (this) {
        SubscriptionAction.pause =>
          'Pause meals for ${s.customerName}? Daily preparation will exclude this subscription.',
        SubscriptionAction.resume => 'Resume meals for ${s.customerName}?',
        SubscriptionAction.renew =>
          'Extend ${s.customerName}\'s plan by ${s.durationDays} days?',
        SubscriptionAction.cancel =>
          'Cancel ${s.customerName}\'s subscription? This cannot be undone.',
      };

  String get successMessage => switch (this) {
        SubscriptionAction.pause => 'Subscription paused.',
        SubscriptionAction.resume => 'Subscription resumed.',
        SubscriptionAction.renew => 'Subscription renewed.',
        SubscriptionAction.cancel => 'Subscription cancelled.',
      };
}
