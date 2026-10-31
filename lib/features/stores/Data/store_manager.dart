class StoreManager {
  // القائمة الأساسية للمتاجر المشتركة
  static final List sharedStores = [
    {'name': 'بقالة الاخوين', 'category': 'groceries'},
    {'name': 'مطعم يونايتد', 'category': 'restaurants'},
    {'name': 'صيدلية الحريري', 'category': 'pharmacy'},
  ];

  // قائمة المحافظات ومدن التوصيل المتاحة
  static final List sharedLocations = [
    {'governorate': 'لحج', 'city': 'الحوطة'},
    {'governorate': 'عدن', 'city': 'كريتر'},
    {'governorate': 'عدن', 'city': 'المنصورة'},
    {'governorate': 'تعز', 'city': 'الباب المرتفع'},
    {'governorate': 'صنعاء', 'city': 'السبعين'},
    {'governorate': 'الضالع', 'city': 'قعطبة'},
  ];

  // دالة لإضافة متجر جديد
  static void addStore(String name, String categoryArabic) {
    String categoryId = 'groceries';
    if (categoryArabic == 'مطاعم') categoryId = 'restaurants';
    if (categoryArabic == 'صيدلية') categoryId = 'pharmacy';
    if (categoryArabic == 'إلكترونيات') categoryId = 'electronics';

    sharedStores.add({
      'name': name,
      'category': categoryId,
    });
  }

  // دالة لحذف متجر
  static void removeStore(int index) {
    if (index >= 0 && index < sharedStores.length) {
      sharedStores.removeAt(index);
    }
  }

  // دالة لإضافة محافظة ومدينتها لتغطية الخدمة
  static void addLocation(String governorate, String city) {
    if (governorate.isNotEmpty && city.isNotEmpty) {
      sharedLocations.add({
        'governorate': governorate,
        'city': city,
      });
    }
  }

  // دالة لحذف موقع توصيل
  static void removeLocation(int index) {
    if (index >= 0 && index < sharedLocations.length) {
      sharedLocations.removeAt(index);
    }
  }
}