import 'package:flutter/material.dart';
import 'package:TanthaCinema/widgets/movie_card.dart';

import '../models/movie_model.dart';

class MovieList extends StatelessWidget {
  final List<Movie> movieList;
  final String heading;

  const MovieList({Key? key, required this.movieList, required this.heading})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<Movie> _movieList = movieList;

    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            child: Text(
              heading,
              style: const TextStyle(
                fontFamily: 'GothamBold',
                color: Colors.white,
                fontSize: 24.0,
              ),
            ),
          ),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) =>
                  MovieCard(movie: _movieList[index], index: index),
              separatorBuilder: (_, index) => const SizedBox(
                width: 10,
              ),
              itemCount: _movieList.length,
            ),
          )
        ],
      ),
    );
  }
}
