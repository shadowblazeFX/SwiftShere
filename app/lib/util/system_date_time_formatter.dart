import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class SystemDateTimeFormatter {
  static String date(BuildContext context, DateTime value) {
    return DateFormat.yMd().format(value);
  }

  static String time(BuildContext context, DateTime value) {
    return DateFormat.jm().format(value);
  }

  static String dateTime(BuildContext context, DateTime value) {
    return '${date(context, value)} ${time(context, value)}';
  }
}
