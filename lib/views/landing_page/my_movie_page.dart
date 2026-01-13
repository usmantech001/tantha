import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/movie_model.dart';
import '../../models/download_movie.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';

import '../../widgets/buy_movie.dart';
import '../../widgets/rent_movie.dart';
import '../landing_page/main_player_page.dart';
import '../landing_page/trailer_page.dart';
import '../drawer/download_page.dart';
import '../../widgets/section_description.dart';

class MyMoviePage extends StatefulWidget {
  final Movie? movie;
  const MyMoviePage({super.key, this.movie});

  @override
  State<MyMoviePage> createState() => _MyMoviePageState();
}

class _MyMoviePageState extends State<MyMoviePage> {
  final Dio dio = Dio(); // ✅ FIXED
  final CancelToken cancelToken = CancelToken();

  bool downloading = false;
  bool isDownloaded = false;
  String progress = "";
  bool isFav = false;

  Movie get movie => widget.movie!;

  /// ------------------------
  /// PURCHASE LOGIC
  /// ------------------------
  bool get isBought => userBuyMovies?.any((m) => m.id == movie.id) ?? false;
  bool get isRented => userRentMovies?.any((m) => m.id == movie.id) ?? false;
  bool get isFree => allFreeMovies?.any((m) => m.id == movie.id) ?? false;

  bool get canWatch => isBought || isRented || isFree;
  bool get canBuy => !isBought && !isFree;
  bool get canRent => !isBought && !isRented && !isFree;
  bool get canDownload => isBought;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp],
    );

    _checkDownloaded();
    _checkFavorite();
  }

  /// ------------------------
  /// DOWNLOAD CHECK
  /// ------------------------
  Future<File> get _localFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/${movie.id}.mp4');
  }

  Future<void> _checkDownloaded() async {
    final file = await _localFile;
    if (await file.exists()) {
      setState(() => isDownloaded = true);
    }
  }

  /// ------------------------
  /// FAVORITE
  /// ------------------------
  void _checkFavorite() {
    isFav = userLikedMovies?.any((m) => m.id == movie.id) ?? false;
  }

  Future<void> _toggleFavorite() async {
    setState(() => isFav = !isFav);
    await MovieApiService.movieLikedUnliked(movie.id!);
    userLikedMovies = await UserApiService.userLikedMovies() ?? [];
  }

  /// ------------------------
  /// DOWNLOAD
  /// ------------------------
  Future<void> _downloadMovie() async {
    final dir = await getApplicationDocumentsDirectory();

    setState(() {
      downloading = true;
      progress = "0%";
    });

    try {
      await dio.download(
        movie.mediaDownloadLink!,
        '${dir.path}/${movie.id}.mp4',
        cancelToken: cancelToken,
        onReceiveProgress: (rec, total) {
          if (!mounted) return;
          setState(() {
            progress = "${((rec / total) * 100).toStringAsFixed(0)}%";
          });
        },
      );

      setState(() {
        downloading = false;
        isDownloaded = true;
        progress = "Completed";
      });

      downloadList.movies.add(
        DownloadMovie(movieId: movie.id!, userId: userId),
      );
      storage.setItem('downloads', downloadList.toJSONEncodable());
    } catch (e) {
      setState(() {
        downloading = false;
        progress = "Failed";
      });
      Fluttertoast.showToast(msg: "Download failed");
    }
  }

  /// ------------------------
  /// UI
  /// ------------------------
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _appBar(h),
          SliverList(
            delegate: SliverChildListDelegate([
              SectionHeading(text: 'Synopsis'),
              SectionDescription(text: movie.movieDescription ?? ""),
              SectionHeading(text: 'Cast'),
              SectionDescription(text: movie.cast ?? ""),
              SectionHeading(text: 'Director'),
              SectionDescription(text: movie.movieDirector ?? ""),
              SectionHeading(text: 'Producer'),
              SectionDescription(text: movie.movieProducer ?? ""),
            ]),
          )
        ],
      ),
    );
  }

  /// ------------------------
  /// APP BAR
  /// ------------------------
  SliverAppBar _appBar(double height) {
    return SliverAppBar(
      backgroundColor: Colors.black,
      expandedHeight: height * 0.45,
      pinned: true,
      stretch: true,
      automaticallyImplyLeading: true,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.fadeTitle,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            /// 🎬 HERO IMAGE
            Image.network(
              movie.coverThumbnail!,
              fit: BoxFit.cover,
            ),

            /// 🌑 NETFLIX DARK GRADIENT
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black54,
                    Colors.black,
                  ],
                  stops: [0.4, 0.75, 1.0],
                ),
              ),
            ),

            /// 🎞 TITLE + ACTIONS
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// MOVIE TITLE
                  Text(
                    movie.movieTitle ?? "",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// ACTION BUTTONS (Netflix style)
                  Row(
                    children: [
                      /// ▶ PLAY / RESUME
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(
                            Hive.box("continue watching").containsKey(movie.id)
                                ? "Resume"
                                : "Play",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: canWatch
                              ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => MainPlayer(
                                        movie: movie,
                                        isMovieDownloaded: isDownloaded,
                                      ),
                                    ),
                                  );
                                }
                              : () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => BuyMovie(movie: movie),
                                  );
                                },
                        ),
                      ),

                      const SizedBox(width: 10),

                      /// 🎬 TRAILER
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        icon: const Icon(Icons.play_circle_outline),
                        label: const Text("Trailer"),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TrailerPage(movie: movie),
                            ),
                          );
                        },
                      ),

                      const SizedBox(width: 6),

                      /// ❤️ LIKE
                      IconButton(
                        onPressed: _toggleFavorite,
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? tanthaRed : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ------------------------
  /// ACTION BUTTONS
  /// ------------------------
  Widget _actionButtons(double width) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        canWatch
            ? ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  Hive.box("continue watching").containsKey(movie.id)
                      ? "Resume"
                      : "Play",
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MainPlayer(
                        movie: movie,
                        isMovieDownloaded: isDownloaded,
                      ),
                    ),
                  );
                },
              )
            : ElevatedButton(
                child: const Text("Buy"),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => BuyMovie(movie: movie),
                  );
                },
              ),
        ElevatedButton(
          child: const Text("Trailer"),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TrailerPage(movie: movie),
              ),
            );
          },
        ),
        if (isDownloaded)
          IconButton(
            icon: const Icon(Icons.download_done),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DownloadPage()),
              );
            },
          )
        else if (canDownload)
          IconButton(
            icon: downloading
                ? const CircularProgressIndicator(strokeWidth: 2)
                : const Icon(Icons.download),
            onPressed: downloading ? null : _downloadMovie,
          ),
        IconButton(
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: tanthaRed,
          ),
          onPressed: _toggleFavorite,
        ),
      ],
    );
  }
}
