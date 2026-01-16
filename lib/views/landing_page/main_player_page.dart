// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/movie_model.dart';
import '../../models/login_request_model.dart';
import '../../services/auth_api_service.dart';
import '../../services/movie_api_service.dart';
import '../../services/user_api_service.dart';
import '../../services/global.dart';

const int maxFailedLoadAttempts = 3;

class MainPlayer extends StatefulWidget {
  final Movie? movie;
  final bool isMovieDownloaded;

  const MainPlayer({
    super.key,
    this.movie,
    required this.isMovieDownloaded,
  });

  @override
  State<MainPlayer> createState() => _MainPlayerState();
}

class _MainPlayerState extends State<MainPlayer> {
  // Video
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;

  // Playback tracking
  Duration startDuration = Duration.zero;
  Duration currentProgress = Duration.zero;
  Duration totalDuration = Duration.zero;
  Timer? progressTimer;

  // Ads
  InterstitialAd? _interstitialAd;
  int _numInterstitialLoadAttempts = 0;
  bool adLoaded = false;

  // Logic
  bool counted = false;
  bool moviePurchased = false;
  bool isFreeAccount =
      sharedPreferences?.getString('accountType') == "free";

  final List<Duration> adsForFree = [
    const Duration(minutes: 120),
    const Duration(minutes: 90),
    const Duration(minutes: 60),
    const Duration(minutes: 30),
    const Duration(minutes: 1),
  ];

  // WATERMARK
  Timer? _watermarkTimer;
  Alignment _watermarkAlignment = Alignment.topLeft;

  String? get watermarkText {
    String? phone = sharedPreferences?.getString('username');
   if(phone!=null){
    phone = '${phone!.substring(0,4)} ******* ${phone!.substring(phone.length-3,phone.length)}';
   }
    //final deviceId = sharedPreferences?.getString('deviceId') ?? 'A1B2C3D4';
    return phone;
  }

  @override
  void initState() {
    super.initState();
    // SystemChrome.setPreferredOrientations([
    //   DeviceOrientation.landscapeLeft,
    //   DeviceOrientation.landscapeRight,
    // ]);

    _checkMovieAccess();
    _createInterstitialAd();
    _initVideo();
    _startWatermarkMovement();
  }

  void _startWatermarkMovement() {
    final random = Random();
    _watermarkTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted) return;
      setState(() {
        _watermarkAlignment = Alignment(
          random.nextDouble() * 2 - 1,
          random.nextDouble() * 2 - 1,
        );
      });
    });
  }

  Future<void> _initVideo() async {
    final source = widget.isMovieDownloaded
        ? await Utils.getFileUrl("${widget.movie!.id!}.mp4")
        : widget.movie!.mediaLink!;

    _videoController = widget.isMovieDownloaded
        ? VideoPlayerController.file(File(source))
        : VideoPlayerController.networkUrl(Uri.parse(source));

    await _videoController.initialize();

    if (startDuration > Duration.zero) {
      await _videoController.seekTo(startDuration);
    }

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      allowMuting: true,
      showControls: true,
    );

    _startProgressWatcher();
    setState(() {});
  }

  void _startProgressWatcher() {
    progressTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_videoController.value.isInitialized) return;

      currentProgress = _videoController.value.position;
      totalDuration = _videoController.value.duration;

      if (currentProgress >= totalDuration) {
        Navigator.pop(context);
        return;
      }

      if (isFreeAccount &&
          moviePurchased &&
          adsForFree.isNotEmpty &&
          currentProgress > adsForFree.last &&
          adLoaded) {
        _videoController.pause();
        await AuthApiService.adClick(widget.movie!.id!);
        _showInterstitialAd();
        await AuthApiService.adImpression(widget.movie!.id!);
        adsForFree.removeLast();
      }

      if (!counted &&
          currentProgress.inMinutes >
              (0.75 * totalDuration.inMinutes)) {
        counted = true;
        await MovieApiService.movieStreamCount(widget.movie!.id!);

        if (moviePurchased) {
          final model = LoginRequestModel(
            userId: userId,
            movieId: widget.movie?.id,
            datetime: DateTime.now(),
          );
          await UserApiService.updateMovieCount(model);
        }
      }
    });
  }

  void _createInterstitialAd() {
    InterstitialAd.load(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-1717339431493488/7152669232'
          : 'ca-app-pub-1717339431493488/9172688210',
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          adLoaded = true;
          _numInterstitialLoadAttempts = 0;
        },
        onAdFailedToLoad: (LoadAdError error) {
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

    _interstitialAd!.fullScreenContentCallback =
        FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _createInterstitialAd();
        _videoController.play();
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
  }

  void _checkMovieAccess() {
    for (final m in userBuyMovies ?? []) {
      if (m.id == widget.movie?.id) moviePurchased = true;
    }
    for (final m in userRentMovies ?? []) {
      if (m.id == widget.movie?.id) moviePurchased = true;
    }

    if (Hive.box('movie last seen').containsKey(widget.movie?.id)) {
      startDuration =
          Hive.box('movie last seen').get(widget.movie?.id);
    }
  }

  @override
  void dispose() {
    progressTimer?.cancel();
    _watermarkTimer?.cancel();

    _videoController.dispose();
    _chewieController?.dispose();
    _interstitialAd?.dispose();

    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp]);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
     // appBar: AppBar(),
      body: _chewieController == null
          ? const Center(
              child: CircularProgressIndicator(color: Colors.red),
            )
          : Stack(
            children: [
              Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        AspectRatio(
                          aspectRatio:
                              _videoController.value.aspectRatio,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Chewie(controller: _chewieController!),
                        
                             if(watermarkText!=null) IgnorePointer(
                                child: AnimatedAlign(
                                  alignment: _watermarkAlignment,
                                  duration: const Duration(milliseconds: 800),
                                  child: Opacity(
                                    opacity: 0.28,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Text(
                                        watermarkText!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 2,
                                              color: Colors.black,
                                              offset: Offset(1, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Now Playing",
                          style: TextStyle(
                              color: Colors.white,
                              fontFamily: "GothamBold"),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.movie?.movieTitle ?? "",
                          style: const TextStyle(
                              color: Colors.white70,
                              fontFamily: "GothamBold"),
                        ),
                      ],
                    )
                  ],
                ),
                  Positioned(
                        top: 70,
                        child: 
                       InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.navigate_before, color: Colors.white, size: 40,))
                      )
            ],
          ),
    );
  }
}

class Utils {
  static Future<String> getFileUrl(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/$fileName";
  }
}
