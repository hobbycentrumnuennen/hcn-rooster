import 'package:hcn_rooster/data/app_version.dart' as version;
import 'package:hcn_rooster/model/app_models.dart';

class AppData {
  AppData._() {
    _initialize();
  }

  static final instance = AppData._();

  void _initialize() {}

  RunMode runMode = version.appRunModus;

  static DateTime defaultStartDate = DateTime(2025, 1, 1);
  static final DateTime defaultStartEndDate = DateTime(2035, 12, 31);
}
