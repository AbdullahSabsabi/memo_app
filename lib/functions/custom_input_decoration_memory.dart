import 'package:flutter/material.dart';
import 'package:memo/constant.dart';

InputDecoration inputDecorationMemory({required String hint}) {
  return InputDecoration(
    hintStyle: TextStyle(color: Color(0xffAD7575)),
    hintText: hint,

    filled: true,
    fillColor: KprimaryColor,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
  );
}
