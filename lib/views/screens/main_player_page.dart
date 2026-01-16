import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/movie_model.dart';
import '../../models/login_request_model.dart';
import '../../services/global.dart';
import '../../services/auth_api_service.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';

const int maxFailedLoadAttempts = 3;

class MainPlayer extends StatefulWidget {
  final Movie? movie;
  final bool isMovieDownloaded;

  const MainPlayer({
    Key? key,
    this.movie,
    required this.isMovieDownloaded,
  }) : super(key: key);

  @override
  State<MainPlayer> createState() => _MainPlayerState();
}

class _MainPlayerState extends State<MainPlayer> {
  // Player
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;

  // Ads
  InterstitialAd? _interstitialAd;
  int _numInterstitialLoadAttempts = 0;
  bool adLoaded = false;

  // Progress
  Timer? progressTimer;
  Duration currentProgress = Duration.zero;
  Duration totalDuration = Duration.zero;
  bool counted = false;
  int adCounter = 0;

  final List<Duration> adsForFree = [
    const Duration(minutes: 120),
    const Duration(minutes: 90),
    const Duration(minutes: 60),
    const Duration(minutes: 30),
    const Duration(minutes: 1),
  ];

  bool get isFreeAccount =>
      sharedPreferences?.getString('accountType') == "free";

  /* -------------------- INIT -------------------- */

  @override
  void initState() {
    super.initState();
        SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _createInterstitialAd();
    _initVideo();
  }

  /* -------------------- VIDEO -------------------- */

  Future<void> _initVideo() async {
    final source = widget.isMovieDownloaded
        ? await Utils.getFileUrl("${widget.movie!.id!}.mp4")
        : widget.movie!.mediaLink!;

    _videoController = widget.isMovieDownloaded
        ? VideoPlayerController.file(File(source))
        : VideoPlayerController.networkUrl(Uri.parse(source));

    await _videoController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      showControls: true,
      autoInitialize: true,
      //fullScreenByDefault: true,
      // deviceOrientationsAfterFullScreen: const [
      //   DeviceOrientation.portraitUp,
      //   DeviceOrientation.portraitDown,
      // ],
      // deviceOrientationsOnEnterFullScreen: const [
      //   DeviceOrientation.landscapeLeft,
      //   DeviceOrientation.landscapeRight,
      // ],
    );

    _startProgressTracking();
    setState(() {});
  }

  /* -------------------- PROGRESS & ADS -------------------- */

  void _startProgressTracking() {
    progressTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_videoController.value.isInitialized) return;

      currentProgress = _videoController.value.position;
      totalDuration = _videoController.value.duration;

      if (currentProgress >= totalDuration) {
        Navigator.pop(context);
        return;
      }

      // Ads for free users
      if (isFreeAccount &&
          adsForFree.isNotEmpty &&
          adLoaded &&
          currentProgress > adsForFree.last &&
          adCounter < 6) {
        _videoController.pause();
        await AuthApiService.adClick(widget.movie!.id!);
        _showInterstitialAd();
        await AuthApiService.adImpression(widget.movie!.id!);

        adsForFree.removeLast();
        adCounter++;
      }

      // Stream count
      if (!counted &&
          currentProgress.inMinutes > (0.75 * totalDuration.inMinutes)) {
        counted = true;

        await MovieApiService.movieStreamCount(widget.movie!.id!);

        final model = LoginRequestModel(
          userId: userId,
          movieId: widget.movie?.id,
          datetime: DateTime.now(),
        );
        await UserApiService.updateMovieCount(model);

        userMovieCount++;
      }
    });
  }

  /* -------------------- ADS -------------------- */

  void _createInterstitialAd() {
    InterstitialAd.load(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-1717339431493488/7152669232'
          : 'ca-app-pub-1717339431493488/9172688210',
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          adLoaded = true;
          _numInterstitialLoadAttempts = 0;
        },
        onAdFailedToLoad: (error) {
          _numInterstitialLoadAttempts++;
          if (_numInterstitialLoadAttempts < maxFailedLoadAttempts) {
            _createInterstitialAd();
          }
        },
      ),
    );
  }

  void _showInterstitialAd() {
    if (_interstitialAd == null) return;

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _createInterstitialAd();
        _videoController.play();
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
  }

  /* -------------------- DISPOSE -------------------- */

  @override
  void dispose() {
    progressTimer?.cancel();
    _videoController.dispose();
    _chewieController?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  /* -------------------- UI -------------------- */

  @override
  Widget build(BuildContext context) {
     SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
    return Scaffold(
      backgroundColor: Colors.black,
      body: _chewieController == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
            children: [
              Chewie(controller: _chewieController!),
              Container(
                height: 100,
                width: 400,
                color: Colors.amberAccent,
              )
            ],
          ),
    );
  }
}

/* -------------------- UTILS -------------------- */

class Utils {
  static Future<String> getFileUrl(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return "${directory.path}/$fileName";
  }
}

