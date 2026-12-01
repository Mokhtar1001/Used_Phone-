/// المحافظات المتاحة للتوصيل دلوقتي. الباقي بيظهر "قريبًا" ومش بيتختار.
/// لما تفتح محافظة جديدة: ضيفها هنا + حط أحياءها في [egyptDistricts] + عدّل شرط الـ check في migration_addresses.sql.
const Set<String> availableGovernorates = {'Cairo', 'Giza'};

typedef District = ({String en, String ar});

/// أحياء/مناطق القاهرة والجيزة (الاسم الإنجليزي هو القيمة المخزّنة، والعربي للعرض).
/// القايمة قابلة للتعديل: ضيف أو شيل أي منطقة.
const Map<String, List<District>> egyptDistricts = {
  'Cairo': [
    (en: 'Nasr City', ar: 'مدينة نصر'),
    (en: 'Heliopolis', ar: 'مصر الجديدة'),
    (en: 'New Cairo – First Settlement', ar: 'القاهرة الجديدة – التجمع الأول'),
    (en: 'New Cairo – Third Settlement', ar: 'القاهرة الجديدة – التجمع الثالث'),
    (en: 'New Cairo – Fifth Settlement', ar: 'القاهرة الجديدة – التجمع الخامس'),
    (en: 'Rehab City', ar: 'مدينة الرحاب'),
    (en: 'Madinaty', ar: 'مدينتي'),
    (en: 'El Shorouk', ar: 'الشروق'),
    (en: 'Badr City', ar: 'مدينة بدر'),
    (en: 'New Administrative Capital', ar: 'العاصمة الإدارية الجديدة'),
    (en: 'Maadi', ar: 'المعادي'),
    (en: 'Zahraa El Maadi', ar: 'زهراء المعادي'),    
    (en: 'Zamalek', ar: 'الزمالك'),
    (en: 'Downtown', ar: 'وسط البلد'),
    (en: 'Garden City', ar: 'جاردن سيتي'),
    (en: 'Abbasia', ar: 'العباسية'),
    (en: 'Shubra', ar: 'شبرا'),
    (en: 'Rod El Farag', ar: 'روض الفرج'),
    (en: 'El Sharabeya', ar: 'الشرابية'),
    (en: 'Hadayek El Qobba', ar: 'حدائق القبة'),
    (en: 'El Zeitoun', ar: 'الزيتون'),
    (en: 'El Matareya', ar: 'المطرية'),
    (en: 'Ain Shams', ar: 'عين شمس'),
    (en: 'El Marg', ar: 'المرج'),
    (en: 'El Salam', ar: 'السلام'),
    (en: 'El Nozha', ar: 'النزهة'),
    (en: 'New Nozha', ar: 'النزهة الجديدة'),
    (en: 'El Amiriya', ar: 'الأميرية'),
    (en: 'El Waili', ar: 'الوايلي'),
    (en: 'El Daher', ar: 'الظاهر'),
    (en: 'Zawya El Hamra', ar: 'الزاوية الحمراء'),
    (en: 'Abdeen', ar: 'عابدين'),
    (en: 'El Azbakeya', ar: 'الأزبكية'),
    (en: 'El Mosky', ar: 'الموسكي'),
    (en: 'Bab El Shaaria', ar: 'باب الشعرية'),
    (en: 'Bulaq', ar: 'بولاق'),
    (en: 'El Gamaliya', ar: 'الجمالية'),
    (en: 'El Darb El Ahmar', ar: 'الدرب الأحمر'),
    (en: 'El Khalifa', ar: 'الخليفة'),
    (en: 'El Moqattam', ar: 'المقطم'),
    (en: 'El Sayeda Zeinab', ar: 'السيدة زينب'),
    (en: 'Old Cairo', ar: 'مصر القديمة'),
    (en: 'Manshiyet Nasser', ar: 'منشأة ناصر'),
    (en: 'El Basatin', ar: 'البساتين'),
    (en: 'Dar El Salam', ar: 'دار السلام'),
    (en: 'El Maasara', ar: 'المعصرة'),
    (en: 'Helwan', ar: 'حلوان'),
    (en: 'Tora', ar: 'طرة'),
    (en: '15th of May City', ar: 'مدينة 15 مايو'),
    (en: 'El Katameya', ar: 'القطامية'),
    (en: 'El Sahel', ar: 'الساحل'),
  ],
  'Giza': [
    (en: 'Dokki', ar: 'الدقي'),
    (en: 'Mohandessin', ar: 'المهندسين'),
    (en: 'Agouza', ar: 'العجوزة'),
    (en: 'Giza', ar: 'الجيزة'),
    (en: 'Haram', ar: 'الهرم'),
    (en: 'Faisal', ar: 'فيصل'),
    (en: 'Omraneya', ar: 'العمرانية'),
    (en: 'Boulaq El Dakrour', ar: 'بولاق الدكرور'),
    (en: 'Imbaba', ar: 'إمبابة'),
    (en: 'Warraq', ar: 'الوراق'),
    (en: 'Kit Kat', ar: 'الكيت كات'),
    (en: 'Sheikh Zayed City', ar: 'الشيخ زايد'),
    (en: '6th of October City', ar: 'مدينة 6 أكتوبر'),
    (en: 'Hadayek October', ar: 'حدائق أكتوبر'),
    (en: 'Hadayek El Ahram', ar: 'حدائق الأهرام'),
    (en: 'Ard El Lewa', ar: 'أرض اللواء'),
    (en: 'Sakiat Mekki', ar: 'ساقية مكي'),
    (en: 'Bashtil', ar: 'بشتيل'),
    (en: 'Abu El Nomros', ar: 'أبو النمرس'),
    (en: 'El Hawamdeya', ar: 'الحوامدية'),
    (en: 'El Badrashin', ar: 'البدرشين'),
    (en: 'Kerdasa', ar: 'كرداسة'),
    (en: 'Ossim', ar: 'أوسيم'),
    (en: 'Mit Okba', ar: 'ميت عقبة'),
    (en: 'El Ayat', ar: 'العياط'),
    (en: 'El Saf', ar: 'الصف'),
    (en: 'Atfih', ar: 'أطفيح'),
    (en: 'Manshiyet El Qanater', ar: 'منشأة القناطر'),
  ],
};

/// اسم الحي للعرض (عربي/إنجليزي) من القيمة المخزّنة
String districtLabel(String governorate, String en, bool isArabic) {
  if (!isArabic) return en;
  for (final d in egyptDistricts[governorate] ?? const <District>[]) {
    if (d.en == en) return d.ar;
  }
  return en;
}
