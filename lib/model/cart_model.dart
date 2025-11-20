class CartItem {
  final String id;
  final String name;
  final String type; // 'meja' or 'product'
  final double price;
  int quantity;
  final String? duration; // untuk meja (jam)

  CartItem({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
    this.quantity = 1,
    this.duration,
  });

  double get totalPrice => price * quantity;

  String get formattedPrice => 'Rp. ${price.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      )}';

  String get formattedTotal => 'Rp. ${totalPrice.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      )}';
}