const _months = ['ינואר', 'פברואר', 'מרץ', 'אפריל', 'מאי', 'יוני', 'יולי', 'אוגוסט', 'ספטמבר', 'אוקטובר', 'נובמבר', 'דצמבר'];

/// "3 בדצמבר 2026"
String dayWords(DateTime day) => '${day.day} ב${monthWords(day)}';

/// "דצמבר 2026"
String monthWords(DateTime day) => '${_months[day.month - 1]} ${day.year}';

/// "18,420"
String count(int number) => '$number'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
