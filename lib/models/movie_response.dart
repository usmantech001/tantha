// To parse this JSON data, do
//
//     final movieResponse = movieResponseFromJson(jsonString);

import 'dart:convert';

import 'movie_model.dart';

MovieResponse movieResponseFromJson(String str) =>
    MovieResponse.fromJson(json.decode(str));

String movieResponseToJson(MovieResponse data) => json.encode(data.toJson());

class MovieResponse {
  MovieResponse({
    this.movies,
  });

  List<Movie>? movies;

  factory MovieResponse.fromJson(Map<String, dynamic> json) => MovieResponse(
        movies: json["movies"] == null
            ? null
            : List<Movie>.from(json["movies"].map((x) => Movie.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "movies": movies == null
            ? null
            : List<dynamic>.from(movies!.map((x) => x.toJson())),
      };
}
