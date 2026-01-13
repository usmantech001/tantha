import 'movie_model.dart';

/// search : [{"_id":"62bfbcb84aa30479aa335c8e","movie_title":"Ningthou","thumbnail":"https://tantha-image-bucket.tantha-object-storage.sg-sin1.upcloudobjects.com/9335f9fc-028f-48af-bbca-2f6411d4dff8.jpeg","movie_description":"Ningthou is a romantic movie, Khaba is a magician in the movie, Khaba and Nicky was attacked by the villain of the movie and killed both of them.  Later the child grew up and found out one of his parents necklace, on wearing the necklace the wearer becomes invincible.","likes_count":0,"stream_count":0,"release_date":"Jun 23, 2022 12:00 AM"}]

class SearchMovies {
  SearchMovies({
    this.movies,
  });

  SearchMovies.fromJson(dynamic json) {
    if (json['search'] != null) {
      movies = [];
      json['search'].forEach((v) {
        movies?.add(Movie?.fromJson(v));
      });
    }
  }
  List<Movie>? movies;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (movies != null) {
      map['search'] = movies?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// _id : "62bfbcb84aa30479aa335c8e"
/// movie_title : "Ningthou"
/// thumbnail : "https://tantha-image-bucket.tantha-object-storage.sg-sin1.upcloudobjects.com/9335f9fc-028f-48af-bbca-2f6411d4dff8.jpeg"
/// movie_description : "Ningthou is a romantic movie, Khaba is a magician in the movie, Khaba and Nicky was attacked by the villain of the movie and killed both of them.  Later the child grew up and found out one of his parents necklace, on wearing the necklace the wearer becomes invincible."
/// likes_count : 0
/// stream_count : 0
/// release_date : "Jun 23, 2022 12:00 AM"
