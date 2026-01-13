import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../models/movie_model.dart';

class TrailerPage extends StatefulWidget {
  final Movie? movie;

  const TrailerPage({
    super.key,
    this.movie,
  });

  @override
  State<TrailerPage> createState() => _TrailerPageState();
}

class _TrailerPageState extends State<TrailerPage> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  Timer? progressTimer;

  Duration currentProgress = Duration.zero;
  Duration totalDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initTrailer();
  }

  /* -------------------- VIDEO INIT -------------------- */

  Future<void> _initTrailer() async {
    final trailerUrl = widget.movie?.mediaTrailerLink;

    if (trailerUrl == null || trailerUrl.isEmpty) {
      Navigator.pop(context);
      return;
    }

    _videoController =
        VideoPlayerController.networkUrl(Uri.parse(trailerUrl));

    await _videoController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      showControls: true,
      materialProgressColors: ChewieProgressColors(
        playedColor: Colors.redAccent,
        handleColor: Colors.redAccent,
        bufferedColor: Colors.white38,
        backgroundColor: Colors.white24,
      ),
    );

    _startProgressWatcher();
    setState(() {});
  }

  /* -------------------- PROGRESS WATCH -------------------- */

  void _startProgressWatcher() {
    progressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_videoController.value.isInitialized) return;

      currentProgress = _videoController.value.position;
      totalDuration = _videoController.value.duration;

      // Auto close when trailer ends
      if (currentProgress >= totalDuration) {
        Navigator.pop(context);
      }
    });
  }

  /* -------------------- DISPOSE -------------------- */

  @override
  void dispose() {
    progressTimer?.cancel();
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  /* -------------------- UI -------------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _chewieController == null
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  automaticallyImplyLeading: true,
                  backgroundColor: Colors.black,
                  pinned: true,
                  floating: true,
                  expandedHeight:
                      MediaQuery.of(context).size.width * 0.56,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Chewie(
                      controller: _chewieController!,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
