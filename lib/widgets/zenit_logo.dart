import 'package:flutter/material.dart';

class ZenitLogo extends StatelessWidget {
  final bool dark;
  const ZenitLogo({super.key, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final color = dark ? const Color(0xFF0D8A6A) : Colors.white;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF0D8A6A) : Colors.white,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Center(
            child: Text(
              'Z',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: dark ? Colors.white : const Color(0xFF0D8A6A),
                fontFamily: 'Nunito',
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'ZENIT',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 1.5,
            fontFamily: 'Nunito',
          ),
        ),
      ],
    );
  }
}
