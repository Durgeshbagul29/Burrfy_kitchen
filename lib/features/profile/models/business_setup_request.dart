class BusinessSetupRequest {
  const BusinessSetupRequest({
    required this.delivery,
    required this.takeAway,
    required this.scheduleOrder,
    required this.tiffinService,
    required this.veg,
    required this.nonVeg,
    required this.minimumOrder,
    required this.deliveryCharge,
    required this.tiffinCancelDaysInAdvance,
    required this.openingTime,
    required this.closingTime,
    this.offDay = '',
    this.gstStatus = false,
    this.gst = '',
  });

  final bool delivery;
  final bool takeAway;
  final bool scheduleOrder;
  final bool tiffinService;
  final bool veg;
  final bool nonVeg;
  final double minimumOrder;
  final double deliveryCharge;
  final int tiffinCancelDaysInAdvance;
  final String openingTime;
  final String closingTime;
  final String offDay;
  final bool gstStatus;
  final String gst;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'delivery': delivery,
        'take_away': takeAway,
        'schedule_order': scheduleOrder,
        'tiffin_service': tiffinService,
        'veg': veg,
        'non_veg': nonVeg,
        'minimum_order': minimumOrder,
        'delivery_charge': deliveryCharge,
        'tiffin_cancel_days_in_advance': tiffinCancelDaysInAdvance,
        'opening_time': openingTime,
        'closeing_time': closingTime,
        'off_day': offDay,
        'gst_status': gstStatus,
        'gst': gst,
      };
}
