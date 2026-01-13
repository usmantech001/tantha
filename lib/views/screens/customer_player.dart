// ignore_for_file: public_member_api_docs, sort_constructors_first, use_super_parameters

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class CustomerPlayer extends StatefulWidget {
  final VideoPlayerController videoController;
  final VoidCallback onNextPressed;

  const CustomerPlayer({
    Key? key,
    required this.videoController,
    required this.onNextPressed,
  }) : super(key: key);

  @override
  State<CustomerPlayer> createState() => _CustomerPlayerState();
}

class _CustomerPlayerState extends State<CustomerPlayer> {
  bool get isPlaying => widget.videoController.value.isPlaying;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Bottom controls
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            color: Colors.black.withOpacity(0.4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous,
                      color: Colors.white),
                  onPressed: () {
                    // Optional: previous action
                  },
                ),
                IconButton(
                  icon: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () {
                    setState(() {
                      isPlaying
                          ? widget.videoController.pause()
                          : widget.videoController.play();
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next,
                      color: Colors.white),
                  onPressed: widget.onNextPressed,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
