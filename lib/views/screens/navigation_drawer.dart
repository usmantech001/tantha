import 'dart:ui';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:TanthaCinema/services/global.dart';

import '../../services/auth_api_service.dart';
import '../../widgets/snackbar.dart';
import 'download_page.dart';
import 'mail.dart';
import 'update_user_image.dart';

getNavigationDrawer(BuildContext context) {
  String? profileImage = sharedPreferences?.getString('profileImage');
  String? coverImage = sharedPreferences?.getString('coverImage');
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
                  placeholder: const AssetImage('images/logo/logo_tantha.png'),
                  image: NetworkImage(
                    coverImage!,
                    // 'https://t4.ftcdn.net/jpg/04/44/53/99/360_F_444539901_2GSnvmTX14LELJ6edPudUsarbcytOEgj.jpg',
                  ),
                  fit: BoxFit.cover,
                  imageErrorBuilder: (ctx, exception, stackTrace) {
                    return Container();
                  }),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(
                  sigmaX: 10, sigmaY: 10, tileMode: TileMode.clamp),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.33,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                ),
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
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.16,
                      child: CircleAvatar(
                        foregroundColor: Colors.white,
                        radius: 60,
                        backgroundImage: NetworkImage(
                          profileImage!,
                          // 'https://t4.ftcdn.net/jpg/04/44/53/99/360_F_444539901_2GSnvmTX14LELJ6edPudUsarbcytOEgj.jpg',
                        ),
                      ),
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.04,
                      child: Text(
                        sharedPreferences!.getString('username')!,
                        style: const TextStyle(
                          fontSize: 16.0,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 15,
                      child: Text(
                        "Account Type :  ${sharedPreferences!.getString('accountType')!}",
                        style: TextStyle(
                            fontSize: 12.0,
                            fontFamily: 'Poppins',
                            color: Colors.blue.shade50),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 50,
              right: 30,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const ImageFromGalleryEx()));
                },
                child: Icon(
                  Icons.camera_alt,
                  color: Colors.grey[500],
                ),
              ),
            )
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
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => const DownloadPage()));
            // Navigator.push(context,
            //     MaterialPageRoute(builder: (context) => const MyProfilePage()));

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
          title: InkWell(
              onTap: () {
                Navigator.pop(context);
                // Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //         builder: (context) => const DownloadPage()));
              },
              child: const Text('Downloads Library')),
        ),
        Divider(
          color: Colors.grey[600],
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 10.0),
          child: Text(
            'Settings And Privacy',
            style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
                fontWeight: FontWeight.w600),
          ),
        ),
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
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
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
                                  height: 1.5,
                                  fontFamily: "poppins"),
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
                                letterSpacing: 2,
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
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
                                height: 1.5,
                                fontFamily: "poppins",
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
            Navigator.pop(context);
            showDialog<String>(
              context: context,
              builder: (BuildContext context) => AlertDialog(
                insetPadding:
                    const EdgeInsets.symmetric(vertical: 100, horizontal: 10),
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
                              'REFUND  POLICY',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2),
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
                              'In case of any problem or failed transaction on purchasing '
                              'ticket from our mobile app Tantha, our company will '
                              'refund the transact amount and credit the user bank '
                              'account within 5-7 working days. Please feel free '
                              'to write us on support@tanthaentertainment.com '
                              'in case of any delay. For us to speed up the refund '
                              'process please take a screenshot of Razorpay payment '
                              'reference number. Our team will help you on your '
                              'problem as soon as we received your mail. '
                              'Thank You for Choosing Tantha.\n'
                              'Note:\n'
                              'Please keep the razorpay payment reference number'
                              ' for sppedy process.',
                              textAlign: TextAlign.justify,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                height: 1.5,
                                fontFamily: "Poppins",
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
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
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
                                    height: 1.3,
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
                                              fontWeight: FontWeight.w600,
                                              fontFamily: "Poppins",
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
                                            fontWeight: FontWeight.w500,
                                            fontFamily: "Poppins",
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
                                              fontWeight: FontWeight.w600,
                                              fontFamily: "Poppins",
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
                                            fontWeight: FontWeight.w500,
                                            fontFamily: "Poppins",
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
                                              fontWeight: FontWeight.w600,
                                              fontFamily: "Poppins",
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
                                      //     fontWeight: FontWeight.w600,
                                      //     fontFamily: "Poppins",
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
                                            fontWeight: FontWeight.w500,
                                            fontFamily: "Poppins",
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
                                              fontWeight: FontWeight.w600,
                                              fontFamily: "Poppins",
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
                                      //     fontWeight: FontWeight.w600,
                                      //     fontFamily: "Poppins",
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
                                            fontWeight: FontWeight.w500,
                                            fontFamily: "Poppins",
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
                                              fontWeight: FontWeight.w600,
                                              fontFamily: "Poppins",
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
                                      //     fontWeight: FontWeight.w600,
                                      //     fontFamily: "Poppins",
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
                                            fontWeight: FontWeight.w500,
                                            fontFamily: "Poppins",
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
                insetPadding:
                    const EdgeInsets.symmetric(vertical: 180, horizontal: 70),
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
                      height: 15,
                    ),
                    const Text(
                      'Log out of this account ? ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(
                      height: 50,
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
                                await sharedPreferences?.setString(
                                    'user_id', "");
                                await sharedPreferences?.setString(
                                    "userId", "");
                                await sharedPreferences?.setString(
                                    'coverImage', "");
                                await sharedPreferences?.setString(
                                    'profileImage', "");
                                await sharedPreferences?.setString(
                                    'username', "");
                                print(sharedPreferences!.getString('username'));
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  'splash',
                                  (route) => false,
                                );
                                SnackBar snackBar =
                                    const Snackbar(text: 'Logout Successful')
                                        as SnackBar;
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(snackBar);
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
