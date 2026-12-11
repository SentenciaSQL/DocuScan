import 'package:material_ui/material_ui.dart';

abstract final class AppRadii {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
  static const full = 999.0;

  static const card = BorderRadius.all(Radius.circular(lg));
  static const tile = BorderRadius.all(Radius.circular(md));
  static const pill = BorderRadius.all(Radius.circular(full));
}
