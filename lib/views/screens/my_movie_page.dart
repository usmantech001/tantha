import 'dart:async';
import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import '../../models/download_movie.dart';
import '../../models/movie_model.dart';
import '../../services/global.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../widgets/buy_movie.dart';
import '../../widgets/movie_tile.dart';
import '../../widgets/rent_movie.dart';
import '../../widgets/section_description.dart';
import 'download_page.dart';
import 'main_player_page.dart';

class MyMoviePage extends StatefulWidget {
  final Movie? movie;
  const MyMoviePage({Key? key, this.movie}) : super(key: key);

  @override
  State<MyMoviePage> createState() => _MyMoviePageState();
}

class _MyMoviePageState extends State<MyMoviePage> {
  final Dio dio = Dio();
  // Trailer player
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  // Download
  bool downloading = false;
  bool isMovieDownloaded = false;
  String progressString = "";
  CancelToken cancelToken = CancelToken();

  // State
  bool isFav = false;
  bool canBuy = true;
  bool canRent = true;
  bool canWatch = false;
  bool canDownload = false;

  final MovieApiService _movieService = GetIt.I<MovieApiService>();

  /* -------------------- INIT -------------------- */

  @override
  void initState() {
    super.initState();
    _initTrailer();
    _checkStates();
    _checkFile();
  }

  Future<void> _initTrailer() async {
    _videoController =
        VideoPlayerController.networkUrl(Uri.parse(widget.movie!.mediaTrailerLink!));
    await _videoController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: true,
      looping: true,
      showControls: true,
      allowFullScreen: false,
    );

    setState(() {});
  }

  /* -------------------- STATE CHECKS -------------------- */

  void _checkStates() {
    final id = widget.movie!.id;

    isFav = userLikedMovies!.any((m) => m.id == id);
    canBuy = !userBuyMovies!.any((m) => m.id == id);
    canRent = !userRentMovies!.any((m) => m.id == id);
    canWatch = userBuyMovies!.any((m) => m.id == id) ||
        userRentMovies!.any((m) => m.id == id) ||
        (accountType == "free" &&
            userMovieCount < 6 &&
            allFreeMovies!.any((m) => m.id == id));

    canDownload = userBuyMovies!.any((m) => m.id == id);
  }

  /* -------------------- DOWNLOAD -------------------- */

  Future<File> get _localFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File("${dir.path}/${widget.movie!.id}.mp4");
  }

  Future<void> _checkFile() async {
    final file = await _localFile;
    if (await file.exists()) {
      setState(() => isMovieDownloaded = true);
    }
  }

  Future<void> downloadFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      await dio.download(
        widget.movie!.mediaDownloadLink!,
        "${dir.path}/${widget.movie!.id}.mp4",
        cancelToken: cancelToken,
        onReceiveProgress: (rec, total) {
          setState(() {
            downloading = true;
            progressString = "${((rec / total) * 100).toStringAsFixed(0)}%";
          });
        },
      );

      setState(() {
        downloading = false;
        isMovieDownloaded = true;
        progressString = "Completed";
      });
    } catch (_) {
      setState(() {
        downloading = false;
        progressString = "Failed";
      });
    }
  }

  /* -------------------- DISPOSE -------------------- */

  @override
  void dispose() {
    _videoController?.dispose();
    _chewieController?.dispose();
    cancelToken.cancel();
    super.dispose();
  }

  /* -------------------- UI -------------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.black,
            pinned: true,
            expandedHeight: 250,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _chewieController == null
                  ? const Center(child: CircularProgressIndicator())
                  : Chewie(controller: _chewieController!),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              _actionButtons(),
              const SizedBox(height: 10),
              _details(),
              const SizedBox(height: 15),
              _peopleAlsoWatched(),
            ]),
          )
        ],
      ),
    );
  }

  /* -------------------- ACTION BUTTONS -------------------- */

  Widget _actionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _button("Buy", canBuy, () {
          showDialog(context: context, builder: (_) => BuyMovie(movie: widget.movie));
        }),
        _button("Play", canWatch, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MainPlayer(
                movie: widget.movie,
                isMovieDownloaded: isMovieDownloaded,
              ),
            ),
          );
        }),
        _button("Rent", canRent, () {
          showDialog(context: context, builder: (_) => RentMovie(movie: widget.movie));
        }),
        _downloadButton(),
        IconButton(
          icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? tanthaRed : Colors.white),
          onPressed: _toggleFavorite,
        )
      ],
    );
  }

  Widget _button(String text, bool enabled, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: enabled ? onTap : null,
      child: Text(text),
    );
  }

  Widget _downloadButton() {
    if (isMovieDownloaded) {
      return IconButton(
        icon: const Icon(Icons.download_done),
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => const DownloadPage()));
        },
      );
    }

    if (!canDownload) {
      return const Icon(Icons.file_download_off);
    }

    return downloading
        ? Text(progressString)
        : IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              Fluttertoast.showToast(
                  msg: "Please stay on this page until download finishes");
              downloadFile();
            },
          );
  }

  /* -------------------- DETAILS -------------------- */

  Widget _details() {
    final m = widget.movie!;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.movieTitle!, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          SectionDescription(text: m.movieDescription ?? ""),
        ],
      ),
    );
  }

  /* -------------------- PEOPLE ALSO WATCHED -------------------- */

  Widget _peopleAlsoWatched() {
    return SizedBox(
      height: 200,
      child: FutureBuilder(
        future: _movieService.getPopularMovies(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final movies = snapshot.data as List<Movie>;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length.clamp(0, 5),
            itemBuilder: (context, index) {
              return MovieTile(movie: movies[index]);
            },
          );
        },
      ),
    );
  }

  /* -------------------- FAVORITE -------------------- */

  Future<void> _toggleFavorite() async {
    setState(() => isFav = !isFav);
    await MovieApiService.movieLikedUnliked(widget.movie!.id!);
    userLikedMovies = await UserApiService.userLikedMovies() ?? [];
  }
}
