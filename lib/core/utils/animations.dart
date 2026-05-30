import 'package:flutter/material.dart';

class AppAnimations {

  // FADE TRANSITION
  static Route fadeTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (
        context,
        animation,
        secondaryAnimation,
      ) =>
          page,

      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },

      transitionDuration:
          const Duration(milliseconds: 400),
    );
  }

  // SLIDE TRANSITION
  static Route slideTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (
        context,
        animation,
        secondaryAnimation,
      ) =>
          page,

      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;

        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(
          CurveTween(
            curve: Curves.easeInOut,
          ),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },

      transitionDuration:
          const Duration(milliseconds: 500),
    );
  }

  // SCALE TRANSITION
  static Route scaleTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (
        context,
        animation,
        secondaryAnimation,
      ) =>
          page,

      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        return ScaleTransition(
          scale: animation,
          child: child,
        );
      },

      transitionDuration:
          const Duration(milliseconds: 400),
    );
  }
}