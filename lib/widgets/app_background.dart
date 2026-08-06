import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF7E6EE),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF7E6EE),
                  Color(0xFFEFD6E0),
                ],
              ),
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  opacity: 0.17,
                  image: AssetImage('assets/floral.png'),
                  repeat: ImageRepeat.repeat,
                  colorFilter: ColorFilter.mode(
                    Color.fromARGB(255, 178, 131, 155),
                    BlendMode.srcATop,
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
