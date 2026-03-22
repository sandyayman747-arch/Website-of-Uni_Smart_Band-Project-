
import 'package:flutter/material.dart';

class LanguageProvider with ChangeNotifier {
  bool _isArabic = true;

  bool get isArabic => _isArabic;

  void toggleLanguage(bool value) {
    _isArabic = value;
    notifyListeners();
  }

  String get(String key) {
    Map<String, Map<String, String>> localizedValues = {
      'dashboard': {'ar': 'لوحة التحكم', 'en': 'Dashboard'},
      'attendance': {'ar': 'الحضور والغياب', 'en': 'Attendance'},
      'canteen': {'ar': 'نواقص الكانتين', 'en': 'Canteen Stock'},
      'recharge': {'ar': 'شحن المحفظة', 'en': 'Wallet Recharge'},
      'notifications': {'ar': 'التنبيهات', 'en': 'Notifications'},
      'reports': {'ar': 'التقارير المالية', 'en': 'Financial Reports'},
      'staff': {'ar': 'الموظفين', 'en': 'Staff/Teachers'},
      'support': {'ar': 'الدعم الفني', 'en': 'Support'},
      'settings': {'ar': 'الإعدادات', 'en': 'Settings'},
      'logout': {'ar': 'تسجيل الخروج', 'en': 'Logout'},

      // صفحة الحضور (Attendance)
      'attendance_title': {'ar': 'سجل الحضور اللحظي (RFID)', 'en': 'Real-time Attendance Record (RFID)'},
      'student_name': {'ar': 'طالب رقم', 'en': 'Student No.'},
      'main_gate': {'ar': 'بوابة المبنى الرئيسي', 'en': 'Main Building Gate'},
      'entry': {'ar': 'دخول', 'en': 'Entry'},

      // صفحة الكانتين (Canteen)
      'canteen_title': {'ar': 'إدارة المنتجات', 'en': 'Product Management'},
      'chicken_sandwich': {'ar': 'ساندوتش دجاج', 'en': 'Chicken Sandwich'},
      'apple_juice': {'ar': 'عصير تفاح', 'en': 'Apple Juice'},
      'croissant': {'ar': 'كرواسون', 'en': 'Croissant'},
      'water': {'ar': 'مياه معدنية', 'en': 'Mineral Water'},
      'stock_label': {'ar': 'المخزون:', 'en': 'Stock:'},
      'price_unit': {'ar': 'ج.م', 'en': 'EGP'},

      // صفحة التقارير المالية
      'reports_title': {'ar': 'التقارير المالية والمبيعات', 'en': 'Financial & Sales Reports'},
      'reports_sub': {'ar': 'هنا سيتم عرض الرسوم البيانية للمبيعات والشحن', 'en': 'Sales and recharge charts will be displayed here'},

      // صفحة التنبيهات
      'notif_title': {'ar': 'إرسال تنبيهات لأولياء الأمور', 'en': 'Send Parent Notifications'},
      'notif_sub': {'ar': 'هنا سيتم إضافة واجهة إرسال الرسائل SMS', 'en': 'SMS or Notifications interface will be added here'},

      // صفحة الموظفين
      'staff_title': {'ar': 'إدارة شؤون الموظفين والمدرسين', 'en': 'Staff & Teachers Management'},
      'staff_sub': {'ar': 'قائمة المدرسين ومتابعة حضورهم عبر الـ RFID', 'en': 'Teachers list and RFID attendance tracking'},
      'total_products': {'ar': 'إجمالي المنتجات', 'en': 'Total Products'},
      'out_of_stock': {'ar': 'نفد من المخزن', 'en': 'Out of Stock'},
      'low_stock_warn': {'ar': 'مخزون منخفض', 'en': 'Low Stock'},
      'product_name': {'ar': 'اسم المنتج', 'en': 'Product Name'},
      'price': {'ar': 'السعر', 'en': 'Price'},
      'actions': {'ar': 'الإجراءات', 'en': 'Actions'},
      'ai_analysis': {'ar': 'تحليل الذكاء الاصطناعي', 'en': 'AI Analytics'},
      'stock_prediction': {'ar': 'توقع الاستهلاك', 'en': 'Stock Prediction'},
      'recommendation': {'ar': 'التوصية', 'en': 'Recommendation'},
      'order_more': {'ar': 'اطلب المزيد فوراً', 'en': 'Order more now'},
      'popular_item': {'ar': 'منتج عالي الطلب', 'en': 'Highly Popular'},
      'sales_history': {'ar': 'تاريخ المبيعات (أسبوعي)', 'en': 'Weekly Sales History'},
      'stock_status': {'ar': 'حالة التوفر', 'en': 'Availability Status'},
      'last_restock': {'ar': 'آخر شحن للمخزن', 'en': 'Last Restocked'},
      'recent_activities': {'ar': 'آخر العمليات على المخزن', 'en': 'Recent Stock Activities'},
      'item_added': {'ar': 'تم إضافة كمية', 'en': 'Quantity Added'},
      'item_sold': {'ar': 'عملية بيع', 'en': 'Item Sold'},
    };

    if (!localizedValues.containsKey(key)) return key;
    return localizedValues[key]![_isArabic ? 'ar' : 'en'] ?? key;
  }
}