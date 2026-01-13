// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'package:TanthaCinema/models/movie_suggestions.dart';
import 'package:TanthaCinema/views/landing_page/main_player_page.dart';
import 'package:TanthaCinema/views/landing_page/trailer_page.dart';
import 'package:TanthaCinema/views/screens/series_player.dart';
import 'package:TanthaCinema/widgets/section_description.dart';

import '../../main.dart';
import '../../models/download_movie.dart';
import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/rent_movie.dart';
import '../drawer/download_page.dart';

class SuggestionPage extends StatefulWidget {
  final Movie? movie;
  final Suggestion series_list;
  const SuggestionPage({
    Key? key,
    this.movie,
    required this.series_list,
  }) : super(key: key);

  @override
  State<SuggestionPage> createState() => _SuggestionPageState();
}

class _SuggestionPageState extends State<SuggestionPage> {
  late Duration myProgress;
  // BetterPlayerController? _betterPlayerController;
  String imgUrl =
      "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4";
  bool onLoaded = false;
  bool downloading = false;
  var progressString = "";
  var cancelToken = CancelToken();
  bool isFav = false;
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  bool canDownload = false;
  bool initialized = false;
  String dropdownValue = 'Buy';
  String? mediaLink =
      '/data/user/0/com.sirobcorp.tantha/app_flutter/rent/testVideo.mp4';
  bool isMovieDownloaded = false;
  final MovieApiService _movieService = GetIt.instance.get<MovieApiService>();
  Future getFreeMovies() async {
    List<Movie>? movies = [];
    movies = await _movieService.getPopularMovies();
    return movies;
  }

  getMovieInfo(movieId) async {
    Movie movie = await MovieApiService.getMovieInfo(movieId);
    return movie;
  }

  loadItem() {
    if (!initialized) {
      print("************** initialising **************");
      var items = storage.getItem('downloads');
      print("************** $items **************");
      if (items != null) {
        setState(() {
          downloadList.movies = List<DownloadMovie>.from(
            (items as List).map(
              (item) => DownloadMovie(
                movieId: item['movieId'],
                userId: item['userId'],
              ),
            ),
          );
          print("**************${downloadList.movies.length}**************");
        });
      }

      initialized = true;
    }
  }

  _checkItem(String id) {
    final item = DownloadMovie(movieId: id, userId: userId);
    print("******************$id *************************");
    var result = downloadList.movies.where((element) => element.movieId == id);
    print(result);
    if (result.isNotEmpty) {
      print("****************** File in json *************************");
      return true;
    } else {
      print("****************** File not in json *************************");
      return false;
    }
  }

  _addItem(String id) {
    setState(() {
      final item = DownloadMovie(movieId: id, userId: userId);
      print("******************$id *************************");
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

  _saveToStorage() {
    storage.setItem('downloads', downloadList.toJSONEncodable());
  }

  @override
  initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    storage.ready.then((value) {
      loadItem();
      checkFile();
    });

    checkWatch(widget.movie?.id);
    checkBuy(widget.movie?.id);
    checkRent(widget.movie?.id);
    checkDownload(widget.movie?.id);
    checkLikedMovies(widget.movie?.id);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    final path = directory.path;
    print('path $path');
    return File('$path/${widget.movie?.id}$userId.mp4');
  }

  checkFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = directory.path;
      print('path $path');
      final file = File('$path/${widget.movie?.id}.mp4');
      if (await file.exists() && await _checkItem(widget.movie!.id!)) {
        print("******************file found*********************");
        setState(() {
          isMovieDownloaded = true;
          print(
              "******************isMovieDownloaded: $isMovieDownloaded*********************");
        });
      } else {
        print("******************file not found*********************");
      }
    } catch (e) {
      print("file not found");
    }
  }

  Future<int> deleteFile() async {
    try {
      final file = await _localFile;
      print(file);
      await file.delete();
      print("file deleted");
      setState(() {
        progressString = "";
      });
      return 1;
    } catch (e) {
      return 0;
    }
  }

