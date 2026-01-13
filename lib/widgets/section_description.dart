import 'package:flutter/material.dart';

class DescriptionHeading extends StatelessWidget {
  final String text;
  const DescriptionHeading({
    Key? key,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10.0, 0, 10.0, 0),
      child: Text(
        text,
        maxLines: 3,
        style: const TextStyle(
          fontFamily: 'GothamLight',
          color: Colors.white,
          fontSize: 20.0,
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String text;
  const SectionHeading({
    Key? key,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10.0, 0, 10.0, 0),
      child: Text(
        text,
        maxLines: 2,
        style: const TextStyle(
          fontFamily: 'GothamMedium',
          color: Colors.white,
          fontSize: 14.0,
        ),
      ),
    );
  }
}

class SectionDescription extends StatelessWidget {
  final String text;
  const SectionDescription({
    Key? key,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20.0, 10, 20.0, 10),
      //padding: const EdgeInsets.symmetric( horizontal: 7.0, vertical: 5.0),
      child: Text(
        text,
        maxLines: 3,
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontFamily: 'GothamLight', color: Colors.white, fontSize: 10.0),
      ),
    );
  }
}
