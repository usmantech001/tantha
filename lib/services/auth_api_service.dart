import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:TanthaCinema/models/login_request_model.dart';
import 'package:TanthaCinema/models/login_response.dart';
import 'package:TanthaCinema/services/global.dart';

import '../models/SignInResponse.dart';
import '../models/signUp_response_model.dart';
import 'config.dart';

class AuthApiService {
  static var client = http.Client();

  static Future<SignInResponse> loginWithEmail(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.loginWithEmailAPI,
    );
    if (kDebugMode) {
      print(jsonEncode(model.toJson()));
    }
    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );

    if (kDebugMode) {
      print(response.body);
    }
    SignInResponse model1 = SignInResponse.fromJson(jsonDecode(response.body));
    if (response.statusCode == 200) {
      await sharedPreferences?.setString('userId', model1.session!.userId!);
      await sharedPreferences?.setBool(
          'isLoggedIn', model1.session!.isLoggedIn!);
      await sharedPreferences?.setString(
          'session_id', model1.session!.sessionId!);
      await sharedPreferences?.setString('email', model1.session!.user!.email!);
      if (model1.session!.user!.coverImg != null) {
        await sharedPreferences?.setString('coverImage',
            model1.session!.user!.coverImg ?? "https://picsum.photos/300/400");
      }
      if (model1.session!.user!.profileImg != null) {
        await sharedPreferences?.setString(
            'profileImage',
            model1.session!.user!.profileImg ??
                "https://picsum.photos/200/200");
      }
      if (kDebugMode) {
        print(
            "*************${sharedPreferences?.getString("profileImage")}*******************");
      }
    } else if (response.statusCode == 401) {
      await sharedPreferences?.setString('userId', model1.userId!);
    } else if (response.statusCode == 422) {
      await sharedPreferences?.setString('userId', model1.userId!);
    } else {}
    return model1;
  }

  static Future<int> loginWithPhone(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.loginWithPhoneAPI,
    );
    if (kDebugMode) {
      print(jsonEncode(model.toJson()));
    }
    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (kDebugMode) {
      print(response.body);
    }
    if (response.statusCode == 200) {
      if (kDebugMode) {
        print("inside login");
      }
      SignInResponse model1 =
          SignInResponse.fromJson(jsonDecode(response.body));
      await sharedPreferences?.setString('userId', model1.session!.userId!);

      await sharedPreferences?.setBool(
          'isLoggedIn', model1.session!.isLoggedIn!);
      if (kDebugMode) {
        print(sharedPreferences?.getBool('isLoggedIn'));
      }
      await sharedPreferences?.setString(
          'session_id', model1.session!.sessionId!);

      await sharedPreferences?.setString('email', model1.session!.user!.email!);
      if (model1.session!.user!.coverImg != null) {
        await sharedPreferences?.setString(
            'coverImg', model1.session!.user!.coverImg!);
      }
      if (model1.session!.user!.profileImg != null) {
        await sharedPreferences?.setString(
            'profileImg', model1.session!.user!.profileImg!);
      }
      if (kDebugMode) {
        print(
            "*************${sharedPreferences?.getString("profileImage")}*******************");
      }
      return 200;
    } else if (response.statusCode == 422) {
      SignInResponse model2 =
          SignInResponse.fromJson(jsonDecode(response.body));
      await sharedPreferences?.setString('userId', model2.userId!);
      return 422;
    } else if (response.statusCode == 401) {
      // SignInResponse model2 =
      //     SignInResponse.fromJson(jsonDecode(response.body));
      // await sharedPreferences?.setString('userId', model2.userId!);
      return 401;
    } else {
      return response.statusCode;
    }
  }

  static Future<SignUpResponseModel> registerEmail(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.registerEmailAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (kDebugMode) {
      print(response.body);
    }
    SignUpResponseModel model1 =
        SignUpResponseModel.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<SignUpResponseModel> registerPhone(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.registerPhoneAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (kDebugMode) {
      print(response.body);
    }
    SignUpResponseModel model1 =
        SignUpResponseModel.fromJson(jsonDecode(response.body));
    if (response.statusCode == 200) {
      await sharedPreferences?.setString('user_id', model1.user_id!);
    }
    if (model1.error != null) {
      if (kDebugMode) {
        print(model1.error![0].msg!);
      }
    }
    return model1;
  }

  static Future<SignUpResponseModel> registerOtp(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.registerOtpVerifyAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (response.statusCode == 200) {
      SignUpResponseModel model1 =
          SignUpResponseModel.fromJson(jsonDecode(response.body));
      return model1;
    } else {
      SignUpResponseModel model1 =
          SignUpResponseModel(msg: 'OTP verification failed', status: 0);
      return model1;
    }
  }

  static Future<LoginResponse> logOutUser() async {
    // Map<String, String> requestHeaders = {
    //   'Content-Type': 'application/json',
    // };
    var url = Uri.http(
      Config.apiURL,
      Config().logoutUserIdAPI,
    );
    if (kDebugMode) {
      print(url);
      print(sharedPreferences?.getString('userId'));
    }

    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print(response.body);
    }
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<LoginResponse> logOutSession() async {
    // Map<String, String> requestHeaders = {
    //   'Content-Type': 'application/json',
    // };
    var url = Uri.http(
      Config.apiURL,
      Config().logoutSessionIdAPI,
    );
    if (kDebugMode) {
      print(url);
      print(sharedPreferences?.getString('userId'));
    }

    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print(response.body);
    }
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<SignInResponse> accountVerifyOtp() async {
    var url = Uri.http(
      Config.apiURL,
      Config().verifyAccountOtp,
    );
    if (kDebugMode) {
      print(url);
      print(sharedPreferences?.getString('userId'));
    }

    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print(response.body);
    }
    SignInResponse model1 = SignInResponse.fromJson(jsonDecode(response.body));
    if (response.statusCode == 200) {
      await sharedPreferences?.setString('userId', model1.session!.userId!);
      await sharedPreferences?.setBool(
          'isLoggedIn', model1.session!.isLoggedIn!);
      if (kDebugMode) {
        print(sharedPreferences?.getBool('isLoggedIn'));
      }
      await sharedPreferences?.setString(
          'session_id', model1.session!.sessionId!);
      await sharedPreferences?.setString(
          'fullName', model1.session!.user!.fullname!);
    }
    return model1;
  }

  static Future<LoginResponse> verifyAccountOtp(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.verifyAccountOtpAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (response.statusCode == 200) {
      LoginResponse model1 =
          LoginResponse(msg: 'Account verification success', status: 1);

      return model1;
    } else {
      LoginResponse model1 =
          LoginResponse(msg: 'Account verification failed', status: 0);
      return model1;
    }
  }

  static Future<LoginResponse> forgotPasswordEmail(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.forgotPasswordEmailAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (kDebugMode) {
      print(response.body);
    }
    if (response.statusCode == 200) {
      LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
      await sharedPreferences?.setString('user_id', model1.user_id!);
      await sharedPreferences?.setString('token_id', model1.token_id!);
      return model1;
    } else {
      LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
      return model1;
    }
  }

  static Future<LoginResponse> forgotPasswordPhone(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.forgotPasswordPhoneAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    if (kDebugMode) {
      print(response.body);
    }
    if (response.statusCode == 200) {
      LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
      await sharedPreferences?.setString('user_id', model1.user_id!);
      await sharedPreferences?.setString('token_id', model1.token_id!);
      return model1;
    } else {
      LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
      return model1;
    }
  }

  static Future<LoginResponse> resetPasswordEmail(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.resetPasswordEmailAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<LoginResponse> resetPasswordPhone(
    LoginRequestModel model,
  ) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
    };

    var url = Uri.http(
      Config.apiURL,
      Config.resetPasswordPhoneAPI,
    );

    var response = await client.post(
      url,
      headers: requestHeaders,
      body: jsonEncode(model.toJson()),
    );
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<LoginResponse> resendEmailLink() async {
    var url = Uri.http(
      Config.apiURL,
      Config().resendEmailLink,
    );
    if (kDebugMode) {
      print(url);
      print(sharedPreferences?.getString('userId'));
    }

    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print(response.body);
    }
    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<LoginResponse> adImpression(String movieId) async {
    String endPoint =
        "/adanalytic/api/push/impression/interstitial/movie/$movieId/${sharedPreferences?.getString('userId')}";
    var url = Uri.http(
      Config.apiURL,
      endPoint,
    );
    if (kDebugMode) {
      print(url);
    }
    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print(response.statusCode);
      print(response.body);
    }

    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }

  static Future<LoginResponse> adClick(String movieId) async {
    String endPoint =
        "/adanalytic/api/push/click/interstitial/movie/$movieId/${sharedPreferences?.getString('userId')}";
    var url = Uri.http(
      Config.apiURL,
      endPoint,
    );
    if (kDebugMode) {
      print(url);
    }
    var response = await client.get(
      url,
    );
    if (kDebugMode) {
      print(response.statusCode);
      print(response.body);
    }

    LoginResponse model1 = LoginResponse.fromJson(jsonDecode(response.body));
    return model1;
  }
}
