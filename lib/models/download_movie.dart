class DownloadMovie {
  String movieId;
  String userId;

  DownloadMovie({required this.movieId,required this.userId});

  toJSONEncodable() {
    Map<String, dynamic> m = {};

    m['movieId'] = movieId;
    m['userId'] = userId;

    return m;
  }
}

class DownloadMovieList {
  List<DownloadMovie> movies = [];

  toJSONEncodable() {
    return movies.map((item) {
      return item.toJSONEncodable();
    }).toList();
  }
}