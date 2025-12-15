import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/category_utils.dart'; // Import utils

class ProductViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // New getter for grouped products
  Map<CategoryStyle, List<Product>> get groupedProducts {
    final Map<CategoryStyle, List<Product>> grouped = {};

    for (var product in _products) {
      final style = CategoryUtils.getStyle(product.category);
      if (!grouped.containsKey(style)) {
        grouped[style] = [];
      }
      grouped[style]!.add(product);
    }
    
    // Optional: Sort categories by a predefined order or just let map order stand?
    // Dart maps preserve insertion order, but keys here are getting added dynamically.
    // We can rely on basic iteration for now.
    return grouped;
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _apiService.getProducts();
    } catch (e) {
      _errorMessage = 'Error loading products: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(String name, String category, int quantity) async {
    final newProduct = Product(
      name: name,
      category: category,
      quantity: quantity,
    );

    try {
      final createdProduct = await _apiService.createProduct(newProduct);
      _products.add(createdProduct);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to add product: $e';
      notifyListeners();
    }
  }

  Future<void> editProduct(Product product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return;

    final oldProduct = _products[index];
    
    // Optimistic Update
    _products[index] = product;
    notifyListeners();

    try {
      await _apiService.updateProduct(product);
    } catch (e) {
      // Revert
      _products[index] = oldProduct;
      _errorMessage = 'Failed to edit product: $e';
      notifyListeners();
    }
  }

  Future<void> updateQuantity(Product product, int change) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return;

    final oldQuantity = product.quantity;
    final newQuantity = oldQuantity + change;

    if (newQuantity < 0) return; // Prevent negative quantity

    // Optimistic Update
    _products[index].quantity = newQuantity;
    notifyListeners();

    try {
        await _apiService.updateProduct(_products[index]);
    } catch (e) {
      // Revert on failure
      _products[index].quantity = oldQuantity;
      _errorMessage = 'Failed to update quantity: $e';
      notifyListeners();
    }
  }

  Future<void> deleteProduct(int id) async {
     // Optimistic delete
    final index = _products.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final deletedProduct = _products[index];
    _products.removeAt(index);
    notifyListeners();

    try {
      await _apiService.deleteProduct(id);
    } catch (e) {
      // Revert on failure
      _products.insert(index, deletedProduct);
      _errorMessage = 'Failed to delete product: $e';
      notifyListeners();
    }
  }
}

