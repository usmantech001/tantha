import 'package:hive/hive.dart';

part 'movie_model.g.dart';

@HiveType(typeId: 1)
class Movie {
  Movie({
    this.id,
    this.movieTitle,
    this.genres,
    this.cast,
    this.castLinks,
    this.streamType,
    this.movieProducer,
    this.movieDirector,
    this.mediaLink,
    this.mediaTrailerLink,
    this.mediaDownloadLink,
    this.totalScreenTime,
    this.releaseDate,
    this.movieDescription,
    this.lgThumbnail,
    this.coverThumbnail,
    this.thumbnail,
    this.cv_thumbnail,
    this.freeStreamStatus,
    this.streamStatus,
    this.sell_status,
    this.sell_price,
    this.rent_status,
    this.rent_price,
    this.rent_duration,
    this.currency,
  });
  @HiveField(0)
  String? id;
  @HiveField(1)
  String? movieTitle;
  @HiveField(2)
  List<String>? genres;
  @HiveField(3)
  String? cast;
  @HiveField(4)
  List<dynamic>? castLinks;
  @HiveField(5)
  String? streamType;
  @HiveField(6)
  String? movieProducer;
  @HiveField(7)
  String? movieDirector;
  @HiveField(8)
  String? mediaLink;
  @HiveField(9)
  String? mediaTrailerLink;
  @HiveField(10)
  String? mediaDownloadLink;
  @HiveField(11)
  String? totalScreenTime;
  @HiveField(12)
  String? releaseDate;
  @HiveField(13)
  String? movieDescription;
  @HiveField(14)
  String? lgThumbnail;
  @HiveField(15)
  String? coverThumbnail;
  @HiveField(16)
  String? thumbnail;
  @HiveField(17)
  String? cv_thumbnail;
  @HiveField(18)
  bool? streamStatus;
  @HiveField(19)
  bool? freeStreamStatus;
  @HiveField(20)
  bool? sell_status;
  @HiveField(21)
  int? sell_price;
  @HiveField(22)
  bool? rent_status;
  @HiveField(23)
  int? rent_price;
  @HiveField(24)
  int? rent_duration;
  @HiveField(25)
  String? currency;
  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
        thumbnail: json["thumbnail"],
        cv_thumbnail: json["cv_thumbnail"],
        id: json["_id"],
        movieTitle: json["movie_title"],
        genres: json["genres"] == null
            ? null
            : List<String>.from(json["genres"].map((x) => x)),
        cast: json["cast"],
        castLinks: json["cast_links"] == null
            ? null
            : List<dynamic>.from(json["cast_links"].map((x) => x)),
        streamType: json["stream_type"],
        movieProducer: json["movie_producer"],
        movieDirector: json["movie_director"],
        mediaLink: json["media_link"],
        mediaTrailerLink: json["media_trailer_link"],
        mediaDownloadLink: json["media_download_link"],
        totalScreenTime: json["total_screen_time"],
        releaseDate: json["release_date"],
        movieDescription: json["movie_description"],
        lgThumbnail: json["lg_thumbnail"],
        coverThumbnail: json["cover_thumbnail"],
        streamStatus: json["streamStatus"],
        freeStreamStatus: json["freeStreamStatus"],
        sell_status: json['sell_status'],
        sell_price: json['sell_price'],
        rent_status: json['rent_status'],
        rent_price: json['rent_price'],
        rent_duration: json['rent_duration'],
        currency: json['currency'],
      );

  Map<String, dynamic> toJson() => {
        "streamStatus": streamStatus,
        "freeStreamStatus": freeStreamStatus,
        "thumbnail": thumbnail,
        "cv_thumbnail": cv_thumbnail,
        "_id": id,
        "movie_title": movieTitle,
        "genres":
            genres == null ? null : List<dynamic>.from(genres!.map((x) => x)),
        "cast": cast,
        "cast_links": castLinks == null
            ? null
            : List<dynamic>.from(castLinks!.map((x) => x)),
        "stream_type": streamType,
        "movie_producer": movieProducer,
        "movie_director": movieDirector,
        "media_link": mediaLink,
        "media_trailer_link": mediaTrailerLink,
        "media_download_link": mediaDownloadLink,
        "total_screen_time": totalScreenTime,
        "release_date": releaseDate,
        "movie_description": movieDescription,
        "lg_thumbnail": lgThumbnail,
        "currency": currency,
        "sell_status": sell_status,
        "sell_price": sell_price,
        "rent_status": rent_status,
        "rent_price": rent_price,
        "rent_duration": rent_duration,
      };
}
