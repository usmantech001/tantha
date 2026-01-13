import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:TanthaCinema/models/login_request_model.dart';
import 'package:TanthaCinema/views/screens/navigation_page.dart';

import '../../services/auth_api_service.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/error_dialog.dart';

class VerifyPhoneOtp extends StatefulWidget {
  final String? phone;
  final String? countryCode;
  final String? password;
  const VerifyPhoneOtp({Key? key, this.phone, this.countryCode, this.password})
      : super(key: key);

  @override
  State<VerifyPhoneOtp> createState() => _VerifyPhoneOtpState();
}

class _VerifyPhoneOtpState extends State<VerifyPhoneOtp> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController otpController = TextEditingController();
  bool isApiCallProcess = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(children: [
        Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            image: const DecorationImage(
              image: AssetImage("images/darkback.webp"),
              fit: BoxFit.cover,
            ),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
            child: Container(
              decoration: const BoxDecoration(color: Colors.black12),
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.12,
                  width: MediaQuery.of(context).size.width,
                  child: Stack(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white70,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: SizedBox(
                    height: 180,
                    child: Column(
                      children: [
                        Container(
                          height: 100,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                'images/logo/logo_tantha.png',
                              ),
                            ),
                          ),
                        ),
                        const Text(
                          'Tantha',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFe51b43),
                            fontSize: 35.0,
                            fontFamily: 'Pacifico',
                          ),
                        ),
                        const Text(
                          'the rhythm of life',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Color(0xFF002ae0),
                              fontSize: 11.0,
                              fontFamily: 'Paprika',
                              fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        child: const Text(
                          'Verify account',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width,
                                child: Stack(
                                  children: [
                                    CustomTextField(
                                      data: Icons.email,
                                      controller: otpController,
                                      hintText: 'OTP',
                                      isObscure: false,
                                      enabled: true,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Container(
                              alignment: Alignment.center,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: tanthaRed,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 50, vertical: 0),
                                ),
                                onPressed: () {
                                  if (otpController.text.isEmpty ||
                                      otpController.text.length != 6) {
                                    showDialog(
                                        context: context,
                                        builder: (c) {
                                          return const ErrorDialog(
                                            message: "Invalid OTP format ",
                                          );
                                        });
                                    return;
                                  }
                                  setState(() {
                                    isApiCallProcess = true;
                                  });
                                  if (isApiCallProcess) {
                                    showDialog(
                                        context: context,
                                        builder: (c) {
                                          return const Center(
                                              child:
                                                  CircularProgressIndicator());
                                        });
                                  }
                                  LoginRequestModel model = LoginRequestModel(
                                    phone: widget.phone,
                                    country_code: widget.countryCode,
                                    otp: otpController.text.trim(),
                                  );

                                  AuthApiService.verifyAccountOtp(model).then(
                                    (response) async {
                                      Fluttertoast.showToast(
                                          msg: "Response: ${response.status}",
                                          toastLength: Toast.LENGTH_LONG);
                                      print(response);
                                      setState(() {
                                        isApiCallProcess = false;
                                      });

                                      if (response.status == 1) {
                                        allMovies = await MovieApiService
                                            .getAllMovies();
                                        allFreeMovies = await MovieApiService
                                                .getFreeMovies() ??
                                            [];
                                        sellMovies = await MovieApiService
                                                .getSellMovies() ??
                                            [];
                                        rentMovies = await MovieApiService
                                                .getRentMovies() ??
                                            [];
                                        await UserApiService.getUserInfo();
                                        userRentMovies = await UserApiService
                                                .userRentMovies() ??
                                            [];
                                        userBuyMovies = await UserApiService
                                                .userBuyMovies() ??
                                            [];
                                        userLikedMovies = await UserApiService
                                                .userLikedMovies() ??
                                            [];
                                        await sharedPreferences?.setBool(
                                            "signInWithPhone", true);
                                        await sharedPreferences?.setString(
                                            "password", widget.password!);
                                        setState(() {
                                          allFreeMovies;
                                          sellMovies;
                                          rentMovies;
                                          userLikedMovies;
                                        });
                                        SnackBar snackBar = SnackBar(
                                          backgroundColor: tanthaRed,
                                          content: Text(
                                            response.msg!,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(snackBar);
                                        Navigator.of(context)
                                            .push(CustomPageRoute(
                                                child: NavigationPage(
                                          moviesModel: sellMovies,
                                        )));
                                      } else {
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return const ErrorDialog(
                                                message:
                                                    "Account verification failed",
                                              );
                                            });
                                      }
                                    },
                                  );
                                  // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                                },
                                child: const Text(
                                  "Verify",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
