import 'dart:ui';

import 'package:flutter/material.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/rent_movie.dart';
import '../../widgets/section_description.dart';
import 'my_movie_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  double? _deviceHeight;
  double? _deviceWidth;
  List<Movie>? _movies = [];
  String? backgroundImage = allMovies?[0].lgThumbnail;

  final _searchTextFieldController = TextEditingController();
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  bool search = false;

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
    _searchTextFieldController.addListener(movieSearch);
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is removed from the
    // widget tree.
    _searchTextFieldController.dispose();
    super.dispose();
  }

  getMovieInfo(movieId) async {
    Movie movie = await MovieApiService.getMovieInfo(movieId);
    return movie;
  }

  movieSearch() async {
    _movies =
        await MovieApiService().searchMovies(_searchTextFieldController.text);
    setState(() {
      search = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    const _border = InputBorder.none;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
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
                  image: NetworkImage(backgroundImage!),
                  fit: BoxFit.cover,
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
              height: _deviceHeight,
              width: _deviceWidth,
              child: SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                        height: _deviceHeight! * 0.06,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Container(
                          width: _deviceWidth,
                          height: _deviceHeight! * 0.05,
                          padding: const EdgeInsets.only(left: 15, right: 15),
                          child: TextField(
                            keyboardType: TextInputType.text,
                            textAlign: TextAlign.left,
                            controller: _searchTextFieldController,
                            // onChanged: (input) {
                            //   setState(() {
                            //     search = true;
                            //     _searchTextFieldController.text = input;
                            //     movieSearch();
                            //     input = "";
                            //   });
                            // },
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                                focusedBorder: _border,
                                border: _border,
                                hintStyle:
                                    const TextStyle(color: Colors.white54),
                                filled: false,
                                suffixIcon: search
                                    ? IconButton(
                                        icon: Icon(
                                          Icons.cancel,
                                          color: tanthaRed,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          _searchTextFieldController.clear();
                                          setState(() {
                                            search = false;
                                          });
                                        },
                                      )
                                    : const Icon(Icons.search,
                                        color: Colors.white24),
                                fillColor: Colors.white24,
                                hintText: 'Search Movies...'),
                          ),
                        )),
                    Container(
                        height: _deviceHeight! * 0.8,
                        padding: EdgeInsets.symmetric(
                            vertical: _deviceHeight! * 0.01),
                        child: search
                            ? _movies!.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No Movies Found!!',
                                      style: TextStyle(
                                        fontFamily: "Poppins",
                                        fontSize: 18,
                                        color: Colors.white54,
                                      ),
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
                                                mainAxisExtent: 210),
                                        itemCount: _movies?.length,
                                        itemBuilder: (BuildContext _context,
                                            int _count) {
                                          return FutureBuilder(
                                              future: getMovieInfo(
                                                  _movies![_count].id),
                                              builder: (_context,
                                                  AsyncSnapshot movie) {
                                                if (movie.hasData) {
                                                  return Container(
                                                    height:
                                                        _deviceHeight! * 0.4,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical:
                                                                _deviceHeight! *
                                                                    0.005,
                                                            horizontal: 0),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          backgroundImage =
                                                              movie.data
                                                                  .lgThumbnail;
                                                        });
                                                        showModal(context,
                                                            movie.data);
                                                      },
                                                      child: MovieTile(
                                                        movie: movie.data,
                                                        height: _deviceHeight! *
                                                            0.9,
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
                                    ),
                                  )
                            : allMovies!.isEmpty
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : Container(
                                    height: _deviceHeight,
                                    width: _deviceWidth,
                                    child: Column(
                                      children: [
                                        Container(
                                          height: 30,
                                          alignment: Alignment.centerLeft,
                                          margin: EdgeInsets.all(8),
                                          child: Text(
                                            "Browse",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                fontFamily: "Poppins"),
                                          ),
                                        ),
                                        Container(
                                          height: _deviceHeight! * 0.1,
                                          width: _deviceWidth,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              CategoryTile(
                                                text: 'Popular',
                                                color: Colors.blueAccent,
                                              ),
                                              CategoryTile(
                                                text: 'New',
                                                color: Colors.purpleAccent,
                                              ),
                                              CategoryTile(
                                                text: 'Free',
                                                color: Colors.cyanAccent,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          height: _deviceHeight! * 0.1,
                                          width: _deviceWidth,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              CategoryTile(
                                                text: 'Action',
                                                color: Colors.yellowAccent,
                                              ),
                                              CategoryTile(
                                                text: 'Family',
                                                color: Colors.red,
                                              ),
                                              CategoryTile(
                                                text: 'Romance',
                                                color: Colors.blue,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          height: _deviceHeight! * 0.1,
                                          width: _deviceWidth,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              CategoryTile(
                                                text: 'Comedy',
                                                color: Colors.indigo,
                                              ),
                                              CategoryTile(
                                                text: 'Horror',
                                                color: Colors.lightGreenAccent,
                                              ),
                                              CategoryTile(
                                                text: 'Drama',
                                                color: Colors.pinkAccent,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                        // SizedBox(
                        //             height: _deviceHeight,
                        //             width: _deviceWidth,
                        //             child: SingleChildScrollView(
                        //               scrollDirection: Axis.vertical,
                        //               child: GridView.builder(
                        //                 shrinkWrap: true,
                        //                 gridDelegate:
                        //                     const SliverGridDelegateWithFixedCrossAxisCount(
                        //                         crossAxisCount: 3,
                        //                         crossAxisSpacing: 0.0,
                        //                         mainAxisSpacing: 0.0,
                        //                         mainAxisExtent: 210),
                        //                 itemCount: allMovies?.length,
                        //                 itemBuilder:
                        //                     (BuildContext _context, int _count) {
                        //                   return FutureBuilder(
                        //                       future: getMovieInfo(
                        //                           allMovies![_count].id),
                        //                       builder: (_context,
                        //                           AsyncSnapshot movie) {
                        //                         if (movie.hasData) {
                        //                           return Container(
                        //                             height: _deviceHeight! * 0.4,
                        //                             padding: EdgeInsets.symmetric(
                        //                                 vertical: _deviceHeight! *
                        //                                     0.005,
                        //                                 horizontal: 0),
                        //                             child: GestureDetector(
                        //                               onTap: () {
                        //                                 setState(() {
                        //                                   backgroundImage = movie
                        //                                       .data.lgThumbnail;
                        //                                 });
                        //                                 showModal(
                        //                                     context, movie.data);
                        //                               },
                        //                               child: MovieTile(
                        //                                 movie: movie.data,
                        //                                 height:
                        //                                     _deviceHeight! * 0.9,
                        //                                 width: _deviceWidth,
                        //                               ),
                        //                             ),
                        //                           );
                        //                         } else {
                        //                           return const Center(
                        //                               child:
                        //                                   CircularProgressIndicator());
                        //                         }
                        //                       });
                        //                 },
                        //               ),
                        //             ),
                        //           ),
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

  void showModal(BuildContext context, Movie movie1) {
    setState(() {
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

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    Key? key,
    required String? text,
    required Color? color,
  })  : _text = text,
        _color = color,
        super(key: key);
  final String? _text;
  final Color? _color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.1,
      width: MediaQuery.of(context).size.width * 0.3,
      margin: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16)),
              color: Colors.black.withOpacity(0.2),
            ),
            child: Center(
              child: Text(
                _text!,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    fontFamily: "Poppins"),
              ),
            ),
          ),
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 1.0, sigmaY: 1.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16)),
                  color: _color?.withOpacity(0.25),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
