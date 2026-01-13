import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:TanthaCinema/services/global.dart';

import '../../services/user_api_service.dart';
import '../../widgets/error_dialog.dart';

const int maxFailedLoadAttempts = 3;

class ImageFromGalleryEx extends StatefulWidget {
  const ImageFromGalleryEx();

  @override
  ImageFromGalleryExState createState() => ImageFromGalleryExState();
}

class ImageFromGalleryExState extends State<ImageFromGalleryEx> {
  var profileImage;
  var coverImage;
  var imagePicker1;
  var imagePicker2;
  var type;

  ImageFromGalleryExState();
  Future<void> updateProfileImage() async {
    if (profileImage == null) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Please select an image.",
            );
          });
    } else {
      UserApiService.updateProfileImage(profileImage!).then((value) async {
        if (value) {
          Fluttertoast.showToast(
              msg: "Successfully upload profile picture",
              timeInSecForIosWeb: 3);
          await sharedPreferences?.setString('coverImage', "");
          await sharedPreferences?.setString('profileImage', "");
          await UserApiService.getUserInfo();
          Navigator.pop(context);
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

  Future<void> updateCoverImage() async {
    if (coverImage == null) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Please select an image.",
            );
          });
    } else {
      UserApiService.updateCoverImage(coverImage!).then((value) async {
        if (value) {
          Fluttertoast.showToast(
              msg: "Successfully upload Cover image", timeInSecForIosWeb: 3);
          await sharedPreferences?.setString('coverImage', "");
          await sharedPreferences?.setString('profileImage', "");
          await UserApiService.getUserInfo();
          Navigator.pop(context);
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
    super.initState();
    imagePicker1 = ImagePicker();
    imagePicker2 = ImagePicker();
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
            color: tanthaRed,
            fontFamily: "Poppins",
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.black87,
        centerTitle: true,
      ),
      body: Stack(children: [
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
              decoration: const BoxDecoration(
                color: Colors.black12,
              ),
            ),
          ),
        ),
        Column(
          children: <Widget>[
            const SizedBox(
              height: 52,
            ),
            Center(
              child: GestureDetector(
                onTap: () async {
                  var source = ImageSource.gallery;
                  XFile image = await imagePicker2.pickImage(
                      source: source,
                      imageQuality: 50,
                      preferredCameraDevice: CameraDevice.front);
                  setState(() {
                    coverImage = File(image.path);
                  });
                },
                child: Container(
                  width: 200,
                  height: 150,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.indigo[100]),
                  child: coverImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            coverImage,
                            width: 200.0,
                            height: 150.0,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.indigo[100]),
                          width: 200,
                          height: 150,
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.grey[800],
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: tanthaRed,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onPressed: () {
                updateCoverImage();
              },
              child: const Text(
                "Update cover Image",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(
              height: 52,
            ),
            Center(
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
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(80),
                      color: Colors.indigo[100]),
                  child: profileImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(80),
                          child: Image.file(
                            profileImage,
                            width: 150.0,
                            height: 150.0,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(80),
                              color: Colors.indigo[100]),
                          width: 150,
                          height: 150,
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.grey[800],
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: tanthaRed,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onPressed: () {
                updateProfileImage();
              },
              child: const Text(
                "Update Profile Image",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ]),
    );
  }
}
