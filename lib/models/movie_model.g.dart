// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MovieAdapter extends TypeAdapter<Movie> {
  @override
  final int typeId = 1;

  @override
  Movie read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Movie(
      id: fields[0] as String?,
      movieTitle: fields[1] as String?,
      genres: (fields[2] as List?)?.cast<String>(),
      cast: fields[3] as String?,
      castLinks: (fields[4] as List?)?.cast<dynamic>(),
      streamType: fields[5] as String?,
      movieProducer: fields[6] as String?,
      movieDirector: fields[7] as String?,
      mediaLink: fields[8] as String?,
      mediaTrailerLink: fields[9] as String?,
      mediaDownloadLink: fields[10] as String?,
      totalScreenTime: fields[11] as String?,
      releaseDate: fields[12] as String?,
      movieDescription: fields[13] as String?,
      lgThumbnail: fields[14] as String?,
      coverThumbnail: fields[15] as String?,
      thumbnail: fields[16] as String?,
      cv_thumbnail: fields[17] as String?,
      freeStreamStatus: fields[19] as bool?,
      streamStatus: fields[18] as bool?,
      sell_status: fields[20] as bool?,
      sell_price: fields[21] as int?,
      rent_status: fields[22] as bool?,
      rent_price: fields[23] as int?,
      rent_duration: fields[24] as int?,
      currency: fields[25] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Movie obj) {
    writer
      ..writeByte(26)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.movieTitle)
      ..writeByte(2)
      ..write(obj.genres)
      ..writeByte(3)
      ..write(obj.cast)
      ..writeByte(4)
      ..write(obj.castLinks)
      ..writeByte(5)
      ..write(obj.streamType)
      ..writeByte(6)
      ..write(obj.movieProducer)
      ..writeByte(7)
      ..write(obj.movieDirector)
      ..writeByte(8)
      ..write(obj.mediaLink)
      ..writeByte(9)
      ..write(obj.mediaTrailerLink)
      ..writeByte(10)
      ..write(obj.mediaDownloadLink)
      ..writeByte(11)
      ..write(obj.totalScreenTime)
      ..writeByte(12)
      ..write(obj.releaseDate)
      ..writeByte(13)
      ..write(obj.movieDescription)
      ..writeByte(14)
      ..write(obj.lgThumbnail)
      ..writeByte(15)
      ..write(obj.coverThumbnail)
      ..writeByte(16)
      ..write(obj.thumbnail)
      ..writeByte(17)
      ..write(obj.cv_thumbnail)
      ..writeByte(18)
      ..write(obj.streamStatus)
      ..writeByte(19)
      ..write(obj.freeStreamStatus)
      ..writeByte(20)
      ..write(obj.sell_status)
      ..writeByte(21)
      ..write(obj.sell_price)
      ..writeByte(22)
      ..write(obj.rent_status)
      ..writeByte(23)
      ..write(obj.rent_price)
      ..writeByte(24)
      ..write(obj.rent_duration)
      ..writeByte(25)
      ..write(obj.currency);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovieAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
