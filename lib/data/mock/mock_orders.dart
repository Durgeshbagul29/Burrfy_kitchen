import '../../features/orders/models/order_model.dart';

List<OrderTimelineEntry> _timeline(DateTime placed, OrderStatus s,
    {int prep = 20}) {
  final t = <OrderTimelineEntry>[OrderTimelineEntry('Order placed', placed)];
  if (s == OrderStatus.cancelled) {
    t.add(OrderTimelineEntry(
        'Order rejected · Kitchen busy', placed.add(const Duration(minutes: 2))));
    return t;
  }
  if (s.index >= OrderStatus.accepted.index) {
    t.add(OrderTimelineEntry('Order accepted · ready in $prep min',
        placed.add(const Duration(minutes: 1))));
  }
  if (s.index >= OrderStatus.preparing.index) {
    t.add(OrderTimelineEntry(
        'Preparation started', placed.add(const Duration(minutes: 3))));
  }
  if (s.index >= OrderStatus.ready.index) {
    t.add(OrderTimelineEntry(
        'Marked as ready', placed.add(Duration(minutes: 3 + prep))));
  }
  if (s.index >= OrderStatus.completed.index) {
    t.add(OrderTimelineEntry(
        'Order completed', placed.add(Duration(minutes: 20 + prep))));
  }
  return t;
}

List<OrderModel> buildMockOrders() {
  DateTime ago(int m) => DateTime.now().subtract(Duration(minutes: m));
  OrderModel make({
    required String id,
    required String name,
    required String phone,
    required int minutesAgo,
    required List<OrderItem> items,
    required OrderType type,
    required OrderStatus status,
    required PaymentStatus pay,
    required String method,
    String? address,
    String? note,
    double delivery = 0,
    int? prep,
  }) {
    final placed = ago(minutesAgo);
    return OrderModel(
      id: id,
      customerName: name,
      customerPhone: phone,
      deliveryAddress: address,
      placedAt: placed,
      items: items,
      type: type,
      status: status,
      paymentStatus: pay,
      paymentMethod: method,
      instructions: note,
      deliveryCharge: delivery,
      prepMinutes: prep,
      rejectionReason:
          status == OrderStatus.cancelled ? 'Kitchen busy' : null,
      timeline: _timeline(placed, status, prep: prep ?? 20),
    );
  }

  return [
    make(
      id: 'BK-2841',
      name: 'Rohit Sharma',
      phone: '+91 98765 43210',
      minutesAgo: 4,
      address: 'Flat 402, Sunrise Residency, 3rd Cross, Indiranagar, Bengaluru - 560038',
      items: const [
        OrderItem(
            name: 'Paneer Butter Masala',
            quantity: 1,
            unitPrice: 240,
            variation: 'Full',
            addons: [OrderAddon('Extra Butter', 20)]),
        OrderItem(name: 'Chapati', quantity: 4, unitPrice: 15),
        OrderItem(name: 'Dal Tadka', quantity: 1, unitPrice: 160),
      ],
      type: OrderType.delivery,
      status: OrderStatus.newOrder,
      pay: PaymentStatus.paid,
      method: 'UPI · Google Pay',
      note: 'Less spicy please. Ring the bell twice.',
      delivery: 40,
    ),
    make(
      id: 'BK-2840',
      name: 'Priya Nair',
      phone: '+91 91234 56780',
      minutesAgo: 9,
      items: const [
        OrderItem(
            name: 'Chicken Biryani',
            quantity: 2,
            unitPrice: 260,
            variation: 'Regular',
            addons: [OrderAddon('Raita', 30)]),
      ],
      type: OrderType.pickup,
      status: OrderStatus.newOrder,
      pay: PaymentStatus.pending,
      method: 'Pay at pickup',
    ),
    make(
      id: 'BK-2839',
      name: 'Amit Verma',
      phone: '+91 99001 22334',
      minutesAgo: 18,
      address: 'B-17, Green Park Apartments, HSR Layout, Bengaluru - 560102',
      items: const [
        OrderItem(name: 'Veg Thali', quantity: 2, unitPrice: 220),
        OrderItem(name: 'Roti', quantity: 6, unitPrice: 12),
      ],
      type: OrderType.delivery,
      status: OrderStatus.accepted,
      pay: PaymentStatus.paid,
      method: 'Card · HDFC',
      delivery: 35,
      prep: 20,
    ),
    make(
      id: 'BK-2838',
      name: 'Sneha Kulkarni',
      phone: '+91 97654 11223',
      minutesAgo: 27,
      address: '12/3, Lakeview Enclave, Koramangala 5th Block, Bengaluru - 560095',
      items: const [
        OrderItem(
            name: 'Veg Biryani',
            quantity: 1,
            unitPrice: 190,
            addons: [OrderAddon('Extra Raita', 25)]),
        OrderItem(name: 'Special Tiffin', quantity: 1, unitPrice: 180),
      ],
      type: OrderType.delivery,
      status: OrderStatus.preparing,
      pay: PaymentStatus.cod,
      method: 'Cash on Delivery',
      note: 'No onions in the biryani.',
      delivery: 40,
      prep: 30,
    ),
    make(
      id: 'BK-2837',
      name: 'Karan Malhotra',
      phone: '+91 98111 67890',
      minutesAgo: 41,
      items: const [
        OrderItem(name: 'Paneer Butter Masala', quantity: 2, unitPrice: 240),
        OrderItem(name: 'Chapati', quantity: 8, unitPrice: 15),
      ],
      type: OrderType.pickup,
      status: OrderStatus.ready,
      pay: PaymentStatus.paid,
      method: 'UPI · PhonePe',
      prep: 20,
    ),
    make(
      id: 'BK-2836',
      name: 'Divya Menon',
      phone: '+91 90000 45678',
      minutesAgo: 95,
      address: '7, Palm Grove Road, Jayanagar 4th Block, Bengaluru - 560011',
      items: const [
        OrderItem(name: 'Chicken Biryani', quantity: 1, unitPrice: 260),
        OrderItem(name: 'Dal Tadka', quantity: 1, unitPrice: 160),
      ],
      type: OrderType.delivery,
      status: OrderStatus.completed,
      pay: PaymentStatus.paid,
      method: 'UPI · Paytm',
      delivery: 40,
      prep: 25,
    ),
    make(
      id: 'BK-2835',
      name: 'Faisal Khan',
      phone: '+91 98450 99887',
      minutesAgo: 130,
      items: const [
        OrderItem(name: 'Veg Thali', quantity: 3, unitPrice: 220),
      ],
      type: OrderType.pickup,
      status: OrderStatus.completed,
      pay: PaymentStatus.paid,
      method: 'Card · ICICI',
      prep: 15,
    ),
    make(
      id: 'BK-2834',
      name: 'Meenakshi Iyer',
      phone: '+91 94480 23456',
      minutesAgo: 180,
      address: '21, MG Road Extension, Ulsoor, Bengaluru - 560008',
      items: const [
        OrderItem(name: 'Special Tiffin', quantity: 2, unitPrice: 180),
        OrderItem(name: 'Roti', quantity: 4, unitPrice: 12),
      ],
      type: OrderType.delivery,
      status: OrderStatus.cancelled,
      pay: PaymentStatus.paid,
      method: 'UPI · Google Pay',
      delivery: 30,
    ),
  ];
}
