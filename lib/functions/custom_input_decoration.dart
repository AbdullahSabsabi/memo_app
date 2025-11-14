import 'package:flutter/material.dart';
import 'package:memo/constant.dart';

InputDecoration inputDecoration({
  required String hint,
  required IconData icon,
}) {
  return InputDecoration(
    hintStyle: TextStyle(color: Colors.black),
    hintText: hint,
    prefixIcon: Icon(icon, color: Colors.black),
    filled: true,
    fillColor: KprimaryColor,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
  );
}
