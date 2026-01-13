import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/download_movie.dart';
import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/rent_movie.dart';
import '../../widgets/section_description.dart';
import 'my_movie_page.dart';

class DownloadPage extends StatefulWidget {
  const DownloadPage({Key? key}) : super(key: key);

  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  bool initialized = false;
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

  _addItem(String id) {
    setState(() {
      final item = DownloadMovie(movieId: id, userId: userId);
      downloadList.movies.add(item);
      _saveToStorage();
    });
  }

  _removeItem(String id) {
    setState(() {
      print("******************$id*****************");
      final item = DownloadMovie(movieId: id, userId: userId);
      print("******************$item*****************");
      downloadList.movies
          .removeWhere((element) => element.movieId == item.movieId);
      print("******************  delete from json*****************");
      _saveToStorage();
    });
  }

  _getFromStorage() {
    List<dynamic> response;
    response = storage.getItem("downloads");
    print(response);
    for (int i = 0; i < response.length; i++) {
      if (response[i]["movieId"] == "mydontknow") {
        print("true");
      }
    }
    // print(jsonDecode(response));
  }

  _saveToStorage() {
    storage.setItem('downloads', downloadList.toJSONEncodable());
  }

  _clearStorage() async {
    await storage.clear();

    setState(() {
      downloadList.movies = storage.getItem('downloads') ?? [];
      print(downloadList.movies);
    });
  }

