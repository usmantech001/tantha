import 'package:TanthaCinema/services/global.dart';

class Config {
  static const String appName = "Tantha";
  static late String apiURL; //PROD_URL
  //Authentication Api
  static const loginWithEmailAPI = "/auth/api/user/signin";
  static const loginWithPhoneAPI = "/auth/api/user/phone/signin";
  static const registerEmailAPI = "/auth/api/user/signup";
  static const registerPhoneAPI = "/auth/api/user/phone/signup";

  static const registerOtpVerifyAPI = "/auth/api/user/verify/otp";
  static const verifyAccountOtpAPI = "/auth/api/user/verify/resent/otp";
  String logoutUserIdAPI =
      "/auth/api/user/all/logout/${sharedPreferences?.getString('userId')}";
  String logoutSessionIdAPI =
      "/auth/api/user/logout/${sharedPreferences?.getString('sessionId')}";
  String verifyAccountOtp =
      "/auth/api/resend/verification/otp/${sharedPreferences?.getString('userId')}";
  static const forgotPasswordEmailAPI =
      "/auth//api/reset/pwd/generate/token/email";
  static const resetPasswordEmailAPI = "/auth/api/verify/token/reset/pwd/";
  static const forgotPasswordPhoneAPI =
      "/auth//api/reset/pwd/generate/token/mobile";
  static const resetPasswordPhoneAPI = "/auth/api/verify/token/reset/pwd/";
  String resendEmailLink =
      "/auth/api/resend/verification/mail/${sharedPreferences?.getString('userId')}";

  //Movies Api
  static const freeMovieStreamAPI = "/movies/api/free/stream/list";
  static const movieListAPI = "/movies/api/list";
  static const movieSellListAPI = "/movies/api/sell/list";
  static const movieRentListAPI = "/movies/api/rent/list";
  static const buyMovieAPI = "/sales/api/movie/buy";
  static const rentMovieAPI = "/sales/api/movie/rent";

  // User Api
  static const userProfileAPI = "/users/user-Profile";
  static const updateMovieCount = "/users/api/activity/add/movie/stream/list";
  String getUserInfo =
      "/users/api/user/info/${sharedPreferences?.getString('userId')}";
  String getSuggestions = "/suggestions/api/movie";
  String getMovieCount =
      "/users/api/activity/count/current/month/movie/stream/${sharedPreferences?.getString('userId')}";
  String getLikedMovies =
      "/users/api/user/movie/like/info/${sharedPreferences?.getString('userId')}";
  String updateProfileImage =
      "/users/api/update/profile/image/${sharedPreferences?.getString('userId')}";
  String updateCoverImage =
      "/users/api/update/cover/image/${sharedPreferences?.getString('userId')}";
  String getFollowingList =
      "/users/api/user/following/info/${sharedPreferences?.getString('userId')}";
  String getFollowerList =
      "/users/api/user/follower/info/${sharedPreferences?.getString('userId')}";
  String monthlyStreamCount =
      "/users/api/activity/count/current/month/movie/stream/${sharedPreferences?.getString('userId')}";
  String userBuyMovies =
      "/users/api/user/movie/buy/list/${sharedPreferences?.getString('userId')}";
  String userRentMovies =
      "/users/api/user/movie/rent/list/${sharedPreferences?.getString('userId')}";
  String userProfileUpdate =
      "/users/api/update/info/${sharedPreferences?.getString('userId')}";
}
