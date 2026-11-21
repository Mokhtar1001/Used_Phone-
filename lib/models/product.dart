import 'condition_item.dart';
import 'product_overview.dart';

class Product {
  final String id;
  final String? categoryId;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final double price;
  final String? condition;
  final String? brand;
  final String? storage;
  final String? color;
  final String status;
  final DateTime createdAt;
  final DateTime? soldAt;
  final int viewsCount;
  final List<String> images;

  /// مدة الضمان بالشهور (الافتراضي 3 شهور)
  final int warrantyMonths;

  /// نسبة صحة البطارية % (للآيفون بس)
  final int? batteryHealth;

  /// الرام بالجيجا (لسامسونج بس)
  final int? ramGb;

  /// الـ Overview اللي الأدمن بيكتبه للمنتج (اختياري)
  final ProductOverview? overview;

  /// السعر الأصلي/قبل الخصم (بيظهر مشطوب جنب السعر لو أكبر من السعر الحالي)
  final double? originalPrice;

  /// تفاصيل الحالة: Screen / Back / Sides ... (الأدمن بيكتبها)
  final List<ConditionItem> conditionBreakdown;

  /// منتج بالكمية (باور بانك، كابلات...). false = قطعة واحدة زي الموبايلات.
  final bool soldByQuantity;

  /// الكمية في المخزون (بتتحسب بس لو [soldByQuantity])
  final int quantity;

  /// نوع الاكسسوار: null = موبايل | 'cable' | 'power_bank'
  final String? accessoryType;
  static const accessoryCable = 'cable';
  static const accessoryPowerBank = 'power_bank';

  /// نوع الكابل (مفتاح من [cableConnectors]) وطوله بالمتر
  final String? cableConnector;
  final double? cableLengthM;

  /// الباور بانك: السعة (mAh) وقدرة الشحن (واط)
  final int? capacityMah;
  final double? outputWatts;

  /// أنواع الكابلات: المفتاح -> (إنجليزي، عربي)
  static const Map<String, (String, String)> cableConnectors = {
    'usb_c_to_usb_c': ('USB-C to USB-C', 'USB-C إلى USB-C'),
    'usb_c_to_lightning': ('USB-C to Lightning', 'USB-C إلى Lightning'),
    'usb_a_to_usb_c': ('USB-A to USB-C', 'USB-A إلى USB-C'),
    'usb_a_to_lightning': ('USB-A to Lightning', 'USB-A إلى Lightning'),
    'usb_a_to_micro': ('USB-A to Micro-USB', 'USB-A إلى Micro-USB'),
  };

  bool get isAccessory => accessoryType != null;

  Product({
    required this.id,
    this.categoryId,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.price,
    this.condition,
    this.brand,
    this.storage,
    this.color,
    required this.status,
    required this.createdAt,
    this.soldAt,
    this.viewsCount = 0,
    this.images = const [],
    this.warrantyMonths = 3,
    this.batteryHealth,
    this.ramGb,
    this.overview,
    this.originalPrice,
    this.conditionBreakdown = const [],
    this.soldByQuantity = false,
    this.quantity = 1,
    this.accessoryType,
    this.cableConnector,
    this.cableLengthM,
    this.capacityMah,
    this.outputWatts,
  });

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String description(bool isArabic) => (isArabic ? descriptionAr : descriptionEn) ?? '';
  /// "3 months" / "3 شهور"
  String warrantyLabel(bool isArabic) {
    final m = warrantyMonths;
    if (isArabic) {
      if (m == 1) return 'شهر';
      if (m == 2) return 'شهرين';
      if (m >= 3 && m <= 10) return '$m شهور';
      return '$m شهر';
    }
    return '$m ${m == 1 ? 'month' : 'months'}';
  }

  String get mainImage => images.isNotEmpty ? images.first : '';

