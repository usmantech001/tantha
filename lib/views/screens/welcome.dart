import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:TanthaCinema/views/authentication/registerPhone.dart';
import 'package:TanthaCinema/views/authentication/register_email.dart';
import 'package:TanthaCinema/views/authentication/sign_in_with_phone.dart';
import 'package:upgrader/upgrader.dart';

import '../../services/global.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/custom_page_route.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({
    Key? key,
  }) : super(key: key);

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  void initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return UpgradeAlert(
      child: SafeArea(
        child: Stack(children: [
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.0),
              image: const DecorationImage(
                image: AssetImage("images/backgroundImage.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
              child: Container(
                decoration: const BoxDecoration(color: Colors.black12),
              ),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.25,
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.3,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Container(
                          height: MediaQuery.of(context).size.height * 0.18,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                'images/logo/logo_tantha.png',
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          bottom: 40,
                          child: Text(
                            'Tantha Cinema',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Color(0xFFe51b43),
                                fontSize: 30.0,
                                fontFamily: 'Pacifico',
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  const Text(
                    "Already have an account ? ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.0,
                      fontFamily: 'GothamLight',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  MyCustomButton(
                    text: 'Sign In',
                    onClicked: () => Navigator.of(context)
                        .push(CustomPageRoute(child: const SignInWithPhone())),
                    buttonColor: tanthaRed,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  const Text(
                    "Not a member yet ?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.0,
                      fontFamily: 'GothamLight',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Container(
                    child: MyCustomButton(
                      text: 'Sign Up',
                      onClicked: () => Navigator.of(context)
                          .push(CustomPageRoute(child: const RegisterPhone())),
                      buttonColor: tanthaBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