  Future<int> deleteFile(String id) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$id.mp4');
      print(file);
      await file.delete();
      print("file deleted");
      return 1;
    } catch (e) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    var _deviceHeight = MediaQuery.of(context).size.height;
    var _deviceWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          'My Downloads',
          style:
              TextStyle(fontFamily: 'Poppins', fontSize: 20, color: tanthaRed),
        ),
        centerTitle: true,
      ),
      body: Container(
          padding: const EdgeInsets.all(10.0),
          constraints: const BoxConstraints.expand(),
          child: FutureBuilder(
            future: storage.ready,
            builder: (BuildContext context, AsyncSnapshot snapshot) {
              if (snapshot.data == null) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (!initialized) {
                var items = storage.getItem('downloads');
                print("*******************$items************************");
                if (items != null) {
                  downloadList.movies = List<DownloadMovie>.from(
                    (items as List).map(
                      (item) => DownloadMovie(
                        movieId: item['movieId'],
                        userId: item['userId'],
                      ),
                    ),
                  );
                  print(
                      "**************${downloadList.movies.length}**************");
                }

                initialized = true;
              }

              return Stack(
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
                  (downloadList.movies.isEmpty)
                      ? const Center(
                          child: Text(
                            'No Downloaded Movies',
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
                              itemCount: downloadList.movies.length,
                              itemBuilder: (BuildContext _context, int _count) {
                                print(downloadList.movies[_count].movieId);
                                return FutureBuilder(
                                    future: getMovieInfo(
                                        downloadList.movies[_count].movieId),
                                    builder: (_context, AsyncSnapshot movie) {
                                      if (movie.hasData) {
                                        return SizedBox(
                                          height: _deviceHeight * 0.25,
                                          width: _deviceWidth * 0.3,
                                          child: Stack(children: [
                                            Container(
                                              height: _deviceHeight * 0.25,
                                              width: _deviceWidth * 0.3,
                                              padding: EdgeInsets.symmetric(
                                                  vertical:
                                                      _deviceHeight * 0.005,
                                                  horizontal: 0),
                                              child: GestureDetector(
                                                onTap: () {
                                                  showModal(
                                                      context, movie.data);
                                                },
                                                child: MovieTile(
                                                  movie: movie.data,
                                                  height: _deviceHeight * 0.9,
                                                  width: _deviceWidth,
                                                ),
                                              ),
                                            ),
                                            const Positioned(
                                              top: 4,
                                              right: 4,
                                              child: CircleAvatar(
                                                foregroundColor: Colors.white,
                                                radius: 12,
                                              ),
                                            ),
                                            Positioned(
                                              top: -8,
                                              right: -8,
                                              child: IconButton(
                                                icon: Icon(
                                                  Icons.delete_forever,
                                                  color: tanthaRed,
                                                  size: 20,
                                                ),
                                                onPressed: () {
                                                  showDialog(
                                                      context: context,
                                                      builder: (c) {
                                                        return AlertDialog(
                                                          backgroundColor:
                                                              Colors
                                                                  .transparent,
                                                          shape: const RoundedRectangleBorder(
                                                              borderRadius: BorderRadius
                                                                  .all(Radius
                                                                      .circular(
                                                                          20.0))),
                                                          insetPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 220,
                                                                  horizontal:
                                                                      0),
                                                          content: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(10.0),
                                                            child: Container(
                                                              height: MediaQuery.of(
                                                                          context)
                                                                      .size
                                                                      .height *
                                                                  0.5,
                                                              width: MediaQuery.of(
                                                                          context)
                                                                      .size
                                                                      .width *
                                                                  0.7,
                                                              decoration:
                                                                  BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            10),
                                                                border: Border.all(
                                                                    width: 1,
                                                                    color: Colors
                                                                        .black12),
                                                                gradient: LinearGradient(
                                                                    begin: FractionalOffset
                                                                        .topLeft,
                                                                    end: FractionalOffset
                                                                        .bottomRight,
                                                                    colors: [
                                                                      tanthaRed
                                                                          .withOpacity(
                                                                              0.7),
                                                                      tanthaRed
                                                                          .withOpacity(
                                                                              0.3),
                                                                    ],
                                                                    stops: const [
                                                                      0,
                                                                      1,
                                                                    ]),
                                                              ),
                                                              child: Column(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  const Padding(
                                                                    padding:
                                                                        EdgeInsets.all(
                                                                            10.0),
                                                                    child: Text(
                                                                      "Delete movie !!",
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                      style: TextStyle(
                                                                          fontSize:
                                                                              20,
                                                                          fontWeight: FontWeight
                                                                              .w600,
                                                                          fontFamily:
                                                                              "Poppins"),
                                                                    ),
                                                                  ),
                                                                  Padding(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            8.0),
                                                                    child:
                                                                        Container(
                                                                      padding: const EdgeInsets
                                                                          .fromLTRB(
                                                                          12,
                                                                          10,
                                                                          0,
                                                                          0),
                                                                      alignment:
                                                                          Alignment
                                                                              .center,
                                                                      child:
                                                                          const Text(
                                                                        "Are you sure ?",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                16,
                                                                            fontWeight:
                                                                                FontWeight.w600),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    height: 30,
                                                                  ),
                                                                  Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceEvenly,
                                                                    children: [
                                                                      InkWell(
                                                                        onTap:
                                                                            () {
                                                                          Navigator.pop(
                                                                              context);
                                                                        },
                                                                        child:
                                                                            Container(
                                                                          height:
                                                                              30,
                                                                          width:
                                                                              100,
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            borderRadius:
                                                                                BorderRadius.circular(10),
                                                                            border:
                                                                                Border.all(width: 0.5, color: Colors.white38),
                                                                          ),
                                                                          child:
                                                                              const Center(
                                                                            child: Text("Cancel",
                                                                                style: TextStyle(
                                                                                  color: Colors.white,
                                                                                )),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      InkWell(
                                                                        onTap:
                                                                            () {
                                                                          deleteFile(downloadList
                                                                              .movies[_count]
                                                                              .movieId);
                                                                          _removeItem(downloadList
                                                                              .movies[_count]
                                                                              .movieId);

                                                                          setState(
                                                                              () {});
                                                                        },
                                                                        child:
                                                                            Container(
                                                                          height:
                                                                              30,
                                                                          width:
                                                                              100,
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            borderRadius:
                                                                                BorderRadius.circular(10),
                                                                            border:
                                                                                Border.all(width: 0.5, color: Colors.white38),
                                                                          ),
                                                                          child:
                                                                              const Center(
                                                                            child:
                                                                                Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      });
                                                },
                                              ),
                                            )
                                          ]),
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
              );
            },
          )),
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
                                      backgroundColor: Colors.black54,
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
                                          width: 0.5, color: Colors.white38),
                                      backgroundColor: Colors.black54,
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
                                          width: 0.5, color: Colors.white38),
                                      backgroundColor: Colors.black54,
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
                                          width: 0.5, color: Colors.white38),
                                      backgroundColor: Colors.black54,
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
