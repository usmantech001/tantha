import 'package:TanthaCinema/models/movie_model.dart';

/// movie_likes : [{"_id":"62c4f376ecf50fa4da7dbf91","movie_title":"A Quiet Place","genres":["Action","Family"],"cast":"John Krasinski, Eamily Blunt, Millicent Sommonds, Noah jupe","media_link":"http://64.227.184.254/movies/api/read/video/s3/output/playlist.m3u8","lg_thumbnail":"https://tantha-image-bucket.tantha-object-storage.sg-sin1.upcloudobjects.com/02e553a6-281a-435b-945a-faaa3f3d47e9.webp","cover_thumbnail":"https://tantha-image-bucket.tantha-object-storage.sg-sin1.upcloudobjects.com/8c21b2cf-bba2-4f83-b86d-69a8136a4b8d.jpeg","stream_status":true,"free_stream_status":true}]

class LikedMoviesModel {
  LikedMoviesModel({
    this.movieLikes,
  });

  LikedMoviesModel.fromJson(dynamic json) {
    if (json['movie_likes'] != null) {
      movieLikes = [];
      json['movie_likes'].forEach((v) {
        movieLikes?.add(Movie.fromJson(v));
      });
    }
  }
  List<Movie>? movieLikes;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (movieLikes != null) {
      map['movie_likes'] = movieLikes?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// _id : "62c4f376ecf50fa4da7dbf91"
/// movie_title : "A Quiet Place"
/// genres : ["Action","Family"]
/// cast : "John Krasinski, Eamily Blunt, Millicent Sommonds, Noah jupe"
/// media_link : "http://64.227.184.254/movies/api/read/video/s3/output/playlist.m3u8"
/// lg_thumbnail : "https://tantha-image-bucket.tantha-object-storage.sg-sin1.upcloudobjects.com/02e553a6-281a-435b-945a-faaa3f3d47e9.webp"
/// cover_thumbnail : "https://tantha-image-bucket.tantha-object-storage.sg-sin1.upcloudobjects.com/8c21b2cf-bba2-4f83-b86d-69a8136a4b8d.jpeg"
/// stream_status : true
/// free_stream_status : true
