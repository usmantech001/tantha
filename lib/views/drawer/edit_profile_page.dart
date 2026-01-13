import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:TanthaCinema/services/global.dart';

import '../../models/login_request_model.dart';
import '../../services/user_api_service.dart';
import '../../widgets/error_dialog.dart';
import '../../widgets/update_text_field.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage();

  @override
  EditProfilePageState createState() => EditProfilePageState();
}

class EditProfilePageState extends State<EditProfilePage> {
  var profileImage;
  var coverImage;
  var imagePicker1;
  var imagePicker2;
  var type;
  bool isApiCallProcess = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController firstNameController =
      TextEditingController(text: firstname);
  TextEditingController lastNameController =
      TextEditingController(text: lastname);
  TextEditingController userNameController =
      TextEditingController(text: username);
  TextEditingController countryCodeController =
      TextEditingController(text: countryCode);
  TextEditingController mobileController = TextEditingController(text: mobile);
  TextEditingController genderController = TextEditingController();
  String? profileImage1 = sharedPreferences?.getString('profileImage') ??
      'https://t4.ftcdn.net/jpg/04/44/53/99/360_F_444539901_2GSnvmTX14LELJ6edPudUsarbcytOEgj.jpg';
  String? coverImage1 = sharedPreferences?.getString('coverImage') ??
      'https://t4.ftcdn.net/jpg/04/44/53/99/360_F_444539901_2GSnvmTX14LELJ6edPudUsarbcytOEgj.jpg';

  EditProfilePageState();
  Future<void> updateProfileImage() async {
    if (profileImage == null) {
      return;
    }
    //   showDialog(
    //       context: context,
    //       builder: (c) {
    //         return const ErrorDialog(
    //           message: "Please select an image.",
    //         );
    //       });
    // } else
    else {
      UserApiService.updateProfileImage(profileImage!).then((value) async {
        if (value) {
          Fluttertoast.showToast(
              msg: "Successfully upload profile picture",
              timeInSecForIosWeb: 3);
          if (kDebugMode) {
            print(
                "****************Success profile upload*********************");
          }
          await sharedPreferences?.setString('coverImage', "");
          await sharedPreferences?.setString('profileImage', "");
          await UserApiService.getUserInfo();
        } else {
          Fluttertoast.showToast(
              msg: "Failed to update profile picture",
              timeInSecForIosWeb: 3,
              backgroundColor: tanthaRed);
        }
      });
    }
  }

  Future<void> updateCoverImage() async {
    if (coverImage == null) {
      return;
    } else {
      UserApiService.updateCoverImage(coverImage!).then((value) async {
        if (value) {
          Fluttertoast.showToast(
              msg: "Successfully upload Cover image", timeInSecForIosWeb: 3);
          await sharedPreferences?.setString('coverImage', "");
          await sharedPreferences?.setString('profileImage', "");
          await UserApiService.getUserInfo();
        } else {
          showDialog(
              context: context,
              builder: (c) {
                return const ErrorDialog(
                  message: "Unable to update profile image!!",
                );
              });
        }
      });
    }
  }

