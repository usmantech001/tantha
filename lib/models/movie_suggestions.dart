import 'package:TanthaCinema/models/media.dart';

class Suggestion {
  String id;
  String suggestionTitle;
  String suggestionDescription;
  List<Media> mediaList;

  Suggestion({
    required this.id,
    required this.suggestionTitle,
    required this.suggestionDescription,
    required this.mediaList,
  });

  factory Suggestion.fromJson(Map<String, dynamic> json) {
    return Suggestion(
      id: json['_id'],
      suggestionTitle: json['suggestion_title'],
      suggestionDescription: json['suggestion_description'],
      mediaList:
          List<Media>.from(json['media_list'].map((x) => Media.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'suggestion_title': suggestionTitle,
      'suggestion_description': suggestionDescription,
      'media_list': List<dynamic>.from(mediaList.map((x) => x.toJson())),
    };
  }
}
