import 'package:flutter/material.dart';

class CenteredLoader extends StatelessWidget {
  final Color? color;
  final EdgeInsets? padding;

  const CenteredLoader({super.key, this.color, this.padding});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: CircularProgressIndicator(color: color),
      ),
    );
  }
}
