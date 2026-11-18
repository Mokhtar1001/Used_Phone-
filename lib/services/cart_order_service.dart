import 'package:supabase_flutter/supabase_flutter.dart';

/// منتجات في السلة بقت مش متاحة بالكمية المطلوبة.
/// [available]: ID المنتج ← الكمية المتاحة فعلًا دلوقتي (0 = اتباع/اتحجز/خلص).
class UnavailableProductsException implements Exception {
  final Map<String, int> available;
  UnavailableProductsException(this.available);
}

/// كود الخصم مش صالح: promo_invalid / promo_expired / promo_min_subtotal
class PromoException implements Exception {
  final String reason;
  PromoException(this.reason);
}

/// العنوان مش موجود أو مش بتاع العميل (address_required)
class AddressRequiredException implements Exception {}

class CartOrderResult {
  final String? orderNumber; // مثال: MRC-1001
  final double subtotal;
  final double discount;
  final double total;
  const CartOrderResult({this.orderNumber, required this.subtotal, required this.discount, required this.total});
}

/// إتمام طلب السلة وكود الخصم. الحساب كله على السيرفر (supabase/migration_cart_checkout.sql).
class CartOrderService {
  final _client = Supabase.instance.client;

  static PromoException? _promoError(String message) {
    for (final r in const ['promo_invalid', 'promo_expired', 'promo_min_subtotal']) {
      if (message.contains(r)) return PromoException(r);
    }
    return null;
  }

  /// بيرجّع قيمة الخصم، أو بيرمي [PromoException]
  Future<double> validatePromo(String code, double subtotal) async {
    try {
      final result = await _client.rpc('validate_promo', params: {'p_code': code, 'p_subtotal': subtotal});
      return (result as num).toDouble();
    } on PostgrestException catch (e) {
      throw _promoError(e.message) ?? e;
    }
  }

  /// بيسجل الطلب ويحجز المنتجات. بيرمي [UnavailableProductsException] أو [PromoException] أو [AddressRequiredException].
  Future<CartOrderResult> placeOrder({
    required List<({String id, int quantity})> items,
    required String zone,
    required String addressId,
    String? promo,
  }) async {
    try {
      final result = await _client.rpc('place_cart_order', params: {
        'p_items': [for (final i in items) {'product_id': i.id, 'quantity': i.quantity}],
        'p_zone': zone,
        'p_address_id': addressId,
        'p_promo': (promo == null || promo.isEmpty) ? null : promo,
      });
      final map = Map<String, dynamic>.from(result as Map);
      return CartOrderResult(
        orderNumber: map['order_number']?.toString(),
        subtotal: (map['subtotal'] as num).toDouble(),
        discount: (map['discount'] as num).toDouble(),
        total: (map['total'] as num).toDouble(),
      );
    } on PostgrestException catch (e) {
      if (e.message.contains('address_required')) throw AddressRequiredException();
      final idx = e.message.indexOf('unavailable:');
      if (idx >= 0) {
        // الشكل: unavailable:<id>=<المتاح>,<id>=<المتاح>
        final available = <String, int>{};
        for (final part in e.message.substring(idx + 'unavailable:'.length).split(',')) {
          final kv = part.trim().split('=');
          if (kv.first.isEmpty) continue;
          available[kv.first] = kv.length > 1 ? (int.tryParse(kv[1]) ?? 0) : 0;
        }
        throw UnavailableProductsException(available);
      }
      throw _promoError(e.message) ?? e;
    }
  }
}
