import 'package:material_ui/material_ui.dart';

class AppColors {
  static Color bg = const Color(0xFF090F1D);
  static Color surface = const Color(0xFF111B2D);
  static Color surface2 = const Color(0xFF17243A);
  static Color gold = const Color(0xFFD8B36A);
  static Color goldSoft = const Color(0xFF9D7C43);
  static Color text = const Color(0xFFF3F1EC);
  static Color muted = const Color(0xFF8D9AAF);
  static Color line = const Color(0xFF26344A);
  static Color green = const Color(0xFF79B89B);
  static Color red = const Color(0xFFD98787);
  static Color heroStart = const Color(0xFF1C1D21);

  static void applyPalette(bool dark) {
    if (dark) {
      bg = const Color(0xFF101114);
      surface = const Color(0xFF1A1B1F);
      surface2 = const Color(0xFF222329);
      gold = const Color(0xFFC2A477);
      goldSoft = const Color(0xFF92764F);
      text = const Color(0xFFF1EFEA);
      muted = const Color(0xFF92939A);
      line = const Color(0xFF303137);
      green = const Color(0xFF83A995);
      red = const Color(0xFFD18B87);
      heroStart = const Color(0xFF25262C);
    } else {
      bg = const Color(0xFFEDE9E0);
      surface = const Color(0xFFF8F6F0);
      surface2 = const Color(0xFFE5DFD3);
      gold = const Color(0xFFAE9167);
      goldSoft = const Color(0xFF8B7557);
      text = const Color(0xFF292720);
      muted = const Color(0xFF898478);
      line = const Color(0xFFD8D1C5);
      green = const Color(0xFF557C65);
      red = const Color(0xFFB45F58);
      heroStart = const Color(0xFFF3EFE6);
    }
  }
}
