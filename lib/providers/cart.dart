
import 'package:flutter/foundation.dart';
import 'package:tarea4/data/models/service.dart';

class CartProvider with ChangeNotifier {
  final List<ServiceDAO> _items = [];

  List<ServiceDAO> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount {
    return _items.fold(0.0, (double total, item) => total + (item.unPrice ?? 0.0));
  }

  void addItem(ServiceDAO service) {
    _items.add(service);
    notifyListeners();
  }

  void removeItem(ServiceDAO service) {
    _items.remove(service);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}