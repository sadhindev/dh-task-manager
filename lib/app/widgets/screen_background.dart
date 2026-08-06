import 'package:flutter/material.dart';

class ScreenBackground extends StatelessWidget {
  final Widget child;

  const ScreenBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // This container will now use the theme's background color
        Container(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        // Faded green pattern that adapts to background
        Positioned.fill(
          child: Opacity(
            opacity: Theme.of(context).brightness == Brightness.dark ? 0.02 : 0.05,
            child: Container(
              color: Colors.green,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
