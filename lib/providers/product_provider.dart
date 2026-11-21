import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final _service = ProductService();

  List<Product> _products = [];
  List<ProductCategory> _categories = [];
  String? _selectedCategoryId;
  String _searchQuery = '';
  double? _minPrice;
  double? _maxPrice;
  String? _condition;
  int? _minRamGb;
  bool _isLoading = false;
  bool _hasError = false;

  // الاكسسوارات (كابلات + باور بانك): بتتحمل مرة واحدة، والفلترة بالنوع بتتم محليًا
  List<Product> _accessories = [];
  String? _accessoryType; // null = الكل | 'cable' | 'power_bank'
  bool _accessoriesLoading = false;
  bool _accessoriesError = false;

  /// true => قايمة المنتجات (products) فيها موبايلات بس. الهوم بيفعّلها، والأدمن بيشوف كل حاجة.
  bool phonesOnly = false;

  Timer? _searchDebounce;
  int _requestId = 0; // رقم آخر طلب - عشان نتجاهل أي رد قديم وصل متأخر

  List<Product> get products => _products;
  List<ProductCategory> get categories => _categories;

  List<Product> get allAccessories => _accessories;
  String? get accessoryType => _accessoryType;
  bool get accessoriesLoading => _accessoriesLoading;
  bool get accessoriesError => _accessoriesError;
  List<Product> get accessories =>
      _accessoryType == null ? _accessories : _accessories.where((p) => p.accessoryType == _accessoryType).toList();

  String? get selectedCategoryId => _selectedCategoryId;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  String? get condition => _condition;
  int? get minRamGb => _minRamGb;

  /// فيه أي فلتر شغال؟ (للأيقونة)
  bool get hasActiveFilters => _minPrice != null || _maxPrice != null || _condition != null || _minRamGb != null;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  Future<void> loadCategories() async {
    _categories = await _service.getCategories();
    notifyListeners();
  }

  Future<void> loadProducts({String? statusFilter}) async {
    final requestId = ++_requestId;
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      final result = await _service.getProducts(
        categoryId: _selectedCategoryId,
        searchQuery: _searchQuery,
        status: statusFilter,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        condition: _condition,
        minRamGb: _minRamGb,
        phonesOnly: phonesOnly,
      );
      // لو فيه طلب أحدث اتبعت وإحنا مستنيين، رد الطلب ده قديم - نتجاهله
      if (requestId != _requestId) return;
      _products = result;
    } catch (e) {
      if (requestId != _requestId) return;
      _hasError = true;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAccessories() async {
    _accessoriesLoading = true;
    _accessoriesError = false;
    notifyListeners();
    try {
      _accessories = await _service.getProducts(accessoriesOnly: true);
    } catch (e) {
      _accessoriesError = true;
    }
    _accessoriesLoading = false;
    notifyListeners();
  }

  void setAccessoryType(String? type) {
    _accessoryType = type;
    notifyListeners();
  }

  /// يطبّق كل الفلاتر مرة واحدة (طلب واحد للداتابيز بدل واحد لكل فلتر)
  void applyFilters({double? minPrice, double? maxPrice, String? condition, int? minRamGb}) {
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _condition = condition;
    _minRamGb = minRamGb;
    loadProducts();
  }

  void clearFilters() => applyFilters();

  void setPriceRange(double? min, double? max) {
    _minPrice = min;
    _maxPrice = max;
    loadProducts();
  }

  void setCondition(String? condition) {
    _condition = condition;
    loadProducts();
  }

  void setCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    loadProducts();
  }

  /// البحث بيتم في الداتابيز (Supabase) مش في التطبيق.
  /// بنستنى 350ms بعد آخر حرف قبل ما نبعت الطلب، عشان مانبعتش طلب لكل حرف.
  void search(String query) {
    final q = query.trim();
    if (q == _searchQuery) return;
    _searchQuery = q;

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), loadProducts);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> deleteProduct(String id) async {
    await _service.deleteProduct(id);
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<void> updateStatus(String id, String status) async {
    await _service.updateProductStatus(id, status);
    await loadProducts();
  }
}