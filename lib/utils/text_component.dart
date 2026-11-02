import 'package:flutter/material.dart';

class TextComponent extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fw;
  final TextAlign textAlign;
  final Color color;

  const TextComponent({
    super.key,
    required this.text,
    this.fontSize = 15,
    this.fw = FontWeight.normal,
    this.textAlign = TextAlign.start,
    this.color = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fw,
      ),
    );
  }
}