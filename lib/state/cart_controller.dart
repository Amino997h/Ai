import 'package:flutter/foundation.dart';
import '../models/tire.dart';

class CartController extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalQuantity =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  int get totalPrice =>
      _items.fold(0, (sum, item) => sum + item.subtotal);

  void addTire(Tire tire) {
    final index = _items.indexWhere((e) => e.tire.id == tire.id);
    if (index >= 0) {
      _items[index].quantity += 1;
    } else {
      _items.add(CartItem(tire: tire));
    }
    notifyListeners();
  }

  void updateQuantity(int tireId, int delta) {
    final index = _items.indexWhere((e) => e.tire.id == tireId);
    if (index < 0) return;
    _items[index].quantity += delta;
    if (_items[index].quantity <= 0) {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

String formatDzd(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    final posFromEnd = str.length - i;
    buffer.write(str[i]);
    if (posFromEnd > 1 && posFromEnd % 3 == 1) {
      buffer.write(' ');
    }
  }
  return '${buffer.toString()} د.ج';
}
