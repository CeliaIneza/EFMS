import 'package:intl/intl.dart';

final _dateFmt = DateFormat('yyyy-MM-dd HH:mm');

String fmtDate(DateTime? dt) {
  if (dt == null) return '-';
  return _dateFmt.format(dt.toLocal());
}

