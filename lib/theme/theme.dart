import 'package:flutter/material.dart';

class AppColors {
  // --------------------- WHITE SHADES ---------------------
  static const Color white = Color.fromRGBO(255, 255, 255, 1);
  static const Color whiteOpacity20 = Color.fromRGBO(255, 255, 255, 0.6);
  static const Color white10 = Color.fromRGBO(246, 248, 252, 1);
  static const Color white20 = Color.fromRGBO(247, 247, 250, 1.0);
  static const Color white30 = Color.fromRGBO(226, 232, 240, 1);
  static const Color white40 = Color.fromRGBO(203, 212, 225, 1);
  static const Color white50 = Color.fromRGBO(148, 163, 184, 1);
  static const Color white60 = Color.fromRGBO(100, 116, 139, 1);
  static const Color white70 = Color.fromRGBO(71, 85, 105, 1);
  static const Color white80 = Color.fromRGBO(39, 54, 75, 1);
  static const Color white90 = Color.fromRGBO(30, 42, 59, 1);
  static const Color white100 = Color.fromRGBO(15, 26, 42, 1);
  static const Color white101 = Color.fromRGBO(240, 242, 245, 1);

  // --------------------- PRIMARY COLORS ---------------------
  static const Color primary400 = Color.fromRGBO(250, 220, 225, 1);
  static const Color primary600 = Color.fromRGBO(241, 170, 171, 1);
  static const Color primaryColor = Color.fromRGBO(2, 175, 150, 1);
  static const Color primaryColor2 = Color.fromRGBO(205, 239, 238, 1.0);
  static const Color presentColor = Color.fromRGBO(4, 175, 170, 0.3);
  static const Color misPunchColor = Color.fromRGBO(73, 117, 190, 0.3);
  static const Color shortColor = Color.fromRGBO(255, 224, 224, 1);
  static const Color short1Color = Color.fromRGBO(243, 99, 93, 1);
  static const Color absentColor = Color.fromRGBO(239, 115, 115, 1.0);
  static const Color misPunch1Color = Color.fromRGBO(73, 117, 190, 1.0);

  static const Color primary = Color.fromRGBO(161, 82, 205, 1.0);
  static const Color primaryWithOpacity20 = Color.fromRGBO(189, 226, 227, 0.5);
  static const Color primaryWithOpacityRandom = Color.fromRGBO(161, 82, 205, 0.1);
  static const Color primary200 = Color.fromRGBO(216, 177, 240, 0.5);
  static const Color primary900 = Color.fromRGBO(163, 45, 63, 1);
  static const Color primary700 = Color.fromRGBO(226, 62, 87, 1);
  static const Color primary1 = Color(0xffbfdbfe);

  // --------------------- SECONDARY COLORS ---------------------
  static const Color secondary400 = Color.fromRGBO(131, 119, 140, 1);
  static const Color secondary500 = Color(0xff27364B);
  static const Color secondary600 = Color.fromRGBO(49, 29, 63, 1);
  static const Color secondary = Color.fromRGBO(39, 23, 50, 1);
  static const Color secondary700 = Color.fromRGBO(39, 23, 50, 1);

  // --------------------- SUCCESS COLORS ---------------------
  static const Color success10 = Color.fromRGBO(232, 252, 241, 1);
  static const Color success20 = Color.fromRGBO(165, 225, 191, 1);
  static const Color success40 = Color.fromRGBO(65, 158, 106, 1);
  static const Color success60 = Color.fromRGBO(0, 99, 43, 1);
  static const Color success80 = Color.fromRGBO(0, 64, 28, 1);
  static const Color success100 = Color.fromRGBO(0, 38, 17, 1);

  // --------------------- INFO COLORS ---------------------
  static const Color info10 = Color.fromRGBO(225, 233, 250, 1.0);
  static const Color info20 = Color.fromRGBO(126, 165, 248, 1);
  static const Color info40 = Color.fromRGBO(77, 130, 243, 1);
  static const Color info60 = Color.fromRGBO(37, 99, 235, 1);
  static const Color info80 = Color.fromRGBO(0, 55, 179, 1);
  static const Color info100 = Color.fromRGBO(23, 162, 183, 1);

  // --------------------- WARNING COLORS ---------------------
  static const Color warning10 = Color.fromRGBO(255, 245, 213, 1);
  static const Color warning11 = Color.fromRGBO(253, 244, 226, 1);
  static const Color warning20 = Color.fromRGBO(255, 222, 129, 1);
  static const Color warning40 = Color.fromRGBO(239, 176, 8, 1);
  static const Color warning60 = Color.fromRGBO(151, 100, 0, 1);
  static const Color warning80 = Color.fromRGBO(114, 75, 0, 1);
  static const Color warning100 = Color.fromRGBO(77, 41, 0, 1);

  // --------------------- ERROR COLORS ---------------------
  static const Color error10 = Color.fromRGBO(255, 235, 235, 1);
  static const Color error20 = Color.fromRGBO(252, 149, 149, 1);
  static const Color error30 = Color.fromRGBO(252, 100, 100, 1);
  static const Color error40 = Color.fromRGBO(216, 50, 50, 1);
  static const Color error60 = Color.fromRGBO(176, 18, 18, 1);
  static const Color error80 = Color.fromRGBO(140, 0, 0, 1);
  static const Color error100 = Color.fromRGBO(102, 0, 0, 1);

  // --------------------- NEUTRAL / BACKGROUND ---------------------
  static const Color neutralBackground = Color.fromRGBO(246, 248, 252, 1);
  static const Color neutralBorder = Color.fromRGBO(203, 212, 225, 1);
  static const Color neutralDark = Color.fromRGBO(15, 26, 42, 1);
  static const Color neutralBodyFont = Color.fromRGBO(39, 54, 75, 1);

  static const Color background = Color(0xff657593);
  static const Color greyHeader = Color(0xff3C5856);

  // --------------------- GRADIENTS ---------------------
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6A11CB), // Purpleas
      Color(0xFF2575FC), // Blue
    ],
  );

  static const LinearGradient blueCyanGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF849298), // Dark Navy
      Color(0xFF849298), // Deep Blue
      Color(0xFF2C5364), // Teal Mix
    ],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [
      Color(0xFF00C6FF), // Cyan
      Color(0xFF0072FF), // Blue
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFA0D8F0), // Very light blue
      Color(0xFF2DBEB8), // Bright teal
    ],
  );
}

Color baseColor = Colors.grey[300]!;
Color highLightColor = Colors.grey[100]!;
