import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
// import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:TanthaCinema/views/landing_page/navigation_page.dart';
import 'package:TanthaCinema/views/screens/welcome.dart';

import '../../services/config.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';

class MySplashScreen extends StatefulWidget {
  const MySplashScreen({Key? key}) : super(key: key);

  @override
  _MySplashScreenState createState() => _MySplashScreenState();
}

class _MySplashScreenState extends State<MySplashScreen> {
  // bool verify = false;
  // verifyAccount() {
  //   bool isLoggedIn = sharedPreferences?.getBool('isLoggedIn') ?? false;
  //   if (isLoggedIn == true) {
  //     if (signInWithPhone) {
  //       LoginRequestModel model = LoginRequestModel(
  //         country_code: countryCode,
  //         phone: phone,
  //         password: password,
  //       );
  //
  //       AuthApiService.loginWithPhone(model).then(
  //         (response) async {
  //           print(response);
  //           if (response == 200) {
  //             setState(() {
  //               verify = true;
  //             });
  //           }
  //         },
  //       );
  //     } else {
  //       LoginRequestModel model = LoginRequestModel(
  //         email: email,
  //         password: password,
  //       );
  //
  //       AuthApiService.loginWithEmail(model).then(
  //         (response) async {
  //           print(response.status);
  //           if (response.status == 200) {
  //             setState(() {
  //               verify = true;
  //             });
  //           }
  //         },
  //       );
  //     }
  //   }
  // }

  startTimer() {
    Timer(const Duration(seconds: 3), () async {
      bool isLoggedIn = sharedPreferences?.getBool('isLoggedIn') ?? false;

      String? userId = sharedPreferences?.getString('userId');
      if (kDebugMode) {
        print("***************user info***************");
        print(isLoggedIn);
        print(userId);
        print(sharedPreferences!.getString('username'));
        // print("***************$signInWithPhone***************");
      }
      if (isLoggedIn == true) {
        allMovies = await MovieApiService.getAllMovies();
        Hive.box("Movies").put("allMovies", allMovies ?? []);

        allFreeMovies = await MovieApiService.getFreeMovies() ?? [];
        Hive.box("Movies").put("allFreeMovies", allFreeMovies ?? []);

        sellMovies = await MovieApiService.getSellMovies() ?? [];
        Hive.box("Movies").put("sellMovies", sellMovies);

        rentMovies = await MovieApiService.getRentMovies() ?? [];

        Hive.box("Movies").put("rentMovies", rentMovies);

        await UserApiService.getUserInfo();
        userRentMovies = await UserApiService.userRentMovies() ?? [];
        Hive.box("Movies").put("userRentMovies", userRentMovies);

        userBuyMovies = await UserApiService.userBuyMovies() ?? [];
        Hive.box("Movies").put("userBuyMovies", userBuyMovies);

        userLikedMovies = await UserApiService.userLikedMovies() ?? [];
        Hive.box("Movies").put("userLikedMovies", userLikedMovies);

        userMovieCount = await UserApiService.userMovieCount();
        print(
            "**************** Movie Count : $userMovieCount *********************");

        // Call suggeon list
        suggestionList = await UserApiService.getSuggestionList();
        setState(() {
          allFreeMovies;
          sellMovies;
          rentMovies;
          userLikedMovies;
          suggestionList;
        });
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (c) => NavigationPage(
                      moviesModel: sellMovies,
                    )));
      } else {
        if (kDebugMode) {
          print('$isLoggedIn');
        }
        allMovies = await MovieApiService.getAllMovies();
        Hive.box("Movies").put("allMovies", allMovies ?? []);

        allFreeMovies = await MovieApiService.getFreeMovies() ?? [];
        Hive.box("Movies").put("allFreeMovies", allFreeMovies ?? []);

        sellMovies = await MovieApiService.getSellMovies() ?? [];
        Hive.box("Movies").put("sellMovies", sellMovies);

        rentMovies = await MovieApiService.getRentMovies() ?? [];

        Hive.box("Movies").put("rentMovies", rentMovies);
        // Navigator.push(
        //     context, MaterialPageRoute(builder: (c) => const WelcomePage()));
        suggestionList = await UserApiService.getSuggestionList();
        setState(() {
          allFreeMovies;
          sellMovies;
          rentMovies;
          userLikedMovies;
          suggestionList;
        });
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (c) => NavigationPage(
                      moviesModel: sellMovies,
                    )));
      }
    });
  }

  Future<void> _setup(BuildContext _context) async {
    final getIt = GetIt.instance;

    final configFile = await rootBundle.loadString('assets/config/main.json');
    final configData = jsonDecode(configFile);
    Config.apiURL = configData['BASE_API_URL'];

    getIt.registerSingleton<MovieApiService>(
      MovieApiService(),
    );
  }

  @override
  void initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);

    Future.delayed(const Duration(seconds: 1)).then(
      (_) => _setup(context).then(
        (_) => startTimer(),
      ),
    );
    initPlatformState();
    super.initState();
  }

  static const String oneSignalAppId = "41d24665-75c7-4ac9-8593-b4203d9c039f";
  Future<void> initPlatformState() async {
    // OneSignal.initialize(oneSignalAppId);
    // OneSignal.Notifications.addPermissionObserver((accepted) {});
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: Center(
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                          image: AssetImage(
                            'images/logo/tanthagif.gif',
                          ),
                          fit: BoxFit.cover),
                    ),
                  ),
                  // Positioned(
                  //   bottom: 25,
                  //   child: Text(
                  //     'tantha cinema',
                  //     textAlign: TextAlign.center,
                  //     style: TextStyle(
                  //         color: Color(0xFFe51b43),
                  //         fontSize: 35.0,
                  //         fontFamily: 'Pacifico',
                  //         fontWeight: FontWeight.w500),
                  //   ),
                  // ),
                  // Positioned(
                  //   bottom: 10,
                  //   child: Text(
                  //     'the rhythm of life',
                  //     textAlign: TextAlign.center,
                  //     style: TextStyle(
                  //         color: Color(0xFF002ae0),
                  //         fontSize: 14.0,
                  //         fontFamily: 'Paprika',
                  //         fontWeight: FontWeight.w700),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
