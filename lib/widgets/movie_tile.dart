import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../models/movie_model.dart';

class MovieTile extends StatelessWidget {
  final GetIt _getIt = GetIt.instance;

  final double? height;
  final double? width;
  final Movie? movie;

  MovieTile({this.movie, this.height, this.width});

  @override
  Widget build(BuildContext context) {
    String? imgUrl = movie?.lgThumbnail ?? movie?.thumbnail;
    return SizedBox(
      height: height! * 0.25,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Container(
              height: height! * 0.25,
              width: width! * 0.3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                image: DecorationImage(
                    image: NetworkImage(imgUrl!), fit: BoxFit.fill),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _movieInfoWidget() {
    return Container(
      height: height! * 0.15,
      width: width! * 0.45,
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: width! * 0.45,
                child: Text(
                  movie!.movieTitle!,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w400),
                ),
              ),
              // Text(
              //   movie!.releaseDate.toString(),
              //   style: TextStyle(
              //     color: Colors.white,
              //     fontSize: 12,
              //   ),
              // ),
            ],
          ),
          // Container(
          //   padding: EdgeInsets.fromLTRB(0, height! * 0.02, 0, 0),
          //   child: RichText(
          //     text: TextSpan(children: <InlineSpan>[
          //       for (var string in movie!.genres!)
          //         TextSpan(
          //             text: string + '\t\t',
          //             style: TextStyle(color: Colors.white, fontSize: 10)),
          //     ]),
          //   ),
          // ),
          // Container(
          //   padding: EdgeInsets.fromLTRB(0, height! * 0.07, 0, 0),
          //   child: Text(
          //     movie!.movieDescription!,
          //     maxLines: 8,
          //     overflow: TextOverflow.clip,
          //     style: TextStyle(color: Colors.white70, fontSize: 10),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _moviePosterWidget(String _imageUrl) {
    return Column(
      children: [
        Container(
          height: height! * 0.7,
          width: width! * 0.45,
          decoration: BoxDecoration(
            image: DecorationImage(
                image: NetworkImage(_imageUrl), fit: BoxFit.cover),
          ),
        ),
        SizedBox(
          height: height! * 0.15,
          width: width! * 0.45,
          child: Text(
            movie!.movieTitle!,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w400),
          ),
        ),
      ],
    );
  }
}
