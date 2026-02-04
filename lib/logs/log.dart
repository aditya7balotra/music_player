import 'package:flutter/foundation.dart';
import "package:logger/logger.dart";

class Logs {
  static final logger = Logger(
    filter: kReleaseMode ? ProductionFilter() : DevelopmentFilter(),
    printer: PrettyPrinter(
      methodCount: 2, // stack trace lines
      errorMethodCount: 5,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: (time) => "${time.hour}:${time.minute}:${time.second}",
    ),
  );
}
