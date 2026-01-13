import 'dart:ui';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:TanthaCinema/services/movie_api_service.dart';
import 'package:TanthaCinema/views/screens/forgot_password_email.dart';
import 'package:TanthaCinema/views/screens/navigation_page.dart';
import 'package:TanthaCinema/views/screens/register_email.dart';
import 'package:TanthaCinema/views/screens/resend_email_verification.dart';
import 'package:TanthaCinema/widgets/custom_text_field.dart';

import '../../models/login_request_model.dart';
import '../../services/auth_api_service.dart';
import '../../services/global.dart';
import '../../services/user_api_service.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/error_dialog.dart';
import '../../widgets/snackbar.dart';

class SignInWithEmail extends StatefulWidget {
  const SignInWithEmail({Key? key}) : super(key: key);

  @override
  State<SignInWithEmail> createState() => _SignInWithEmailState();
}

class _SignInWithEmailState extends State<SignInWithEmail> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isApiCallProcess = false;
  bool _isObscure = true;
  Widget? progressDialog;
  void _toggle() {
    setState(() {
      _isObscure = !_isObscure;
    });
  }

  validate(email, password) {
    final bool isValid = EmailValidator.validate(email);
    if (password.toString().length < 8 || isValid == false) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Please enter a  valid Password  ",
            );
          });
    }
  }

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
                  height: MediaQuery.of(context).size.height * 0.05,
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
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.28,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        height: MediaQuery.of(context).size.height * 0.15,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(
                              'images/logo/logo_tantha.png',
                            ),
                          ),
                        ),
                      ),
                      const Positioned(
                        bottom: 50,
                        child: Text(
                          'Tantha',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFe51b43),
                            fontSize: 35.0,
                            fontFamily: 'Pacifico',
                          ),
                        ),
                      ),
                      const Positioned(
                        bottom: 40,
                        child: Text(
                          'the rhythm of life',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Color(0xFF002ae0),
                              fontSize: 11.0,
                              fontFamily: 'Paprika',
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30.0, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        child: const Text(
                          'Sign In With Email',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              data: Icons.email,
                              controller: emailController,
                              hintText: 'example@gmail.com',
                              isObscure: false,
                              enabled: true,
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Center(
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width,
                                child: Stack(
                                  children: [
                                    CustomTextField(
                                      data: Icons.lock,
                                      controller: passwordController,
                                      hintText: 'password',
                                      isObscure: _isObscure,
                                      enabled: true,
                                    ),
                                    Positioned(
                                      top: 5,
                                      right: 20,
                                      child: IconButton(
                                        onPressed: _toggle,
                                        icon: _isObscure
                                            ? const Icon(
                                                Icons.visibility_off_outlined,
                                                color: Colors.black,
                                                size: 20,
                                              )
                                            : const Icon(
                                                Icons.visibility,
                                                color: Colors.black,
                                                size: 20,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Container(
                              alignment: Alignment.topRight,
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (c) =>
                                              const ForgotPasswordEmail()));
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(12.0),
                                  child: Text(
                                    "Forgot Password",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                    ),
                                  ),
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
                                      horizontal: 50, vertical: 10),
                                ),
                                onPressed: () {
                                  final bool isValid = EmailValidator.validate(
                                      emailController.text);
                                  if (!isValid ||
                                      passwordController.text.length < 6) {
                                    showDialog(
                                        context: context,
                                        builder: (c) {
                                          return const ErrorDialog(
                                            message:
                                                "Please enter a valid email/strong password ",
                                          );
                                        });
                                    return;
                                  }
                                  setState(() {
                                    isApiCallProcess = true;
                                  });
                                  if (isApiCallProcess) {
                                    progressDialog =
                                        const CircularProgressIndicator();
                                    showDialog(
                                        context: context,
                                        builder: (c) {
                                          return Center(child: progressDialog);
                                        });
                                  }
                                  LoginRequestModel model = LoginRequestModel(
                                    email: emailController.text,
                                    password: passwordController.text,
                                  );

                                  AuthApiService.loginWithEmail(model).then(
                                    (response) async {
                                      Fluttertoast.showToast(
                                          msg: "Response: ${response.status}",
                                          toastLength: Toast.LENGTH_LONG);
                                      print(response);
                                      setState(() {
                                        isApiCallProcess = false;
                                      });

                                      if (response.status == 200) {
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
                                        // await sharedPreferences?.setBool(
                                        //     "signInWithPhone", false);
                                        // await sharedPreferences?.setString(
                                        //     "password", passwordController.text);
                                        setState(() {
                                          allFreeMovies;
                                          sellMovies;
                                          rentMovies;
                                          userLikedMovies;
                                        });
                                        SnackBar snackBar = SnackBar(
                                          backgroundColor: tanthaRed,
                                          content: const Text(
                                            "Login successful",
                                            style: TextStyle(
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
                                      } else if (response.status == 401) {
                                        Navigator.of(context).push(
                                            CustomPageRoute(
                                                child:
                                                    const ResendEmailLink()));
                                      } else if (response.status == 422) {
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return AlertDialog(
                                                backgroundColor:
                                                    Colors.transparent,
                                                shape:
                                                    const RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    20.0))),
                                                insetPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 150,
                                                        horizontal: 0),
                                                content: Padding(
                                                  padding: const EdgeInsets.all(
                                                      10.0),
                                                  child: Container(
                                                    height:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .height *
                                                            0.5,
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.7,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      border: Border.all(
                                                          width: 1,
                                                          color:
                                                              Colors.black12),
                                                      gradient: LinearGradient(
                                                          begin:
                                                              FractionalOffset
                                                                  .topLeft,
                                                          end: FractionalOffset
                                                              .bottomRight,
                                                          colors: [
                                                            tanthaRed,
                                                            tanthaRed
                                                                .withOpacity(
                                                                    0.4),
                                                          ],
                                                          stops: const [
                                                            0,
                                                            1,
                                                          ]),
                                                    ),
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        const Padding(
                                                          padding:
                                                              EdgeInsets.all(
                                                                  8.0),
                                                          child: Text(
                                                            "Error!!",
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                fontFamily:
                                                                    "Poppins"),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(8.0),
                                                          child: Container(
                                                            alignment: Alignment
                                                                .center,
                                                            child: const Text(
                                                              "Please logout from other device",
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                  fontSize: 18,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 50,
                                                        ),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceEvenly,
                                                          children: [
                                                            InkWell(
                                                              onTap: () {
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                              child: Container(
                                                                height: 30,
                                                                width: 100,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  border: Border.all(
                                                                      width: 1,
                                                                      color: Colors
                                                                          .black12),
                                                                  gradient: const LinearGradient(
                                                                      begin: FractionalOffset
                                                                          .topLeft,
                                                                      end: FractionalOffset
                                                                          .bottomRight,
                                                                      colors: [
                                                                        Colors
                                                                            .black87,
                                                                        Colors
                                                                            .black12,
                                                                      ],
                                                                      stops: [
                                                                        0,
                                                                        1,
                                                                      ]),
                                                                ),
                                                                child:
                                                                    const Center(
                                                                  child: Text(
                                                                      "Close",
                                                                      style:
                                                                          TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                      )),
                                                                ),
                                                              ),
                                                            ),
                                                            InkWell(
                                                              onTap: () {
                                                                AuthApiService
                                                                        .logOutUser()
                                                                    .then(
                                                                        (model) async {
                                                                  if (model
                                                                          .status ==
                                                                      1) {
                                                                    await sharedPreferences
                                                                        ?.clear();
                                                                    Navigator
                                                                        .pushNamedAndRemoveUntil(
                                                                      context,
                                                                      'splash',
                                                                      (route) =>
                                                                          false,
                                                                    );
                                                                    SnackBar
                                                                        snackBar =
                                                                        const Snackbar(text: 'Logout Successful')
                                                                            as SnackBar;
                                                                    ScaffoldMessenger.of(
                                                                            context)
                                                                        .showSnackBar(
                                                                            snackBar);
                                                                  } else {
                                                                    SnackBar
                                                                        snackBar =
                                                                        const Snackbar(text: 'Error Connection')
                                                                            as SnackBar;
                                                                    ScaffoldMessenger.of(
                                                                            context)
                                                                        .showSnackBar(
                                                                            snackBar);
                                                                  }
                                                                });
                                                              },
                                                              child: Container(
                                                                height: 30,
                                                                width: 100,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  border: Border.all(
                                                                      width: 1,
                                                                      color: Colors
                                                                          .black12),
                                                                  gradient: const LinearGradient(
                                                                      begin: FractionalOffset
                                                                          .topLeft,
                                                                      end: FractionalOffset
                                                                          .bottomRight,
                                                                      colors: [
                                                                        Colors
                                                                            .black87,
                                                                        Colors
                                                                            .black12,
                                                                      ],
                                                                      stops: [
                                                                        0,
                                                                        1,
                                                                      ]),
                                                                ),
                                                                child:
                                                                    const Center(
                                                                  child: Text(
                                                                      "Log Out",
                                                                      style: TextStyle(
                                                                          color: Colors
                                                                              .white,
                                                                          fontWeight:
                                                                              FontWeight.w600)),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            });
                                      } else if (response.status == 400) {
                                        Fluttertoast.showToast(
                                            msg: "Account does not exist",
                                            toastLength: Toast.LENGTH_LONG);
                                        Navigator.pop(context);
                                        Navigator.of(context).push(
                                            CustomPageRoute(
                                                child: const RegisterEmail()));
                                      } else {
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return ErrorDialog(
                                                message: "Sign in failed...\n"
                                                    "${response.error}",
                                              );
                                            });
                                      }
                                    },
                                  );
                                  // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                                },
                                child: const Text(
                                  "Sign In",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height * 0.05,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't Have An Account? ",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.0,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                              CustomPageRoute(child: const RegisterEmail()));
                        },
                        child: const Text(
                          ' Sign Up.',
                          style: TextStyle(
                            color: Color(0xFFe51b43),
                            fontSize: 14.0,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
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
