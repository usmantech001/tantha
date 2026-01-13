import 'package:flutter/material.dart';

import '../services/global.dart';

class Snackbar extends StatelessWidget {
  final String text;
  const Snackbar({
    Key? key,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SnackBar(
      backgroundColor: tanthaRed,
      content: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Colors.white),
      ),
    );
  }
}
