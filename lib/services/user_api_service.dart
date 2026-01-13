import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:TanthaCinema/models/login_request_model.dart';
import 'package:TanthaCinema/models/login_response.dart';
import 'package:TanthaCinema/models/movie_suggestions.dart';
import 'package:TanthaCinema/models/suggestion_response.dart';

import '../models/LikedMoviesModel.dart';
import '../models/movie_model.dart';
import '../models/movie_response.dart';
import '../models/user_info.dart';
import 'config.dart';
import 'global.dart';

class UserApiService {
  static var client = http.Client();

  static Future<List<Suggestion>> getSuggestionList() async {
    var url = Uri.http(
      Config.apiURL,
      Config().getSuggestions,
    );
    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print("Suggestion Lis : $response");
    }
    if (response.statusCode == 200) {
      Suggestions suggestion_list =
          Suggestions.fromJson(jsonDecode(response.body));
      return suggestion_list.suggestions;
    } else {
      return [];
    }
  }

  static Future<bool> getUserInfo() async {
    var url = Uri.http(
      Config.apiURL,
      Config().getUserInfo,
    );
    if (kDebugMode) {
      print(url);
      print(Config().getUserInfo);
      print(sharedPreferences?.getString('userId'));
    }

    var response = await client.get(
      url,
    );
    print(response.statusCode);
    print(response.body);
    if (response.statusCode == 200) {
      UserInfo model1 = UserInfo.fromJson(jsonDecode(response.body));
      await sharedPreferences?.setInt('followers', model1.user!.followers!);
      await sharedPreferences?.setInt('following', model1.user!.following!);
      await sharedPreferences?.setString('username', "");
      await sharedPreferences?.setString('username', model1.user!.username!);
      await sharedPreferences?.setString('role', model1.user!.role!);
      await sharedPreferences?.setString('firstname', model1.user!.firstname!);
      await sharedPreferences?.setString('lastname', model1.user!.lastname!);
      await sharedPreferences?.setString('contact', model1.user!.contact!);
      await sharedPreferences?.setString('email', model1.user!.email!);
      await sharedPreferences?.setString(
          'mobile', model1.user!.contact!.substring(4, 14));
      await sharedPreferences?.setString(
          'countryCode', model1.user!.contact!.substring(1, 3));
      print(
          "********* username : ${sharedPreferences?.getString('username')} **********");
      if (model1.user!.coverImage != null) {
        await sharedPreferences?.setString(
            'coverImage', model1.user!.coverImage!);
      }
      if (model1.user!.profileImage != null) {
        await sharedPreferences?.setString(
            'profileImage', model1.user!.profileImage!);
      }
      print(
          "*************${sharedPreferences?.getString("profileImage")}*******************");
      await sharedPreferences?.setString(
          'accountType', model1.user!.accountType!);
      await sharedPreferences?.setInt('following', model1.user!.following!);
      await sharedPreferences?.setInt('followers', model1.user!.followers!);

      print(sharedPreferences?.getString('profileImage'));
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> updateProfileImage(File file) async {
    try {
      var url = Uri.http(
        Config.apiURL,
        Config().updateProfileImage,
      );
      print("*********inside image upload***********");
      var request = http.MultipartRequest('POST', url);
      request.files
          .add(await http.MultipartFile.fromPath('profile_image', file.path));

      var res = await request.send();
      if (kDebugMode) {
        print(res.statusCode);
      }
      if (kDebugMode) {
        print(res.stream);
      }
      if (res.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (err) {
      return false;
    }
  }

  static Future<bool> updateCoverImage(File file) async {
    try {
      var url = Uri.http(
        Config.apiURL,
        Config().updateCoverImage,
      );
      print("*********inside image upload***********");
      var request = http.MultipartRequest('POST', url);
      request.files
          .add(await http.MultipartFile.fromPath('cover_image', file.path));

      var res = await request.send();
      print(res.stream);
      if (res.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (err) {
      return false;
    }
  }

  static Future<List<Movie>?> userLikedMovies() async {
    var url = Uri.http(
      Config.apiURL,
      Config().getLikedMovies,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print("*******************   User Liked Movies  *********************");
    print(response.body);
    print("*******************   User Liked Movies  *********************");
    LikedMoviesModel model1 =
        LikedMoviesModel.fromJson(jsonDecode(response.body));
    return model1.movieLikes;
  }

  static Future<List<Movie>?> userBuyMovies() async {
    var url = Uri.http(
      Config.apiURL,
      Config().userBuyMovies,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print('*********** User Buy Movies *************');
    print(response.body);
    MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
    return model1.movies;
  }

  static Future<List<Movie>?> userRentMovies() async {
    var url = Uri.http(
      Config.apiURL,
      Config().userRentMovies,
    );
    if (kDebugMode) {
      print(url);
    }
    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print('*********** User Rent Movies *************');
      print(response.body);
    }
    MovieResponse model1 = MovieResponse.fromJson(jsonDecode(response.body));
    return model1.movies;
  }

  static userMovieCount() async {
    var url = Uri.http(
      Config.apiURL,
      Config().getMovieCount,
    );
    print(url);
    var response = await client.get(
      url,
    );
    print('*********** User  Movies Count *************');
    print(response.body);
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1.stream_count;
  }

  static Future<LoginResponse> updateMovieCount(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.updateMovieCount,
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

  static Future<LoginResponse> updateUserInfo(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config().userProfileUpdate,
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
}
