import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:TanthaCinema/views/authentication/sign_in_with_email.dart';

import '../../services/auth_api_service.dart';
import '../../services/global.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/error_dialog.dart';

class ResendEmailLink extends StatefulWidget {
  const ResendEmailLink({
    Key? key,
  }) : super(key: key);

  @override
  State<ResendEmailLink> createState() => _ResendEmailLinkState();
}

class _ResendEmailLinkState extends State<ResendEmailLink> {
  bool isApiCallProcess = false;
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
    return SafeArea(
      child: Scaffold(
        backgroundColor: backgroundLight,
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
                        color: Colors.black,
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
                        'tantha',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFe51b43),
                          fontSize: 35.0,
                          fontFamily: 'Pacifico',
                        ),
                      ),
                      // const Text(
                      //   'the rhythm of life',
                      //   textAlign: TextAlign.center,
                      //   style: TextStyle(
                      //       color: Color(0xFF002ae0),
                      //       fontSize: 11.0,
                      //       fontFamily: 'Paprika',
                      //       fontWeight: FontWeight.w700),
                      // ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 20,
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      child: const Text(
                        'Please verify your account by confirming the link send in your email !!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 15,
                          fontFamily: 'GothamLight',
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
                          setState(() {
                            isApiCallProcess = true;
                          });

                          AuthApiService.resendEmailLink().then(
                            (response) {
                              print(response);
                              setState(() {
                                isApiCallProcess = false;
                              });

                              if (response.status == 1) {
                                SnackBar snackBar = SnackBar(
                                  backgroundColor: tanthaRed,
                                  content: Text(
                                    "${response.msg!}\n${response.verification!}",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(snackBar);
                                Navigator.of(context).push(CustomPageRoute(
                                    child: const SignInWithEmail()));
                              } else {
                                showDialog(
                                    context: context,
                                    builder: (c) {
                                      return const ErrorDialog(
                                        message: "Something went wrong",
                                      );
                                    });
                              }
                            },
                          );
                          // Navigator.push(context, MaterialPageRoute(builder: (c)=>  AssocRegFinal(phone: widget.phone,name: widget.name,password:passwordController.text)));
                        },
                        child: const Text(
                          "Resend Link",
                          style: TextStyle(
                              color: Colors.white, fontFamily: "GothamMedium"),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Center(
                      child: MyCustomButton(
                        text: 'Sign In With Email',
                        onClicked: () => Navigator.of(context).push(
                            CustomPageRoute(child: const SignInWithEmail())),
                        buttonColor: tanthaBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
