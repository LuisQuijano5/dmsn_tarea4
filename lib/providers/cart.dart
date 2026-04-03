import 'package:flutter/material.dart';
import 'package:tarea4/data/models/service.dart';

class CartItem {
  final ServiceDAO service;
  int quantity;

  CartItem({required this.service, required this.quantity});
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount {
    return _items.fold(0.0, (sum, item) => sum + ((item.service.unPrice ?? 0.0) * item.quantity));
  }

  void addItem(ServiceDAO service, int quantity) {
    final index = _items.indexWhere((item) => item.service.id == service.id);
    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(service: service, quantity: quantity));
    }
    notifyListeners();
  }

  void updateQuantity(ServiceDAO service, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(service);
      return;
    }
    final index = _items.indexWhere((item) => item.service.id == service.id);
    if (index >= 0) {
      _items[index].quantity = newQuantity;
      notifyListeners();
    }
  }

  void removeItem(ServiceDAO service) {
    _items.removeWhere((item) => item.service.id == service.id);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  bool isInCart(ServiceDAO service) {
    return _items.any((item) => item.service.id == service.id);
  }
}