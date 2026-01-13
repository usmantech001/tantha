import 'package:flutter/material.dart';

class CustomTextButton extends StatelessWidget {
  final String text;
  final IconData iconn;
  final VoidCallback onClicked;

  const CustomTextButton(
      {Key? key,
      required this.iconn,
      required this.text,
      required this.onClicked})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontSize: 16,
          fontFamily: 'GothamMedium',
        ),
      ),
      onPressed: onClicked,
      child: Row(
        children: [
          Text(text),
          const SizedBox(
            width: 20,
          ),
          Icon(
            iconn,
            size: 13,
          ),
        ],
      ),
    );
  }
}
