import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:TanthaCinema/models/movie_suggestions.dart';

import '../models/download_movie.dart';
import '../models/movie_model.dart';

SharedPreferences? sharedPreferences;
String termsNCondition = '';
String privacyPolicy = '';
var backgroundDark = Colors.black12;
var backgroundLight = Colors.white;

Color tanthaRed = const Color(0xffe51b43);
Color tanthaBlue = const Color(0xFF002ae0);
Color backgroundColor = const Color(0xff222222);
List<Color> colorizeColors = [
  tanthaRed,
  tanthaBlue,
  tanthaRed,
];
List<Movie>? allMovies = [];
List<Movie>? allFreeMovies = [];
List<Movie>? sellMovies = [];
List<Movie>? rentMovies = [];
List<Movie>? userLikedMovies = [];
List<Movie>? userBuyMovies = [];
List<Suggestion> suggestionList = [];
List<Movie>? userRentMovies = [];
String getUserInfoApi =
    "/users/api/user/info/${sharedPreferences?.getString('userId')}";
final DownloadMovieList downloadList = DownloadMovieList();
final LocalStorage storage = LocalStorage('downloads.json');
String userId = sharedPreferences!.getString("userId")!;
String accountType = sharedPreferences!.getString("accountType")!;
// String password = sharedPreferences!.getString("password")!;
// String email = sharedPreferences!.getString("email") ?? "";
// String phone = sharedPreferences!.getString("phone") ?? "";
// String countryCode = sharedPreferences!.getString("countryCode") ?? "";
int userMovieCount = 0;
bool signInWithPhone = sharedPreferences?.getBool("signInWithPhone") ?? false;
String? username = sharedPreferences?.getString("username")?.length != 0
    ? sharedPreferences?.getString("username")
    : "Username";
String? firstname = sharedPreferences?.getString("firstname")?.length != 0
    ? sharedPreferences?.getString("firstname")
    : "Firstname";
String? lastname = sharedPreferences?.getString("lastname")?.length != 0
    ? sharedPreferences?.getString("lastname")
    : "Lastname";
String? mobile = sharedPreferences?.getString("mobile")?.length != 0
    ? sharedPreferences?.getString("mobile")
    : "Mobile";
String? countryCode = sharedPreferences?.getString("countryCode")?.length != 0
    ? sharedPreferences?.getString("countryCode")
    : "Country Code";
