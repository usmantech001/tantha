import 'package:TanthaCinema/models/movie_suggestions.dart';

class Suggestions {
  List<Suggestion> suggestions;

  Suggestions({required this.suggestions});

  factory Suggestions.fromJson(Map<String, dynamic> json) {
    return Suggestions(
      suggestions: List<Suggestion>.from(
          json['suggestions'].map((x) => Suggestion.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'suggestions': List<dynamic>.from(suggestions.map((x) => x.toJson())),
    };
  }
}
