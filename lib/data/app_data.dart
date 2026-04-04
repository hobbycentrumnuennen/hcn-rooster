import 'package:hcn_rooster/data/app_version.dart' as version;
import 'package:hcn_rooster/model/app_models.dart';

class AppData {
  AppData._() {
    _initialize();
  }

  static final instance = AppData._();

  void _initialize() {}

  RunMode runMode = version.appRunModus;
}
