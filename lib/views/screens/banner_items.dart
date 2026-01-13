import 'package:flutter/material.dart';
import 'package:TanthaCinema/widgets/buy_movie.dart';
import 'package:TanthaCinema/widgets/rent_movie.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../widgets/custom_page_route.dart';
import '../../widgets/section_description.dart';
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
            return InkWell(
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(CustomPageRoute(
                    child: MyMoviePage(
                  movie: widget.movieBanner,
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
                              text: widget.movieBanner!.movieTitle!,
                            ),
                          ),
                        ),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            child: RichText(
                              text: TextSpan(children: <InlineSpan>[
                                for (var string in widget.movieBanner!.genres!)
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
                                              width: 0.5,
                                              color: Colors.white38),
                                          backgroundColor: Colors.black54,
                                          foregroundColor: Colors.white),
                                      onPressed: () {
                                        Navigator.pop(context);
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return BuyMovie(
                                                movie: widget.movieBanner,
                                              );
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
                                              width: 0.5,
                                              color: Colors.white38),
                                          backgroundColor: Colors.black54,
                                          foregroundColor: Colors.white),
                                      onPressed: () {},
                                      child: const Center(
                                        child: Text(
                                          'Buy',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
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
                                    movie: widget.movieBanner,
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
                                              width: 0.5,
                                              color: Colors.white38),
                                          backgroundColor: Colors.black12,
                                          foregroundColor: Colors.white),
                                      onPressed: () {
                                        showDialog(
                                            context: context,
                                            builder: (c) {
                                              return RentMovie(
                                                movie: widget.movieBanner,
                                              );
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
                                              width: 0.5,
                                              color: Colors.white38),
                                          backgroundColor: Colors.black12,
                                          foregroundColor: Colors.white),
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
                            text: widget.movieBanner!.cast!,
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Container(
                          child: SectionDescription(
                            text: widget.movieBanner!.movieDescription!,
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
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0),
            image: DecorationImage(
                image: NetworkImage(widget.movieBanner!.coverThumbnail!),
                fit: BoxFit.fill)),
        child: DefaultTextStyle(
          style: TextStyle(
              color: Colors.redAccent.shade400,
              fontSize: 20.0,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(10.0)),
              ),
              // Center(
              //   child: Container(
              //     width: 200.0,
              //     child: Text(
              //       movieBanner.title.toUpperCase(),
              //       textAlign: TextAlign.center,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
