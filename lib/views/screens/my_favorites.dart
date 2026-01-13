import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:TanthaCinema/services/global.dart';

import '../../models/movie_model.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/rent_movie.dart';
import '../../widgets/section_description.dart';
import 'my_movie_page.dart';

class MyFavorites extends StatefulWidget {
  const MyFavorites({Key? key}) : super(key: key);

  @override
  State<MyFavorites> createState() => _MyFavoritesState();
}

class _MyFavoritesState extends State<MyFavorites> {
  double? _deviceHeight;
  double? _deviceWidth;
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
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

  getMovieInfo(movieId) async {
    Movie movie = await MovieApiService.getMovieInfo(movieId);
    return movie;
  }

  getLikedMovies() async {
    userLikedMovies = await UserApiService.userLikedMovies() ?? [];
    setState(() {
      userLikedMovies;
    });
  }

  @override
  void initState() {
    // getLikedMovies();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'My Favorites',
          style:
              TextStyle(fontFamily: 'Poppins', fontSize: 20, color: tanthaRed),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
                color: Colors.white,
                gradient: LinearGradient(
                    begin: FractionalOffset.topCenter,
                    end: FractionalOffset.bottomCenter,
                    colors: [
                      tanthaRed.withOpacity(0.25),
                      tanthaBlue.withOpacity(0.25),
                    ],
                    stops: const [
                      0,
                      1,
                    ])),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                ),
              ),
            ),
          ),
          (userLikedMovies!.isEmpty)
              ? const Center(
                  child: Text(
                    'Add your favorite movies',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        color: Colors.white),
                  ),
                )
              : SizedBox(
                  height: _deviceHeight,
                  width: _deviceWidth,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 0.0,
                              mainAxisSpacing: 0.0,
                              mainAxisExtent: 220),
                      itemCount: userLikedMovies?.length,
                      itemBuilder: (BuildContext _context, int _count) {
                        return FutureBuilder(
                            future: getMovieInfo(userLikedMovies![_count].id),
                            builder: (_context, AsyncSnapshot movie) {
                              if (movie.hasData) {
                                return Container(
                                  height: _deviceHeight! * 0.4,
                                  padding: EdgeInsets.symmetric(
                                      vertical: _deviceHeight! * 0.005,
                                      horizontal: 0),
                                  child: GestureDetector(
                                    onTap: () {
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
                                    child: CircularProgressIndicator());
                              }
                            });
                      },
                    ),
                  ),
                ),
        ],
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
