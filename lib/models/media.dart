// ignore_for_file: public_member_api_docs, sort_constructors_first
class Media {
  String id;
  String movieTitle;
  String movieThumbnail;
  String movieDescription;
  String movieCoverThumbnail;
  String cast;
  List<String> genres;
  String streamType;
  String movieProducer;
  String movieDirector;
  String mediaLink;
  String mediaTrailerLink;
  String mediaDownloadLink;
  String totalScreenTime;
  int likesCount;
  int streamCount;
  String releaseDate;
  bool sellStatus;
  int sellPrice;
  bool rentStatus;
  bool streamStatus;
  bool freeStreamStatus;
  int rentDuration;

  Media({
    required this.id,
    required this.movieTitle,
    required this.movieThumbnail,
    required this.movieDescription,
    required this.movieCoverThumbnail,
    required this.cast,
    required this.genres,
    required this.streamType,
    required this.movieProducer,
    required this.movieDirector,
    required this.mediaLink,
    required this.mediaTrailerLink,
    required this.mediaDownloadLink,
    required this.totalScreenTime,
    required this.likesCount,
    required this.streamCount,
    required this.releaseDate,
    required this.sellStatus,
    required this.sellPrice,
    required this.rentStatus,
    required this.streamStatus,
    required this.freeStreamStatus,
    required this.rentDuration,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json['_id'],
      movieTitle: json['movie_title'],
      movieThumbnail: json['movie_thumbnail'],
      movieDescription: json['movie_description'],
      movieCoverThumbnail: json['movie_cover_thumbnail'],
      cast: json['cast'],
      genres: List<String>.from(json['genres'].map((x) => x)),
      streamType: json['stream_type'],
      movieProducer: json['movie_producer'],
      movieDirector: json['movie_director'],
      mediaLink: json['media_link'],
      mediaTrailerLink: json['media_trailer_link'],
      mediaDownloadLink: json['media_download_link'],
      likesCount: json['likes_count'],
      streamCount: json['stream_count'],
      releaseDate: json['release_date'],
      sellStatus: json['sell_status'],
      rentStatus: json['rent_status'],
      streamStatus: json['stream_status'],
      freeStreamStatus: json['free_stream_status'],
      totalScreenTime: json["total_screen_time"],
      sellPrice: json["sell_price"],
      rentDuration: json["rent_duration"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'movie_title': movieTitle,
      'movie_thumbnail': movieThumbnail,
      'movie_description': movieDescription,
      'movie_cover_thumbnail': movieCoverThumbnail,
      'cast': cast,
      'genres': List<dynamic>.from(genres.map((x) => x)),
      'stream_type': streamType,
      'movie_producer': movieProducer,
      'movie_director': movieDirector,
      'media_link': mediaLink,
      'media_trailer_link': mediaTrailerLink,
      'media_download_link': mediaDownloadLink,
      'likes_count': likesCount,
      'stream_count': streamCount,
      'release_date': releaseDate,
      'sell_status': sellStatus,
      'rent_status': rentStatus,
      'stream_status': streamStatus,
      'free_stream_status': freeStreamStatus,
    };
  }
}
