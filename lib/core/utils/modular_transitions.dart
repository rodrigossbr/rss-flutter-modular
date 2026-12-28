import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable [CustomTransition] presets for Flutter Modular v7 routes.
class ModularTransitions {
  const ModularTransitions._();

  static final PageTransition slideFromRight = CustomTransition(
    duration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: curved.drive(
          Tween<Offset>(begin: const Offset(0.18, 0), end: Offset.zero),
        ),
        child: FadeTransition(opacity: curved, child: child),
      );
    },
  );

  static final PageTransition scaleFade = CustomTransition(
    duration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );
      return ScaleTransition(
        scale: curved.drive(Tween<double>(begin: 0.94, end: 1.0)),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}
