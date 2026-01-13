import 'package:flutter/material.dart';

class MovieSeries extends StatefulWidget {
  const MovieSeries({super.key});

  @override
  State<MovieSeries> createState() => _MovieSeriesState();
}

class _MovieSeriesState extends State<MovieSeries> {
  @override
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('SingleChildScrollView Example'),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              Container(
                color: Colors.red,
                height: 200,
                child: Center(child: Text('Item 1')),
              ),
              Container(
                color: Colors.blue,
                height: 200,
                child: Center(child: Text('Item 2')),
              ),
              Container(
                color: Colors.green,
                height: 200,
                child: Center(child: Text('Item 3')),
              ),
              Container(
                color: Colors.yellow,
                height: 200,
                child: Center(child: Text('Item 4')),
              ),
              Container(
                color: Colors.orange,
                height: 200,
                child: Center(child: Text('Item 5')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
