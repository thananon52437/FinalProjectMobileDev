import 'package:pocketbase/pocketbase.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';

/// Service class for managing Product CRUD operations with Pocketbase
///
/// This service provides:
/// - Connection to Pocketbase server
/// - Fetch all products (with real-time updates)
/// - Fetch single product by ID
/// - Create new product
/// - Update existing product
/// - Delete product
///
/// Uses ChangeNotifier for state management with Provider
class ProductService extends ChangeNotifier {
  final PocketBase _pb;
  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  ProductService({String? baseUrl})
      : _pb = PocketBase(baseUrl ?? 'http://127.0.0.1:8090');

  // Getters
  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;
  PocketBase get pocketbase => _pb;

  /// Fetches all products from the 'products' collection
  /// Sorted by creation date (newest first)
  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final records = await _pb.collection('products').getFullList(
            sort: '-created',
          );

      _products = records.map((record) {
        return Product.fromJson(record.toJson());
      }).toList();

      _error = null;
    } catch (e) {
      _error = 'Failed to fetch products: $e';
      _products = [];
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches a single product by ID
  Future<Product?> getProduct(String id) async {
    try {
      final record = await _pb.collection('products').getOne(id);
      return Product.fromJson(record.toJson());
    } catch (e) {
      _error = 'Failed to fetch product: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Creates a new product in the database
  /// Returns the created Product or null if failed
  Future<Product?> createProduct(Product product) async {
    try {
      final record = await _pb.collection('products').create(
            body: product.toJson(),
          );

      final newProduct = Product.fromJson(record.toJson());
      _products.insert(0, newProduct); // Add to beginning of list
      notifyListeners();

      return newProduct;
    } catch (e) {
      _error = 'Failed to create product: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Updates an existing product in the database
  /// Returns the updated Product or null if failed
  Future<Product?> updateProduct(String id, Product product) async {
    try {
      final record = await _pb.collection('products').update(
            id,
            body: product.toJson(),
          );

      final updatedProduct = Product.fromJson(record.toJson());

      // Update in local list
      final index = _products.indexWhere((p) => p.id == id);
      if (index != -1) {
        _products[index] = updatedProduct;
        notifyListeners();
      }

      return updatedProduct;
    } catch (e) {
      _error = 'Failed to update product: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Deletes a product from the database
  /// Returns true if successful, false otherwise
  Future<bool> deleteProduct(String id) async {
    try {
      await _pb.collection('products').delete(id);

      // Remove from local list
      _products.removeWhere((p) => p.id == id);
      notifyListeners();

      return true;
    } catch (e) {
      _error = 'Failed to delete product: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  /// Subscribes to real-time updates for the products collection
  /// Automatically refreshes the product list when changes occur
  void subscribeToProducts() {
    _pb.collection('products').subscribe('*', (event) {
      debugPrint('Real-time update: ${event.action}');
      fetchProducts(); // Refresh the list on any change
    });
  }

  /// Unsubscribes from real-time updates
  void unsubscribeFromProducts() {
    _pb.collection('products').unsubscribe('*');
  }

  @override
  void dispose() {
    unsubscribeFromProducts();
    super.dispose();
  }
}
