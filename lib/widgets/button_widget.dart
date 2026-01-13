import 'package:flutter/material.dart';

class MyCustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onClicked;
  final IconData? iconData;
  final Color? buttonColor;

  const MyCustomButton({
    Key? key,
    required this.text,
    required this.onClicked,
    this.buttonColor,
    this.iconData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        elevation: 5,
        shadowColor: Colors.black,
        backgroundColor: buttonColor,
        maximumSize: const Size(180, 35),
        minimumSize: const Size(180, 35),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8.0))),
      ),
      onPressed: onClicked,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Text(
              text,
              style:
                  const TextStyle(fontSize: 16.0, fontFamily: "GothamMedium"),
            ),
          ),
        ],
      ),
    );
  }
}
