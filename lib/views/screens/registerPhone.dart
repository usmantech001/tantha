import 'dart:ui';

// import 'package:country_pickers/country.dart';
// import 'package:country_pickers/country_picker_dialog.dart';
// import 'package:country_pickers/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:TanthaCinema/views/screens/register_email.dart';
import 'package:TanthaCinema/views/screens/sign_in_with_phone.dart';
import 'package:TanthaCinema/widgets/custom_text_field.dart';

import '../../models/login_request_model.dart';
import '../../services/auth_api_service.dart';
import '../../services/global.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/error_dialog.dart';

class RegisterPhone extends StatefulWidget {
  const RegisterPhone({Key? key}) : super(key: key);

  @override
  State<RegisterPhone> createState() => _RegisterPhoneState();
}

class _RegisterPhoneState extends State<RegisterPhone> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController countryCodeController =
      TextEditingController(text: "91");
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController otpController = TextEditingController();
  bool isApiCallProcess = false;
  bool _isObscure = true;
  bool _isObscure1 = true;
  bool resend = false;
  bool show = false;
  bool agree = false;
  String? otpId = '';
  Widget? progressDialog;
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

  validate(phone, password, confirmPassword) {
    if (phone.toString().length != 10) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Invalid phone number ",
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

  // Country _selectedDialogCountry =
  //     CountryPickerUtils.getCountryByPhoneCode('91');

  // Widget _buildDialogItem(Country country) => Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: <Widget>[
  //         CountryPickerUtils.getDefaultFlagImage(country),
  //         const SizedBox(width: 8.0),
  //         Text(
  //           "+${country.phoneCode}",
  //           style: const TextStyle(color: Colors.black45),
  //         ),
  //         const SizedBox(width: 8.0),
  //         Flexible(
  //             child: Text(
  //           country.name,
  //           style: const TextStyle(color: Colors.black45),
  //         ))
  //       ],
  //     );
  // void _openCountryPickerDialog() => showDialog(
  //       context: context,
  //       builder: (context) => Theme(
  //         data: Theme.of(context).copyWith(
  //           dialogBackgroundColor: Colors.indigo[100],
  //         ),
  //         child: CountryPickerDialog(
  //           titlePadding: const EdgeInsets.all(8.0),
  //           searchCursorColor: Colors.pinkAccent,
  //           searchInputDecoration: const InputDecoration(hintText: 'Search...'),
  //           isSearchable: true,
  //           title: const Text('Select your phone code'),
  //           onValuePicked: (Country country) => setState(() {
  //             _selectedDialogCountry = country;
  //             countryCodeController.text = country.phoneCode;
  //           }),
  //           itemBuilder: _buildDialogItem,
  //           priorityList: [
  //             CountryPickerUtils.getCountryByIsoCode('TR'),
  //             CountryPickerUtils.getCountryByIsoCode('US'),
  //           ],
  //         ),
  //       ),
  //     );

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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30.0, vertical: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        child: const Text(
                          'Sign Up With Phone',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      // Center(
                      //   child: Container(
                      //     padding: const EdgeInsets.only(bottom: 15, top: 0),
                      //     width: MediaQuery.of(context).size.width * 0.8,
                      //     height: 45,
                      //     decoration: BoxDecoration(
                      //         color: Colors.white,
                      //         borderRadius:
                      //             const BorderRadius.all(Radius.circular(10)),
                      //         boxShadow: [
                      //           BoxShadow(
                      //             color: Colors.grey.shade200,
                      //             blurRadius: 2.0, // soften the shadow
                      //             spreadRadius: 2.0, //extend the shadow
                      //             offset: const Offset(
                      //               0.0, // Move to right 10  horizontally
                      //               0.0, // Move to bottom 10 Vertically
                      //             ),
                      //           )
                      //         ]),
                      //     child: ListTile(
                      //       onTap: _openCountryPickerDialog,
                      //       title: _buildDialogItem(_selectedDialogCountry),
                      //     ),
                      //   ),
                      // ),
                      Center(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // CustomTextField(
                              //   keyboardType: TextInputType.number,
                              //   data: Icons.add,
                              //   controller: countryCodeController,
                              //   hintText: 'country code (91)',
                              //   isObscure: false,
                              //   enabled: true,
                              // ),
                              const SizedBox(
                                height: 8,
                              ),
                              CustomTextField(
                                keyboardType: TextInputType.number,
                                data: Icons.call,
                                controller: phoneController,
                                hintText: 'phone',
                                isObscure: false,
                                enabled: true,
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Stack(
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
                              const SizedBox(
                                height: 5,
                              ),
                              Stack(
                                children: [
                                  CustomTextField(
                                    data: Icons.lock,
                                    controller: confirmPasswordController,
                                    hintText: 'confirm password',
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
                              const SizedBox(
                                height: 10,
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
                                            fontFamily: "Poppins",
                                            wordSpacing: 2,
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
                                                backgroundColor:
                                                    Colors.grey[900],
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
                                                            width:
                                                                MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width,
                                                            child: const Text(
                                                              'TERMS AND CONDITIONS ',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    'Poppins',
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
                                                              textAlign:
                                                                  TextAlign
                                                                      .justify,
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 12,
                                                                  height: 1.5,
                                                                  fontFamily:
                                                                      "poppins"),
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
                                                fontFamily: "Poppins",
                                                wordSpacing: 2,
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
                              agree
                                  ? Container(
                                      alignment: Alignment.center,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: tanthaRed,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 50, vertical: 10),
                                        ),
                                        onPressed: () {
                                          // validate(
                                          //     phoneController.text,
                                          //     passwordController.text,
                                          //     confirmPasswordController.text);
                                          if (phoneController.text
                                                  .toString()
                                                  .length !=
                                              10) {
                                            showDialog(
                                                context: context,
                                                builder: (c) {
                                                  return const ErrorDialog(
                                                    message:
                                                        "Invalid phone number ",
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
                                          Fluttertoast.showToast(
                                              msg: "Registering account...",
                                              toastLength: Toast.LENGTH_SHORT);
                                          setState(() {
                                            isApiCallProcess = true;
                                            show = true;
                                          });

                                          // showDialog(
                                          //     context: context,
                                          //     builder: (context) {
                                          //       if (!isApiCallProcess) {
                                          //         Navigator.of(context,
                                          //                 rootNavigator: true)
                                          //             .pop();
                                          //       }
                                          //       return const Center(
                                          //           child:
                                          //               CircularProgressIndicator());
                                          //     });
                                          LoginRequestModel model =
                                              LoginRequestModel(
                                            country_code:
                                                countryCodeController.text,
                                            phone: phoneController.text,
                                            password: passwordController.text,
                                          );

                                          AuthApiService.registerPhone(model)
                                              .then(
                                            (model1) {
                                              print(model1.msg);
                                              print(model1.status);
                                              print(model1.otp_id);
                                              print(model1.user_id);
                                              setState(() {
                                                print(
                                                    "**********************api call stop**********************");
                                                isApiCallProcess = false;
                                                print(
                                                    "**********************api call stop:$isApiCallProcess**********************");
                                                otpId =
                                                    model1.otp_id.toString();
                                              });

                                              if (model1.status == 200) {
                                                SnackBar snackBar = SnackBar(
                                                  backgroundColor: tanthaRed,
                                                  content: Text(
                                                    model1.msg!,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                );
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(snackBar);
                                                // Navigator.of(context).push(
                                                //     CustomPageRoute(
                                                //         child: const HomePage()));
                                              } else if (model1.error != null) {
                                                showDialog(
                                                    context: context,
                                                    builder: (c) {
                                                      return ErrorDialog(
                                                        message: model1
                                                            .error![0].msg!,
                                                      );
                                                    });
                                              } else {
                                                showDialog(
                                                    context: context,
                                                    builder: (c) {
                                                      return const ErrorDialog(
                                                        message:
                                                            'Sign up failed!!',
                                                      );
                                                    });
                                              }
                                            },
                                          );
                                          // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                                        },
                                        child: const Text(
                                          "Next",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Container(
                                      alignment: Alignment.center,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.black12,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 50, vertical: 10),
                                        ),
                                        onPressed: () {
                                          showDialog<String>(
                                            context: context,
                                            builder: (BuildContext context) =>
                                                AlertDialog(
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
                                                      vertical: 250,
                                                      horizontal: 0),
                                              content: Padding(
                                                padding:
                                                    const EdgeInsets.all(10.0),
                                                child: Stack(children: [
                                                  Container(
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
                                                              .start,
                                                      children: [
                                                        const Padding(
                                                          padding:
                                                              EdgeInsets.all(
                                                                  15.0),
                                                          child: Text(
                                                            "NOTE",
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
                                                              "Please read and accept the terms and conditions",
                                                              textAlign:
                                                                  TextAlign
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
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                      ))
                                                ]),
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          "Next",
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
                              show
                                  ? CustomTextField(
                                      keyboardType: TextInputType.number,
                                      data: Icons.email_outlined,
                                      controller: otpController,
                                      hintText: 'OTP',
                                      isObscure: false,
                                      enabled: true,
                                    )
                                  : Container(),
                              const SizedBox(
                                height: 10,
                              ),
                              show
                                  ? Container(
                                      alignment: Alignment.center,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: tanthaRed,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 50, vertical: 10),
                                        ),
                                        onPressed: () {
                                          if (otpController.text.length != 6 ||
                                              otpController.text.isEmpty) {
                                            showDialog(
                                                context: context,
                                                builder: (c) {
                                                  return const ErrorDialog(
                                                    message: "Invalid OTP",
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
                                            otp_id: otpId,
                                            otp: otpController.text,
                                          );

                                          AuthApiService.registerOtp(model)
                                              .then(
                                            (model1) async {
                                              print(model1.msg);
                                              print(model1.status);
                                              setState(() {
                                                isApiCallProcess = false;
                                              });

                                              if (model1.status == 1) {
                                                SnackBar snackBar = SnackBar(
                                                  backgroundColor: tanthaRed,
                                                  content: Text(
                                                    model1.msg!,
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
                                                            const SignInWithPhone()));
                                              } else {
                                                showDialog(
                                                    context: context,
                                                    builder: (c) {
                                                      return ErrorDialog(
                                                        message: model1.msg!,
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
                                      // resend
                                      //     ? ElevatedButton(
                                      //         child: const Text(
                                      //           "Verify",
                                      //           style: TextStyle(
                                      //             color: Colors.white,
                                      //             fontWeight: FontWeight.bold,
                                      //           ),
                                      //         ),
                                      //         style: ElevatedButton.styleFrom(
                                      //           backgroundColor: tanthaRed,
                                      //           padding: const EdgeInsets.symmetric(
                                      //               horizontal: 50, vertical: 10),
                                      //         ),
                                      //         onPressed: () {
                                      //           if (otpController.text.isEmpty) {
                                      //             showDialog(
                                      //                 context: context,
                                      //                 builder: (c) {
                                      //                   return const ErrorDialog(
                                      //                     message:
                                      //                         "Please fill all the fields ",
                                      //                   );
                                      //                 });
                                      //             return;
                                      //           }
                                      //           setState(() {
                                      //             isApiCallProcess = true;
                                      //           });
                                      //
                                      //           LoginRequestModel model =
                                      //               LoginRequestModel(
                                      //             phone: phoneController.text,
                                      //             country_code:
                                      //                 countryCodeController.text,
                                      //             otp: otpController.text.trim(),
                                      //           );
                                      //
                                      //           APIService.verifyAccountOtp(model).then(
                                      //             (response) {
                                      //               print(response);
                                      //               setState(() {
                                      //                 isApiCallProcess = false;
                                      //               });
                                      //
                                      //               if (response.status == 1) {
                                      //                 SnackBar snackBar = SnackBar(
                                      //                   content: Text(
                                      //                     response.msg!,
                                      //                     style: TextStyle(
                                      //                       fontSize: 14,
                                      //                     ),
                                      //                   ),
                                      //                 );
                                      //                 ScaffoldMessenger.of(context)
                                      //                     .showSnackBar(snackBar);
                                      //                 Navigator.of(context).push(
                                      //                     CustomPageRoute(
                                      //                         child: const HomePage()));
                                      //               } else {
                                      //                 showDialog(
                                      //                     context: context,
                                      //                     builder: (c) {
                                      //                       return const ErrorDialog(
                                      //                         message:
                                      //                             "Account verification failed",
                                      //                       );
                                      //                     });
                                      //               }
                                      //             },
                                      //           );
                                      //         },
                                      //       )
                                      //     : ElevatedButton(
                                      //         child: const Text(
                                      //           "Verify",
                                      //           style: TextStyle(
                                      //             color: Colors.white,
                                      //             fontWeight: FontWeight.bold,
                                      //           ),
                                      //         ),
                                      //         style: ElevatedButton.styleFrom(
                                      //           backgroundColor: tanthaRed,
                                      //           padding: const EdgeInsets.symmetric(
                                      //               horizontal: 50, vertical: 10),
                                      //         ),
                                      //         onPressed: () {
                                      //           if (otpController.text.length != 6 ||
                                      //               otpController.text.isEmpty) {
                                      //             showDialog(
                                      //                 context: context,
                                      //                 builder: (c) {
                                      //                   return const ErrorDialog(
                                      //                     message: "Invalid OTP",
                                      //                   );
                                      //                 });
                                      //             return;
                                      //           }
                                      //           setState(() {
                                      //             isApiCallProcess = true;
                                      //           });
                                      //           RegisterOtpVerifyModel model =
                                      //               RegisterOtpVerifyModel(
                                      //             otp_id: otpId,
                                      //             otp: otpController.text,
                                      //           );
                                      //
                                      //           APIService.registerOtp(model).then(
                                      //             (model1) {
                                      //               print(model1.msg);
                                      //               print(model1.status);
                                      //               setState(() {
                                      //                 isApiCallProcess = false;
                                      //               });
                                      //
                                      //               if (model1.status == 1) {
                                      //                 SnackBar snackBar = SnackBar(
                                      //                   content: Text(
                                      //                     model1.msg!,
                                      //                     style: const TextStyle(
                                      //                       fontSize: 14,
                                      //                     ),
                                      //                   ),
                                      //                 );
                                      //                 ScaffoldMessenger.of(context)
                                      //                     .showSnackBar(snackBar);
                                      //                 Navigator.of(context).push(
                                      //                     CustomPageRoute(
                                      //                         child: const HomePage()));
                                      //               } else {
                                      //                 showDialog(
                                      //                     context: context,
                                      //                     builder: (c) {
                                      //                       return ErrorDialog(
                                      //                         message: model1.msg!,
                                      //                       );
                                      //                     });
                                      //               }
                                      //             },
                                      //           );
                                      //           // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                                      //         },
                                      //       ),
                                    )
                                  : Container(),
                              const SizedBox(
                                height: 5,
                              ),
                              // Container(
                              //   alignment: Alignment.center,
                              //   child: ElevatedButton(
                              //     child: const Text(
                              //       "Resend OTP",
                              //       style: TextStyle(
                              //         color: Colors.white,
                              //         fontWeight: FontWeight.bold,
                              //       ),
                              //     ),
                              //     style: ElevatedButton.styleFrom(
                              //       backgroundColor: tanthaRed,
                              //       padding: const EdgeInsets.symmetric(
                              //           horizontal: 30, vertical: 0),
                              //     ),
                              //     onPressed: () {
                              //       setState(() {
                              //         isApiCallProcess = true;
                              //       });
                              //
                              //       APIService.accountVerifyOtp().then(
                              //         (response) {
                              //           print(response);
                              //           setState(() {
                              //             isApiCallProcess = false;
                              //           });
                              //
                              //           if (response.status == 1) {
                              //             SnackBar snackBar = SnackBar(
                              //               content: Text(
                              //                 response.msg!,
                              //                 style: const TextStyle(
                              //                   fontSize: 14,
                              //                 ),
                              //               ),
                              //             );
                              //             ScaffoldMessenger.of(context)
                              //                 .showSnackBar(snackBar);
                              //           } else {
                              //             showDialog(
                              //                 context: context,
                              //                 builder: (c) {
                              //                   return ErrorDialog(
                              //                     message: response.msg!,
                              //                   );
                              //                 });
                              //           }
                              //         },
                              //       );
                              //       // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                              //     },
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height * 0.02,
                  margin: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        "Or ",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.0,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // InkWell(
                      //   onTap: () {
                      //     Navigator.of(context)
                      //         .push(CustomPageRoute(child: RegisterEmail()));
                      //   },
                      //   child: const Text(
                      //     ' Sign up with Email',
                      //     style: TextStyle(
                      //       color: Color(0xFFe51b43),
                      //       fontSize: 14.0,
                      //       fontFamily: 'Poppins',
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 0),
                    ),
                    onPressed: () {
                      Navigator.of(context)
                          .push(CustomPageRoute(child: const RegisterEmail()));
                    },
                    child: const Text(
                      "Sign Up with Email ",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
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
