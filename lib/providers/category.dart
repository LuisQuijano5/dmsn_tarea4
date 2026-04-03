import 'package:flutter/material.dart';

class CategoryProvider with ChangeNotifier {
  int _selectedCategoryId = 0; 

  int get selectedCategoryId => _selectedCategoryId;

  void selectCategory(int id) {
    _selectedCategoryId = id;
    notifyListeners();
  }
}