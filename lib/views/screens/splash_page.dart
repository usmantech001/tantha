import 'dart:async';
import 'dart:convert';

//Packages
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:TanthaCinema/services/config.dart';
import 'package:upgrader/upgrader.dart';

import '../../services/movie_api_service.dart';

class SplashPage extends StatefulWidget {
  final VoidCallback onInitializationComplete;

  const SplashPage({
    Key? key,
    required this.onInitializationComplete,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _SplashPageState();
  }
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 0)).then(
      (_) => _setup(context).then(
        (_) => widget.onInitializationComplete(),
      ),
    );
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
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: UpgradeAlert(
          child: Container(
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
                    //     'Tantha',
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
      ),
    );
  }
}
