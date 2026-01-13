import 'dart:ui';

import 'package:TanthaCinema/views/screens/welcome.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hive/hive.dart';
import 'package:TanthaCinema/views/landing_page/trailer_page.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/rent_movie.dart';
import 'my_movie_page.dart';

class MoviesPage extends StatefulWidget {
  const MoviesPage({Key? key}) : super(key: key);

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  double? _deviceHeight;
  double? _deviceWidth;
  List<Movie>? _movies = allMovies;
  List<Movie>? newMovies = [];
  String? backgroundImage = "images/backgroundImage.png";
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  bool search = false;
  String dropdownValue = 'All';
  getNewMovies() {
    List<Movie>? movies = [];
    movies = allMovies;
    movies?.sort((a, b) => a.releaseDate!.compareTo(b.releaseDate!));
    setState(() {
      newMovies = movies?.sublist(0, 6);
    });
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
    for (var i = 0; i < allFreeMovies!.length; i++) {
      if (movieId == allFreeMovies![i].id) {
        canWatch = true;
        // setState(() {
        //   canWatch = true;
        //   print(
        //       "*************************  canWatch is true  ******************************");
        // });
      }
    }
    for (var i = 0; i < userBuyMovies!.length; i++) {
      if (movieId == userBuyMovies![i].id) {
        canWatch = true;
        // setState(() {
        //   canWatch = true;
        // });
      }
    }
    for (var i = 0; i < userRentMovies!.length; i++) {
      if (movieId == userRentMovies![i].id) {
        canWatch = true;
        // setState(() {
        //   canWatch = true;
        // });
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
  initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
    getNewMovies();
    super.initState();
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is removed from the
    // widget tree.
    super.dispose();
  }

  getMovieInfo(movieId) async {
    Movie movie = await MovieApiService.getMovieInfo(movieId);
    return movie;
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SizedBox(
        height: _deviceHeight,
        width: _deviceWidth,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Container(
            //   height: _deviceHeight,
            //   width: _deviceWidth,
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(10.0),
            //     // image: DecorationImage(
            //     //   image: AssetImage(backgroundImage!),
            //     //   fit: BoxFit.cover,
            //     // ),
            //     color: Colors.white54,
            //     gradient: LinearGradient(
            //         begin: FractionalOffset.topCenter,
            //         end: FractionalOffset.bottomCenter,
            //         colors: [
            //           Colors.black,
            //           // tanthaRed.withOpacity(0.1),
            //           // tanthaBlue.withOpacity(0.2),
            //           Colors.black54,
            //           Colors.black,
            //         ],
            //         stops: const [
            //           0,
            //           0.5,
            //           // 0.3,
            //           // 0.7,
            //           1,
            //         ]),
            //   ),
            //   child: BackdropFilter(
            //     filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
            //     child: Container(
            //       decoration: BoxDecoration(
            //         color: Colors.indigo.withOpacity(0.15),
            //       ),
            //     ),
            //   ),
            // ),
            Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    margin: EdgeInsets.only(left: 10, top: 10),
                    padding: EdgeInsets.only(left: 8, right: 8),
                    height: _deviceHeight! * 0.04,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: DropdownButton<String>(
                      underline: const Text(""),
                      dropdownColor: Colors.black87,
                      value: dropdownValue,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white24,
                      ),
                      elevation: 16,
                      style: TextStyle(color: Colors.indigo[100]),
                      onChanged: (String? newValue) {
                        setState(() {
                          dropdownValue = newValue!;
                          switch (dropdownValue) {
                            case "All":
                              {
                                setState(() {
                                  _movies = allMovies;
                                });
                              }
                              break;

                            case "New Release":
                              {
                                setState(() {
                                  _movies = newMovies;
                                });
                              }
                              break;

                            case "Paid":
                              {
                                setState(() {
                                  _movies = sellMovies;
                                });
                              }
                              break;

                            case "Free":
                              {
                                setState(() {
                                  _movies = allFreeMovies;
                                });
                              }
                              break;

                            default:
                              {
                                print("Invalid choice");
                              }
                              break;
                          }
                        });
                      },
                      items: <String>['All', 'New Release', 'Paid', 'Free']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(value),
                          ),
                        );
                      }).toList(),
                    )),
                Expanded(
                  child: Container(
                      padding:
                          EdgeInsets.symmetric(vertical: _deviceHeight! * 0.01),
                      child: _movies!.isEmpty
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : SizedBox(
                              height: _deviceHeight,
                              width: _deviceWidth,
                              child: GridView.builder(
                                shrinkWrap: true,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 0.0,
                                        mainAxisSpacing: 0.0,
                                        mainAxisExtent: _deviceHeight! * 0.24),
                                itemCount: _movies?.length,
                                itemBuilder:
                                    (BuildContext _context, int _count) {
                                  return FutureBuilder(
                                      future: getMovieInfo(_movies![_count].id),
                                      builder: (_context, AsyncSnapshot movie) {
                                        if (movie.hasData) {
                                          return Container(
                                            height: _deviceHeight! * 0.4,
                                            padding: EdgeInsets.symmetric(
                                                vertical:
                                                    _deviceHeight! * 0.005,
                                                horizontal: 0),
                                            child: GestureDetector(
                                              onTap: () {
                                                setState(() {});
                                                showModal(context, movie.data);
                                              },
                                              child: MovieTile(
                                                movie: movie.data,
                                                height: _deviceHeight! * 0.9,
                                                width: _deviceWidth,
                                              ),
                                            ),
                                          );
                                        } else {
                                          return const Center(
                                              child:
                                                  CircularProgressIndicator());
                                        }
                                      });
                                },
                              ),
                            )),
                ),
                SizedBox(
                  height: 50,
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  void showModal(BuildContext context, Movie movie1) {
    bool isLoggedIn = sharedPreferences?.getBool('isLoggedIn') ?? false;
    double width = MediaQuery.of(context).size.width;
    bool isFav = false;
    for (var i = 0; i < userLikedMovies!.length; i++) {
      if (movie1.id == userLikedMovies?[i].id) {
        setState(() {
          isFav = true;
          print(
              "*************************  isFav is true  ******************************");
        });
      }
    }
    setState(() {
      // backgroundImage = movie1.lgThumbnail!;
      canBuy = true;
      canRent = true;
      canWatch = false;
    });
    checkBuy(movie1.id);
    checkWatch(movie1.id);
    checkRent(movie1.id);
    showModalBottomSheet(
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
          return InkWell(
            onTap: () {
              if (!isLoggedIn) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (c) => const WelcomePage()));
              } else {
                Navigator.of(context).push(CustomPageRoute(
                    child: MyMoviePage(
                  movie: movie1,
                )));
              }
            },
            child: SizedBox(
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
                                  width:
                                      MediaQuery.of(context).size.width * 0.35,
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
                                          borderRadius:
                                              BorderRadius.circular(10),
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
                                            fontFamily: "GothamBold"),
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
                                                  fontFamily: "GothamLight")),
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
                                          fontFamily: "GothamLight"),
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
                                              fontFamily: "GothamLight"),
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
                                          fontFamily: "GothamLight"),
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
                                          fontFamily: "GothamLight"),
                                    ),
                                  ),
                                  // Row(
                                  //   children: [
                                  //     !canBuy
                                  //         ? Container()
                                  //         : ElevatedButton(
                                  //             style: ElevatedButton.styleFrom(
                                  //               minimumSize: const Size(40, 25),
                                  //               shape: const StadiumBorder(),
                                  //               side: const BorderSide(
                                  //                   width: 1,
                                  //                   color: Colors.white38),
                                  //               backgroundColor: Colors.black12,
                                  //             ),
                                  //             child: const Text(
                                  //               'Buy',
                                  //               style: TextStyle(
                                  //                   fontSize: 12,
                                  //                   fontFamily: 'GothamMedium'),
                                  //             ),
                                  //             onPressed: () {
                                  //               showDialog(
                                  //                   context: context,
                                  //                   builder: (c) {
                                  //                     return BuyMovie(
                                  //                       movie: movie1,
                                  //                     );
                                  //                   });
                                  //             },
                                  //           ),
                                  //     SizedBox(
                                  //       width: 16,
                                  //     ),
                                  //     !canRent
                                  //         ? Container()
                                  //         : ElevatedButton(
                                  //             style: ElevatedButton.styleFrom(
                                  //               minimumSize: const Size(50, 25),
                                  //               shape: const StadiumBorder(),
                                  //               side: const BorderSide(
                                  //                   width: 1,
                                  //                   color: Colors.white38),
                                  //               backgroundColor: Colors.black12,
                                  //             ),
                                  //             child: const Text(
                                  //               'Rent',
                                  //               style: TextStyle(
                                  //                   fontSize: 12,
                                  //                   fontFamily: 'GothamMedium'),
                                  //             ),
                                  //             onPressed: () {
                                  //               showDialog(
                                  //                   context: context,
                                  //                   builder: (c) {
                                  //                     return RentMovie(
                                  //                       movie: movie1,
                                  //                     );
                                  //                   });
                                  //             },
                                  //           ),
                                  //   ],
                                  // )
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
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        Hive.box("continue watching")
                                                .containsKey(movie1.id)
                                            ? 'Resume'
                                            : 'Play',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontFamily: 'GothamMedium',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                onPressed: () {
                                  if (!isLoggedIn) {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (c) =>
                                                const WelcomePage()));
                                  } else {
                                    Navigator.of(context).push(CustomPageRoute(
                                        child: MyMoviePage(
                                      movie: movie1,
                                    )));
                                  }
                                },
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(40, 25),
                                //maximumSize: Size(width * 0.25, 25),
                                shape: const StadiumBorder(),
                                side: const BorderSide(
                                    width: 1, color: Colors.white38),
                                backgroundColor: Colors.black12,
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.play_circle_fill,
                                    size: 16,
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      'Trailer',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'GothamMedium',
                                      ),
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
                              width: width * 0.3,
                            ),
                            IconButton(
                              onPressed: () async {
                                setModalState(() {
                                  isFav = !isFav;
                                });
                                if (isFav) {
                                  Fluttertoast.showToast(
                                    msg:
                                        "Add ${movie1.movieTitle} to favorites",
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
                                    await UserApiService.userLikedMovies() ??
                                        [];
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
            ),
          );
        });
      },
    );
  }
}
