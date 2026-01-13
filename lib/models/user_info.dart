// To parse this JSON data, do
//
//     final userInfo = userInfoFromJson(jsonString);

import 'dart:convert';

UserInfo userInfoFromJson(String str) => UserInfo.fromJson(json.decode(str));

String userInfoToJson(UserInfo data) => json.encode(data.toJson());

class UserInfo {
  UserInfo({
    this.user,
  });

  User? user;

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "user": user == null ? null : user?.toJson(),
      };
}

class User {
  User({
    this.id,
    this.username,
    this.firstname,
    this.lastname,
    this.fullname,
    this.email,
    this.about,
    this.dateOfBirth,
    this.gender,
    this.contact,
    this.role,
    this.profileImage,
    this.coverImage,
    this.followers,
    this.following,
    this.verifiedAccount,
    this.preferredGenre,
    this.accountType,
    this.purchases,
    this.subscriptions,
  });

  String? id;
  String? username;
  String? firstname;
  String? lastname;
  String? fullname;
  String? email;
  String? about;
  String? dateOfBirth;
  String? gender;
  String? contact;
  String? role;
  String? profileImage;
  String? coverImage;
  int? followers;
  int? following;
  bool? verifiedAccount;
  dynamic preferredGenre;
  String? accountType;
  List<dynamic>? purchases;
  List<dynamic>? subscriptions;

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["_id"],
        username: json["username"],
        firstname: json["firstname"],
        lastname: json["lastname"],
        fullname: json["fullname"],
        email: json["email"],
        about: json["about"],
        dateOfBirth:
            json["date_of_birth"],
        gender: json["gender"],
        contact: json["contact"],
        role: json["role"],
        profileImage:
            json["profile_image"],
        coverImage: json["cover_image"],
        followers: json["followers"],
        following: json["following"],
        verifiedAccount:
            json["verified_account"],
        preferredGenre: json["preferred_genre"],
        accountType: json["account_type"],
        purchases: json["purchases"] == null
            ? null
            : List<dynamic>.from(json["purchases"].map((x) => x)),
        subscriptions: json["subscriptions"] == null
            ? null
            : List<dynamic>.from(json["subscriptions"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "username": username,
        "firstname": firstname,
        "lastname": lastname,
        "fullname": fullname,
        "email": email,
        "about": about,
        "date_of_birth": dateOfBirth,
        "gender": gender,
        "contact": contact,
        "role": role,
        "profile_image": profileImage,
        "cover_image": coverImage,
        "followers": followers,
        "following": following,
        "verified_account": verifiedAccount,
        "preferred_genre": preferredGenre,
        "account_type": accountType,
        "purchases": purchases == null
            ? null
            : List<dynamic>.from(purchases!.map((x) => x)),
        "subscriptions": subscriptions == null
            ? null
            : List<dynamic>.from(subscriptions!.map((x) => x)),
      };
}
