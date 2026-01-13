import 'dart:ui';

//Packages
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:TanthaCinema/widgets/buy_movie.dart';
import 'package:TanthaCinema/widgets/rent_movie.dart';

import '../../controllers/movie_page_data_controller.dart';
import '../../models/movie_model.dart';
import '../../models/movie_page_data.dart';
import '../../models/search_category.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/section_description.dart';
import 'my_movie_page.dart';

final mainPageDataControllerProvider =
    StateNotifierProvider<MainPageDataController, MainPageData>((ref) {
  return MainPageDataController();
});

final selectedMoviePosterURLProvider = StateProvider<String?>((ref) {
  final movies = ref.watch(mainPageDataControllerProvider).movies!;
  return movies.isNotEmpty ? movies[0].lgThumbnail : null;
});

class moviePage extends ConsumerWidget {
  double? _deviceHeight;
  double? _deviceWidth;

  late var _selectedMoviePosterURL;

  late MainPageDataController _mainPageDataController;
  late MainPageData _mainPageData;
  getMovieInfo(movieId) async {
    Movie movie = await MovieApiService.getMovieInfo(movieId);
    return movie;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;

    _mainPageDataController =
        ref.watch(mainPageDataControllerProvider.notifier);
    _mainPageData = ref.watch(mainPageDataControllerProvider);
    _selectedMoviePosterURL = ref.watch(selectedMoviePosterURLProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox(
        height: _deviceHeight,
        width: _deviceWidth,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: _deviceHeight,
              width: _deviceWidth,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                image: DecorationImage(
                  image: AssetImage("images/darkback.webp"),
                  fit: BoxFit.cover,
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                height: _deviceHeight,
                width: _deviceWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: _deviceWidth! * 0.33,
                      height: _deviceHeight! * 0.05,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          DropdownButton(
                            underline: const Text(""),
                            dropdownColor: Colors.black38,
                            value: _mainPageData.searchCategory,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: Colors.white24,
                            ),
                            onChanged: (dynamic _value) =>
                                _value.toString().isNotEmpty
                                    ? _mainPageDataController
                                        .updateSearchCategory(_value)
                                    : null,
                            items: const [
                              DropdownMenuItem(
                                value: SearchCategory.all,
                                child: Text(
                                  SearchCategory.all,
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 14),
                                ),
                              ),
                              DropdownMenuItem(
                                value: SearchCategory.newRelease,
                                child: Text(
                                  SearchCategory.newRelease,
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 14),
                                ),
                              ),
                              DropdownMenuItem(
                                value: SearchCategory.none,
                                child: Text(
                                  SearchCategory.none,
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 14),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    Container(
                      height: _deviceHeight! * 0.8,
                      padding:
                          EdgeInsets.symmetric(vertical: _deviceHeight! * 0.01),
                      child: _moviesListViewWidget(context),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moviesListViewWidget(context) {
    final List _movies = _mainPageData.movies!;
    if (_movies.isNotEmpty) {
      return NotificationListener(
        onNotification: (dynamic _onScrollNotification) {
          if (_onScrollNotification is ScrollEndNotification) {
            final before = _onScrollNotification.metrics.extentBefore;
            final max = _onScrollNotification.metrics.maxScrollExtent;
            if (before == max) {
              // _mainPageDataController.getMovies();
              return true;
            }
            return false;
          }
          return false;
        },
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2,
              mainAxisExtent: _deviceHeight! * 0.3),
          itemCount: _movies.length,
          itemBuilder: (BuildContext _context, int _count) {
            return FutureBuilder(
                future: getMovieInfo(_movies[_count].id),
                builder: (_context, AsyncSnapshot movie) {
                  if (movie.hasData) {
                    bool canBuy = true;
                    bool canRent = true;

                    for (var i = 0; i < allFreeMovies!.length; i++) {
                      if (movie.data.id == allFreeMovies![i].id) {
                        canBuy = false;
                        print(
                            "*************************  canBuy is false  ******************************");
                        // setState(() {
                        //   canBuy = false;
                        //   print(
                        //       "*************************  canWatch is true  ******************************");
                        // });
                      }
                    }
                    for (var i = 0; i < userBuyMovies!.length; i++) {
                      if (movie.data.id == userBuyMovies![i].id) {
                        canBuy = false;
                        // setState(() {
                        //   canBuy = false;
                        // });
                      }
                    }
                    for (var i = 0; i < allFreeMovies!.length; i++) {
                      if (movie.data.id == allFreeMovies![i].id) {
                        canRent = false;
                        // setState(() {
                        //   canRent = false;
                        //   print(
                        //       "*************************  canWatch is true  ******************************");
                        // });
                      }
                    }
                    for (var i = 0; i < userRentMovies!.length; i++) {
                      if (movie.data.id == userRentMovies![i].id) {
                        canRent = false;
                        // setState(() {
                        //   canRent = false;
                        // });
                      }
                    }
                    for (var i = 0; i < userBuyMovies!.length; i++) {
                      if (movie.data.id == userBuyMovies![i].id) {
                        canRent = false;
                        // setState(() {
                        //   canRent = false;
                        // });
                      }
                    }

                    return Container(
                      height: _deviceHeight! * 0.8,
                      padding: EdgeInsets.symmetric(
                          vertical: _deviceHeight! * 0.005, horizontal: 0),
                      child: GestureDetector(
                        onTap: () {
                          _selectedMoviePosterURL = movie.data.lgThumbnail;
                          showModalBottomSheet(
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20.0),
                                topRight: Radius.circular(20.0),
                              ),
                            ),
                            barrierColor: Colors.black.withOpacity(0.8),
                            useRootNavigator: true,
                            context: _context,
                            builder: (context) {
                              return InkWell(
                                onTap: () {
                                  Navigator.of(context).push(CustomPageRoute(
                                      child: MyMoviePage(
                                    movie: movie.data,
                                  )));
                                },
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.45,
                                  child: Stack(
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.45,
                                        child: Column(
                                          children: [
                                            SizedBox(
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.25,
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(20.0),
                                                child: Image.network(
                                                  movie.data.coverThumbnail ??
                                                      movie.data.cv_thumbnail,
                                                  width: MediaQuery.of(context)
                                                      .size
                                                      .width,
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.25,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.20,
                                            )
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.5,
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            color: Colors.white,
                                            gradient: LinearGradient(
                                                begin:
                                                    FractionalOffset.topCenter,
                                                end: FractionalOffset
                                                    .bottomCenter,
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Center(
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              child: DescriptionHeading(
                                                text: movie.data.movieTitle!,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              child: RichText(
                                                text: TextSpan(
                                                    children: <InlineSpan>[
                                                      for (var string
                                                          in movie.data.genres!)
                                                        TextSpan(
                                                            text:
                                                                string + '\t\t',
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        10)),
                                                    ]),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8.0, vertical: 0.0),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceAround,
                                              children: [
                                                canBuy
                                                    ? TextButton(
                                                        style: TextButton.styleFrom(
                                                            minimumSize:
                                                                const Size(
                                                                    90, 30),
                                                            maximumSize:
                                                                const Size(
                                                                    90, 30),
                                                            side: const BorderSide(
                                                                width: 1,
                                                                color: Colors
                                                                    .white38),
                                                            backgroundColor:
                                                                Colors.black12,
                                                            foregroundColor:
                                                                Colors.white),
                                                        onPressed: () {
                                                          showDialog(
                                                              context: context,
                                                              builder: (c) {
                                                                return BuyMovie(
                                                                  movie: movie
                                                                      .data,
                                                                );
                                                              });
                                                        },
                                                        child: const Center(
                                                          child: Text(
                                                            'Buy',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ),
                                                      )
                                                    : TextButton(
                                                        style: TextButton.styleFrom(
                                                            minimumSize:
                                                                const Size(
                                                                    90, 30),
                                                            maximumSize:
                                                                const Size(
                                                                    90, 30),
                                                            side: const BorderSide(
                                                                width: 1,
                                                                color: Colors
                                                                    .white38),
                                                            backgroundColor:
                                                                Colors.black12,
                                                            foregroundColor:
                                                                Colors.white38),
                                                        onPressed: () {
                                                          showDialog(
                                                              context: context,
                                                              builder: (c) {
                                                                return BuyMovie(
                                                                  movie: movie
                                                                      .data,
                                                                );
                                                              });
                                                        },
                                                        child: const Center(
                                                          child: Text(
                                                            'Buy',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                TextButton(
                                                  style: TextButton.styleFrom(
                                                      minimumSize:
                                                          const Size(90, 30),
                                                      maximumSize:
                                                          const Size(90, 30),
                                                      backgroundColor:
                                                          tanthaRed,
                                                      foregroundColor:
                                                          Colors.white),
                                                  onPressed: () {
                                                    Navigator.of(context)
                                                        .push(CustomPageRoute(
                                                            child: MyMoviePage(
                                                      movie: movie.data,
                                                    )));
                                                  },
                                                  child: const Center(
                                                    child: Text(
                                                      'Watch',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                canRent
                                                    ? TextButton(
                                                        style: TextButton.styleFrom(
                                                            minimumSize:
                                                                const Size(
                                                                    90, 30),
                                                            maximumSize:
                                                                const Size(
                                                                    90, 30),
                                                            side: const BorderSide(
                                                                width: 1,
                                                                color: Colors
                                                                    .white38),
                                                            backgroundColor:
                                                                Colors.black12,
                                                            foregroundColor:
                                                                Colors.white),
                                                        onPressed: () {
                                                          showDialog(
                                                              context: context,
                                                              builder: (c) {
                                                                return RentMovie(
                                                                    movie: movie
                                                                        .data);
                                                              });
                                                        },
                                                        child: const Center(
                                                          child: Text(
                                                            'Rent',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ),
                                                      )
                                                    : TextButton(
                                                        style: TextButton.styleFrom(
                                                            minimumSize:
                                                                const Size(
                                                                    90, 30),
                                                            maximumSize:
                                                                const Size(
                                                                    90, 30),
                                                            side: const BorderSide(
                                                                width: 1,
                                                                color: Colors
                                                                    .white38),
                                                            backgroundColor:
                                                                Colors.black12,
                                                            foregroundColor:
                                                                Colors.white38),
                                                        onPressed: () {
                                                          showDialog(
                                                              context: context,
                                                              builder: (c) {
                                                                return RentMovie(
                                                                    movie: movie
                                                                        .data);
                                                              });
                                                        },
                                                        child: const Center(
                                                          child: Text(
                                                            'Rent',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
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
                                              text: movie.data.cast!,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 5,
                                          ),
                                          Container(
                                            child: SectionDescription(
                                              text:
                                                  movie.data.movieDescription!,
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
                        },
                        child: MovieTile(
                          movie: movie.data,
                          height: _deviceHeight! * 0.9,
                          width: _deviceWidth,
                        ),
                      ),
                    );
                  } else {
                    return const Center(child: CircularProgressIndicator());
                  }
                });
          },
        ),
      );
    } else {
      // return Center(child: Text("No movies found"));
      return const Center(child: CircularProgressIndicator());
    }
  }
}
