import 'dart:ui';

import 'package:flutter/material.dart';

class Neon {
  static const bg = Color(0xFF070E19);
  static const teal = Color(0xFF3FE0D0);
  static const blue = Color(0xFF8BC4FF);
  static const backdrop = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A1B3A), Color(0xFF070E19), Color(0xFF0B2A33)],
  );
}

/// A frosted-glass card with a soft glowing edge.
class Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Glass({super.key, required this.child, this.padding = const EdgeInsets.all(22)});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: const Color(0x331B3358),
            border: Border.all(color: const Color(0x558BC4FF)),
            boxShadow: const [BoxShadow(color: Color(0x223FE0D0), blurRadius: 24)],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// The big rounded action button.
class Glow extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool busy;
  const Glow({super.key, required this.label, required this.onTap, this.busy = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onTap,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(colors: [Color(0xFF3FE0D0), Color(0xFF3F8CE0)]),
          boxShadow: const [BoxShadow(color: Color(0x553FE0D0), blurRadius: 18)],
        ),
        child: busy
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF07202A)))
            : Text(label, style: const TextStyle(color: Color(0xFF07202A), fontSize: 17, fontWeight: FontWeight.w800)),
      ),
    );
  }
}
