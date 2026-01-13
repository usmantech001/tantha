import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:TanthaCinema/views/landing_page/trailer_page.dart';
import 'package:TanthaCinema/widgets/buy_movie.dart';
import 'package:TanthaCinema/widgets/rent_movie.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../widgets/custom_page_route.dart';
import 'my_movie_page.dart';

class BannerItems extends StatefulWidget {
  final Movie? movieBanner;
  const BannerItems({Key? key, this.movieBanner}) : super(key: key);

  @override
  State<BannerItems> createState() => _BannerItemsState();
}

class _BannerItemsState extends State<BannerItems> {
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  @override
  initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
    checkBuy(widget.movieBanner?.id);
    checkWatch(widget.movieBanner?.id);
    checkRent(widget.movieBanner?.id);
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    bool isFav = false;
    for (var i = 0; i < userLikedMovies!.length; i++) {
      if (widget.movieBanner?.id == userLikedMovies?[i].id) {
        setState(() {
          isFav = true;
          print(
              "*************************  isFav is true  ******************************");
        });
      }
    }
    return InkWell(
      onTap: () {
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
            return StatefulBuilder(builder: (BuildContext context,
                StateSetter setModalState /*You can rename this!*/) {
              return InkWell(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(CustomPageRoute(
                      child: MyMoviePage(
                    movie: widget.movieBanner,
                  )));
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
                                  widget.movieBanner!.coverThumbnail!,
                                  width: MediaQuery.of(context).size.width,
                                  height:
                                      MediaQuery.of(context).size.height * 0.25,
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
                                          MediaQuery.of(context).size.height *
                                              0.25,
                                      width: MediaQuery.of(context).size.width *
                                          0.35,
                                      placeholder: const AssetImage(
                                        "images/logo/logo_tantha.png",
                                      ),
                                      image: NetworkImage(
                                        widget.movieBanner!.lgThumbnail!,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 4, horizontal: 0.0),
                                        child: SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.55,
                                          child: Text(
                                            widget.movieBanner!.movieTitle!,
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
                                            for (var string
                                                in widget.movieBanner!.genres!)
                                              TextSpan(
                                                  text: '$string\t\t',
                                                  style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 12,
                                                      fontFamily:
                                                          "GothamLight")),
                                          ]),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 4, horizontal: 0.0),
                                        child: Text(
                                          widget.movieBanner!.releaseDate!,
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
                                              widget.movieBanner!
                                                  .totalScreenTime!,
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
                                          "Directed by ${widget.movieBanner!.movieDirector!}",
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
                                          "Produced by ${widget.movieBanner!.movieProducer!}",
                                          style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                              overflow: TextOverflow.fade,
                                              fontFamily: "GothamLight"),
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          !canBuy
                                              ? Container()
                                              : ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    minimumSize:
                                                        const Size(40, 25),
                                                    shape:
                                                        const StadiumBorder(),
                                                    side: const BorderSide(
                                                        width: 1,
                                                        color: Colors.white38),
                                                    backgroundColor:
                                                        Colors.black12,
                                                  ),
                                                  child: const Text(
                                                    'Buy',
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontFamily:
                                                            'GothamMedium'),
                                                  ),
                                                  onPressed: () {
                                                    showDialog(
                                                        context: context,
                                                        builder: (c) {
                                                          return BuyMovie(
                                                            movie: widget
                                                                .movieBanner,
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
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    minimumSize:
                                                        const Size(50, 25),
                                                    shape:
                                                        const StadiumBorder(),
                                                    side: const BorderSide(
                                                        width: 1,
                                                        color: Colors.white38),
                                                    backgroundColor:
                                                        Colors.black12,
                                                  ),
                                                  child: const Text(
                                                    'Rent',
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontFamily:
                                                            'GothamMedium'),
                                                  ),
                                                  onPressed: () {
                                                    showDialog(
                                                        context: context,
                                                        builder: (c) {
                                                          return RentMovie(
                                                            movie: widget
                                                                .movieBanner,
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
                                      //maximumSize: Size(width * 0.23, 25),
                                      shape: const StadiumBorder(),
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
                                          'Play',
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
                                                    movie: widget.movieBanner,
                                                  )));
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
                                    backgroundColor: Colors.black54,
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
                                          fontFamily: 'GothamMedium',
                                        ),
                                      ),
                                    ],
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (c) => TrailerPage(
                                                  movie: widget.movieBanner,
                                                )));
                                  },
                                ),
                                SizedBox(
                                  width: width * 0.33,
                                ),
                                IconButton(
                                  onPressed: () async {
                                    setModalState(() {
                                      isFav = !isFav;
                                    });
                                    if (isFav) {
                                      Fluttertoast.showToast(
                                        msg:
                                            "Add ${widget.movieBanner!.movieTitle} to favorites",
                                        backgroundColor: tanthaRed,
                                      );
                                    } else {
                                      Fluttertoast.showToast(
                                        msg:
                                            "Removed ${widget.movieBanner!.movieTitle} from favorites",
                                        backgroundColor: tanthaRed,
                                      );
                                    }
                                    await MovieApiService.movieLikedUnliked(
                                        widget.movieBanner!.id!);
                                    userLikedMovies = await UserApiService
                                            .userLikedMovies() ??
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
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.0),
        child: Image.network(
          widget.movieBanner!.coverThumbnail!,
          // width: MediaQuery.of(context).size.width,
          // height: MediaQuery.of(context).size.height * 0.25,
          fit: BoxFit.cover,
        ),
      ),
      // Container(
      //   height: MediaQuery.of(context).size.height * 0.22,
      //   decoration: BoxDecoration(
      //       borderRadius: BorderRadius.circular(20.0),
      //       image: DecorationImage(
      //           image: NetworkImage(widget.movieBanner!.coverThumbnail!),
      //           fit: BoxFit.cover)),
      //   // child: DefaultTextStyle(
      //   //   style: TextStyle(
      //   //     color: Colors.redAccent.shade400,
      //   //     fontSize: 20.0,
      //   //     fontFamily: 'GothamMedium',
      //   //   ),
      //   //   child: Stack(
      //   //     children: [
      //   //       Container(
      //   //         decoration: BoxDecoration(
      //   //             color: Colors.black26,
      //   //             borderRadius: BorderRadius.circular(20.0)),
      //   //       ),
      //   //       // Center(
      //   //       //   child: Container(
      //   //       //     width: 200.0,
      //   //       //     child: Text(
      //   //       //       movieBanner.title.toUpperCase(),
      //   //       //       textAlign: TextAlign.center,
      //   //       //     ),
      //   //       //   ),
      //   //       // ),
      //   //     ],
      //   //   ),
      //   // ),
      // ),
    );
  }
}
