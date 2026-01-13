import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:TanthaCinema/models/movie_suggestions.dart';
import 'package:TanthaCinema/services/movie_api_service.dart';
import 'package:TanthaCinema/views/landing_page/trailer_page.dart';
import 'package:TanthaCinema/views/screens/suggestion_page.dart';
import 'package:TanthaCinema/views/screens/welcome.dart';
import 'package:TanthaCinema/widgets/buy_movie.dart';
import 'package:TanthaCinema/widgets/custom_page_route.dart';
import 'package:TanthaCinema/widgets/rent_movie.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/user_api_service.dart';
import '../../widgets/movie_tile.dart';
import 'my_movie_page.dart';

class HomePage extends StatefulWidget {
  List<Movie>? movies;
  HomePage({
    Key? key,
    this.movies,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // String? backgroundImage = allMovies?[0].lgThumbnail;
  String? backgroundImage = "images/backgroundImage.png";
  var _selectedIndex = 1;
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  List<Movie>? newMovies = [];
  List<Movie>? continueWatching = [];
  checkBuy(movieId) {
    for (var i = 0; i < Hive.box("Movies").get("allFreeMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("allFreeMovies")[i].id) {
        setState(() {
          canBuy = false;
          print(
              "*************************  canBuy is false  ******************************");
        });
      }
    }
    for (var i = 0; i < Hive.box("Movies").get("userBuyMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("userBuyMovies")[i].id) {
        setState(() {
          canBuy = false;
          print(
              "*************************  canBuy is false  ******************************");
        });
      }
    }
  }

  makeList() {
    for (int i = Hive.box("continue watching").length - 1; i >= 0; i--) {
      continueWatching?.add(Hive.box("continue watching").getAt(i));
    }
    setState(() {
      continueWatching;
    });
  }

  checkWatch(movieId) {
    for (var i = 0; i < Hive.box("Movies").get("allFreeMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("allFreeMovies")[i].id) {
        setState(() {
          canWatch = true;
          print(
              "*************************  canWatch is true  ******************************");
        });
      }
    }
    for (var i = 0; i < Hive.box("Movies").get("userBuyMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("userBuyMovies")[i].id) {
        setState(() {
          canWatch = true;
        });
      }
    }
    for (var i = 0; i < Hive.box("Movies").get("userRentMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("userRentMovies")[i].id) {
        setState(() {
          canWatch = true;
        });
      }
    }
  }

  checkRent(movieId) {
    for (var i = 0; i < Hive.box("Movies").get("allFreeMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("allFreeMovies")[i].id) {
        setState(() {
          canRent = false;
          print(
              "*************************  canWatch is true  ******************************");
        });
      }
    }
    for (var i = 0; i < Hive.box("Movies").get("userRentMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("userRentMovies")[i].id) {
        setState(() {
          canRent = false;
        });
      }
    }
    for (var i = 0; i < Hive.box("Movies").get("userBuyMovies")?.length; i++) {
      if (movieId == Hive.box("Movies").get("userBuyMovies")[i].id) {
        setState(() {
          canRent = false;
        });
      }
    }
  }

  List<Widget> freeMovies = [];
  final MovieApiService _movieService = GetIt.instance.get<MovieApiService>();
  // final movieList1 = widget.moviesModel.movies;
  // final movieList2 = Movie.getPremiumMovies();
  // final movieList3 = Movie.getFreeMovies();
  Future getAllMovies() async {
    List<Movie>? movies = [];
    movies = await MovieApiService.getAllMovies();
    return movies;
  }

  getNewMovies() {
    List<Movie>? movies = [];
    movies = Hive.box("Movies").get("allMovies");
    movies?.sort((a, b) => a.releaseDate!.compareTo(b.releaseDate!));
    setState(() {
      newMovies = movies;
    });
  }

  getMovieInfo(movieId) async {
    Movie movie = await MovieApiService.getMovieInfo(movieId);
    return movie;
  }

  @override
  void initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
    getNewMovies();
    makeList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: SizedBox(
        height: deviceHeight,
        width: deviceWidth,
        child: Stack(
          children: [
            ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                //crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
                    child: Text(
                      'Trending Now',
                      style: TextStyle(
                        fontSize: 16,
                        // fontWeight: FontWeight.w600,
                        fontFamily: "GothamBold",
                        color: Colors.white,
                      ),
                    ),
                  ),
                  CarouselSlider.builder(
                    itemCount: sellMovies?.length,
                    itemBuilder: (BuildContext context, int itemIndex, _) =>
                        FutureBuilder(
                            future: getMovieInfo(sellMovies![itemIndex].id),
                            builder: (context, AsyncSnapshot movie) {
                              if (movie.hasData) {
                                return SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.2,
                                  child: InkWell(
                                    onTap: () {
                                      showModal(context, movie.data);
                                    },
                                    child: Container(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.2,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.network(
                                          sellMovies![itemIndex]
                                              .coverThumbnail!,
                                          fit: BoxFit.fill,
                                          width: double.infinity,
                                        ),
                                      ),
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
                            }),
                    options: CarouselOptions(
                      autoPlayInterval: Duration(seconds: 3),
                      autoPlay: true,
                      enlargeCenterPage: true,
                      viewportFraction: 0.98,
                      initialPage: 0,
                    ),
                  ),
                  // Container(
                  //   // margin: const EdgeInsets.symmetric(
                  //   //   vertical: 10.0,
                  //   // ),
                  //   decoration: BoxDecoration(
                  //     borderRadius: BorderRadius.circular(20),
                  //   ),
                  //   height: MediaQuery.of(context).size.height * 0.22,
                  //   child: PageView.builder(
                  //     onPageChanged: (index) {
                  //       setState(() {
                  //         _selectedIndex = index;
                  //       });
                  //     },
                  //     controller:
                  //         PageController(viewportFraction: 0.93, initialPage: 1),
                  //     itemCount: (Hive.box("Movies").get("sellMovies")?.length) > 5
                  //         ? 5
                  //         : Hive.box("Movies").get("sellMovies")?.length,
                  //     itemBuilder: (context, index) {
                  //       var _scale = _selectedIndex == index ? 1.05 : 0.89;
                  //       return FutureBuilder(
                  //           future: getMovieInfo(
                  //               Hive.box("Movies").get("sellMovies")[index].id),
                  //           builder: (context, AsyncSnapshot movie) {
                  //             if (movie.hasData) {
                  //               return TweenAnimationBuilder(
                  //                 duration: const Duration(milliseconds: 350),
                  //                 tween: Tween(begin: _scale, end: _scale),
                  //                 curve: Curves.ease,
                  //                 child: BannerItems(
                  //                   movieBanner: movie.data,
                  //                 ),
                  //                 builder: (context, value, child) {
                  //                   return Transform.scale(
                  //                     scale: _scale,
                  //                     child: child,
                  //                   );
                  //                 },
                  //               );
                  //             } else {
                  //               return const Center(
                  //                   child: CircularProgressIndicator());
                  //             }
                  //           });
                  //     },
                  //   ),
                  // ),
                  // MovieList(movieList: movieList1, heading: 'Watch Free Movies'),
                  // MovieList(movieList: movieList2, heading: 'Premium Movies'),
                  // MovieList(movieList: movieList2, heading: 'Watch Free Movies'),
                  Hive.box("continue watching").isNotEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 5.0, vertical: 10),
                          child: Text(
                            'Continue Watching',
                            style: TextStyle(
                              fontSize: 16,
                              // fontWeight: FontWeight.w600,
                              fontFamily: "GothamBold",
                              color: Colors.white,
                            ),
                          ),
                        )
                      : const SizedBox(
                          height: 0,
                        ),
                  Hive.box("continue watching").isNotEmpty
                      ? SizedBox(
                          height: MediaQuery.of(context).size.height * .22,
                          width: double.infinity,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              scrollDirection: Axis.horizontal,
                              itemCount: (continueWatching!.length) > 7
                                  ? 7
                                  : continueWatching?.length,
                              itemBuilder: (context, index) {
                                return FutureBuilder(
                                    future: getMovieInfo(
                                        continueWatching![index].id),
                                    builder: (context, AsyncSnapshot movie) {
                                      if (movie.hasData) {
                                        return SizedBox(
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.22,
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
                            ),
                          ),
                        )
                      : const SizedBox(
                          height: 0,
                        ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 8),
                    child: Text(
                      'New Release',
                      style: TextStyle(
                        fontSize: 16,
                        // fontWeight: FontWeight.w600,
                        fontFamily: "GothamBold",
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * .22,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            (newMovies!.length) > 7 ? 7 : newMovies?.length,
                        itemBuilder: (context, index) {
                          return FutureBuilder(
                              future: getMovieInfo(newMovies![index].id),
                              builder: (context, AsyncSnapshot movie) {
                                if (movie.hasData) {
                                  return SizedBox(
                                    height: MediaQuery.of(context).size.height *
                                        0.22,
                                    width: MediaQuery.of(context).size.width *
                                        0.33,
                                    child: InkWell(
                                      onTap: () {
                                        showModal(context, movie.data);
                                      },
                                      child: MovieTile(
                                        movie: movie.data,
                                        height:
                                            MediaQuery.of(context).size.height,
                                        width:
                                            MediaQuery.of(context).size.width,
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
                      ),
                    ),
                  ),
                  if (suggestionList.isNotEmpty)
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
                      child: Text(
                        'Trending Series',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: "GothamBold",
                          color: Colors.white,
                        ),
                      ),
                    ),
                  if (suggestionList.isNotEmpty)
                    SizedBox(
                      height: MediaQuery.of(context).size.height * .22,
                      width: double.infinity,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          scrollDirection: Axis.horizontal,
                          itemCount: suggestionList.length > 7
                              ? 7
                              : suggestionList.length,
                          itemBuilder: (context, index) {
                            return FutureBuilder(
                                future: getMovieInfo(
                                    suggestionList[index].mediaList[0].id),
                                builder: (context, AsyncSnapshot movie) {
                                  if (movie.hasData) {
                                    return SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.25,
                                      width: MediaQuery.of(context).size.width *
                                          0.33,
                                      child: InkWell(
                                        onTap: () {
                                          showSeriesModal(context, movie.data,
                                              suggestionList[index]);
                                        },
                                        child: MovieTile(
                                          movie: movie.data,
                                          height: MediaQuery.of(context)
                                              .size
                                              .height,
                                          width:
                                              MediaQuery.of(context).size.width,
                                        ),
                                      ),
                                    );
                                  } else {
                                    return const Center(
                                        child: CircularProgressIndicator());
                                  }
                                });
                          },
                        ),
                      ),
                    ),

                  const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
                    child: Text(
                      'Free Movies',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "GothamBold",
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * .22,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            Hive.box("Movies").get("allFreeMovies")?.length > 7
                                ? 7
                                : Hive.box("Movies")
                                    .get("allFreeMovies")
                                    ?.length,
                        itemBuilder: (context, index) {
                          return FutureBuilder(
                              future: getMovieInfo(Hive.box("Movies")
                                  .get("allFreeMovies")[index]
                                  .id),
                              builder: (context, AsyncSnapshot movie) {
                                if (movie.hasData) {
                                  return SizedBox(
                                    height: MediaQuery.of(context).size.height *
                                        0.25,
                                    width: MediaQuery.of(context).size.width *
                                        0.33,
                                    child: InkWell(
                                      onTap: () {
                                        showModal(context, movie.data);
                                      },
                                      child: MovieTile(
                                        movie: movie.data,
                                        height:
                                            MediaQuery.of(context).size.height,
                                        width:
                                            MediaQuery.of(context).size.width,
                                      ),
                                    ),
                                  );
                                } else {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }
                              });
                        },
                      ),
                    ),
                  ),

                  const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
                    child: Text(
                      'Paid Movies',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "GothamBold",
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * .22,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            Hive.box("Movies").get("sellMovies")?.length > 7
                                ? 7
                                : Hive.box("Movies").get("sellMovies")?.length,
                        itemBuilder: (context, index) {
                          return FutureBuilder(
                              future: getMovieInfo(Hive.box("Movies")
                                  .get("sellMovies")?[index]
                                  .id),
                              builder: (context, AsyncSnapshot movie) {
                                if (movie.hasData) {
                                  return SizedBox(
                                    height: MediaQuery.of(context).size.height *
                                        0.27,
                                    width: MediaQuery.of(context).size.width *
                                        0.33,
                                    child: InkWell(
                                      onTap: () {
                                        showModal(context, movie.data);
                                      },
                                      child: MovieTile(
                                        movie: movie.data,
                                        height:
                                            MediaQuery.of(context).size.height,
                                        width:
                                            MediaQuery.of(context).size.width,
                                      ),
                                    ),
                                  );
                                } else {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }
                              });
                        },
                      ),
                    ),
                  ),
                  const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
                    child: Text(
                      'Recommended Movies',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "GothamBold",
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * .22,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            Hive.box("Movies").get("allMovies")?.length > 7
                                ? 7
                                : Hive.box("Movies").get("allMovies")?.length,
                        itemBuilder: (context, index) {
                          return FutureBuilder(
                              future: getMovieInfo(Hive.box("Movies")
                                  .get("allMovies")?[index]
                                  .id),
                              builder: (context, AsyncSnapshot movie) {
                                if (movie.hasData) {
                                  return SizedBox(
                                    height: MediaQuery.of(context).size.height *
                                        0.25,
                                    width: MediaQuery.of(context).size.width *
                                        0.33,
                                    child: InkWell(
                                      onTap: () {
                                        showModal(context, movie.data);
                                      },
                                      child: MovieTile(
                                        movie: movie.data,
                                        height:
                                            MediaQuery.of(context).size.height,
                                        width:
                                            MediaQuery.of(context).size.width,
                                      ),
                                    ),
                                  );
                                } else {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }
                              });
                        },
                      ),
                    ),
                  ),
                  // const Padding(
                  //   padding: EdgeInsets.all(8.0),
                  //   child: Text(
                  //     'You may like',
                  //     style: TextStyle(
                  //       fontSize: 16,
                  //       fontFamily: "GothamBold",
                  //       color: Colors.white,
                  //     ),
                  //   ),
                  // ),
                  // SizedBox(
                  //   height: MediaQuery.of(context).size.height * .26,
                  //   width: double.infinity,
                  //   child: SingleChildScrollView(
                  //     scrollDirection: Axis.horizontal,
                  //     child: FutureBuilder(
                  //       builder: (context, AsyncSnapshot movies) {
                  //         if (!movies.hasData) {
                  //           //print('project snapshot data is: ${projectSnap.data}');
                  //           return const Center(
                  //             child: CircularProgressIndicator(
                  //               foregroundColor: Colors.white,
                  //             ),
                  //           );
                  //         }
                  //         return ListView.builder(
                  //           shrinkWrap: true,
                  //           physics: const NeverScrollableScrollPhysics(),
                  //           scrollDirection: Axis.horizontal,
                  //           itemCount: movies.data?.length,
                  //           itemBuilder: (context, index) {
                  //             Movie movie1 = movies.data![index];
                  //             return SizedBox(
                  //               height: MediaQuery.of(context).size.height * 0.25,
                  //               width: MediaQuery.of(context).size.width * 0.33,
                  //               child: GestureDetector(
                  //                 onTap: () {
                  //                   showModal(context, movie1);
                  //                 },
                  //                 child: MovieTile(
                  //                   movie: movie1,
                  //                   height: MediaQuery.of(context).size.height,
                  //                   width: MediaQuery.of(context).size.width,
                  //                 ),
                  //               ),
                  //             );
                  //           },
                  //         );
                  //       },
                  //       future: getAllMovies(),
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(
                    height: 65,
                  )
                ]),
          ],
        ),
      ),
    );
  }

  void showModal(BuildContext context, Movie movie1) {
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
    bool isLoggedIn = sharedPreferences?.getBool('isLoggedIn') ?? false;
    if (isLoggedIn) {
      checkBuy(movie1.id);
      checkWatch(movie1.id);
      checkRent(movie1.id);
    }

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
          if (kDebugMode) {
            print("The movie is buyable as can buy is set to : $canBuy");
          }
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
                              fit: BoxFit.fill,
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
                                            fit: BoxFit.fill,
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
                              padding: const EdgeInsets.all(5),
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
                                //maximumSize: Size(width * 0.30, 25),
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
                              width: width * 0.2,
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
    // future.then((value) {
    //    Navigator.of(context).pop();
    //   Navigator.pushReplacement(context,
    //       MaterialPageRoute(builder: (BuildContext context) => super.widget));
    // });
  }

  void showSeriesModal(
      BuildContext context, Movie movie1, Suggestion suggestion) {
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
    bool isLoggedIn = sharedPreferences?.getBool('isLoggedIn') ?? false;
    if (isLoggedIn) {
      checkBuy(movie1.id);
      checkWatch(movie1.id);
      checkRent(movie1.id);
    }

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
          if (kDebugMode) {
            print("The movie is buyable as can buy is set to : $canBuy");
          }
          return InkWell(
            onTap: () {
              if (!isLoggedIn) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (c) => const WelcomePage()));
              } else {
                Navigator.of(context).push(CustomPageRoute(
                    child: SuggestionPage(
                  movie: movie1,
                  series_list: suggestion,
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
                              fit: BoxFit.fill,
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
                                            fit: BoxFit.fill,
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
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(5),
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
                                        child: SuggestionPage(
                                      movie: movie1,
                                      series_list: suggestion,
                                    )));
                                  }
                                },
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(40, 25),
                                //maximumSize: Size(width * 0.30, 25),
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
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: const Text(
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
                              width: width * 0.2,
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
                ],
              ),
            ),
          );
        });
      },
    );
    // future.then((value) {
    // Navigator.of(context).pop();
    //   Navigator.pushReplacement(context,
    //       MaterialPageRoute(builder: (BuildContext context) => super.widget));
    // });
  }
}
