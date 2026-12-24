class OrderAddon {
  const OrderAddon(this.name, this.price);
  final String name;
  final double price;

  factory OrderAddon.fromJson(Map<String, dynamic> json) => OrderAddon(
        (json['name'] ?? '').toString(),
        (json['price'] is num)
            ? (json['price'] as num).toDouble()
            : double.tryParse(json['price']?.toString() ?? '') ?? 0,
      );
}
