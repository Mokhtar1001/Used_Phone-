import '../core/egypt_districts.dart';
import '../core/egypt_governorates.dart';

/// عنوان توصيل للعميل (لحد عنوانين). المحافظة (القاهرة/الجيزة حاليًا) ← الحي ← العنوان بالتفصيل.
class Address {
  final String? id;
  final String label;
  final String governorate; // بالإنجليزي: Cairo / Giza
  final String district; // الحي، بالإنجليزي زي ما هو في egypt_districts.dart
  final String details; // الشارع، العمارة، الدور، الشقة، علامة مميزة

  const Address({
    this.id,
    this.label = 'Home',
    required this.governorate,
    required this.district,
    required this.details,
  });

  factory Address.fromJson(Map<dynamic, dynamic> json) => Address(
        id: json['id']?.toString(),
        label: (json['label'] ?? 'Home').toString(),
        governorate: (json['governorate'] ?? '').toString(),
        district: (json['district'] ?? '').toString(),
        details: (json['details'] ?? '').toString(),
      );

  /// بدون id و user_id (بيتضافوا وقت الحفظ)
  Map<String, dynamic> toJson() => {
        'label': label,
        'governorate': governorate,
        'district': district,
        'details': details,
      };

  /// القاهرة والجيزة = "Inside Cairo" في السلة
  bool get isGreaterCairo => governorate == 'Cairo' || governorate == 'Giza';

  /// سطر واحد للعرض: العنوان بالتفصيل، الحي، المحافظة
  String summary(bool isArabic) => [
        details,
        districtLabel(governorate, district, isArabic),
        governorateLabel(governorate, isArabic),
      ].where((e) => e.trim().isNotEmpty).join('، ');
}
