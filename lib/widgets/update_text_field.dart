import 'package:flutter/material.dart';

import '../services/global.dart';

class UpdateTextField extends StatefulWidget {
  final TextEditingController? controller;
  final IconData? data;
  final String? hintText;
  final String? initialValue;
  bool? isObscure = true;
  bool? enabled = true;
  final String? labelText;
  final TextInputType? keyboardType;

  UpdateTextField({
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
  State<UpdateTextField> createState() => _UpdateTextFieldState();
}

class _UpdateTextFieldState extends State<UpdateTextField> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: MediaQuery.of(context).size.width * 0.8,
      // decoration: BoxDecoration(
      //     color: Colors.white70,
      //     borderRadius: const BorderRadius.all(Radius.circular(10)),
      //     boxShadow: [
      //       BoxShadow(
      //         color: Colors.grey.shade200,
      //         blurRadius: 2.0, // soften the shadow
      //         spreadRadius: 2.0, //extend the shadow
      //         offset: const Offset(
      //           0.0, // Move to right 10  horizontally
      //           0.0, // Move to bottom 10 Vertically
      //         ),
      //       )
      //     ]),
      padding: const EdgeInsets.all(5.0),
      margin: const EdgeInsets.all(5),
      child: TextFormField(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
        ),
        textAlignVertical: TextAlignVertical.bottom,
        initialValue: widget.initialValue,
        enabled: widget.enabled,
        controller: widget.controller,
        obscureText: widget.isObscure!,
        cursorColor: Colors.white,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 10.0),
          enabledBorder: const UnderlineInputBorder(
            // width: 0.0 produces a thin "hairline" border
            borderSide: BorderSide(
                width: 0.7, color: Colors.white, style: BorderStyle.solid),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(
                width: 0.7, color: Colors.white, style: BorderStyle.solid),
          ),
          border: InputBorder.none,
          prefixIcon: Icon(
            widget.data,
            color: Colors.grey,
            size: 20,
          ),
          focusColor: tanthaRed,
          labelText: widget.labelText,
          labelStyle: const TextStyle(
              color: Colors.white, fontSize: 15.0, fontFamily: 'GothamLight'),
          hintText: widget.hintText,
          hintStyle: const TextStyle(
              color: Colors.white, fontSize: 15.0, fontFamily: 'GothamLight'),
        ),
      ),
    );
  }
}
