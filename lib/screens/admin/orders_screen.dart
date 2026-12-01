import 'package:flutter/material.dart';
import '../../core/egypt_districts.dart';
import '../../core/egypt_governorates.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/locale_provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _client = Supabase.instance.client;

  /// كل عنصر = فاتورة واحدة (مجموعة صفوف لها نفس order_number)
  List<List<Map<String, dynamic>>> _invoices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await _client
        .from('orders')
        .select('*, products(name_ar, name_en), profiles!orders_customer_id_fkey(full_name, phone)')
        .order('created_at', ascending: false);

    // تجميع الصفوف في فواتير حسب order_number (والترتيب بيفضل من الأحدث للأقدم)
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final row in List<Map<String, dynamic>>.from(data)) {
      final key = (row['order_number'] ?? row['id']).toString();
      groups.putIfAbsent(key, () => []).add(row);
    }

    setState(() {
      _invoices = groups.values.toList();
      _isLoading = false;
    });
  }

  /// تغيير حالة الفاتورة كلها: بنحدّث كل صفوفها مع بعض، والـ trigger (orders_stock_sync)
  /// بيظبط المخزون/حالة كل منتج لوحده. لو منتج واحد مينفعش، العملية كلها بتتلغي.
  Future<void> _updateStatus(List<Map<String, dynamic>> invoice, String newStatus) async {
    final first = invoice.first;
    try {
      final query = _client.from('orders').update({'status': newStatus});
      if (first['order_number'] != null) {
        await query.eq('order_number', first['order_number']);
      } else {
        await query.eq('id', first['id']);
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        final isArabic = context.read<LocaleProvider>().isArabic;
        final msg = e.message.contains('insufficient_stock') || e.message.contains('product_unavailable')
            ? (isArabic ? 'مينفعش: منتج أو أكتر مبقاش متاح' : 'Not possible: one or more products are no longer available')
            : (isArabic ? 'حصل خطأ، حاول تاني' : 'Something went wrong, please try again');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
    _load();
  }

  /// عنوان الشحن المحفوظ مع الطلب (نسخة وقت الشراء): التفاصيل، الحي، المحافظة
  String _addressLine(dynamic raw, bool isArabic) {
    if (raw is! Map) return '';
    final gov = (raw['governorate'] ?? '').toString();
    final district = (raw['district'] ?? '').toString();
    return [
      (raw['details'] ?? '').toString(),
      if (district.isNotEmpty) districtLabel(gov, district, isArabic),
      if (gov.isNotEmpty) governorateLabel(gov, isArabic),
    ].where((e) => e.trim().isNotEmpty).join('، ');
  }

  String _zoneLabel(String? zone, bool isArabic) {
    switch (zone) {
      case 'cairo':
        return isArabic ? 'داخل القاهرة' : 'Inside Cairo';
      case 'outside':
        return isArabic ? 'خارج القاهرة' : 'Outside Cairo';
      default:
        return '';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'failed':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  num _sum(List<Map<String, dynamic>> rows, String key) =>
      rows.fold<num>(0, (s, r) => s + ((r[key] as num?) ?? 0));

  Widget _moneyRow(String label, String value, {bool bold = false, Color? color}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 15 : 13, color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }

  Widget _invoiceCard(List<Map<String, dynamic>> invoice, bool isArabic) {
    final first = invoice.first;
    final customer = first['profiles'];
    final money = NumberFormat.decimalPattern();
    final egp = isArabic ? 'ج.م' : 'EGP';

    final statuses = invoice.map((r) => r['status'] as String).toSet();
    final status = statuses.length == 1 ? statuses.first : 'mixed';

    final total = _sum(invoice, 'amount');
    final discount = _sum(invoice, 'discount_amount');
    final subtotal = total + discount;
    final unitsCount = invoice.fold<int>(0, (s, r) => s + ((r['quantity'] as num?)?.toInt() ?? 1));
    final createdAt = DateTime.tryParse('${first['created_at']}')?.toLocal();
    final address = _addressLine(first['shipping_address'], isArabic);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس الفاتورة: الرقم + التاريخ + الحالة
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        first['order_number']?.toString() ?? (isArabic ? 'طلب' : 'Order'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (createdAt != null)
                        Text(DateFormat('d MMM yyyy, h:mm a').format(createdAt),
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) => _updateStatus(invoice, v),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'pending', child: Text(isArabic ? 'قيد الانتظار' : 'Pending')),
                    PopupMenuItem(value: 'paid', child: Text(isArabic ? 'تم الدفع' : 'Paid')),
                    PopupMenuItem(value: 'failed', child: Text(isArabic ? 'فشل' : 'Failed')),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(status, style: TextStyle(color: _statusColor(status), fontSize: 11)),
                        const SizedBox(width: 2),
                        Icon(Icons.arrow_drop_down, size: 14, color: _statusColor(status)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // العميل والعنوان
            Text('${customer?['full_name'] ?? ''} • ${customer?['phone'] ?? ''}'),
            if (first['delivery_zone'] != null)
              Text(
                _zoneLabel(first['delivery_zone'] as String?, isArabic),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            if (address.isNotEmpty) Text(address, style: const TextStyle(fontSize: 12)),

            const Divider(height: 20),

            // المنتجات
            for (final row in invoice)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${isArabic ? (row['products']?['name_ar'] ?? '') : (row['products']?['name_en'] ?? '')}'
                        '${((row['quantity'] ?? 1) as num) > 1 ? '  ×${row['quantity']}' : ''}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${money.format(((row['amount'] as num?) ?? 0) + ((row['discount_amount'] as num?) ?? 0))} $egp',
                    ),
                  ],
                ),
              ),

            const Divider(height: 20),

            // الإجماليات
            if (invoice.length > 1 || discount > 0)
              _moneyRow(
                isArabic ? 'المجموع الفرعي ($unitsCount قطعة)' : 'Subtotal ($unitsCount items)',
                '${money.format(subtotal)} $egp',
              ),
            if (discount > 0)
              _moneyRow(
                '${isArabic ? 'خصم' : 'Discount'}${first['promo_code'] != null ? ' (${first['promo_code']})' : ''}',
                '− ${money.format(discount)} $egp',
                color: Colors.green.shade700,
              ),
            _moneyRow(isArabic ? 'الإجمالي' : 'Total', '${money.format(total)} $egp', bold: true),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;

    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'الطلبات' : 'Orders'), automaticallyImplyLeading: false),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _invoices.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      Center(child: Text(isArabic ? 'لا يوجد طلبات بعد' : 'No orders yet')),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _invoices.length,
                    itemBuilder: (context, i) => _invoiceCard(_invoices[i], isArabic),
                  ),
      ),
    );
  }
}