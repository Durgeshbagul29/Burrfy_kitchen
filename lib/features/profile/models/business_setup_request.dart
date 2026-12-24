/// Request payload for `PUT /api/v1/kitchen/update-business-setup`.
///
/// Supports partial updates: only non-null fields are serialized.
/// Set [includeTiffinOffDay] to `true` when updating `tiffin_off_day`,
/// including when clearing it back to `null` (deliver all 7 days).
class BusinessSetupRequest {
  const BusinessSetupRequest({
    this.delivery,
    this.takeAway,
    this.scheduleOrder,
    this.tiffinService,
    this.veg,
    this.nonVeg,
    this.minimumOrder,
    this.deliveryCharge,
    this.tiffinCancelDaysInAdvance,
    this.tiffinOffDay,
    this.includeTiffinOffDay = false,
    this.openingTime,
    this.closingTime,
    this.offDay,
    this.gstStatus,
    this.gst,
  });

  final bool? delivery;
  final bool? takeAway;
  final bool? scheduleOrder;
  final bool? tiffinService;
  final bool? veg;
  final bool? nonVeg;
  final double? minimumOrder;
  final double? deliveryCharge;
  final int? tiffinCancelDaysInAdvance;

  /// `0` = Sunday ... `6` = Saturday, or `null` = no off day.
  final int? tiffinOffDay;
  final bool includeTiffinOffDay;

  final String? openingTime;
  final String? closingTime;
  final String? offDay;
  final bool? gstStatus;
  final String? gst;

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (delivery != null) 'delivery': delivery,
        if (takeAway != null) 'take_away': takeAway,
        if (scheduleOrder != null) 'schedule_order': scheduleOrder,
        if (tiffinService != null) 'tiffin_service': tiffinService,
        if (veg != null) 'veg': veg,
        if (nonVeg != null) 'non_veg': nonVeg,
        if (minimumOrder != null) 'minimum_order': minimumOrder,
        if (deliveryCharge != null) 'delivery_charge': deliveryCharge,
        if (tiffinCancelDaysInAdvance != null)
          'tiffin_cancel_days_in_advance': tiffinCancelDaysInAdvance,
        if (includeTiffinOffDay) 'tiffin_off_day': tiffinOffDay,
        if (openingTime != null) 'opening_time': openingTime,
        if (closingTime != null) 'closeing_time': closingTime,
        if (offDay != null) 'off_day': offDay,
        if (gstStatus != null) 'gst_status': gstStatus,
        if (gst != null) 'gst': gst,
      };
}
