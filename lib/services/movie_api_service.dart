//Packages
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:TanthaCinema/models/SearchMovies.dart';

import '../models/login_request_model.dart';
import '../models/login_response.dart';
import '../models/movie_model.dart';
import '../models/movie_response.dart';
//Services
import 'config.dart';
import 'global.dart';

class MovieApiService {
  static var client = http.Client();

  MovieApiService();
  static Future<LoginResponse> buyMovie(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.buyMovieAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (kDebugMode) {
      print("Buying movie and waiting for response");
      print(response.body);
    }
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<LoginResponse> rentMovie(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.rentMovieAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    print(response.body);
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<List<Movie>?> getFreeMovies() async {
    var url = Uri.http(
      Config.apiURL,
      Config.freeMovieStreamAPI,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);
    MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
    return model1.movies;
  }

  static Future<Movie> getMovieInfo(movieId) async {
    String endpoint = "/movies/api/info/$movieId";
    var url = Uri.http(
      Config.apiURL,
      endpoint,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);
    Movie model1 = Movie.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<List<Movie>?> getSellMovies() async {
    var url = Uri.http(
      Config.apiURL,
      Config.movieSellListAPI,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);
    MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
    return model1.movies;
  }

  static Future<List<Movie>?> getRentMovies() async {
    var url = Uri.http(
      Config.apiURL,
      Config.movieRentListAPI,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);
    MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
    return model1.movies;
  }

  static Future<List<Movie>?> getAllMovies() async {
    var url = Uri.http(
      Config.apiURL,
      Config.movieListAPI,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);
    MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
    return model1.movies;
  }

  static Future<LoginResponse> movieLikedUnliked(String movieId) async {
    String endPoint =
        "/movies/api/like/toggle/$movieId/${sharedPreferences?.getString('userId')}";
    var url = Uri.http(
      Config.apiURL,
      endPoint,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.statusCode);
    print(response.body);
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<LoginResponse> movieStreamCount(String movieId) async {
    String endPoint =
        "/movies/api/movie/increase/stream/$movieId/${sharedPreferences?.getString('userId')}";
    var url = Uri.http(
      Config.apiURL,
      endPoint,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.statusCode);
    print(response.body);
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  Future<List<Movie>?> getPopularMovies({int? page}) async {
    var url = Uri.http(
      Config.apiURL,
      Config.movieListAPI,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);

    if (response.statusCode == 200) {
      MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
      return model1.movies;
    } else {
      throw Exception('Couldn\'t load popular movies.');
    }
  }

  Future<List<Movie>?> getUpcomingMovies({int? page}) async {
    var url = Uri.http(
      Config.apiURL,
      Config.movieListAPI,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);

    if (response.statusCode == 200) {
      MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
      model1.movies?.sort((a, b) => a.releaseDate!.compareTo(b.releaseDate!));
      return model1.movies;
    } else {
      throw Exception('Couldn\'t load popular movies.');
    }
  }

  Future<List<Movie>?> searchMovies(
    String? _searchTerm,
  ) async {
    String endPoint = "/search/api/movie/$_searchTerm";
    var url = Uri.http(
      Config.apiURL,
      endPoint,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print(response.body);

    if (response.statusCode == 200) {
      SearchMovies model1 = SearchMovies.fromJson(jsonDecode(response.body));
      return model1.movies;
    } else {
      throw Exception('Couldn\'t found any movies.');
    }
  }
}
