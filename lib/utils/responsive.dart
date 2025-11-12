import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) => MediaQuery.of(context).size.width;
  static double height(BuildContext context) => MediaQuery.of(context).size.height;
  
  // Breakpoints
  static bool isMobile(BuildContext context) => width(context) < 600;
  static bool isTablet(BuildContext context) => width(context) >= 600 && width(context) < 1024;
  static bool isDesktop(BuildContext context) => width(context) >= 1024;
  
  // Tamaños de fuente responsivos
  static double fontSize(BuildContext context, double size) {
    final w = width(context);
    if (w < 360) return size * 0.85;
    if (w < 400) return size * 0.9;
    return size;
  }
  
  // Espaciado responsivo
  static double spacing(BuildContext context, double size) {
    final w = width(context);
    if (w < 360) return size * 0.8;
    return size;
  }
  
  // Tamaños de iconos responsivos
  static double iconSize(BuildContext context, double size) {
    final w = width(context);
    if (w < 360) return size * 0.85;
    if (w < 400) return size * 0.9;
    return size;
  }
  
  // Padding responsivo
  static EdgeInsets padding(BuildContext context, {
    double all = 16,
    double? horizontal,
    double? vertical,
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    final w = width(context);
    final multiplier = w < 360 ? 0.75 : (w < 400 ? 0.85 : 1.0);
    
    if (horizontal != null || vertical != null || left != null || top != null || right != null || bottom != null) {
      return EdgeInsets.only(
        left: (left ?? horizontal ?? 0) * multiplier,
        top: (top ?? vertical ?? 0) * multiplier,
        right: (right ?? horizontal ?? 0) * multiplier,
        bottom: (bottom ?? vertical ?? 0) * multiplier,
      );
    }
    
    return EdgeInsets.all(all * multiplier);
  }
  
  // Altura de AppBar responsiva
  static double appBarHeight(BuildContext context) {
    final w = width(context);
    if (w < 360) return 48;
    if (w < 400) return 52;
    return 56;
  }
  
  // Tamaño de card responsivo
  static double cardElevation(BuildContext context) {
    final w = width(context);
    if (w < 360) return 2;
    return 3;
  }
  
  // Border radius responsivo
  static double borderRadius(BuildContext context, double size) {
    final w = width(context);
    if (w < 360) return size * 0.8;
    return size;
  }
}

