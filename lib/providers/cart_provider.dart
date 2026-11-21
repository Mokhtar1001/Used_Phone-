import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../core/analytics.dart';

/// سلة المشتريات.
/// - الموبايل قطعة واحدة (الكمية دايمًا 1).
/// - الاكسسوار بالكمية (باور بانك، كابلات...): العميل يختار الكمية لحد المخزون المتاح.
/// بتتحفظ (ID + الكمية بس) على الجهاز، وبتتحدّث من الداتابيز عند الفتح عشان نشيل أي منتج اتباع.
class CartProvider extends ChangeNotifier {
  static const _prefsKey = 'cart_items'; // "id:qty"
  static const _legacyKey = 'cart_product_ids'; // النسخة القديمة (IDs بس)

  final ProductService _service = ProductService();
  final List<Product> _items = [];
  final Map<String, int> _quantities = {};

  CartProvider() {
    _restore();
  }

  List<Product> get items => List.unmodifiable(_items);

  /// عدد القطع الكلي (بيتحسب بالكميات): للبادچ وسطر "Subtotal (n items)"
  int get count => _items.fold(0, (sum, p) => sum + quantityOf(p.id));

  double get total => _items.fold(0.0, (sum, p) => sum + p.price * quantityOf(p.id));

  bool contains(String productId) => _items.any((p) => p.id == productId);

  int quantityOf(String productId) => _quantities[productId] ?? 1;

  /// بيضيف المنتج. لو موجود بالفعل بيزوّد الكمية (لحد المخزون المتاح).
  Future<void> add(Product product, {int quantity = 1}) async {
    final max = product.maxOrderQuantity < 1 ? 1 : product.maxOrderQuantity;
    final index = _items.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _items[index] = product; // أحدث بيانات (المخزون)
      _quantities[product.id] = (quantityOf(product.id) + quantity).clamp(1, max).toInt();
    } else {
      _items.add(product);
      _quantities[product.id] = quantity.clamp(1, max).toInt();
    }
    notifyListeners();
    await _persist();
  }

  /// بيغيّر الكمية (لحد المخزون). كمية 0 أو أقل = إزالة من السلة.
  Future<void> setQuantity(String productId, int quantity) async {
    final index = _items.indexWhere((p) => p.id == productId);
    if (index < 0) return;
    if (quantity <= 0) return remove(productId);
    final max = _items[index].maxOrderQuantity < 1 ? 1 : _items[index].maxOrderQuantity;
    _quantities[productId] = quantity.clamp(1, max).toInt();
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String productId) async {
    _items.removeWhere((p) => p.id == productId);
    _quantities.remove(productId);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _items.clear();
    _quantities.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _items.map((p) => '${p.id}:${quantityOf(p.id)}').toList());
    await prefs.remove(_legacyKey);
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // "id:qty" (والنسخة القديمة اللي كانت IDs بس = كمية 1)
      final saved = <String, int>{};
      for (final entry in prefs.getStringList(_prefsKey) ?? const <String>[]) {
        final parts = entry.split(':');
        saved[parts.first] = parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1;
      }
      for (final id in prefs.getStringList(_legacyKey) ?? const <String>[]) {
        saved.putIfAbsent(id, () => 1);
      }
      if (saved.isEmpty) return;

      final products = await _service.getProductsByIds(saved.keys.toList());
      final byId = {for (final p in products) p.id: p};

      // نرجّع نفس ترتيب الإضافة، ونشيل المنتجات اللي اتباعت أو اتمسحت
      for (final id in saved.keys) {
        final p = byId[id];
        if (p != null && p.status != 'sold') {
          _items.add(p);
          final max = p.maxOrderQuantity < 1 ? 1 : p.maxOrderQuantity;
          _quantities[id] = saved[id]!.clamp(1, max).toInt();
        }
      }
      notifyListeners();
      if (_items.length != saved.length) await _persist();
    } catch (_) {
      // لو الاتصال فشل، السلة بتبدأ فاضية ومبنخسرش حاجة (القيم لسه محفوظة)
    }
  }
}
