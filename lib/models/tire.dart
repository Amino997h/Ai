class Tire {
  const Tire({
    required this.id,
    required this.brand,
    required this.model,
    required this.width,
    required this.ratio,
    required this.rim,
    required this.season,
    required this.price,
    required this.loadIndex,
    required this.rating,
    required this.noise,
  });

  final int id;
  final String brand;
  final String model;
  final String width;
  final String ratio;
  final String rim;
  final String season;
  final int price;
  final String loadIndex;
  final double rating;
  final String noise;

  String get sizeLabel => '$width/$ratio R$rim';
}

class CartItem {
  CartItem({required this.tire, this.quantity = 1});

  final Tire tire;
  int quantity;

  int get subtotal => tire.price * quantity;
}
