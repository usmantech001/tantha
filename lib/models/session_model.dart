// To parse this JSON data, do
//
//     final session = sessionFromJson(jsonString);

import 'dart:convert';

Session sessionFromJson(String str) => Session.fromJson(json.decode(str));

String sessionToJson(Session data) => json.encode(data.toJson());

class Session {
  Session({
    required this.isLoggedIn,
    this.id,
    this.lastAccess,
    required this.user,
    required this.userId,
    required this.sessionId,
  });
  bool isLoggedIn;
  String? id;
  String? lastAccess;
  User? user;
  String userId;
  String sessionId;

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: json[" _id"],
        lastAccess: json["lastAccess"],
        user: User.fromJson(json[" user"]),
        userId: json[" userId"],
        sessionId: json[" session_id"],
        isLoggedIn: json[" isLoggedIn"],
      );

  Map<String, dynamic> toJson() => {
        " _id": id,
        "lastAccess": lastAccess,
        " user": user?.toJson(),
        " userId": userId,
        " session_id": sessionId,
        "isLoggedIn": isLoggedIn,
      };
}

class User {
  User({
    this.username,
    this.email,
  });

  String? username;
  String? email;

  factory User.fromJson(Map<String, dynamic> json) => User(
        username: json[" username"],
        email: json[" email"],
      );

  Map<String, dynamic> toJson() => {
        " username": username,
        " email": email,
      };
}
