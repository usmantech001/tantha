import 'dart:ui';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:TanthaCinema/services/global.dart';
import 'package:TanthaCinema/views/authentication/sign_in_with_email.dart';
import 'package:TanthaCinema/widgets/custom_text_field.dart';

import '../../models/login_request_model.dart';
import '../../services/auth_api_service.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/error_dialog.dart';

class ForgotPasswordEmail extends StatefulWidget {
  const ForgotPasswordEmail({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordEmail> createState() => _ForgotPasswordEmailState();
}

class _ForgotPasswordEmailState extends State<ForgotPasswordEmail> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController otpController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isApiCallProcess = false;
  bool _isObscure = true;
  String getOtp = "Send OTP";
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
                          'tantha',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFe51b43),
                            fontSize: 35.0,
                            fontFamily: 'Pacifico',
                          ),
                        ),
                      ),
                      // Positioned(
                      //   bottom: 40,
                      //   child: Text(
                      //     'the rhythm of life',
                      //     textAlign: TextAlign.center,
                      //     style: TextStyle(
                      //         color: Color(0xFF002ae0),
                      //         fontSize: 12.0,
                      //         fontFamily: 'Paprika',
                      //         fontWeight: FontWeight.w700),
                      //   ),
                      // ),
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
                          'Reset Password',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: 'GothamBold',
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CustomTextField(
                              data: Icons.email,
                              controller: emailController,
                              hintText: 'Email',
                              isObscure: false,
                              enabled: true,
                            ),
                            const SizedBox(
                              height: 20,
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
                                  //     horizontal: 30, vertical: 10),
                                ),
                                onPressed: () {
                                  final bool isValid = EmailValidator.validate(
                                      emailController.text);
                                  if (!isValid ||
                                      emailController.text.isEmpty) {
                                    showDialog(
                                        context: context,
                                        builder: (c) {
                                          return const ErrorDialog(
                                            message:
                                                "Please enter a valid email ",
                                          );
                                        });
                                    return;
                                  }
                                  setState(() {
                                    isApiCallProcess = true;
                                    getOtp = "Resend OTP";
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
                                    email: emailController.text,
                                  );

                                  AuthApiService.forgotPasswordEmail(model)
                                      .then(
                                    (response) {
                                      print(response);
                                      setState(() {
                                        isApiCallProcess = false;
                                      });

                                      if (response.status == 1) {
                                        SnackBar snackBar = SnackBar(
                                          backgroundColor: tanthaRed,
                                          content: const Text(
                                            "OTP has been send to your mail",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(snackBar);
                                      } else {
                                        Navigator.of(context).pop();
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return const ErrorDialog(
                                                message:
                                                    "Something went wrong!!",
                                              );
                                            });
                                      }
                                    },
                                  );
                                  // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                                },
                                child: Text(
                                  getOtp,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontFamily: "GothamMedium",
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            CustomTextField(
                              keyboardType: TextInputType.number,
                              data: Icons.email,
                              controller: otpController,
                              hintText: 'OTP',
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
                                  alignment: Alignment.center,
                                  children: [
                                    CustomTextField(
                                      data: Icons.lock,
                                      controller: passwordController,
                                      hintText: 'New password',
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
                            ),
                            const SizedBox(
                              height: 20,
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
                                  //     horizontal: 20, vertical: 10),
                                ),
                                onPressed: () {
                                  if (otpController.text.isEmpty ||
                                      passwordController.text.length < 7) {
                                    showDialog(
                                        context: context,
                                        builder: (c) {
                                          return const ErrorDialog(
                                            message:
                                                "Please a valid otp/strong password ",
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
                                    token_id: sharedPreferences
                                        ?.getString('token_id'),
                                    user_id:
                                        sharedPreferences?.getString('user_id'),
                                    otp: otpController.text.trim(),
                                    new_password: passwordController.text,
                                  );

                                  AuthApiService.resetPasswordEmail(model).then(
                                    (response) {
                                      print(response);
                                      setState(() {
                                        isApiCallProcess = false;
                                      });

                                      if (response.status == 200) {
                                        SnackBar snackBar = SnackBar(
                                          backgroundColor: tanthaRed,
                                          content: const Text(
                                            "Reset Password successful",
                                            style: TextStyle(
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
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return const ErrorDialog(
                                                message:
                                                    "Something went wrong!!",
                                              );
                                            });
                                      }
                                    },
                                  );
                                  // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                                },
                                child: const Text(
                                  "Reset Password",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: "GothamMedium",
                                      fontSize: 16),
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
