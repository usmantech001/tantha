import 'package:flutter/material.dart';

import '../services/global.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController? controller;
  final IconData? data;
  final String? hintText;
  final String? initialValue;
  bool? isObscure = true;
  bool? enabled = true;
  final String? labelText;
  final TextInputType? keyboardType;

  CustomTextField({
    Key? key,
    this.controller,
    this.data,
    this.hintText,
    this.isObscure,
    this.enabled,
    this.keyboardType,
    this.labelText,
    this.initialValue,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width * 0.8,
      decoration: BoxDecoration(
          color: Colors.white70,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 0.0, // soften the shadow
              spreadRadius: 0.0, //extend the shadow
              offset: const Offset(
                0.0, // Move to right 10  horizontally
                0.0, // Move to bottom 10 Vertically
              ),
            )
          ]),
      padding: const EdgeInsets.symmetric(horizontal: 5.0),
      margin: const EdgeInsets.all(5),
      child: TextFormField(
        style: const TextStyle(
            height: 1.5,
            color: Colors.black54,
            fontSize: 14,
            fontFamily: "GothamLight"),
        textAlignVertical: TextAlignVertical.bottom,
        initialValue: widget.initialValue,
        enabled: widget.enabled,
        controller: widget.controller,
        obscureText: widget.isObscure!,
        cursorHeight: 20,
        cursorColor: Colors.grey,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          enabledBorder: const OutlineInputBorder(
            // width: 0.0 produces a thin "hairline" border
            borderSide: BorderSide(width: 0.0, style: BorderStyle.none),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(width: 0.0, style: BorderStyle.none),
          ),
          border: InputBorder.none,
          alignLabelWithHint: true,
          prefixIcon: Icon(
            widget.data,
            color: Colors.grey,
            size: 20,
          ),
          focusColor: tanthaRed,
          labelText: widget.labelText,
          labelStyle: const TextStyle(
              color: Colors.black45, fontSize: 15.0, fontFamily: 'GothamLight'),
          hintText: widget.hintText,
          hintStyle: const TextStyle(
              color: Colors.black45,
              height: 3.5,
              fontSize: 15.0,
              fontFamily: 'GothamLight'),
        ),
      ),
    );
  }
}