  @override
  void initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
    imagePicker1 = ImagePicker();
    imagePicker2 = ImagePicker();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Update Profile",
          style: TextStyle(
            fontSize: 18,
            color: tanthaRed,
            fontFamily: "GothamBold",
          ),
        ),
        backgroundColor: Colors.black87,
        centerTitle: true,
      ),
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: SingleChildScrollView(
          child: Stack(children: [
            SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Column(
                children: [
                  Expanded(
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height * 0.3,
                      child: Stack(
                        children: [
                          coverImage == null
                              ? FadeInImage(
                                  placeholder: const AssetImage(
                                    "images/logo/logo_tantha.png",
                                  ),
                                  image: NetworkImage(
                                    coverImage1!,
                                  ),
                                  fit: BoxFit.cover,
                                  imageErrorBuilder:
                                      (ctx, exception, stackTrace) {
                                    return Container(
                                      width: MediaQuery.of(context).size.width,
                                      decoration: const BoxDecoration(
                                          image: DecorationImage(
                                        image: AssetImage(
                                          "images/coverImage.jpg",
                                        ),
                                        fit: BoxFit.cover,
                                      )),
                                    );
                                  })
                              : Image.file(
                                  coverImage,
                                  fit: BoxFit.fill,
                                  width: MediaQuery.of(context).size.width,
                                ),
                          Container(
                            color: Colors.black12,
                          )
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.6,
                    ),
                  )
                ],
              ),
            ),
            Container(
              height: MediaQuery.of(context).size.height,
              decoration: BoxDecoration(
                  color: Colors.white,
                  gradient: LinearGradient(
                      begin: FractionalOffset.topCenter,
                      end: FractionalOffset.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.2),
                        Colors.black,
                      ],
                      stops: const [
                        0.1,
                        0.25,
                      ])),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.07,
                ),
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 53,
                        backgroundColor: tanthaRed,
                        child: CircleAvatar(
                          foregroundColor: Colors.white,
                          radius: 50,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(50),
                            child: profileImage == null
                                ? FadeInImage(
                                    width: MediaQuery.of(context).size.height *
                                        0.3,
                                    placeholder: const AssetImage(
                                      "images/logo/logo_tantha.png",
                                    ),
                                    image: NetworkImage(
                                      profileImage1!,
                                    ),
                                    fit: BoxFit.cover,
                                    imageErrorBuilder:
                                        (ctx, exception, stackTrace) {
                                      return Container(
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(50),
                                            image: const DecorationImage(
                                              image: AssetImage(
                                                "images/logo/logo_tantha.png",
                                              ),
                                              fit: BoxFit.cover,
                                            )),
                                      );
                                    })
                                : Image.file(
                                    profileImage,
                                    fit: BoxFit.fill,
                                    width: MediaQuery.of(context).size.height *
                                        0.2,
                                  ),
                          ),
                        ),
                      ),
                      CircleAvatar(
                        radius: 53,
                        backgroundColor: Colors.black38,
                      ),
                      Positioned(
                          top: 30,
                          right: 30,
                          child: GestureDetector(
                            onTap: () async {
                              var source = ImageSource.gallery;
                              XFile image = await imagePicker1.pickImage(
                                  source: source,
                                  imageQuality: 50,
                                  preferredCameraDevice: CameraDevice.front);
                              setState(() {
                                profileImage = File(image.path);
                              });
                            },
                            child: Icon(
                              Icons.add_a_photo_outlined,
                              size: 40,
                            ),
                          ))
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                TextButton(
                  style: TextButton.styleFrom(
                      minimumSize: const Size(100, 30),
                      maximumSize: const Size(100, 30),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                          side: BorderSide(color: tanthaRed)),
                      //backgroundColor: Colors.black12,
                      foregroundColor: Colors.white),
                  onPressed: () {
                    updateProfileImage();
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Center(
                    child: Text(
                      'Update Photo',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.only(
                          left: MediaQuery.of(context).size.width * 0.1,
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Username",
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1),
                        ),
                      ),
                      UpdateTextField(
                        data: Icons.person,
                        controller: userNameController,
                        hintText: username,
                        isObscure: false,
                        enabled: true,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        padding: EdgeInsets.only(
                          left: MediaQuery.of(context).size.width * 0.1,
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Firstname",
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1),
                        ),
                      ),
                      UpdateTextField(
                        data: Icons.person,
                        controller: firstNameController,
                        hintText: firstname,
                        isObscure: false,
                        enabled: true,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        padding: EdgeInsets.only(
                          left: MediaQuery.of(context).size.width * 0.1,
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Lastname",
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1),
                        ),
                      ),
                      UpdateTextField(
                        data: Icons.person,
                        controller: lastNameController,
                        hintText: lastname,
                        isObscure: false,
                        enabled: true,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        padding: EdgeInsets.only(
                          left: MediaQuery.of(context).size.width * 0.1,
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Country Code",
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1),
                        ),
                      ),
                      UpdateTextField(
                        keyboardType: TextInputType.number,
                        data: Icons.call,
                        controller: countryCodeController,
                        hintText: countryCode,
                        isObscure: false,
                        enabled: true,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        padding: EdgeInsets.only(
                          left: MediaQuery.of(context).size.width * 0.1,
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Mobile",
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1),
                        ),
                      ),
                      UpdateTextField(
                        keyboardType: TextInputType.number,
                        data: Icons.phone_android,
                        controller: mobileController,
                        hintText: mobile,
                        isObscure: false,
                        enabled: true,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                      minimumSize: const Size(100, 30),
                      maximumSize: const Size(100, 30),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                          side: BorderSide(color: tanthaRed)),
                      backgroundColor: Colors.black12,
                      foregroundColor: Colors.white),
                  onPressed: () {
                    setState(() {});
                    if (userNameController.text.toString().length < 4) {
                      showDialog(
                          context: context,
                          builder: (c) {
                            return const ErrorDialog(
                              message: "Username too short ",
                            );
                          });
                      return;
                    } else if (countryCodeController.text.length != 2) {
                      showDialog(
                          context: context,
                          builder: (c) {
                            return const ErrorDialog(
                              message: "Invalid Country Code  ",
                            );
                          });
                      return;
                    } else if (mobileController.text.length != 10) {
                      showDialog(
                          context: context,
                          builder: (c) {
                            return const ErrorDialog(
                              message: "Invalid Mobile Number ",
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
                                child: CircularProgressIndicator());
                          });
                    }

                    LoginRequestModel model = LoginRequestModel(
                      username: userNameController.text,
                      firstname: firstNameController.text,
                      lastname: lastNameController.text,
                      countrycode: countryCodeController.text,
                      mobile: mobileController.text,
                    );

                    UserApiService.updateUserInfo(model).then(
                      (model1) async {
                        print(model1.msg);
                        print(model1.status);
                        setState(() {
                          isApiCallProcess = false;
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
                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          UserApiService.getUserInfo();
                          setState(() {
                            username = userNameController.text;
                            firstname = firstNameController.text;
                            lastname = lastNameController.text;
                            countryCode = countryCodeController.text;
                            mobile = mobileController.text;
                          });
                          int count = 0;
                          Navigator.of(context).popUntil((_) => count++ >= 3);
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
                  },
                  child: const Center(
                    child: Text(
                      'Update Info',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Positioned(
            //   top: 30,
            //   right: 30,
            //   child: GestureDetector(
            //     onTap: () async {
            //       var source = ImageSource.gallery;
            //       XFile image = await imagePicker2.pickImage(
            //           source: source,
            //           imageQuality: 50,
            //           preferredCameraDevice: CameraDevice.front);
            //       setState(() {
            //         coverImage = File(image.path);
            //       });
            //     },
            //     child: Icon(
            //       Icons.add_a_photo_outlined,
            //       size: 40,
            //       color: Colors.white,
            //     ),
            //   ),
            // ),
          ]),
        ),
      ),
      // Stack(children: [
      //   Container(
      //     height: MediaQuery.of(context).size.height,
      //     width: MediaQuery.of(context).size.width,
      //     decoration: BoxDecoration(
      //       borderRadius: BorderRadius.circular(10.0),
      //       image: const DecorationImage(
      //         image: AssetImage("images/darkback.webp"),
      //         fit: BoxFit.cover,
      //       ),
      //     ),
      //     child: BackdropFilter(
      //       filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
      //       child: Container(
      //         decoration: const BoxDecoration(
      //           color: Colors.black12,
      //         ),
      //       ),
      //     ),
      //   ),
      //   Column(
      //     children: <Widget>[
      //       const SizedBox(
      //         height: 52,
      //       ),
      //       Center(
      //         child:
      //         GestureDetector(
      //           onTap: () async {
      //             var source = ImageSource.gallery;
      //             XFile image = await imagePicker2.pickImage(
      //                 source: source,
      //                 imageQuality: 50,
      //                 preferredCameraDevice: CameraDevice.front);
      //             setState(() {
      //               coverImage = File(image.path);
      //             });
      //           },
      //           child: Container(
      //             width: 200,
      //             height: 150,
      //             decoration: BoxDecoration(
      //                 borderRadius: BorderRadius.circular(8),
      //                 color: Colors.indigo[100]),
      //             child: coverImage != null
      //                 ? ClipRRect(
      //                     borderRadius: BorderRadius.circular(8),
      //                     child: Image.file(
      //                       coverImage,
      //                       width: 200.0,
      //                       height: 150.0,
      //                       fit: BoxFit.cover,
      //                     ),
      //                   )
      //                 : Container(
      //                     decoration: BoxDecoration(
      //                         borderRadius: BorderRadius.circular(8),
      //                         color: Colors.indigo[100]),
      //                     width: 200,
      //                     height: 150,
      //                     child: Icon(
      //                       Icons.camera_alt,
      //                       color: Colors.grey[800],
      //                     ),
      //                   ),
      //           ),
      //         ),
      //       ),
      //       const SizedBox(
      //         height: 20,
      //       ),
      //       ElevatedButton(
      //         style: ElevatedButton.styleFrom(
      //           backgroundColor: tanthaRed,
      //           padding:
      //               const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      //         ),
      //         onPressed: () {
      //           updateCoverImage();
      //         },
      //         child: const Text(
      //           "Update cover Image",
      //           style: TextStyle(
      //             color: Colors.white,
      //             fontWeight: FontWeight.bold,
      //           ),
      //         ),
      //       ),
      //       const SizedBox(
      //         height: 52,
      //       ),
      //       Center(
      //         child: GestureDetector(
      //           onTap: () async {
      //             var source = ImageSource.gallery;
      //             XFile image = await imagePicker1.pickImage(
      //                 source: source,
      //                 imageQuality: 50,
      //                 preferredCameraDevice: CameraDevice.front);
      //             setState(() {
      //               profileImage = File(image.path);
      //             });
      //           },
      //           child: Container(
      //             width: 150,
      //             height: 150,
      //             decoration: BoxDecoration(
      //                 borderRadius: BorderRadius.circular(80),
      //                 color: Colors.indigo[100]),
      //             child: profileImage != null
      //                 ? ClipRRect(
      //                     borderRadius: BorderRadius.circular(80),
      //                     child: Image.file(
      //                       profileImage,
      //                       width: 150.0,
      //                       height: 150.0,
      //                       fit: BoxFit.cover,
      //                     ),
      //                   )
      //                 : Container(
      //                     decoration: BoxDecoration(
      //                         borderRadius: BorderRadius.circular(80),
      //                         color: Colors.indigo[100]),
      //                     width: 150,
      //                     height: 150,
      //                     child: Icon(
      //                       Icons.camera_alt,
      //                       color: Colors.grey[800],
      //                     ),
      //                   ),
      //           ),
      //         ),
      //       ),
      //       const SizedBox(
      //         height: 20,
      //       ),
      //       ElevatedButton(
      //         style: ElevatedButton.styleFrom(
      //           backgroundColor: tanthaRed,
      //           padding:
      //               const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      //         ),
      //         onPressed: () {
      //           updateProfileImage();
      //         },
      //         child: const Text(
      //           "Update Profile Image",
      //           style: TextStyle(
      //             color: Colors.white,
      //             fontWeight: FontWeight.bold,
      //           ),
      //         ),
      //       ),
      //     ],
      //   ),
      // ]),
    );
  }
}
