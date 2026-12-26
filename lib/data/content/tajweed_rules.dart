import '../../domain/models/tajweed_rule.dart';

/// ألوان الأحكام كما هي في خطوط صفحات المصحف (اللوحة الأولى من CPAL).
/// قائمة quran_library تعرض لوحة أخرى لا تطابق المرسوم.
const tajweedRules = [
  TajweedRule(label: 'مدّ ٦ حركات لزوماً', color: 0xFFB50000),
  TajweedRule(label: 'مدّ واجب ٤ أو ٥ حركات', color: 0xFFF40000),
  TajweedRule(label: 'مدّ ٢ أو ٤ أو ٦ جوازاً', color: 0xFFFF7B00),
  TajweedRule(label: 'مدّ حركتان', color: 0xFFCE9E00),
  TajweedRule(label: 'إخفاء ومواقع الغنّة', color: 0xFF09B000),
  TajweedRule(label: 'قلقلة', color: 0xFF2FADFF),
  TajweedRule(label: 'تفخيم', color: 0xFF3F48E6),
  TajweedRule(label: 'إدغام وما لا يُلفظ', color: 0xFFA5A5A5),
];
