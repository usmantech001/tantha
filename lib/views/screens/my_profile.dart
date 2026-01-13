import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:TanthaCinema/services/user_api_service.dart';
import 'package:TanthaCinema/views/screens/update_user_image.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/error_dialog.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/rent_movie.dart';
import '../../widgets/section_description.dart';
import 'my_movie_page.dart';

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
    if (accountType == "free" && userMovieCount < 6) {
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
                    height: MediaQuery.of(context).size.height * 0.13,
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
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                        minimumSize: const Size(90, 30),
                        maximumSize: const Size(90, 30),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                            side:
                                BorderSide(color: tanthaRed.withOpacity(0.4))),
                        backgroundColor: tanthaRed,
                        foregroundColor: Colors.white),
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => const ImageFromGalleryEx()));
                    },
                    child: const Center(
                      child: Text(
                        'Edit Profile',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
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
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Text(
                              'Followers',
                              style: TextStyle(
                                  fontFamily: "Poppins",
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
                                  fontFamily: "Poppins",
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
                            child: Text(accountType),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Text(
                              'Subscription',
                              style: TextStyle(
                                  fontFamily: "Poppins",
                                  fontSize: 10,
                                  color: Colors.grey[400]),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    alignment: Alignment.topLeft,
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'Favorites',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          fontSize: 16,
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * .26,
                    width: double.infinity,
                    child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: userLikedMovies?.length == 0
                            ? Center(
                                child: Container(
                                  height: 100,
                                  width: MediaQuery.of(context).size.width,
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
                                physics: const NeverScrollableScrollPhysics(),
                                scrollDirection: Axis.horizontal,
                                itemCount: userLikedMovies!.length > 5
                                    ? 5
                                    : userLikedMovies?.length,
                                itemBuilder: (context, index) {
                                  return FutureBuilder(
                                      future: getMovieInfo(
                                          userLikedMovies![index].id),
                                      builder: (context, AsyncSnapshot movie) {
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
                                                showModal(context, movie.data);
                                              },
                                              child: MovieTile(
                                                movie: movie.data,
                                                height: MediaQuery.of(context)
                                                    .size
                                                    .height,
                                                width: MediaQuery.of(context)
                                                    .size
                                                    .width,
                                              ),
                                            ),
                                          );
                                        } else {
                                          return const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1,
                                            ),
                                          );
                                        }
                                      });
                                },
                              )),
                  ),
                  Container(
                    alignment: Alignment.topLeft,
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'Movies Bought',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          fontSize: 16,
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * .26,
                    width: double.infinity,
                    child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: userBuyMovies?.length == 0
                            ? Center(
                                child: Container(
                                  height: 100,
                                  width: MediaQuery.of(context).size.width,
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
                                physics: const NeverScrollableScrollPhysics(),
                                scrollDirection: Axis.horizontal,
                                itemCount: userBuyMovies!.length > 5
                                    ? 5
                                    : userBuyMovies?.length,
                                itemBuilder: (context, index) {
                                  return FutureBuilder(
                                      future: getMovieInfo(
                                          userBuyMovies![index].id),
                                      builder: (context, AsyncSnapshot movie) {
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
                                                showModal(context, movie.data);
                                              },
                                              child: MovieTile(
                                                movie: movie.data,
                                                height: MediaQuery.of(context)
                                                    .size
                                                    .height,
                                                width: MediaQuery.of(context)
                                                    .size
                                                    .width,
                                              ),
                                            ),
                                          );
                                        } else {
                                          return const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1,
                                            ),
                                          );
                                        }
                                      });
                                },
                              )),
                  ),
                  Container(
                    alignment: Alignment.topLeft,
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'Rented Movies',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          fontSize: 16,
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * .26,
                    width: double.infinity,
                    child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: userRentMovies?.length == 0
                            ? Center(
                                child: Container(
                                  height: 100,
                                  width: MediaQuery.of(context).size.width,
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
                                physics: const NeverScrollableScrollPhysics(),
                                scrollDirection: Axis.horizontal,
                                itemCount: userRentMovies!.length > 5
                                    ? 5
                                    : userRentMovies?.length,
                                itemBuilder: (context, index) {
                                  return FutureBuilder(
                                      future: getMovieInfo(
                                          userRentMovies![index].id),
                                      builder: (context, AsyncSnapshot movie) {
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
                                                showModal(context, movie.data);
                                              },
                                              child: MovieTile(
                                                movie: movie.data,
                                                height: MediaQuery.of(context)
                                                    .size
                                                    .height,
                                                width: MediaQuery.of(context)
                                                    .size
                                                    .width,
                                              ),
                                            ),
                                          );
                                        } else {
                                          return const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1,
                                            ),
                                          );
                                        }
                                      });
                                },
                              )),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void showModal(BuildContext context, Movie movie1) {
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
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.45,
          child: Stack(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.45,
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
                height: MediaQuery.of(context).size.height * 0.45,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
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
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      child: DescriptionHeading(
                        text: movie1.movieTitle!,
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      child: RichText(
                        text: TextSpan(children: <InlineSpan>[
                          for (var string in movie1.genres!)
                            TextSpan(
                                text: '$string\t\t',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10)),
                        ]),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 0.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        canBuy
                            ? TextButton(
                                style: TextButton.styleFrom(
                                    minimumSize: const Size(90, 30),
                                    maximumSize: const Size(90, 30),
                                    side: const BorderSide(
                                        width: 0.5, color: Colors.white38),
                                    backgroundColor: Colors.black12,
                                    foregroundColor: Colors.white),
                                onPressed: () {
                                  showDialog(
                                      context: context,
                                      builder: (c) {
                                        return BuyMovie(movie: movie1);
                                      });
                                },
                                child: const Center(
                                  child: Text(
                                    'Buy',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                            : TextButton(
                                style: TextButton.styleFrom(
                                    minimumSize: const Size(90, 30),
                                    maximumSize: const Size(90, 30),
                                    side: const BorderSide(
                                        width: 0.5, color: Colors.white38),
                                    backgroundColor: Colors.black12,
                                    foregroundColor: Colors.white38),
                                onPressed: () {
                                  // showDialog(
                                  //     context: context,
                                  //     builder: (c) {
                                  //       return BuyMovie(movieId: movie1.id);
                                  //     });
                                },
                                child: const Center(
                                  child: Text(
                                    'Buy',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                // Row(
                                //   mainAxisAlignment:
                                //       MainAxisAlignment
                                //           .center,
                                //   crossAxisAlignment:
                                //       CrossAxisAlignment
                                //           .start,
                                //   children: [
                                //     Icon(Icons.play_arrow),
                                //     SizedBox(
                                //       width: 5,
                                //     ),
                                //
                                //   ],
                                // ),
                              ),
                        TextButton(
                          style: TextButton.styleFrom(
                              minimumSize: const Size(90, 30),
                              maximumSize: const Size(90, 30),
                              backgroundColor: tanthaRed,
                              foregroundColor: Colors.white),
                          onPressed: () {
                            Navigator.of(context).push(CustomPageRoute(
                                child: MyMoviePage(
                              movie: movie1,
                            )));
                          },
                          child: const Center(
                            child: Text(
                              'Watch',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        canRent
                            ? TextButton(
                                style: TextButton.styleFrom(
                                    minimumSize: const Size(90, 30),
                                    maximumSize: const Size(90, 30),
                                    side: const BorderSide(
                                        width: 0.5, color: Colors.white38),
                                    backgroundColor: Colors.black12,
                                    foregroundColor: Colors.white),
                                onPressed: () {
                                  showDialog(
                                      context: context,
                                      builder: (c) {
                                        return RentMovie(movie: movie1);
                                      });
                                },
                                child: const Center(
                                  child: Text(
                                    'Rent',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                            : TextButton(
                                style: TextButton.styleFrom(
                                    minimumSize: const Size(90, 30),
                                    maximumSize: const Size(90, 30),
                                    side: const BorderSide(
                                        width: 0.5, color: Colors.white38),
                                    backgroundColor: Colors.black12,
                                    foregroundColor: Colors.white38),
                                onPressed: () {
                                  showDialog(
                                      context: context,
                                      builder: (c) {
                                        return RentMovie(movie: movie1);
                                      });
                                },
                                child: const Center(
                                  child: Text(
                                    'Rent',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                  Container(
                    child: SectionDescription(
                      text: movie1.cast!,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Container(
                    child: SectionDescription(
                      text: movie1.movieDescription ?? "",
                    ),
                  ),
                  const SizedBox(
                    height: 40,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    future.then((value) {
      // Navigator.of(context).pop();
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (BuildContext context) => super.widget));
    });
  }
}
