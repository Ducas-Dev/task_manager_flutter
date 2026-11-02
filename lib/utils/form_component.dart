import 'package:flutter/material.dart';
import 'package:task_manager/utils/colors.dart';

class FormComponent extends StatelessWidget {
  final TextEditingController? controller;
  final TextInputType type;
  final bool showIcon;
  final bool showIconSuffix;
  final bool password;
  final String placeholder;
  final IconData icon;
  final IconData iconSuffix;
  final Color focusColor;

  const FormComponent({
    super.key,
    this.controller,
    required this.type,
    this.showIcon = false,
    this.showIconSuffix = false,
    this.password = false,
    required this.placeholder,
    this.icon = Icons.email,
    this.iconSuffix = Icons.remove_red_eye,
    this.focusColor = primary
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      obscureText: password,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: secondary,
            width: 1,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: secondary,
            width: 1,
          ),
        ),
        
        prefixIcon: showIcon ? Icon(icon) : null,
        suffixIcon: showIconSuffix ? Icon(iconSuffix) : null,
        hintText: placeholder,
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: focusColor,
            width: 1,
          ),
        ),
      ),
    );
  }
}