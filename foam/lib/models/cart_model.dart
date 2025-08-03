import 'package:flutter/material.dart';

class CartModel extends ChangeNotifier {
  final List<Map> _cart = [];
  List<Map> get cart => _cart;
  int get count => _cart.length;

  void add(Map product) {
    _cart.add(product);
    notifyListeners();
  }

  void remove(Map product) {
    _cart.remove(product);
    notifyListeners();
  }

  double get total => _cart.fold(
      0, (sum, item) => sum + (item['price'] is num ? item['price'] : 0));
}