  Future<void> downloadFile() async {
    try {
      var dir = await getApplicationDocumentsDirectory();
      print("path ${dir.path}");
      await dio.download(widget.movie!.mediaDownloadLink!,
          "${dir.path}/${widget.movie?.id}.mp4",
          data: DateTime.now(),
          deleteOnError: true,
          cancelToken: cancelToken,
          queryParameters: {
            "downloadDate": DateTime.now(),
          }, onReceiveProgress: (rec, total) {
        print("Rec: $rec , Total: $total");
        setState(() {
          downloading = true;
          progressString = "${((rec / total) * 100).toStringAsFixed(0)}%";
        });
      });
      _addItem(widget.movie!.id!);
    } catch (e) {
      print(e);
    }
    if (progressString == "100%") {
      setState(() {
        downloading = false;
        progressString = "Completed";
        isMovieDownloaded = true;
        print("Download completed");
      });
    } else {
      setState(() {
        downloading = false;
        progressString = "Not Completed";
        isMovieDownloaded = false;
        print("Download not completed");
      });
    }
  }

  getFile() async {
    var dir = await getApplicationDocumentsDirectory();
    var response = await dio.get("${dir.path}/${widget.movie?.id}.mp4");
    print(response.data);
  }

  checkLikedMovies(movieId) {
    for (var i = 0; i < userLikedMovies!.length; i++) {
      if (movieId == userLikedMovies![i].id) {
        setState(() {
          isFav = true;
          print(
              "*************************  isFav is true  ******************************");
        });
      }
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
    print("User movie count : $userMovieCount");
    print("Account type : $accountType");
    if (accountType == "free" && userMovieCount < 4) {
      print("checking to watchable or not : $canWatch");
      for (var i = 0; i < allFreeMovies!.length; i++) {
        print("iterating for loop");
        if (movieId == allFreeMovies![i].id) {
          print("movie match");
          setState(() {
            canWatch = true;
            print(
                "*************************  canWatch is true  ******************************");
          });
        }
      }
    }
    if (accountType == "premium" && userMovieCount < 4) {
      print("checking to watchable or not : $canWatch");
      for (var i = 0; i < allFreeMovies!.length; i++) {
        print("iterating for loop");
        if (movieId == allFreeMovies![i].id) {
          print("movie match");
          setState(() {
            canWatch = true;
            print(
                "*************************  canWatch is true  ******************************");
          });
        }
      }
    }
    print("cehecking to watchable or not : $canWatch");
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

  checkDownload(movieId) {
    for (var i = 0; i < userBuyMovies!.length; i++) {
      if (movieId == userBuyMovies![i].id) {
        setState(() {
          canDownload = true;
        });
      }
    }
  }

  Widget movieCard(Movie movie, List<Movie> series_list) {
    return InkWell(
      onTap: () {
        List<Movie> playlist = [];
        playlist.add(movie);
        for (var series in series_list) {
          if (series.id != movie.id) {
            playlist.add(series);
          }
        }
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (c) => VideoPlaylistPlayer(
                      series: playlist,
                    )));
      },
      child: Column(
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  width: 120,
                  height: 150,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      shape: BoxShape.rectangle,
                      image: DecorationImage(
                          image: NetworkImage("${movie.thumbnail}"),
                          fit: BoxFit.fill)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${movie.movieTitle}",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          overflow: TextOverflow.fade,
                          fontFamily: "GothamBold"),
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
                            " ${movie.totalScreenTime}",
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                overflow: TextOverflow.fade,
                                fontFamily: "GothamLight"),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2,
                      // padding: const EdgeInsets.symmetric(
                      //     vertical: 4, horizontal: 0.0),
                      child: Text(
                        "Directed by ${movie.movieDirector!}",
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            overflow: TextOverflow.fade,
                            fontFamily: "GothamLight"),
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2,
                      // padding: const EdgeInsets.symmetric(
                      //     vertical: 4, horizontal: 0.0),
                      child: Text(
                        "Produced by ${movie.movieProducer!}",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: "GothamLight"),
                      ),
                    ),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Movie> series_movies = [];

    for (int i = 0; i < widget.series_list.mediaList.length; i++) {
      series_movies.add(
        Movie(
            id: widget.series_list.mediaList[i].id,
            movieTitle: widget.series_list.mediaList[i].movieTitle,
            genres: widget.series_list.mediaList[i].genres,
            cast: widget.series_list.mediaList[i].cast,
            castLinks: [],
            streamType: widget.series_list.mediaList[i].streamType,
            movieProducer: widget.series_list.mediaList[i].movieProducer,
            movieDirector: widget.series_list.mediaList[i].movieDirector,
            mediaLink: widget.series_list.mediaList[i].mediaLink,
            mediaTrailerLink: widget.series_list.mediaList[i].mediaTrailerLink,
            mediaDownloadLink:
                widget.series_list.mediaList[i].mediaDownloadLink,
            totalScreenTime: widget.series_list.mediaList[i].totalScreenTime,
            releaseDate: widget.series_list.mediaList[i].releaseDate,
            movieDescription: widget.series_list.mediaList[i].movieDescription,
            coverThumbnail: widget.series_list.mediaList[i].movieCoverThumbnail,
            thumbnail: widget.series_list.mediaList[i].movieThumbnail,
            freeStreamStatus: widget.series_list.mediaList[i].freeStreamStatus,
            streamStatus: widget.series_list.mediaList[i].freeStreamStatus,
            sell_status: widget.series_list.mediaList[i].sellStatus,
            sell_price: widget.series_list.mediaList[i].sellPrice,
            rent_duration: widget.series_list.mediaList[i].rentDuration),
      );
    }

    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    print("Account type free can watch $canWatch");
    print("******************$height and $width******************************");
    return SafeArea(
      child: Scaffold(
        body: CustomScrollView(
          slivers: <Widget>[
            SliverAppBar(
              backgroundColor: Colors.black,
              pinned: true,
              snap: true,
              floating: true,
              expandedHeight: height * 0.4,
              leading: IconButton(
                onPressed: () {
                  if (downloading) {
                    showDialog<String>(
                      context: context,
                      builder: (BuildContext context) => AlertDialog(
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 0, horizontal: 0),
                        insetPadding: EdgeInsets.symmetric(
                            vertical: MediaQuery.of(context).size.height * 0.35,
                            horizontal: 70),
                        backgroundColor: Colors.grey[900],
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.redAccent[400],
                              size: 30,
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            const Text(
                              'Download will be cancel if you leave the page!!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(
                              height: 40,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    'CANCEL',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 30,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    cancelToken.cancel();
                                    cancelToken = CancelToken();
                                    _removeItem(widget.movie!.id!);
                                    setState(() {
                                      downloading = false;
                                    });
                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    'Confirm',
                                    style: TextStyle(
                                      color: tanthaRed,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.arrow_back_outlined),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  children: [
                    SizedBox(
                      height: 290,
                      width: MediaQuery.of(context).size.width,
                      child: FadeInImage(
                          placeholder: const AssetImage(
                            "images/logo/logo_tantha.png",
                          ),
                          image: NetworkImage(
                            widget.movie!.coverThumbnail!,
                          ),
                          fit: BoxFit.fill,
                          imageErrorBuilder: (ctx, exception, stackTrace) {
                            return Container(
                              decoration: const BoxDecoration(
                                  image: DecorationImage(
                                image: AssetImage(
                                  "images/coverImage.jpg",
                                ),
                                fit: BoxFit.fill,
                              )),
                            );
                          }),
                    ),
                    BackdropFilter(
                      filter: ImageFilter.blur(
                          sigmaX: 0, sigmaY: 0, tileMode: TileMode.clamp),
                      child: Container(
                        height: 300,
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                            // color: Colors.black.withOpacity(0.4),
                            gradient: LinearGradient(
                                begin: FractionalOffset.topCenter,
                                end: FractionalOffset.bottomCenter,
                                colors: [
                              Colors.black.withOpacity(0.1),
                              Colors.black,
                            ],
                                stops: const [
                              0.25,
                              0.9,
                            ])),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 0,
                      child: Container(
                        height: 250,
                        color: Colors.transparent,
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: FadeInImage(
                                  height:
                                      MediaQuery.of(context).size.height * 0.22,
                                  width:
                                      MediaQuery.of(context).size.width * 0.33,
                                  placeholder: const AssetImage(
                                    "images/logo/logo_tantha.png",
                                  ),
                                  image: NetworkImage(
                                    widget.movie!.lgThumbnail!,
                                  ),
                                  fit: BoxFit.fill,
                                  imageErrorBuilder:
                                      (ctx, exception, stackTrace) {
                                    return Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(60),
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
                                        widget.series_list.suggestionTitle,
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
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
                                            in widget.movie!.genres!)
                                          TextSpan(
                                              text: '$string\t\t',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontFamily: "GothamLight")),
                                      ]),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4, horizontal: 0.0),
                                    child: Text(
                                      widget.movie!.releaseDate!,
                                      style: TextStyle(
                                          color: Colors.white,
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
                                          widget.movie!.totalScreenTime!,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              overflow: TextOverflow.fade,
                                              fontFamily: "GothamLight"),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      !canBuy
                                          ? Container()
                                          : ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                minimumSize: const Size(40, 25),
                                                shape: const StadiumBorder(),
                                                side: const BorderSide(
                                                    width: 1,
                                                    color: Colors.white38),
                                                backgroundColor: Colors.black12,
                                              ),
                                              child: const Text(
                                                'Buy Series',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    fontFamily: 'GothamMedium'),
                                              ),
                                              onPressed: () {
                                                showDialog(
                                                    context: context,
                                                    builder: (c) {
                                                      return BuyMovie(
                                                        movie: widget.movie,
                                                      );
                                                    });
                                              },
                                            ),
                                      SizedBox(
                                        width: 16,
                                      ),
                                      // !canRent
                                      //     ? Container()
                                      //     : ElevatedButton(
                                      //         style: ElevatedButton.styleFrom(
                                      //           minimumSize: const Size(50, 25),
                                      //           shape: const StadiumBorder(),
                                      //           side: const BorderSide(
                                      //               width: 1,
                                      //               color: Colors.white38),
                                      //           backgroundColor: Colors.black12,
                                      //         ),
                                      //         child: const Text(
                                      //           'Rent',
                                      //           style: TextStyle(
                                      //               fontSize: 12,
                                      //               fontFamily: 'GothamMedium'),
                                      //         ),
                                      //         onPressed: () {
                                      //           showDialog(
                                      //               context: context,
                                      //               builder: (c) {
                                      //                 return RentMovie(
                                      //                   movie: widget.movie,
                                      //                 );
                                      //               });
                                      //         },
                                      //       ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // BetterPlayer(controller: _betterPlayerController!),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    canWatch
                        ? Padding(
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
                                children: [
                                  Icon(
                                    Icons.play_circle_fill,
                                    size: 16,
                                  ),
                                  SizedBox(
                                    width: 2,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      Hive.box("continue watching")
                                              .containsKey(widget.movie?.id)
                                          ? 'Resume'
                                          : 'Play All',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'GothamMedium',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              onPressed: () {
                                // _betterPlayerController?.pause();
                                if (downloading) {
                                  showDialog<String>(
                                    context: context,
                                    builder: (BuildContext context) =>
                                        AlertDialog(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 0, horizontal: 0),
                                      insetPadding: EdgeInsets.symmetric(
                                          vertical: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.35,
                                          horizontal: 70),
                                      backgroundColor: Colors.grey[900],
                                      content: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            color: Colors.redAccent[400],
                                            size: 30,
                                          ),
                                          const SizedBox(
                                            height: 20,
                                          ),
                                          const Text(
                                            'Download will be cancel if you leave the page!!',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 40,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.pop(context);
                                                },
                                                child: const Text(
                                                  'CANCEL',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 30,
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    cancelToken.cancel();
                                                    downloading = false;
                                                    isMovieDownloaded = false;
                                                  });
                                                  resetDownload();
                                                },
                                                child: Text(
                                                  'Confirm',
                                                  style: TextStyle(
                                                    color: tanthaRed,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                } else {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (c) => VideoPlaylistPlayer(
                                                series: series_movies,
                                              )
                                          // MainPlayer(
                                          //       movie: widget.movie,
                                          //       isMovieDownloaded:
                                          //           isMovieDownloaded,
                                          //     )
                                          ));
                                }
                              },
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 0, horizontal: 8.0),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(width * 0.2, 25),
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
                                      'Play',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'GothamMedium',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              onPressed: () {
                                // if (onLoaded) {
                                //   _showInterstitialAd();
                                // }
                                // Navigator.push(
                                //     context,
                                //     MaterialPageRoute(
                                //         builder: (c) => MainPlayer(
                                //               movie: widget.movie,
                                //             )));
                              },
                            ),
                          ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(40, 25),
                        //maximumSize: Size(width * 0.28, 25),
                        shape: const StadiumBorder(),
                        side: const BorderSide(width: 1, color: Colors.white38),
                        backgroundColor: Colors.black12,
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.play_circle_fill,
                            size: 16,
                          ),
                          SizedBox(
                            width: 2,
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
                        // _betterPlayerController?.pause();
                        if (downloading) {
                          showDialog<String>(
                            context: context,
                            builder: (BuildContext context) => AlertDialog(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 0, horizontal: 0),
                              insetPadding: EdgeInsets.symmetric(
                                  vertical:
                                      MediaQuery.of(context).size.height * 0.35,
                                  horizontal: 70),
                              backgroundColor: Colors.grey[900],
                              content: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.redAccent[400],
                                    size: 30,
                                  ),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  const Text(
                                    'Download will be cancel if you leave the page!!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 40,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pop(context);
                                        },
                                        child: const Text(
                                          'CANCEL',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 30,
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            cancelToken.cancel();
                                            downloading = false;
                                            isMovieDownloaded = false;
                                          });
                                          resetDownload();
                                        },
                                        child: Text(
                                          'Confirm',
                                          style: TextStyle(
                                            color: tanthaRed,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (c) => TrailerPage(
                                        movie: widget.movie,
                                      )));
                        }
                      },
                    ),
                    SizedBox(
                      width: width * 0.09,
                    ),
                    IconButton(
                      onPressed: () async {
                        setState(() {
                          isFav = !isFav;
                        });
                        if (isFav) {
                          Fluttertoast.showToast(
                            msg: "Add ${widget.movie?.movieTitle} to favorites",
                            backgroundColor: tanthaRed,
                          );
                        } else {
                          Fluttertoast.showToast(
                            msg:
                                "Removed ${widget.movie?.movieTitle} from favorites",
                            backgroundColor: tanthaRed,
                          );
                        }
                        await MovieApiService.movieLikedUnliked(
                            widget.movie!.id!);
                        userLikedMovies =
                            await UserApiService.userLikedMovies() ?? [];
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
                //SectionHeading(text: 'Synopsis'),
                // Padding(
                //   padding: const EdgeInsets.all(10.0),
                //   child: Text(
                //     widget.movie!.movieDescription ?? "",
                //     //textAlign: TextAlign.justify,
                //     style: const TextStyle(
                //         height: 1.2,
                //         fontSize: 13,
                //         color: Colors.white70,
                //         fontFamily: "GothamLight"),
                //   ),
                // ),
                const SizedBox(height: 15),
                const SectionHeading(text: 'Cast'),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    widget.movie!.cast!,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                        height: 1.2,
                        fontSize: 13,
                        color: Colors.white70,
                        fontFamily: "GothamLight"),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),

                Column(
                  children: series_movies
                      .map((movie) => movieCard(movie, series_movies))
                      .toList(),
                )
              ]),
            )
          ],
        ),
      ),
    );
  }

  // void showModal(BuildContext context, Movie movie1) {
  //   double width = MediaQuery.of(context).size.width;
  //   bool isFav = false;
  //   for (var i = 0; i < Hive.box("Movies").get("userLikedMovies").length; i++) {
  //     if (movie1.id == Hive.box("Movies").get("userLikedMovies")[i].id) {
  //       setState(() {
  //         isFav = true;
  //         print(
  //             "*************************  isFav is true  ******************************");
  //       });
  //     }
  //   }
  //   checkBuy(movie1.id);
  //   checkWatch(movie1.id);
  //   checkRent(movie1.id);
  //   Future<void> future = showModalBottomSheet(
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.only(
  //         topLeft: Radius.circular(20.0),
  //         topRight: Radius.circular(20.0),
  //       ),
  //     ),
  //     barrierColor: Colors.black.withOpacity(0.8),
  //     useRootNavigator: true,
  //     context: context,
  //     builder: (context) {
  //       return StatefulBuilder(builder: (BuildContext context,
  //           StateSetter setModalState /*You can rename this!*/) {
  //         return SizedBox(
  //           height: MediaQuery.of(context).size.height * 0.5,
  //           child: Stack(
  //             children: [
  //               SizedBox(
  //                 height: MediaQuery.of(context).size.height * 0.5,
  //                 child: Column(
  //                   children: [
  //                     SizedBox(
  //                       height: MediaQuery.of(context).size.height * 0.25,
  //                       child: ClipRRect(
  //                         borderRadius: BorderRadius.circular(20.0),
  //                         child: Image.network(
  //                           movie1.coverThumbnail!,
  //                           width: MediaQuery.of(context).size.width,
  //                           height: MediaQuery.of(context).size.height * 0.25,
  //                           fit: BoxFit.fill,
  //                         ),
  //                       ),
  //                     ),
  //                     Container(
  //                       height: MediaQuery.of(context).size.height * 0.20,
  //                     )
  //                   ],
  //                 ),
  //               ),
  //               Container(
  //                 height: MediaQuery.of(context).size.height * 0.5,
  //                 decoration: BoxDecoration(
  //                     borderRadius: const BorderRadius.only(
  //                         topLeft: Radius.circular(20),
  //                         topRight: Radius.circular(20)),
  //                     color: Colors.white,
  //                     gradient: LinearGradient(
  //                         begin: FractionalOffset.topCenter,
  //                         end: FractionalOffset.bottomCenter,
  //                         colors: [
  //                           Colors.black.withOpacity(0.2),
  //                           Colors.black,
  //                         ],
  //                         stops: const [
  //                           0.2,
  //                           0.5,
  //                         ])),
  //               ),
  //               Positioned(
  //                 left: 10,
  //                 bottom: 10,
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Row(
  //                       children: [
  //                         ClipRRect(
  //                           borderRadius: BorderRadius.circular(10),
  //                           child: FadeInImage(
  //                               height:
  //                                   MediaQuery.of(context).size.height * 0.25,
  //                               width: MediaQuery.of(context).size.width * 0.35,
  //                               placeholder: const AssetImage(
  //                                 "images/logo/logo_tantha.png",
  //                               ),
  //                               image: NetworkImage(
  //                                 movie1.lgThumbnail!,
  //                               ),
  //                               fit: BoxFit.fill,
  //                               imageErrorBuilder:
  //                                   (ctx, exception, stackTrace) {
  //                                 return Container(
  //                                   decoration: BoxDecoration(
  //                                       borderRadius: BorderRadius.circular(10),
  //                                       image: const DecorationImage(
  //                                         image: AssetImage(
  //                                           "images/logo/logo_tantha.png",
  //                                         ),
  //                                         fit: BoxFit.fill,
  //                                       )),
  //                                 );
  //                               }),
  //                         ),
  //                         Container(
  //                           color: Colors.transparent,
  //                           padding: EdgeInsets.all(15),
  //                           child: Column(
  //                             mainAxisAlignment: MainAxisAlignment.center,
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               Padding(
  //                                 padding: const EdgeInsets.symmetric(
  //                                     vertical: 4, horizontal: 0.0),
  //                                 child: SizedBox(
  //                                   width: MediaQuery.of(context).size.width *
  //                                       0.55,
  //                                   child: Text(
  //                                     movie1.movieTitle!,
  //                                     style: TextStyle(
  //                                         fontSize: 20,
  //                                         overflow: TextOverflow.fade,
  //                                         fontWeight: FontWeight.w600),
  //                                   ),
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.symmetric(
  //                                     vertical: 4, horizontal: 0.0),
  //                                 child: RichText(
  //                                   text: TextSpan(children: <InlineSpan>[
  //                                     for (var string in movie1.genres!)
  //                                       TextSpan(
  //                                           text: '$string\t\t',
  //                                           style: const TextStyle(
  //                                               color: Colors.white70,
  //                                               fontSize: 12,
  //                                               fontWeight: FontWeight.bold)),
  //                                   ]),
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.symmetric(
  //                                     vertical: 4, horizontal: 0.0),
  //                                 child: Text(
  //                                   movie1.releaseDate!,
  //                                   style: TextStyle(
  //                                       color: Colors.white70,
  //                                       fontSize: 12,
  //                                       overflow: TextOverflow.fade,
  //                                       fontWeight: FontWeight.w600),
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.symmetric(
  //                                     vertical: 4, horizontal: 0.0),
  //                                 child: Row(
  //                                   children: [
  //                                     Icon(
  //                                       Icons.timer,
  //                                       size: 15,
  //                                     ),
  //                                     SizedBox(
  //                                       width: 5,
  //                                     ),
  //                                     Text(
  //                                       movie1.totalScreenTime!,
  //                                       style: TextStyle(
  //                                           color: Colors.white70,
  //                                           fontSize: 12,
  //                                           overflow: TextOverflow.fade,
  //                                           fontWeight: FontWeight.w600),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.symmetric(
  //                                     vertical: 4, horizontal: 0.0),
  //                                 child: Text(
  //                                   "Directed by ${movie1.movieDirector!}",
  //                                   style: TextStyle(
  //                                       color: Colors.white70,
  //                                       fontSize: 12,
  //                                       overflow: TextOverflow.fade,
  //                                       fontWeight: FontWeight.w600),
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.symmetric(
  //                                     vertical: 4, horizontal: 0.0),
  //                                 child: Text(
  //                                   "Produced by ${movie1.movieProducer!}",
  //                                   style: TextStyle(
  //                                       color: Colors.white70,
  //                                       fontSize: 12,
  //                                       overflow: TextOverflow.fade,
  //                                       fontWeight: FontWeight.w600),
  //                                 ),
  //                               ),
  //                               Row(
  //                                 children: [
  //                                   !canBuy
  //                                       ? Container()
  //                                       : ElevatedButton(
  //                                           style: ElevatedButton.styleFrom(
  //                                             minimumSize: const Size(40, 25),
  //                                             shape: const StadiumBorder(),
  //                                             side: const BorderSide(
  //                                                 width: 1,
  //                                                 color: Colors.white38),
  //                                             backgroundColor: Colors.black12,
  //                                           ),
  //                                           child: const Text(
  //                                             'Buy',
  //                                             style: TextStyle(
  //                                                 fontSize: 12,
  //                                                 fontFamily: 'GothamMedium'),
  //                                           ),
  //                                           onPressed: () {
  //                                             showDialog(
  //                                                 context: context,
  //                                                 builder: (c) {
  //                                                   return BuyMovie(
  //                                                     movie: movie1,
  //                                                   );
  //                                                 });
  //                                           },
  //                                         ),
  //                                   SizedBox(
  //                                     width: 16,
  //                                   ),
  //                                   // !canRent
  //                                   //     ? Container()
  //                                   //     : ElevatedButton(
  //                                   //         style: ElevatedButton.styleFrom(
  //                                   //           minimumSize: const Size(50, 25),
  //                                   //           shape: const StadiumBorder(),
  //                                   //           side: const BorderSide(
  //                                   //               width: 1,
  //                                   //               color: Colors.white38),
  //                                   //           backgroundColor: Colors.black12,
  //                                   //         ),
  //                                   //         child: const Text(
  //                                   //           'Rent',
  //                                   //           style: TextStyle(
  //                                   //               fontSize: 12,
  //                                   //               fontFamily: 'GothamMedium'),
  //                                   //         ),
  //                                   //         onPressed: () {
  //                                   //           showDialog(
  //                                   //               context: context,
  //                                   //               builder: (c) {
  //                                   //                 return RentMovie(
  //                                   //                   movie: movie1,
  //                                   //                 );
  //                                   //               });
  //                                   //         },
  //                                   //       ),
  //                                 ],
  //                               )
  //                             ],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         Padding(
  //                           padding: const EdgeInsets.symmetric(
  //                               vertical: 0, horizontal: 8.0),
  //                           child: ElevatedButton(
  //                             style: ElevatedButton.styleFrom(
  //                               backgroundColor: tanthaRed,
  //                               minimumSize: Size(width * 0.23, 25),
  //                               //maximumSize: Size(width * 0.26, 25),
  //                               shape: const StadiumBorder(),
  //                             ),
  //                             child: Row(
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 Icon(
  //                                   Icons.play_circle_fill,
  //                                   size: 16,
  //                                 ),
  //                                 SizedBox(
  //                                   width: 5,
  //                                 ),
  //                                 Text(
  //                                   Hive.box("continue watching")
  //                                           .containsKey(widget.movie?.id)
  //                                       ? 'Resume'
  //                                       : 'Play',
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     fontFamily: 'GothamMedium',
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                             onPressed: () {
  //                               Navigator.push(
  //                                   context,
  //                                   MaterialPageRoute(
  //                                       builder: (c) => SuggestionPage(
  //                                             movie: movie1, series_list: null,
  //                                           )));
  //                             },
  //                           ),
  //                         ),
  //                         ElevatedButton(
  //                           style: ElevatedButton.styleFrom(
  //                             minimumSize: const Size(40, 25),
  //                             //maximumSize: Size(width * 0.25, 25),
  //                             shape: const StadiumBorder(),
  //                             side: const BorderSide(
  //                                 width: 1, color: Colors.white38),
  //                             backgroundColor: tanthaRed,
  //                           ),
  //                           child: Row(
  //                             children: [
  //                               Icon(
  //                                 Icons.play_circle_fill,
  //                                 size: 16,
  //                               ),
  //                               SizedBox(
  //                                 width: 5,
  //                               ),
  //                               const Text(
  //                                 'Trailer',
  //                                 style: TextStyle(
  //                                   fontSize: 12,
  //                                   fontFamily: 'GothamMedium',
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           onPressed: () {
  //                             Navigator.push(
  //                                 context,
  //                                 MaterialPageRoute(
  //                                     builder: (c) => TrailerPage(
  //                                           movie: movie1,
  //                                         )));
  //                           },
  //                         ),
  //                         SizedBox(
  //                           width: width * 0.33,
  //                         ),
  //                         IconButton(
  //                           onPressed: () async {
  //                             setModalState(() {
  //                               isFav = !isFav;
  //                             });
  //                             if (isFav) {
  //                               Fluttertoast.showToast(
  //                                 msg: "Add ${movie1.movieTitle} to favorites",
  //                                 backgroundColor: tanthaRed,
  //                               );
  //                             } else {
  //                               Fluttertoast.showToast(
  //                                 msg:
  //                                     "Removed ${movie1.movieTitle} from favorites",
  //                                 backgroundColor: tanthaRed,
  //                               );
  //                             }
  //                             await MovieApiService.movieLikedUnliked(
  //                                 movie1.id!);
  //                             userLikedMovies =
  //                                 await UserApiService.userLikedMovies() ?? [];
  //                             setState(() {
  //                               userLikedMovies;
  //                             });
  //                           },
  //                           icon: isFav
  //                               ? Icon(
  //                                   Icons.favorite,
  //                                   color: tanthaRed,
  //                                   size: 25,
  //                                 )
  //                               : const Icon(
  //                                   Icons.favorite_border_outlined,
  //                                   color: Colors.white38,
  //                                   size: 25,
  //                                 ),
  //                         )
  //                       ],
  //                     ),
  //                     SizedBox(
  //                       height: 20,
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         );
  //       });
  //     },
  //   );
  //   future.then((value) {
  //     // Navigator.of(context).pop();
  //     Navigator.pushReplacement(context,
  //         MaterialPageRoute(builder: (BuildContext context) => super.widget));
  //   });
  // }

  resetDownload() async {
    Timer(const Duration(seconds: 2), () {
      cancelToken = CancelToken();
      _removeItem(widget.movie!.id!);
      Navigator.pop(context);
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (c) => MainPlayer(
                    movie: widget.movie,
                    isMovieDownloaded: false,
                  )));
    });
  }
}
