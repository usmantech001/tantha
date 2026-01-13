import 'dart:ui';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:TanthaCinema/views/screens/welcome.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/auth_api_service.dart';
import '../../services/global.dart';
import '../../widgets/snackbar.dart';
import 'download_page.dart';
import 'mail.dart';
import 'my_profile.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({Key? key}) : super(key: key);

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  String? profileImage = sharedPreferences?.getString('profileImage');
  String? coverImage = sharedPreferences?.getString('coverImage');
  double? height;
  double? width;
  initImage() {
    if (profileImage == null) {
      setState(() {
        profileImage = sharedPreferences?.getString('profileImg');
      });
    } else {
      setState(() {
        profileImage = sharedPreferences?.getString('profileImage');
      });
    }
    if (coverImage == null) {
      setState(() {
        coverImage = sharedPreferences?.getString('coverImg');
      });
    } else {
      setState(() {
        coverImage = sharedPreferences?.getString('coverImage');
      });
    }
  }

  @override
  void initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
    initImage();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
    bool isLoggedIn = sharedPreferences?.getBool('isLoggedIn') ?? false;
    if (!isLoggedIn) {
      return Drawer(
        backgroundColor: Colors.black,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.3,
              width: MediaQuery.of(context).size.width,
              child: FadeInImage(
                  placeholder: const AssetImage(
                    "images/logo/logo_tantha.png",
                  ),
                  image: const AssetImage(
                    "images/logo/logo_tantha.png",
                  ),
                  fit: BoxFit.contain,
                  imageErrorBuilder: (ctx, exception, stackTrace) {
                    return Container(
                      decoration: const BoxDecoration(
                          image: DecorationImage(
                        image: AssetImage(
                          "images/coverImage.jpg",
                        ),
                        fit: BoxFit.cover,
                      )),
                    );
                  }),
            ),
            //overflow in phone
            Padding(
              padding: const EdgeInsets.only(left: 0, top: 10.0),
              child: InkWell(
                onTap: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (c) => const WelcomePage()));
                },
                child: const Center(
                  child: Text(
                    'Create account',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'GothamBold',
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.red, // Set underline color to red
                      decorationThickness: 1,
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      );
    }
    return Drawer(
      backgroundColor: Colors.black,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          //overflow in phone
          Stack(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.3,
                width: MediaQuery.of(context).size.width,
                child: FadeInImage(
                    placeholder: const AssetImage(
                      "images/logo/logo_tantha.png",
                    ),
                    image: NetworkImage(
                      coverImage!,
                    ),
                    fit: BoxFit.cover,
                    imageErrorBuilder: (ctx, exception, stackTrace) {
                      return Container(
                        decoration: const BoxDecoration(
                            image: DecorationImage(
                          image: AssetImage(
                            "images/coverImage.jpg",
                          ),
                          fit: BoxFit.cover,
                        )),
                      );
                    }),
              ),
              BackdropFilter(
                filter: ImageFilter.blur(
                    sigmaX: 5, sigmaY: 5, tileMode: TileMode.clamp),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.33,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                      // color: Colors.black.withOpacity(0.4),
                      gradient: LinearGradient(
                          begin: FractionalOffset.topCenter,
                          end: FractionalOffset.bottomCenter,
                          colors: [
                        Colors.black.withOpacity(0.1),
                        Colors.black,
                      ],
                          stops: const [
                        0.35,
                        0.9,
                      ])),
                ),
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.33,
                width: MediaQuery.of(context).size.width,
                child: DrawerHeader(
                  decoration: const BoxDecoration(
                    color: Colors.white10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // height: MediaQuery.of(context).size.height * 0.14,
                      // width: MediaQuery.of(context).size.height * 0.14,
                      CircleAvatar(
                        foregroundColor: Colors.white,
                        radius: 50,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(60),
                          child: FadeInImage(
                              width: MediaQuery.of(context).size.width * 0.33,
                              placeholder: const AssetImage(
                                "images/logo/logo_tantha.png",
                              ),
                              image: NetworkImage(
                                profileImage!,
                              ),
                              fit: BoxFit.cover,
                              imageErrorBuilder: (ctx, exception, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(60),
                                      image: const DecorationImage(
                                        image: AssetImage(
                                          "images/logo/logo_tantha.png",
                                        ),
                                        fit: BoxFit.cover,
                                      )),
                                );
                              }),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.only(top: 5),
                        height: MediaQuery.of(context).size.height * 0.04,
                        child: Text(
                          sharedPreferences!.getString('username')!,
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontFamily: 'GothamBold',
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 15,
                        child: Text(
                          " ${sharedPreferences!.getString('accountType')!.toUpperCase()} Subscription",
                          style: TextStyle(
                              fontSize: 12.0,
                              fontFamily: 'GothamMedium',
                              color: Colors.blue.shade50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Positioned(
              //   top: 50,
              //   right: 30,
              //   child: InkWell(
              //     onTap: () {
              //       Navigator.of(context).push(MaterialPageRoute(
              //           builder: (context) => ImageFromGalleryEx()));
              //     },
              //     child: Icon(
              //       Icons.camera_alt,
              //       color: Colors.grey[500],
              //     ),
              //   ),
              // )
            ],
          ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.account_circle,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const MyProfilePage()));

              // Update the state of the app
              // ...
              // Then close the drawer
            },
          ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.save_alt,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text('Download Library'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const DownloadPage()));
            },
          ),
          Divider(
            color: Colors.grey[600],
          ),
          // Container(
          //   padding:
          //       const EdgeInsets.symmetric(vertical: 5.0, horizontal: 10.0),
          //   child: Text(
          //     'Settings And Privacy',
          //     style: TextStyle(
          //         color: Colors.grey[600],
          //         fontSize: 13,
          //         fontWeight: FontWeight.w600),
          //   ),
          // ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.assignment_outlined,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text('Terms And Conditions'),
            onTap: () {
              Navigator.pop(context);
              showDialog<String>(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  insetPadding:
                      const EdgeInsets.symmetric(vertical: 50, horizontal: 10),
                  backgroundColor: Colors.grey[900],
                  content: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.8,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Stack(children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: const Text(
                                'TERMS AND CONDITIONS ',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'GothamBold',
                                ),
                              ),
                            ),
                            Positioned(
                                top: -15,
                                right: -10,
                                child: IconButton(
                                  icon: Icon(
                                    Icons.cancel_outlined,
                                    size: 20,
                                    color: tanthaRed,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ))
                          ]),
                        ),
                        Expanded(
                          flex: 10,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: SingleChildScrollView(
                              child: Text(
                                termsNCondition,
                                textAlign: TextAlign.justify,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    height: 1.8,
                                    fontFamily: "GothamLight"),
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
          ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.security,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text('Privacy Policy'),
            onTap: () {
              Navigator.pop(context);
              showDialog<String>(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  insetPadding:
                      const EdgeInsets.symmetric(vertical: 50, horizontal: 10),
                  backgroundColor: Colors.grey[900],
                  content: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.8,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Stack(children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: const Text(
                                'PRIVACY  POLICY',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'GothamBold',
                                ),
                              ),
                            ),
                            Positioned(
                                top: -15,
                                right: -10,
                                child: IconButton(
                                  icon: Icon(
                                    Icons.cancel_outlined,
                                    size: 20,
                                    color: tanthaRed,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ))
                          ]),
                        ),
                        Expanded(
                          flex: 10,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: SingleChildScrollView(
                              child: Text(
                                privacyPolicy,
                                textAlign: TextAlign.justify,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  height: 1.7,
                                  fontFamily: "GothamLight",
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.monetization_on_outlined,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text('Refund Policy'),
            onTap: () {
              var height = MediaQuery.of(context).size.height * 0.3;
              Navigator.pop(context);
              showDialog<String>(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  insetPadding:
                      EdgeInsets.symmetric(vertical: height, horizontal: 10),
                  backgroundColor: Colors.grey[900],
                  content: SizedBox(
                    height: 200,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Stack(children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: const Text(
                                'REFUND  POLICY',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'GothamBold',
                                ),
                              ),
                            ),
                            Positioned(
                                top: -15,
                                right: -10,
                                child: IconButton(
                                  icon: Icon(
                                    Icons.cancel_outlined,
                                    size: 20,
                                    color: tanthaRed,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ))
                          ]),
                        ),
                        Expanded(
                          flex: 5,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: const SingleChildScrollView(
                              child: Text(
                                'The subscription fees once billed are non-refundable '
                                'irrespective of whether the subscription has been used'
                                ' by You or not and there are no refunds or credits for '
                                'partially used periods. Following any cancellations,'
                                ' however, you will continue to have access to the '
                                'service through the end of current billing period.',
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  height: 1.5,
                                  fontFamily: "GothamLight",
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Divider(
            color: Colors.grey[600],
          ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text(
              'About  Us',
            ),
            onTap: () {
              Navigator.pop(context);
              showDialog<String>(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  insetPadding:
                      const EdgeInsets.symmetric(vertical: 50, horizontal: 10),
                  backgroundColor: Colors.grey[900],
                  content: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.8,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Stack(children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: const Text(
                                'ABOUT  US',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'GothamBold',
                                ),
                              ),
                            ),
                            Positioned(
                                top: -15,
                                right: -10,
                                child: IconButton(
                                  icon: Icon(
                                    Icons.cancel_outlined,
                                    size: 20,
                                    color: tanthaRed,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ))
                          ]),
                        ),
                        Expanded(
                          flex: 10,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  const Text(
                                    'Tantha Entertainment Pvt. Ltd. is an media and entertainment '
                                    'company which core services are entertainment content '
                                    'related production such as Music Video, Audio Records, '
                                    'Motion Picture, Talk Show and other entertainment related contents.'
                                    ' The company is also into content acquisition and sales.\n'
                                    'We also produce Music Audio Under Tantha Record Label,'
                                    ' we promote and partner young talents to assist their growth.',
                                    textAlign: TextAlign.justify,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  const Text(
                                    'OUR TEAM',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Container(
                                    child: Stack(children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          'images/team/bryan_akoijam.webp',
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 20,
                                        left: 75,
                                        child: AnimatedTextKit(
                                          repeatForever: true,
                                          animatedTexts: [
                                            TypewriterAnimatedText(
                                              'Bryan Akoijam',
                                              speed: const Duration(
                                                  milliseconds: 100),
                                              textAlign: TextAlign.center,
                                              textStyle: const TextStyle(
                                                fontSize: 24,
                                                fontFamily: "GothamBold",
                                                shadows: <Shadow>[
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        255, 0, 0, 0),
                                                  ),
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        125, 0, 0, 255),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Positioned(
                                          bottom: 0,
                                          left: 80,
                                          child: Text(
                                            'Chief Executive Officer',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: "GothamMedium",
                                              shadows: <Shadow>[
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      255, 0, 0, 0),
                                                ),
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      125, 0, 0, 255),
                                                ),
                                              ],
                                            ),
                                          ))
                                    ]),
                                  ),
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Container(
                                    child: Stack(children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          'images/team/samir_luwang.webp',
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 20,
                                        left: 70,
                                        child: AnimatedTextKit(
                                          repeatForever: true,
                                          animatedTexts: [
                                            TypewriterAnimatedText(
                                              'Samir Luwang',
                                              speed: const Duration(
                                                  milliseconds: 100),
                                              textAlign: TextAlign.center,
                                              textStyle: const TextStyle(
                                                fontSize: 24,
                                                fontFamily: "GothamBold",
                                                shadows: <Shadow>[
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        255, 0, 0, 0),
                                                  ),
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        125, 0, 0, 255),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Positioned(
                                          bottom: 0,
                                          left: 80,
                                          child: Text(
                                            'Managing Director',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: "GothamMedium",
                                              shadows: <Shadow>[
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      255, 0, 0, 0),
                                                ),
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      125, 0, 0, 255),
                                                ),
                                              ],
                                            ),
                                          ))
                                    ]),
                                  ),
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Container(
                                    child: Stack(children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          'images/team/jean_khaidem.webp',
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 20,
                                        left: 70,
                                        child: AnimatedTextKit(
                                          repeatForever: true,
                                          animatedTexts: [
                                            TypewriterAnimatedText(
                                              'Jean Khaidem',
                                              speed: const Duration(
                                                  milliseconds: 100),
                                              textAlign: TextAlign.center,
                                              textStyle: const TextStyle(
                                                fontSize: 24,
                                                fontFamily: "GothamBold",
                                                shadows: <Shadow>[
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        255, 0, 0, 0),
                                                  ),
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        125, 0, 0, 255),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Text(
                                        //   'Jean Khaidem',
                                        //   textAlign: TextAlign.center,
                                        //   style: TextStyle(
                                        //     fontSize: 24,
                                        //     fontFamily: "GothamBold",
                                        //     shadows: <Shadow>[
                                        //       Shadow(
                                        //         offset: Offset(0.0, 0.0),
                                        //         blurRadius: 3.0,
                                        //         color: Color.fromARGB(
                                        //             255, 0, 0, 0),
                                        //       ),
                                        //       Shadow(
                                        //         offset: Offset(0.0, 0.0),
                                        //         blurRadius: 3.0,
                                        //         color: Color.fromARGB(
                                        //             125, 0, 0, 255),
                                        //       ),
                                        //     ],
                                        //   ),
                                        // ),
                                      ),
                                      const Positioned(
                                          bottom: 0,
                                          left: 65,
                                          child: Text(
                                            'Marketing Manager Manipur',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: "GothamMedium",
                                              shadows: <Shadow>[
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      255, 0, 0, 0),
                                                ),
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      125, 0, 0, 255),
                                                ),
                                              ],
                                            ),
                                          ))
                                    ]),
                                  ),
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Container(
                                    child: Stack(children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          'images/team/daerick_khuman.webp',
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 20,
                                        left: 65,
                                        child: AnimatedTextKit(
                                          repeatForever: true,
                                          animatedTexts: [
                                            TypewriterAnimatedText(
                                              'Daerick Khuman',
                                              speed: const Duration(
                                                  milliseconds: 100),
                                              textAlign: TextAlign.center,
                                              textStyle: const TextStyle(
                                                fontSize: 24,
                                                fontFamily: "GothamBold",
                                                shadows: <Shadow>[
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        255, 0, 0, 0),
                                                  ),
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        125, 0, 0, 255),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Text(
                                        //   'Daerick Khuman',
                                        //   textAlign: TextAlign.center,
                                        //   style: TextStyle(
                                        //     fontSize: 24,
                                        //     fontFamily: "GothamBold",
                                        //     shadows: <Shadow>[
                                        //       Shadow(
                                        //         offset: Offset(0.0, 0.0),
                                        //         blurRadius: 3.0,
                                        //         color: Color.fromARGB(
                                        //             255, 0, 0, 0),
                                        //       ),
                                        //       Shadow(
                                        //         offset: Offset(0.0, 0.0),
                                        //         blurRadius: 3.0,
                                        //         color: Color.fromARGB(
                                        //             125, 0, 0, 255),
                                        //       ),
                                        //     ],
                                        //   ),
                                        // ),
                                      ),
                                      const Positioned(
                                          bottom: 0,
                                          left: 60,
                                          child: Text(
                                            'Head Director of Photography',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: "GothamMedium",
                                              shadows: <Shadow>[
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      255, 0, 0, 0),
                                                ),
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      125, 0, 0, 255),
                                                ),
                                              ],
                                            ),
                                          ))
                                    ]),
                                  ),
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Container(
                                    child: Stack(children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          'images/team/babul_khuman.webp',
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 20,
                                        left: 75,
                                        child: AnimatedTextKit(
                                          repeatForever: true,
                                          animatedTexts: [
                                            TypewriterAnimatedText(
                                              'Babul Khuman',
                                              speed: const Duration(
                                                  milliseconds: 100),
                                              textAlign: TextAlign.center,
                                              textStyle: const TextStyle(
                                                fontSize: 24,
                                                fontFamily: "GothamBold",
                                                shadows: <Shadow>[
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        255, 0, 0, 0),
                                                  ),
                                                  Shadow(
                                                    offset: Offset(0.0, 0.0),
                                                    blurRadius: 3.0,
                                                    color: Color.fromARGB(
                                                        125, 0, 0, 255),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Text(
                                        //   'Babul Khuman',
                                        //   textAlign: TextAlign.center,
                                        //   style: TextStyle(
                                        //     fontSize: 24,
                                        //     fontFamily: "GothamBold",
                                        //     shadows: <Shadow>[
                                        //       Shadow(
                                        //         offset: Offset(0.0, 0.0),
                                        //         blurRadius: 3.0,
                                        //         color: Color.fromARGB(
                                        //             255, 0, 0, 0),
                                        //       ),
                                        //       Shadow(
                                        //         offset: Offset(0.0, 0.0),
                                        //         blurRadius: 3.0,
                                        //         color: Color.fromARGB(
                                        //             125, 0, 0, 255),
                                        //       ),
                                        //     ],
                                        //   ),
                                        // ),
                                      ),
                                      const Positioned(
                                          bottom: 0,
                                          left: 80,
                                          child: Text(
                                            'Director of Photography',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: "GothamMedium",
                                              shadows: <Shadow>[
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      255, 0, 0, 0),
                                                ),
                                                Shadow(
                                                  offset: Offset(0.0, 0.0),
                                                  blurRadius: 3.0,
                                                  color: Color.fromARGB(
                                                      125, 0, 0, 255),
                                                ),
                                              ],
                                            ),
                                          ))
                                    ]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.mail_outline_rounded,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text('Contact Us'),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (c) => const EmailSender()));
            },
          ),
          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.delete,
              size: 20,
              color: Colors.grey.shade300,
            ),
            title: const Text('Delete Account'),
            onTap: () async {
              await launch('http://64.227.155.184/deleteaccount');
            },
          ),

          ListTile(
            visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
            textColor: Colors.grey[300],
            leading: Icon(
              Icons.logout,
              size: 22,
              color: Colors.grey.shade300,
            ),
            title: const Text('Log Out'),
            onTap: () {
              Navigator.pop(context);

              showDialog<String>(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 0, horizontal: 0),
                  insetPadding: EdgeInsets.symmetric(
                      vertical: height! * 0.35, horizontal: 70),
                  backgroundColor: Colors.grey[900],
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.redAccent[400],
                        size: 30,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      const Text(
                        'Log out of this account ? ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(
                        height: 40,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'CANCEL',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 30,
                          ),
                          GestureDetector(
                            onTap: () {
                              AuthApiService.logOutSession();
                              AuthApiService.logOutUser().then((model) async {
                                if (model.status == 1) {
                                  await sharedPreferences?.clear();
                                  print(
                                      sharedPreferences!.getString('username'));
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    'welcome',
                                    (route) => false,
                                  );
                                  // Navigator.push(
                                  //     context,
                                  //     MaterialPageRoute(
                                  //         builder: (context) => WelcomePage()));
                                } else {
                                  SnackBar snackBar =
                                      const Snackbar(text: 'Error Connection')
                                          as SnackBar;
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(snackBar);
                                }
                              });
                            },
                            child: Text(
                              'LOG OUT',
                              style: TextStyle(
                                color: tanthaRed,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
