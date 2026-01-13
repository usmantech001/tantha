import 'package:flutter/material.dart';

class MyTextFieldWidget extends StatelessWidget {
  final String labelTextt;
  final String hintTextt;
  final bool? isPassword;

  const MyTextFieldWidget({
    Key? key,
    required this.labelTextt,
    required this.hintTextt,
    this.isPassword,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      child: TextField(
        cursorColor: const Color(0xFFe51b43),
        decoration: InputDecoration(
          floatingLabelBehavior: FloatingLabelBehavior.never,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
          border: const OutlineInputBorder(
            borderSide: BorderSide(width: 0.0, style: BorderStyle.none),
          ),
          labelText: labelTextt,
          labelStyle: const TextStyle(
              color: Colors.black45, fontSize: 15.0, fontFamily: 'GothamLight'),
          hintText: hintTextt,
          hintStyle: TextStyle(
              color: Colors.red[100],
              fontSize: 15.0,
              fontFamily: 'GothamLight'),
        ),
        style: const TextStyle(color: Colors.black),
      ),
    );
  }
}