  /// تحويل الـ condition (excellent/good/fair) لحرف Grade مختصر (A/B/C) لعرضه في البادچ
  String? get gradeLetter {
    switch (condition) {
      case 'excellent':
        return 'A';
      case 'good':
        return 'B';
      case 'fair':
        return 'C';
      default:
        return condition != null && condition!.isNotEmpty ? condition![0].toUpperCase() : null;
    }
  }

  /// الاسم المعروض للحالة بالكامل (للفلاتر وتفاصيل المنتج)
  String conditionLabel(bool isArabic) {
    switch (condition) {
      case 'excellent':
        return isArabic ? 'ممتازة (Grade A)' : 'Excellent (Grade A)';
      case 'good':
        return isArabic ? 'جيدة (Grade B)' : 'Good (Grade B)';
      case 'fair':
        return isArabic ? 'مقبولة (Grade C)' : 'Fair (Grade C)';
      default:
        return condition ?? '';
    }
  }

  /// أقصى كمية ينفع العميل يطلبها: المخزون للاكسسوار، و1 للموبايل
  int get maxOrderQuantity => soldByQuantity ? quantity : 1;

  /// المنتج ينفع يتشرى دلوقتي؟ (متاح، ولو بالكمية لازم يكون فيه مخزون)
  bool get isAvailable => status == 'available' && (!soldByQuantity || quantity > 0);

  /// اكسسوار خلص من المخزون
  bool get isOutOfStock => soldByQuantity && quantity <= 0;

  /// مخزون قليل (بنظهر "باقي X بس")
  bool get isLowStock => soldByQuantity && quantity > 0 && quantity <= 5;

  factory Product.fromJson(Map<String, dynamic> json) {
    final imagesJson = json['product_images'] as List<dynamic>? ?? [];
    final images = imagesJson.map((e) => e['image_url'] as String).toList();

    return Product(
      id: json['id'],
      categoryId: json['category_id'],
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      price: (json['price'] as num).toDouble(),
      condition: json['condition'],
      brand: json['brand'],
      storage: json['storage'],
      color: json['color'],
      status: json['status'] ?? 'available',
      createdAt: DateTime.parse(json['created_at']),
      soldAt: json['sold_at'] != null ? DateTime.parse(json['sold_at']) : null,
      viewsCount: json['views_count'] ?? 0,
      images: images,
      warrantyMonths: (json['warranty_months'] as num?)?.toInt() ?? 3,
      batteryHealth: (json['battery_health'] as num?)?.toInt(),
      ramGb: (json['ram_gb'] as num?)?.toInt(),
      overview: ProductOverview.fromJson(json['overview']),
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      conditionBreakdown: ConditionItem.listFromJson(json['condition_breakdown']),
      soldByQuantity: json['sold_by_quantity'] == true,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      accessoryType: json['accessory_type'],
      cableConnector: json['cable_connector'],
      cableLengthM: (json['cable_length_m'] as num?)?.toDouble(),
      capacityMah: (json['capacity_mah'] as num?)?.toInt(),
      outputWatts: (json['output_watts'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'category_id': categoryId,
        'name_ar': nameAr,
        'name_en': nameEn,
        'description_ar': descriptionAr,
        'description_en': descriptionEn,
        'price': price,
        'condition': condition,
        'brand': brand,
        'storage': storage,
        'color': color,
        'status': status,
        'warranty_months': warrantyMonths,
        // بنبعتهم دايمًا (حتى لو null) عشان لو الأدمن غيّر نوع المنتج أو مسح القيمة، القيمة القديمة تتصفّر
        'battery_health': batteryHealth,
        'ram_gb': ramGb,
        'overview': overview?.toJson(),
        'original_price': originalPrice,
        'condition_breakdown': conditionBreakdown.map((e) => e.toJson()).toList(),
        'sold_by_quantity': soldByQuantity,
        'quantity': soldByQuantity ? quantity : 1,
        'accessory_type': accessoryType,
        'cable_connector': cableConnector,
        'cable_length_m': cableLengthM,
        'capacity_mah': capacityMah,
        'output_watts': outputWatts,
      };
}