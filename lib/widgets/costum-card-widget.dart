import 'package:flutter/material.dart';

class CustomCardWidget extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  CustomCardWidget({super.key, required this.child, this.color, this.padding});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color ?? Colors.white,
      child: Padding(
        padding: padding ?? EdgeInsets.all(10.0),
        child: child,
      ),
    );
  }
}
