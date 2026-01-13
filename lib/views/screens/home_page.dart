import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:TanthaCinema/services/movie_api_service.dart';
import 'package:TanthaCinema/widgets/buy_movie.dart';
import 'package:TanthaCinema/widgets/custom_page_route.dart';
import 'package:TanthaCinema/widgets/rent_movie.dart';
import 'package:TanthaCinema/widgets/section_description.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../widgets/movie_tile.dart';
import 'banner_items.dart';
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
  String? backgroundImage = allMovies?[0].lgThumbnail;
  var _selectedIndex = 1;
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  List<Movie>? newMovies = [];
  checkBuy(movieId) {
    for (var i = 0; i < allFreeMovies!.length; i++) {
      if (movieId == allFreeMovies![i].id) {
        setState(() {
          canBuy = false;
          print(
              "*************************  canBuy is false  ******************************");
        });
      }
    }
    for (var i = 0; i < userBuyMovies!.length; i++) {
      if (movieId == userBuyMovies![i].id) {
        setState(() {
          canBuy = false;
          print(
              "*************************  canBuy is false  ******************************");
        });
      }
    }
  }

  checkWatch(movieId) {
    for (var i = 0; i < allFreeMovies!.length; i++) {
      if (movieId == allFreeMovies![i].id) {
        setState(() {
          canWatch = true;
          print(
              "*************************  canWatch is true  ******************************");
        });
      }
    }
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
    movies = allMovies;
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
    getNewMovies();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // allMovies?.sort((a, b) => a.releaseDate!.compareTo(b.releaseDate!));
    //
    // for (int i = 0; i < widget.moviesModel!.movies!.length; i++) {
    //   print(widget.moviesModel!.movies![i].releaseDate);
    // }
    // for (var i = 0; i < min(widget.moviesModel!.movies!.length, 5); i++) {
    //   print(widget.moviesModel!.movies![i].releaseDate);
    //   freeMovies.add(InkWell(
    //     onTap: () {
    //       showModal(context, widget.moviesModel!.movies![i]);
    //     },
    //     onDoubleTap: () {},
    //     child: Padding(
    //       padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 5),
    //       child: ClipRRect(
    //         borderRadius: BorderRadius.circular(5.0),
    //         child: Image.network(
    //           widget.moviesModel!.movies![i].lgThumbnail!,
    //           width: MediaQuery.of(context).size.width * 0.3,
    //           height: MediaQuery.of(context).size.height * 0.22,
    //           fit: BoxFit.contain,
    //         ),
    //       ),
    //     ),
    //   ));
    // }

    return Stack(
      children: [
        Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(backgroundImage!),
                fit: BoxFit.fill,
              ),
              color: Colors.white,
              gradient: LinearGradient(
                  begin: FractionalOffset.topCenter,
                  end: FractionalOffset.bottomCenter,
                  colors: [
                    Colors.black,
                    tanthaRed.withOpacity(0.1),
                    tanthaBlue.withOpacity(0.2),
                    Colors.black
                  ],
                  stops: const [
                    0,
                    0.3,
                    0.7,
                    1,
                  ])),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
              ),
            ),
          ),
        ),
        ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            //crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(
                  vertical: 10.0,
                ),
                height: MediaQuery.of(context).size.height * 0.2,
                child: PageView.builder(
                  onPageChanged: (index) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  controller:
                      PageController(viewportFraction: 0.80, initialPage: 1),
                  itemCount:
                      (widget.movies!.length) > 5 ? 5 : widget.movies?.length,
                  itemBuilder: (context, index) {
                    var _scale = _selectedIndex == index ? 1.05 : 0.89;
                    return FutureBuilder(
                        future: getMovieInfo(widget.movies![index].id),
                        builder: (context, AsyncSnapshot movie) {
                          if (movie.hasData) {
                            return TweenAnimationBuilder(
                              duration: const Duration(milliseconds: 350),
                              tween: Tween(begin: _scale, end: _scale),
                              curve: Curves.ease,
                              child: BannerItems(
                                movieBanner: movie.data,
                              ),
                              builder: (context, value, child) {
                                return Transform.scale(
                                  scale: _scale,
                                  child: child,
                                );
                              },
                            );
                          } else {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                        });
                  },
                ),
              ),
              // MovieList(movieList: movieList1, heading: 'Watch Free Movies'),
              // MovieList(movieList: movieList2, heading: 'Premium Movies'),
              // MovieList(movieList: movieList2, heading: 'Watch Free Movies'),
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'New Release1',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: "poppins",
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
                    itemCount: (newMovies!.length) > 7 ? 7 : newMovies?.length,
                    itemBuilder: (context, index) {
                      return FutureBuilder(
                          future: getMovieInfo(newMovies![index].id),
                          builder: (context, AsyncSnapshot movie) {
                            if (movie.hasData) {
                              return SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.22,
                                width: MediaQuery.of(context).size.width * 0.33,
                                child: InkWell(
                                  onTap: () {
                                    print(
                                        "Movie link url :${movie.data.mediaLink}");
                                    showModal(context, movie.data);
                                  },
                                  child: MovieTile(
                                    movie: movie.data,
                                    height: MediaQuery.of(context).size.height,
                                    width: MediaQuery.of(context).size.width,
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
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  ' Free Movies',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: "poppins",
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
                        allFreeMovies!.length > 7 ? 7 : allFreeMovies?.length,
                    itemBuilder: (context, index) {
                      return FutureBuilder(
                          future: getMovieInfo(allFreeMovies![index].id),
                          builder: (context, AsyncSnapshot movie) {
                            if (movie.hasData) {
                              return SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.25,
                                width: MediaQuery.of(context).size.width * 0.33,
                                child: InkWell(
                                  onTap: () {
                                    showModal(context, movie.data);
                                  },
                                  child: MovieTile(
                                    movie: movie.data,
                                    height: MediaQuery.of(context).size.height,
                                    width: MediaQuery.of(context).size.width,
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
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Popular Movies',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: "poppins",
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
                    itemCount: allMovies!.length > 7 ? 7 : allMovies?.length,
                    itemBuilder: (context, index) {
                      return FutureBuilder(
                          future: getMovieInfo(allMovies![index].id),
                          builder: (context, AsyncSnapshot movie) {
                            if (movie.hasData) {
                              return SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.25,
                                width: MediaQuery.of(context).size.width * 0.33,
                                child: InkWell(
                                  onTap: () {
                                    showModal(context, movie.data);
                                  },
                                  child: MovieTile(
                                    movie: movie.data,
                                    height: MediaQuery.of(context).size.height,
                                    width: MediaQuery.of(context).size.width,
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
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Recommended Movies',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: "poppins",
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
                    itemCount: allMovies!.length > 7 ? 7 : allMovies?.length,
                    itemBuilder: (context, index) {
                      return FutureBuilder(
                          future: getMovieInfo(allMovies![index].id),
                          builder: (context, AsyncSnapshot movie) {
                            if (movie.hasData) {
                              return SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.25,
                                width: MediaQuery.of(context).size.width * 0.33,
                                child: InkWell(
                                  onTap: () {
                                    showModal(context, movie.data);
                                  },
                                  child: MovieTile(
                                    movie: movie.data,
                                    height: MediaQuery.of(context).size.height,
                                    width: MediaQuery.of(context).size.width,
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
              //       fontWeight: FontWeight.w600,
              //       fontFamily: "poppins",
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
    );
  }

  void showModal(BuildContext context, Movie movie1) {
    print("Movie link url :${movie1.mediaLink}");
    setState(() {
      backgroundImage = movie1.lgThumbnail!;
      canBuy = true;
      canRent = true;
      canWatch = false;
    });
    checkBuy(movie1.id);
    checkWatch(movie1.id);
    checkRent(movie1.id);
    showModalBottomSheet(
      barrierColor: Colors.black.withOpacity(0.8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      useRootNavigator: true,
      context: context,
      builder: (context) {
        return InkWell(
          onTap: () {
            Navigator.of(context).push(CustomPageRoute(
                child: MyMoviePage(
              movie: movie1,
            )));
          },
          child: SizedBox(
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
                                          width: 1, color: Colors.white38),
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
                                )
                              : TextButton(
                                  style: TextButton.styleFrom(
                                      minimumSize: const Size(90, 30),
                                      maximumSize: const Size(90, 30),
                                      side: const BorderSide(
                                          width: 1, color: Colors.white38),
                                      backgroundColor: Colors.black12,
                                      foregroundColor: Colors.grey),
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
                          canRent
                              ? TextButton(
                                  style: TextButton.styleFrom(
                                      minimumSize: const Size(90, 30),
                                      maximumSize: const Size(90, 30),
                                      side: const BorderSide(
                                          width: 1, color: Colors.white38),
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
                                )
                              : TextButton(
                                  style: TextButton.styleFrom(
                                      minimumSize: const Size(90, 30),
                                      maximumSize: const Size(90, 30),
                                      side: const BorderSide(
                                          width: 1, color: Colors.white38),
                                      backgroundColor: Colors.black12,
                                      foregroundColor: Colors.grey),
                                  onPressed: () {},
                                  child: const Center(
                                    child: Text(
                                      'Rent',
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
          ),
        );
      },
    );
  }
}
