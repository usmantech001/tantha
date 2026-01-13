import 'dart:ui';

// import 'package:country_pickers/country.dart';
// import 'package:country_pickers/country_picker_dialog.dart';
// import 'package:country_pickers/utils/utils.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:TanthaCinema/services/global.dart';
import 'package:TanthaCinema/views/screens/sign_in_with_phone.dart';
import 'package:TanthaCinema/widgets/custom_text_field.dart';

import '../../models/login_request_model.dart';
import '../../services/auth_api_service.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/error_dialog.dart';

class ForgotPasswordPhone extends StatefulWidget {
  const ForgotPasswordPhone({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordPhone> createState() => _ForgotPasswordPhoneState();
}

class _ForgotPasswordPhoneState extends State<ForgotPasswordPhone> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController phoneController = TextEditingController();
  TextEditingController countryCodeController =
      TextEditingController(text: '91');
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30.0, vertical: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        child: const Text(
                          'Reset Password',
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
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // CustomTextField(
                            //   keyboardType: TextInputType.number,
                            //   data: Icons.add,
                            //   controller: countryCodeController,
                            //   hintText: '91',
                            //   isObscure: false,
                            //   enabled: true,
                            // ),
                            const SizedBox(
                              height: 8,
                            ),
                            CustomTextField(
                              keyboardType: TextInputType.number,
                              data: Icons.phone,
                              controller: phoneController,
                              hintText: 'phone',
                              isObscure: false,
                              enabled: true,
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                            Container(
                              alignment: Alignment.center,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: tanthaRed,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 30, vertical: 0),
                                ),
                                onPressed: () {
                                  if (countryCodeController.text.isEmpty ||
                                      phoneController.text.isEmpty ||
                                      phoneController.text.length != 10) {
                                    showDialog(
                                        context: context,
                                        builder: (c) {
                                          return const ErrorDialog(
                                            message:
                                                "Please enter a valid country code and phone ",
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
                                    country_code: countryCodeController.text,
                                    phone: phoneController.text,
                                  );

                                  AuthApiService.forgotPasswordPhone(model)
                                      .then(
                                    (response) {
                                      print(response);
                                      setState(() {
                                        isApiCallProcess = false;
                                      });

                                      if (response.status == 200) {
                                        SnackBar snackBar = SnackBar(
                                          backgroundColor: tanthaRed,
                                          content: const Text(
                                            "OTP is send to your mobile number",
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.white),
                                          ),
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(snackBar);
                                      } else if (response.status == 422) {
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return const AlertDialog();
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
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 10,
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
                              height: 8,
                            ),
                            Center(
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width,
                                child: Stack(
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
                              height: 15,
                            ),
                            Container(
                              alignment: Alignment.center,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: tanthaRed,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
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

                                  AuthApiService.resetPasswordPhone(model).then(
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
                                                    const SignInWithPhone()));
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
