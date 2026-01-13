import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:TanthaCinema/services/user_api_service.dart';
import 'package:TanthaCinema/views/drawer/edit_profile_page.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/error_dialog.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/rent_movie.dart';
import '../landing_page/my_movie_page.dart';
import '../landing_page/trailer_page.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({Key? key}) : super(key: key);

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  File? _image;
  XFile? imageXFile;
  final ImagePicker _picker = ImagePicker();
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  bool favToggle = false;
  bool buyMovieToggle = false;
  bool rentMovieToggle = false;
  int movieQuota = userMovieCount > 3 ? 0 : 3 - userMovieCount;
  Future<void> _getImage() async {
    imageXFile = await _picker.pickImage(source: ImageSource.gallery);
    setState(() {
      if (imageXFile != null) {
        _image = File(imageXFile!.path);
      } else {
        print('No image selected.');
      }
    });
  }

  Future getFreeMovies() async {
    List<Movie>? movies = [];
    movies = await MovieApiService().getPopularMovies();
    return movies;
  }

  getMovieInfo(movieId) async {
    Movie movie = await MovieApiService.getMovieInfo(movieId);
    return movie;
  }

  Future<void> formValidation() async {
    if (imageXFile == null) {
      showDialog(
          context: context,
          builder: (c) {
            return const ErrorDialog(
              message: "Please select an image.",
            );
          });
    } else {
      showDialog(
          context: context,
          builder: (c) {
            return const Center(
              child: CircularProgressIndicator(
                backgroundColor: Colors.white,
              ),
            );
          });
      UserApiService.updateProfileImage(_image!).then((value) async {
        if (value) {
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

  checkBuy(movieId) {
    for (var i = 0; i < allFreeMovies!.length; i++) {
      if (movieId == allFreeMovies![i].id) {
        setState(() {
          canBuy = false;
          print(
              "*************************  canWatch is true  ******************************");
        });
      }
    }
    for (var i = 0; i < userBuyMovies!.length; i++) {
      if (movieId == userBuyMovies![i].id) {
        setState(() {
          canBuy = false;
        });
      }
    }
  }

  checkWatch(movieId) {
    for (var i = 0; i < userBuyMovies!.length; i++) {
      if (movieId == userBuyMovies![i].id) {
        setState(() {
          canWatch = true;
        });
      }
    }
    for (var i = 0; i < userRentMovies!.length; i++) {
      if (movieId == userRentMovies![i].id) {
        setState(() {
          canWatch = true;
        });
      }
    }

    if (accountType == "free" && userMovieCount < 4) {
      for (var i = 0; i < allFreeMovies!.length; i++) {
        if (movieId == allFreeMovies![i].id) {
          setState(() {
            canWatch = true;
            print(
                "*************************  canWatch is true  ******************************");
          });
        }
      }
    }
  }

  checkRent(movieId) {
    for (var i = 0; i < allFreeMovies!.length; i++) {
      if (movieId == allFreeMovies![i].id) {
        setState(() {
          canRent = false;
          print(
              "*************************  canWatch is true  ******************************");
        });
      }
    }
    for (var i = 0; i < userRentMovies!.length; i++) {
      if (movieId == userRentMovies![i].id) {
        setState(() {
          canRent = false;
        });
      }
    }
    for (var i = 0; i < userBuyMovies!.length; i++) {
      if (movieId == userBuyMovies![i].id) {
        setState(() {
          canRent = false;
        });
      }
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
    int? following = sharedPreferences?.getInt('following') ?? 0;
    int? followers = sharedPreferences?.getInt('followers') ?? 0;
    String? role = sharedPreferences?.getString('role') ?? "";
    String? accountType = sharedPreferences?.getString('accountType') ?? "";
    String? profileImage = sharedPreferences?.getString('profileImage') ??
        'https://t4.ftcdn.net/jpg/04/44/53/99/360_F_444539901_2GSnvmTX14LELJ6edPudUsarbcytOEgj.jpg';
    String? coverImage = sharedPreferences?.getString('coverImage') ??
        'https://t4.ftcdn.net/jpg/04/44/53/99/360_F_444539901_2GSnvmTX14LELJ6edPudUsarbcytOEgj.jpg';
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Profile",
            style: TextStyle(
              fontSize: 20,
              overflow: TextOverflow.ellipsis,
              color: tanthaRed,
              fontFamily: 'GothamBold',
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: true,
          actions: [
            IconButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const EditProfilePage()));
                },
                icon: Icon(
                  Icons.edit,
                  size: 20,
                ))
          ],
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
                        child: FadeInImage(
                            placeholder: const AssetImage(
                              "images/logo/logo_tantha.png",
                            ),
                            image: NetworkImage(
                              coverImage,
                            ),
                            fit: BoxFit.cover,
                            imageErrorBuilder: (ctx, exception, stackTrace) {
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
                            }),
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
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.1,
                  ),
                  CircleAvatar(
                    radius: 53,
                    backgroundColor: tanthaRed,
                    child: CircleAvatar(
                      foregroundColor: Colors.white,
                      radius: 50,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: FadeInImage(
                            width: MediaQuery.of(context).size.height * 0.3,
                            placeholder: const AssetImage(
                              "images/logo/logo_tantha.png",
                            ),
                            image: NetworkImage(
                              profileImage,
                            ),
                            fit: BoxFit.cover,
                            imageErrorBuilder: (ctx, exception, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50),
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
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Text(
                      sharedPreferences!.getString('username')!,
                      style: const TextStyle(
                        fontSize: 16,
                        overflow: TextOverflow.ellipsis,
                        color: Colors.white,
                        fontFamily: 'GothamBold',
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 20.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.call,
                              size: 14,
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text(
                              sharedPreferences!.getString('contact')!,
                              style: const TextStyle(
                                fontSize: 10,
                                overflow: TextOverflow.ellipsis,
                                color: Colors.white,
                                fontFamily: 'GothamLight',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 20.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              size: 16,
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text(
                              sharedPreferences!.getString('email')!,
                              style: const TextStyle(
                                fontSize: 10,
                                overflow: TextOverflow.ellipsis,
                                color: Colors.white,
                                fontFamily: 'GothamLight',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // TextButton(
                  //   style: TextButton.styleFrom(
                  //       minimumSize: const Size(90, 30),
                  //       maximumSize: const Size(90, 30),
                  //       shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(20.0),
                  //           side:
                  //               BorderSide(color: tanthaRed.withOpacity(0.4))),
                  //       backgroundColor: tanthaRed,
                  //       foregroundColor: Colors.white),
                  //   onPressed: () {
                  //     Navigator.of(context).push(MaterialPageRoute(
                  //         builder: (context) => const ImageFromGalleryEx()));
                  //   },
                  //   child: const Center(
                  //     child: Text(
                  //       'Edit Profile',
                  //       style: TextStyle(
                  //         fontSize: 12,
                  //         fontWeight: FontWeight.w600,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Text(
                              followers.toString(),
                              style: const TextStyle(
                                fontFamily: "GothamLight",
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Text(
                              'Followers',
                              style: TextStyle(
                                  fontFamily: "GothamMedium",
                                  fontSize: 10,
                                  color: Colors.grey[400]),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 30,
                        child: VerticalDivider(
                          width: 60,
                          color: Colors.white24,
                          thickness: 2,
                        ),
                      ),
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(following.toString()),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Text(
                              'Following',
                              style: TextStyle(
                                  fontFamily: "GothamMedium",
                                  fontSize: 10,
                                  color: Colors.grey[400]),
                            ),
                          ),
                        ],
                      ),
                      // const SizedBox(
                      //   height: 30,
                      //   child: VerticalDivider(
                      //     width: 60,
                      //     color: Colors.white24,
                      //     thickness: 2,
                      //   ),
                      // ),
                      // Column(
                      //   children: [
                      //     Padding(
                      //       padding: const EdgeInsets.all(8.0),
                      //       child: Text(accountType),
                      //     ),
                      //     Padding(
                      //       padding: const EdgeInsets.all(5.0),
                      //       child: Text(
                      //         'Subscription',
                      //         style: TextStyle(
                      //             fontFamily: "GothamMedium",
                      //             fontSize: 10,
                      //             color: Colors.grey[400]),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                  Container(
                      margin: EdgeInsets.all(16),
                      height: 120,
                      width: MediaQuery.of(context).size.width * 0.8,
                      decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(16)),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Active Plan',
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: "GothamMedium",
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  '${accountType.toUpperCase()} Subscription',
                                  textAlign: TextAlign.start,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: "GothamBold",
                                  ),
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                if (accountType == "free")
                                  Text(
                                    'Free Movie Quota  :  $movieQuota',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: "GothamLight",
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      )),

                  Container(
                    alignment: Alignment.topLeft,
                    padding: const EdgeInsets.only(
                      left: 15,
                      top: 10,
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          favToggle = !favToggle;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.favorite,
                                size: 20,
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              const Text(
                                'Favorites',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: "GothamBold",
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                              onPressed: () {
                                setState(() {
                                  favToggle = !favToggle;
                                });
                              },
                              icon: favToggle
                                  ? Icon(
                                      Icons.keyboard_arrow_down,
                                      size: 18,
                                    )
                                  : Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                    ))
                        ],
                      ),
                    ),
                  ),
                  favToggle
                      ? Container(
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          height: MediaQuery.of(context).size.height * .26,
                          width: double.infinity,
                          child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: userLikedMovies?.length == 0
                                  ? Center(
                                      child: Container(
                                        height: 30,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        alignment: Alignment.center,
                                        child: Text(
                                          'No favorite movies',
                                          style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 12,
                                              color: Colors.white),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      scrollDirection: Axis.horizontal,
                                      itemCount: userLikedMovies!.length > 5
                                          ? 5
                                          : userLikedMovies?.length,
                                      itemBuilder: (context, index) {
                                        return FutureBuilder(
                                            future: getMovieInfo(
                                                userLikedMovies![index].id),
                                            builder:
                                                (context, AsyncSnapshot movie) {
                                              if (movie.hasData) {
                                                return SizedBox(
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.25,
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.33,
                                                  child: InkWell(
                                                    onTap: () {
                                                      showModal(
                                                          context, movie.data);
                                                    },
                                                    child: MovieTile(
                                                      movie: movie.data,
                                                      height:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .height,
                                                      width:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .width,
                                                    ),
                                                  ),
                                                );
                                              } else {
                                                return const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 1,
                                                  ),
                                                );
                                              }
                                            });
                                      },
                                    )),
                        )
                      : SizedBox(
                          height: 0,
                        ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        buyMovieToggle = !buyMovieToggle;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          alignment: Alignment.topLeft,
                          padding: const EdgeInsets.only(left: 15),
                          child: Row(
                            children: [
                              Icon(
                                Icons.local_movies_outlined,
                                size: 20,
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              const Text(
                                'Movies Bought',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                    fontSize: 16,
                                    letterSpacing: 1,
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                            onPressed: () {
                              setState(() {
                                buyMovieToggle = !buyMovieToggle;
                              });
                            },
                            icon: buyMovieToggle
                                ? Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 20,
                                  )
                                : Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                  ))
                      ],
                    ),
                  ),
                  buyMovieToggle
                      ? Container(
                          padding: const EdgeInsets.all(10),
                          height: MediaQuery.of(context).size.height * .26,
                          width: double.infinity,
                          child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: userBuyMovies?.length == 0
                                  ? Center(
                                      child: Container(
                                        height: 30,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        alignment: Alignment.center,
                                        child: Text(
                                          'No movies bought..',
                                          style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 12,
                                              color: Colors.white),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      scrollDirection: Axis.horizontal,
                                      itemCount: Hive.box("Movies")
                                                  .get("userBuyMovies")
                                                  .length >
                                              5
                                          ? 5
                                          : Hive.box("Movies")
                                              .get("userBuyMovies")
                                              .length,
                                      itemBuilder: (context, index) {
                                        return FutureBuilder(
                                            future: getMovieInfo(
                                                Hive.box("Movies")
                                                    .get("userBuyMovies")[index]
                                                    .id),
                                            builder:
                                                (context, AsyncSnapshot movie) {
                                              if (movie.hasData) {
                                                return SizedBox(
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.25,
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.33,
                                                  child: InkWell(
                                                    onTap: () {
                                                      showModal(
                                                          context, movie.data);
                                                    },
                                                    child: MovieTile(
                                                      movie: movie.data,
                                                      height:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .height,
                                                      width:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .width,
                                                    ),
                                                  ),
                                                );
                                              } else {
                                                return const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 1,
                                                  ),
                                                );
                                              }
                                            });
                                      },
                                    )),
                        )
                      : SizedBox(
                          height: 0,
                        ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        rentMovieToggle = !rentMovieToggle;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          alignment: Alignment.topLeft,
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            children: [
                              Icon(
                                Icons.slow_motion_video,
                                size: 20,
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              const Text(
                                'Rented Movies',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                    fontSize: 16,
                                    letterSpacing: 1,
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                            onPressed: () {
                              setState(() {
                                rentMovieToggle = !rentMovieToggle;
                              });
                            },
                            icon: rentMovieToggle
                                ? Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 20,
                                  )
                                : Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                  ))
                      ],
                    ),
                  ),
                  rentMovieToggle
                      ? Container(
                          padding: const EdgeInsets.all(10),
                          height: MediaQuery.of(context).size.height * .26,
                          width: double.infinity,
                          child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: userRentMovies?.length == 0
                                  ? Center(
                                      child: Container(
                                        height: 30,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        alignment: Alignment.center,
                                        child: Text(
                                          'No Rented movies ',
                                          style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 12,
                                              color: Colors.white),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      scrollDirection: Axis.horizontal,
                                      itemCount: Hive.box("Movies")
                                                  .get("userRentMovies")
                                                  .length >
                                              5
                                          ? 5
                                          : Hive.box("Movies")
                                              .get("userRentMovies")
                                              .length,
                                      itemBuilder: (context, index) {
                                        return FutureBuilder(
                                            future: getMovieInfo(Hive.box(
                                                    "Movies")
                                                .get("userRentMovies")[index]
                                                .id),
                                            builder:
                                                (context, AsyncSnapshot movie) {
                                              if (movie.hasData) {
                                                return SizedBox(
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.25,
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.33,
                                                  child: InkWell(
                                                    onTap: () {
                                                      showModal(
                                                          context, movie.data);
                                                    },
                                                    child: MovieTile(
                                                      movie: movie.data,
                                                      height:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .height,
                                                      width:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .width,
                                                    ),
                                                  ),
                                                );
                                              } else {
                                                return const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 1,
                                                  ),
                                                );
                                              }
                                            });
                                      },
                                    )),
                        )
                      : SizedBox(
                          height: 0,
                        ),
                ],
              ),
              // Positioned(
              //   top: 0,
              //   left: 0,
              //   child: IconButton(
              //     onPressed: () {
              //       Navigator.pop(context);
              //     },
              //     icon: const Icon(
              //       Icons.arrow_back_outlined,
              //       color: Colors.white,
              //     ),
              //   ),
              // ),
            ]),
          ),
        ),
      ),
    );
  }

  void showModal(BuildContext context, Movie movie1) {
    double width = MediaQuery.of(context).size.width;
    bool isFav = false;
    for (var i = 0; i < Hive.box("Movies").get("userLikedMovies").length; i++) {
      if (movie1.id == Hive.box("Movies").get("userLikedMovies")[i].id) {
        setState(() {
          isFav = true;
          print(
              "*************************  isFav is true  ******************************");
        });
      }
    }
    checkBuy(movie1.id);
    checkWatch(movie1.id);
    checkRent(movie1.id);
    Future<void> future = showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      barrierColor: Colors.black.withOpacity(0.8),
      useRootNavigator: true,
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (BuildContext context,
            StateSetter setModalState /*You can rename this!*/) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: Stack(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: Column(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.25,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20.0),
                          child: Image.network(
                            movie1.coverThumbnail!,
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height * 0.25,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Container(
                        height: MediaQuery.of(context).size.height * 0.20,
                      )
                    ],
                  ),
                ),
                Container(
                  height: MediaQuery.of(context).size.height * 0.5,
                  decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20)),
                      color: Colors.white,
                      gradient: LinearGradient(
                          begin: FractionalOffset.topCenter,
                          end: FractionalOffset.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.2),
                            Colors.black,
                          ],
                          stops: const [
                            0.2,
                            0.5,
                          ])),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: FadeInImage(
                                height:
                                    MediaQuery.of(context).size.height * 0.25,
                                width: MediaQuery.of(context).size.width * 0.35,
                                placeholder: const AssetImage(
                                  "images/logo/logo_tantha.png",
                                ),
                                image: NetworkImage(
                                  movie1.lgThumbnail!,
                                ),
                                fit: BoxFit.fill,
                                imageErrorBuilder:
                                    (ctx, exception, stackTrace) {
                                  return Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        image: const DecorationImage(
                                          image: AssetImage(
                                            "images/logo/logo_tantha.png",
                                          ),
                                          fit: BoxFit.cover,
                                        )),
                                  );
                                }),
                          ),
                          Container(
                            color: Colors.transparent,
                            padding: EdgeInsets.all(15),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 0.0),
                                  child: SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.55,
                                    child: Text(
                                      movie1.movieTitle!,
                                      style: TextStyle(
                                          fontSize: 20,
                                          overflow: TextOverflow.fade,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 0.0),
                                  child: RichText(
                                    text: TextSpan(children: <InlineSpan>[
                                      for (var string in movie1.genres!)
                                        TextSpan(
                                            text: '$string\t\t',
                                            style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold)),
                                    ]),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 0.0),
                                  child: Text(
                                    movie1.releaseDate!,
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        overflow: TextOverflow.fade,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 0.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.timer,
                                        size: 15,
                                      ),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        movie1.totalScreenTime!,
                                        style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                            overflow: TextOverflow.fade,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 0.0),
                                  child: Text(
                                    "Directed by ${movie1.movieDirector!}",
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        overflow: TextOverflow.fade,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 0.0),
                                  child: Text(
                                    "Produced by ${movie1.movieProducer!}",
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        overflow: TextOverflow.fade,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Row(
                                  children: [
                                    !canBuy
                                        ? Container()
                                        : ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(40, 25),
                                              shape: const StadiumBorder(),
                                              side: const BorderSide(
                                                  width: 1,
                                                  color: Colors.white38),
                                              backgroundColor: Colors.black12,
                                            ),
                                            child: const Text(
                                              'Buy',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontFamily: 'Poppins'),
                                            ),
                                            onPressed: () {
                                              showDialog(
                                                  context: context,
                                                  builder: (c) {
                                                    return BuyMovie(
                                                      movie: movie1,
                                                    );
                                                  });
                                            },
                                          ),
                                    SizedBox(
                                      width: 16,
                                    ),
                                    !canRent
                                        ? Container()
                                        : ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(50, 25),
                                              shape: const StadiumBorder(),
                                              side: const BorderSide(
                                                  width: 1,
                                                  color: Colors.white38),
                                              backgroundColor: Colors.black12,
                                            ),
                                            child: const Text(
                                              'Rent',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontFamily: 'Poppins'),
                                            ),
                                            onPressed: () {
                                              showDialog(
                                                  context: context,
                                                  builder: (c) {
                                                    return RentMovie(
                                                      movie: movie1,
                                                    );
                                                  });
                                            },
                                          ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 0, horizontal: 8.0),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: tanthaRed,
                                minimumSize: Size(width * 0.23, 25),
                                //maximumSize: Size(width * 0.27, 25),
                                shape: const StadiumBorder(),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.play_circle_fill,
                                    size: 16,
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    Hive.box("continue watching")
                                            .containsKey(movie1.id)
                                        ? 'Resume'
                                        : 'Play',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'GothamMedium',
                                    ),
                                  ),
                                ],
                              ),
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (c) => MyMoviePage(
                                              movie: movie1,
                                            )));
                              },
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(40, 25),
                              //maximumSize: Size(width * 0.26, 25),
                              shape: const StadiumBorder(),
                              side: const BorderSide(
                                  width: 1, color: Colors.white38),
                              backgroundColor: Colors.black12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.play_circle_fill,
                                  size: 16,
                                ),
                                SizedBox(
                                  width: 5,
                                ),
                                const Text(
                                  'Trailer',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (c) => TrailerPage(
                                            movie: movie1,
                                          )));
                            },
                          ),
                          SizedBox(
                            width: width * 0.2,
                          ),
                          IconButton(
                            onPressed: () async {
                              setModalState(() {
                                isFav = !isFav;
                              });
                              if (isFav) {
                                Fluttertoast.showToast(
                                  msg: "Add ${movie1.movieTitle} to favorites",
                                  backgroundColor: tanthaRed,
                                );
                              } else {
                                Fluttertoast.showToast(
                                  msg:
                                      "Removed ${movie1.movieTitle} from favorites",
                                  backgroundColor: tanthaRed,
                                );
                              }
                              await MovieApiService.movieLikedUnliked(
                                  movie1.id!);
                              userLikedMovies =
                                  await UserApiService.userLikedMovies() ?? [];
                              setState(() {
                                userLikedMovies;
                              });
                            },
                            icon: isFav
                                ? Icon(
                                    Icons.favorite,
                                    color: tanthaRed,
                                    size: 25,
                                  )
                                : const Icon(
                                    Icons.favorite_border_outlined,
                                    color: Colors.white38,
                                    size: 25,
                                  ),
                          )
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
                // Column(
                //   mainAxisAlignment: MainAxisAlignment.end,
                //   children: [
                //     Center(
                //       child: Container(
                //         padding: const EdgeInsets.all(5),
                //         child: DescriptionHeading(
                //           text: movie1.movieTitle!,
                //         ),
                //       ),
                //     ),
                //     Center(
                //       child: Container(
                //         padding: const EdgeInsets.all(5),
                //         child: RichText(
                //           text: TextSpan(children: <InlineSpan>[
                //             for (var string in movie1.genres!)
                //               TextSpan(
                //                   text: '$string\t\t',
                //                   style: const TextStyle(
                //                       color: Colors.white, fontSize: 10)),
                //           ]),
                //         ),
                //       ),
                //     ),
                //     Padding(
                //       padding: const EdgeInsets.symmetric(
                //           horizontal: 8.0, vertical: 0.0),
                //       child: Row(
                //         mainAxisAlignment: MainAxisAlignment.spaceAround,
                //         children: [
                //           canBuy
                //               ? TextButton(
                //                   style: TextButton.styleFrom(
                //                       minimumSize: const Size(90, 30),
                //                       maximumSize: const Size(90, 30),
                //                       side: const BorderSide(
                //                           width: 1, color: Colors.white38),
                //                       backgroundColor: Colors.black12,
                //                       foregroundColor: Colors.white),
                //                   onPressed: () {
                //                     showDialog(
                //                         context: context,
                //                         builder: (c) {
                //                           return BuyMovie(movie: movie1);
                //                         });
                //                   },
                //                   child: const Center(
                //                     child: Text(
                //                       'Buy',
                //                       style: TextStyle(
                //                         fontSize: 12,
                //                         fontWeight: FontWeight.w600,
                //                       ),
                //                     ),
                //                   ),
                //                   // Row(
                //                   //   mainAxisAlignment:
                //                   //       MainAxisAlignment
                //                   //           .center,
                //                   //   crossAxisAlignment:
                //                   //       CrossAxisAlignment
                //                   //           .start,
                //                   //   children: [
                //                   //     Icon(Icons.play_arrow),
                //                   //     SizedBox(
                //                   //       width: 5,
                //                   //     ),
                //                   //
                //                   //   ],
                //                   // ),
                //                 )
                //               : TextButton(
                //                   style: TextButton.styleFrom(
                //                       minimumSize: const Size(90, 30),
                //                       maximumSize: const Size(90, 30),
                //                       side: const BorderSide(
                //                           width: 1, color: Colors.white38),
                //                       backgroundColor: Colors.black12,
                //                       backgroundColor: Colors.grey),
                //                   onPressed: () {
                //                     // showDialog(
                //                     //     context: context,
                //                     //     builder: (c) {
                //                     //       return BuyMovie(movieId: movie1.id);
                //                     //     });
                //                   },
                //                   child: const Center(
                //                     child: Text(
                //                       'Buy',
                //                       style: TextStyle(
                //                         fontSize: 12,
                //                         fontWeight: FontWeight.w600,
                //                       ),
                //                     ),
                //                   ),
                //                   // Row(
                //                   //   mainAxisAlignment:
                //                   //       MainAxisAlignment
                //                   //           .center,
                //                   //   crossAxisAlignment:
                //                   //       CrossAxisAlignment
                //                   //           .start,
                //                   //   children: [
                //                   //     Icon(Icons.play_arrow),
                //                   //     SizedBox(
                //                   //       width: 5,
                //                   //     ),
                //                   //
                //                   //   ],
                //                   // ),
                //                 ),
                //           TextButton(
                //             style: TextButton.styleFrom(
                //                 minimumSize: const Size(90, 30),
                //                 maximumSize: const Size(90, 30),
                //                 backgroundColor: tanthaRed,
                //                 foregroundColor: Colors.white),
                //             onPressed: () {
                //               Navigator.of(context).push(MaterialPageRoute(
                //                   builder: (context) => MyMoviePage(
                //                         movie: movie1,
                //                       )));
                //               // Navigator.of(context).push(CustomPageRoute(
                //               //     child: MyMoviePage(
                //               //   movie: movie1,
                //               // )));
                //             },
                //             child: const Center(
                //               child: Text(
                //                 'Watch',
                //                 style: TextStyle(
                //                   fontSize: 12,
                //                   fontWeight: FontWeight.w600,
                //                 ),
                //               ),
                //             ),
                //             // Row(
                //             //   mainAxisAlignment:
                //             //       MainAxisAlignment
                //             //           .center,
                //             //   crossAxisAlignment:
                //             //       CrossAxisAlignment
                //             //           .start,
                //             //   children: [
                //             //     Icon(Icons.play_arrow),
                //             //     SizedBox(
                //             //       width: 5,
                //             //     ),
                //             //
                //             //   ],
                //             // ),
                //           ),
                //           canRent
                //               ? TextButton(
                //                   style: TextButton.styleFrom(
                //                       minimumSize: const Size(90, 30),
                //                       maximumSize: const Size(90, 30),
                //                       side: const BorderSide(
                //                           width: 1, color: Colors.white38),
                //                       backgroundColor: Colors.black12,
                //                       foregroundColor: Colors.white),
                //                   onPressed: () {
                //                     showDialog(
                //                         context: context,
                //                         builder: (c) {
                //                           return RentMovie(movie: movie1);
                //                         });
                //                   },
                //                   child: const Center(
                //                     child: Text(
                //                       'Rent',
                //                       style: TextStyle(
                //                         fontSize: 12,
                //                         fontWeight: FontWeight.w600,
                //                       ),
                //                     ),
                //                   ),
                //                   // Row(
                //                   //   mainAxisAlignment:
                //                   //       MainAxisAlignment
                //                   //           .center,
                //                   //   crossAxisAlignment:
                //                   //       CrossAxisAlignment
                //                   //           .start,
                //                   //   children: [
                //                   //     Icon(Icons.play_arrow),
                //                   //     SizedBox(
                //                   //       width: 5,
                //                   //     ),
                //                   //
                //                   //   ],
                //                   // ),
                //                 )
                //               : TextButton(
                //                   style: TextButton.styleFrom(
                //                       minimumSize: const Size(90, 30),
                //                       maximumSize: const Size(90, 30),
                //                       side: const BorderSide(
                //                           width: 1, color: Colors.white38),
                //                       backgroundColor: Colors.black12,
                //                       backgroundColor: Colors.grey),
                //                   onPressed: () {},
                //                   child: const Center(
                //                     child: Text(
                //                       'Rent',
                //                       style: TextStyle(
                //                         fontSize: 12,
                //                         fontWeight: FontWeight.w600,
                //                       ),
                //                     ),
                //                   ),
                //                   // Row(
                //                   //   mainAxisAlignment:
                //                   //       MainAxisAlignment
                //                   //           .center,
                //                   //   crossAxisAlignment:
                //                   //       CrossAxisAlignment
                //                   //           .start,
                //                   //   children: [
                //                   //     Icon(Icons.play_arrow),
                //                   //     SizedBox(
                //                   //       width: 5,
                //                   //     ),
                //                   //
                //                   //   ],
                //                   // ),
                //                 ),
                //         ],
                //       ),
                //     ),
                //     Container(
                //       child: SectionDescription(
                //         text: movie1.cast!,
                //       ),
                //     ),
                //     const SizedBox(
                //       height: 5,
                //     ),
                //     Container(
                //       child: SectionDescription(
                //         text: movie1.movieDescription ?? "",
                //       ),
                //     ),
                //     const SizedBox(
                //       height: 40,
                //     ),
                //   ],
                // ),
              ],
            ),
          );
        });
      },
    );
    future.then((value) {
      // Navigator.of(context).pop();
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (BuildContext context) => super.widget));
    });
  }
}
