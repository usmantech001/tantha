import 'dart:ui';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:TanthaCinema/views/authentication/sign_in_with_email.dart';
import 'package:TanthaCinema/widgets/custom_text_field.dart';

import '../../models/login_request_model.dart';
import '../../services/auth_api_service.dart';
import '../../services/global.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/error_dialog.dart';
import 'registerPhone.dart';

class RegisterEmail extends StatefulWidget {
  const RegisterEmail({Key? key}) : super(key: key);

  @override
  State<RegisterEmail> createState() => _RegisterEmailState();
}

class _RegisterEmailState extends State<RegisterEmail> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  bool isApiCallProcess = false;
  bool _isObscure = true;
  bool _isObscure1 = true;
  bool agree = false;
  void _toggle() {
    setState(() {
      _isObscure = !_isObscure;
    });
  }

  void _toggle1() {
    setState(() {
      _isObscure1 = !_isObscure1;
    });
  }

  validate(username, email, password, confirmPassword) {
    final bool isValid = EmailValidator.validate(email);
    if (username.toString().length < 4) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Invalid username ",
            );
          });
    } else if (!isValid) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Invalid email ",
            );
          });
    } else if (password.toString().length < 8) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Password too short ",
            );
          });
    } else if (password != confirmPassword) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Password did not match!!",
            );
          });
    } else {
      return;
    }
  }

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
    double widthSize = MediaQuery.of(context).size.width * 0.8;
    return SafeArea(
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
            filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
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
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.03,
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
                          size: 24,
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
                        bottom: 45,
                        child: Text(
                          'tantha',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFe51b43),
                            fontSize: 35.0,
                            fontFamily: 'Pacifico',
                          ),
                        ),
                      ),
                      // const Positioned(
                      //   bottom: 40,
                      //   child: Text(
                      //     'the rhythm of life',
                      //     textAlign: TextAlign.center,
                      //     style: TextStyle(
                      //         color: Color(0xFF002ae0),
                      //         fontSize: 11.0,
                      //         fontFamily: 'Paprika',
                      //         fontWeight: FontWeight.w700),
                      //   ),
                      // ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30.0, vertical: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        child: const Text(
                          'Register with Email',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'GothamBold',
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomTextField(
                              data: Icons.person,
                              controller: userNameController,
                              hintText: 'Username',
                              isObscure: false,
                              enabled: true,
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            CustomTextField(
                              data: Icons.email,
                              controller: emailController,
                              hintText: 'Example@gmail.com',
                              isObscure: false,
                              enabled: true,
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomTextField(
                                    data: Icons.lock,
                                    controller: passwordController,
                                    hintText: 'Password',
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
                                              color: Colors.grey,
                                              size: 20,
                                            )
                                          : const Icon(
                                              Icons.visibility,
                                              color: Colors.grey,
                                              size: 20,
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomTextField(
                                    data: Icons.lock,
                                    controller: confirmPasswordController,
                                    hintText: 'Confirm Password',
                                    isObscure: _isObscure1,
                                    enabled: true,
                                  ),
                                  Positioned(
                                    top: 5,
                                    right: 20,
                                    child: IconButton(
                                      onPressed: _toggle1,
                                      icon: _isObscure1
                                          ? const Icon(
                                              Icons.visibility_off_outlined,
                                              color: Colors.grey,
                                              size: 20,
                                            )
                                          : const Icon(
                                              Icons.visibility,
                                              color: Colors.grey,
                                              size: 20,
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Checkbox(
                                    activeColor: tanthaRed,
                                    value: agree,
                                    onChanged: (value) {
                                      setState(() {
                                        agree = value ?? false;
                                      });
                                    },
                                  ),
                                  Column(
                                    children: [
                                      const Text(
                                        'I have read and accept the ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: "GothamLight",
                                          wordSpacing: 1,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          showDialog<String>(
                                            context: context,
                                            builder: (BuildContext context) =>
                                                AlertDialog(
                                              insetPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 50,
                                                      horizontal: 10),
                                              backgroundColor: Colors.grey[900],
                                              content: SizedBox(
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .height *
                                                    0.8,
                                                child: Column(
                                                  children: [
                                                    Expanded(
                                                      flex: 1,
                                                      child: Stack(children: [
                                                        SizedBox(
                                                          width: MediaQuery.of(
                                                                  context)
                                                              .size
                                                              .width,
                                                          child: const Text(
                                                            'TERMS AND CONDITIONS ',
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 16,
                                                              fontFamily:
                                                                  'GothamMedium',
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                          ),
                                                        ),
                                                        Positioned(
                                                            top: -15,
                                                            right: -10,
                                                            child: IconButton(
                                                              icon: Icon(
                                                                Icons
                                                                    .cancel_outlined,
                                                                size: 20,
                                                                color:
                                                                    tanthaRed,
                                                              ),
                                                              onPressed: () {
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                            ))
                                                      ]),
                                                    ),
                                                    Expanded(
                                                      flex: 10,
                                                      child: SizedBox(
                                                        height: MediaQuery.of(
                                                                    context)
                                                                .size
                                                                .height *
                                                            0.6,
                                                        child:
                                                            SingleChildScrollView(
                                                          child: Text(
                                                            termsNCondition,
                                                            textAlign: TextAlign
                                                                .justify,
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 12,
                                                                height: 1.5,
                                                                fontFamily:
                                                                    "GothamLight"),
                                                          ),
                                                          // Column(
                                                          //   crossAxisAlignment: CrossAxisAlignment.center,
                                                          //   mainAxisAlignment: MainAxisAlignment.start,
                                                          //   children: [
                                                          //     SizedBox(
                                                          //       height: 15,
                                                          //     ),
                                                          //     Text(
                                                          //       'TERMS AND CONDITIONS ',
                                                          //       textAlign: TextAlign.center,
                                                          //       style: TextStyle(
                                                          //         color: Colors.white,
                                                          //         fontSize: 16,
                                                          //       ),
                                                          //     ),
                                                          //     SizedBox(
                                                          //       height: 20,
                                                          //     ),
                                                          //     Text(
                                                          //       termsNCondition,
                                                          //       textAlign: TextAlign.justify,
                                                          //       style: TextStyle(
                                                          //         color: Colors.white,
                                                          //         fontSize: 12,
                                                          //       ),
                                                          //     ),
                                                          //   ],
                                                          // ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'terms and conditions',
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: "GothamLight",
                                              wordSpacing: 1,
                                              decoration:
                                                  TextDecoration.underline),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            agree
                                ? Container(
                                    alignment: Alignment.center,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: tanthaRed,
                                        minimumSize: Size(widthSize, 45),
                                        maximumSize: Size(widthSize, 45),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        // padding: const EdgeInsets.symmetric(
                                        //     horizontal: 50, vertical: 10),
                                      ),
                                      onPressed: () {
                                        final bool isValid =
                                            EmailValidator.validate(
                                                emailController.text);
                                        if (userNameController.text
                                                .toString()
                                                .length <
                                            4) {
                                          showDialog(
                                              context: context,
                                              builder: (c) {
                                                return const ErrorDialog(
                                                  message: "Invalid username ",
                                                );
                                              });
                                          return;
                                        } else if (!isValid) {
                                          showDialog(
                                              context: context,
                                              builder: (c) {
                                                return const ErrorDialog(
                                                  message: "Invalid email ",
                                                );
                                              });
                                          return;
                                        } else if (passwordController.text
                                                .toString()
                                                .length <
                                            8) {
                                          showDialog(
                                              context: context,
                                              builder: (c) {
                                                return const ErrorDialog(
                                                  message:
                                                      "Password too short ",
                                                );
                                              });
                                          return;
                                        } else if (passwordController.text !=
                                            confirmPasswordController.text) {
                                          showDialog(
                                              context: context,
                                              builder: (c) {
                                                return const ErrorDialog(
                                                  message:
                                                      "Password did not match!!",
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
                                        LoginRequestModel model =
                                            LoginRequestModel(
                                          username: userNameController.text,
                                          email: emailController.text,
                                          password: passwordController.text,
                                          confirm_password:
                                              confirmPasswordController.text,
                                          day: "00",
                                          month: "00 ",
                                          year: " 0000",
                                        );

                                        AuthApiService.registerEmail(model)
                                            .then(
                                          (model1) {
                                            print(model1.msg);
                                            print(model1.status);
                                            print(model1.verification);
                                            setState(() {
                                              isApiCallProcess = false;
                                            });

                                            if (model1.status == 1) {
                                              SnackBar snackBar = SnackBar(
                                                backgroundColor: tanthaRed,
                                                content: Text(
                                                  '${model1.msg!}\n${model1.verification!}',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              );
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(snackBar);
                                              Navigator.of(context).push(
                                                  CustomPageRoute(
                                                      child:
                                                          const SignInWithEmail()));
                                            } else {
                                              String error =
                                                  model1.error?[0].msg ??
                                                      'Sign up failed!!';
                                              Navigator.of(context).pop();
                                              showDialog(
                                                  context: context,
                                                  builder: (c) {
                                                    return ErrorDialog(
                                                      message: error,
                                                    );
                                                  });
                                            }
                                          },
                                        );
                                        // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                                      },
                                      child: const Text(
                                        "Register",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontFamily: "GothamMedium"),
                                      ),
                                    ),
                                  )
                                : Container(
                                    alignment: Alignment.center,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        foregroundColor: Colors.white24,
                                        minimumSize: Size(widthSize, 45),
                                        maximumSize: Size(widthSize, 45),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        side: const BorderSide(
                                            width: 0.5, color: Colors.white10),
                                        // padding: const EdgeInsets.symmetric(
                                        //     horizontal: 50, vertical: 10),
                                      ),
                                      onPressed: () {
                                        showDialog<String>(
                                          context: context,
                                          builder: (BuildContext context) =>
                                              AlertDialog(
                                            backgroundColor: Colors.transparent,
                                            shape: const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(20.0))),
                                            insetPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 250,
                                                    horizontal: 0),
                                            content: Padding(
                                              padding:
                                                  const EdgeInsets.all(10.0),
                                              child: Stack(children: [
                                                Container(
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.5,
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.7,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    border: Border.all(
                                                        width: 1,
                                                        color: Colors.black12),
                                                    gradient: LinearGradient(
                                                        begin: FractionalOffset
                                                            .topLeft,
                                                        end: FractionalOffset
                                                            .bottomRight,
                                                        colors: [
                                                          tanthaRed,
                                                          tanthaRed
                                                              .withOpacity(0.4),
                                                        ],
                                                        stops: const [
                                                          0,
                                                          1,
                                                        ]),
                                                  ),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      const Padding(
                                                        padding: EdgeInsets.all(
                                                            15.0),
                                                        child: Text(
                                                          "NOTE",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                              fontSize: 20,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontFamily:
                                                                  "GothamMedium"),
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
                                                          alignment:
                                                              Alignment.center,
                                                          child: const Text(
                                                            "Please read and accept the terms and conditions",
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                                fontSize: 15,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Positioned(
                                                    top: 0,
                                                    right: 0,
                                                    child: IconButton(
                                                      icon: const Icon(
                                                          Icons.clear),
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                    ))
                                              ]),
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        "Register",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontFamily: "GothamMedium"),
                                      ),
                                    ),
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
                    children: const [
                      Text(
                        "Or ",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.0,
                          fontFamily: 'GothamLight',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // InkWell(
                      //   onTap: () {
                      //     Navigator.of(context)
                      //         .push(CustomPageRoute(child: RegisterPhone()));
                      //   },
                      //   child: const Text(
                      //     ' Sign up with Phone',
                      //     style: TextStyle(
                      //       color: Color(0xFFe51b43),
                      //       fontSize: 14.0,
                      //       fontFamily: 'GothamMedium',
                      //       fontWeight: FontWeight.w600,
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tanthaRed,
                      minimumSize: Size(widthSize, 45),
                      maximumSize: Size(widthSize, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      // padding: const EdgeInsets.symmetric(
                      //     horizontal: 20, vertical: 0),
                    ),
                    onPressed: () {
                      Navigator.of(context)
                          .push(CustomPageRoute(child: const RegisterPhone()));
                    },
                    child: const Text(
                      "Register with Phone ",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: "GothamMedium"),
                    ),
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
