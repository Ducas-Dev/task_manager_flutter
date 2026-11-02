import 'package:flutter/material.dart';

import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/text_component.dart';

class ButtonComponent extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fw;
  final TextAlign textAlign;
  final Color color;
  final bool showIcon;
  final IconData icon;
  final bool showIconPrefix;
  final IconData iconPrefix;
  final VoidCallback? onPressed;

  const ButtonComponent({
    super.key,
    this.onPressed,
    required this.text,
    this.fontSize = 15,
    this.fw = FontWeight.normal,
    this.textAlign = TextAlign.center,
    this.showIcon = false,
    this.icon = Icons.person,
    this.showIconPrefix = false,
    this.iconPrefix = Icons.person,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showIconPrefix) ...[
              Icon(
                iconPrefix,
                color: color,
              ),
              const SizedBox(width: 8),
            ],

            TextComponent(
              text: text,
              fontSize: fontSize,
              fw: fw,
              textAlign: textAlign,
              color: color,
            ),

            if (showIcon) ...[
              const SizedBox(width: 8),
              Icon(
                icon,
                color: color,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
