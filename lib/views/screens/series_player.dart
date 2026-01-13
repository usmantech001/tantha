// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:TanthaCinema/models/movie_model.dart';
import 'package:TanthaCinema/views/screens/customer_player.dart';

class VideoPlaylistPlayer extends StatefulWidget {
  final List<Movie> series;

  const VideoPlaylistPlayer({
    Key? key,
    required this.series,
  }) : super(key: key);

  @override
  State<VideoPlaylistPlayer> createState() => _VideoPlaylistPlayerState();
}

class _VideoPlaylistPlayerState extends State<VideoPlaylistPlayer> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;

  int _currentVideoIndex = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _initializeVideo();
  }

  /* -------------------- VIDEO INIT -------------------- */

  Future<void> _initializeVideo() async {
    _disposeControllers();

    final movie = widget.series[_currentVideoIndex];
    final url = movie.mediaLink;

    _videoController =
        VideoPlayerController.networkUrl(Uri.parse(url!));

    await _videoController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      showControls: true,
    );

    _videoController.addListener(_videoListener);

    setState(() {
      _isInitialized = true;
    });
  }

  /* -------------------- LISTENERS -------------------- */

  void _videoListener() {
    if (!_videoController.value.isInitialized) return;

    final position = _videoController.value.position;
    final duration = _videoController.value.duration;

    if (position >= duration && duration != Duration.zero) {
      _playNextVideo();
    }
  }

  /* -------------------- PLAYLIST CONTROL -------------------- */

  void _playNextVideo() {
    if (_currentVideoIndex < widget.series.length - 1) {
      setState(() {
        _currentVideoIndex++;
        _isInitialized = false;
      });
      _initializeVideo();
    }
  }

  void _playPreviousVideo() {
    if (_currentVideoIndex > 0) {
      setState(() {
        _currentVideoIndex--;
        _isInitialized = false;
      });
      _initializeVideo();
    }
  }

  /* -------------------- DISPOSE -------------------- */

  void _disposeControllers() {
    _videoController.removeListener(_videoListener);
    _videoController.dispose();
    _chewieController?.dispose();
  }

  @override
  void dispose() {
    _disposeControllers();
    WakelockPlus.disable();
    super.dispose();
  }

  /* -------------------- UI -------------------- */

  @override
  Widget build(BuildContext context) {
    final movie = widget.series[_currentVideoIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(),
      body: !_isInitialized
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AspectRatio(
                  aspectRatio:
                      _videoController.value.aspectRatio,
                  child: Stack(
                    children: [
                      Chewie(controller: _chewieController!),
                      CustomerPlayer(
                        videoController: _videoController,
                        onNextPressed: _playNextVideo,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.skip_previous,
                            color: Colors.white),
                        onPressed: _playPreviousVideo,
                      ),
                      Expanded(
                        child: Text(
                          movie.movieTitle ?? "",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: "GothamBold",
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next,
                            color: Colors.white),
                        onPressed: _playNextVideo,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Episode ${_currentVideoIndex + 1} of ${widget.series.length}",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }
}
