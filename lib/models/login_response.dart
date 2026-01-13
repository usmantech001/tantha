// To parse this JSON data, do
//
//     final loginResponse = loginResponseFromJson(jsonString);

import 'dart:convert';

import 'package:TanthaCinema/models/user_model.dart';

LoginResponse loginResponseFromJson(String str) =>
    LoginResponse.fromJson(json.decode(str));

String loginResponseToJson(LoginResponse data) => json.encode(data.toJson());

class LoginResponse {
  LoginResponse({
    this.session,
    this.status,
    this.userId,
    this.error,
    this.otp,
    this.otp_id,
    this.email,
    this.phone,
    this.user_id,
    this.msg,
    this.verification,
    this.token_id,
    this.auth,
    this.stream_count,
  });

  Session? session;
  String? error;
  String? userId;
  int? status;
  String? msg;
  String? verification;
  String? otp_id;
  String? auth;
  String? token_id;
  int? otp;
  String? user_id;
  String? phone;
  String? email;
  int? stream_count;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        session:
            json["session"] != null ? Session.fromJson(json["session"]) : null,
        status: json["status"],
        error: json["error"],
        userId: json["userId"],
        msg: json["msg"],
        verification: json["verification"],
        otp_id: json["otp_id"],
        auth: json["auth"],
        token_id: json["token_id"],
        otp: json["otp"],
        user_id: json["user_id"],
        phone: json["phone"],
        email: json["email"],
        stream_count: json["stream_count"],
      );

  Map<String, dynamic> toJson() => {
        "session": session?.toJson(),
        "status": status,
        "userId": userId,
        "error": error,
        "msg": msg,
        "verification": verification,
        "otp_id": otp_id,
        "auth": auth,
        "token_id": token_id,
        "otp": otp,
        "user_id": user_id,
        "phone": phone,
        "email": email,
        "stream_count": stream_count,
      };
}

class Session {
  Session({
    this.cookie,
    this.isLoggedIn,
    this.user,
    this.userId,
    this.sessionId,
  });

  Cookie? cookie;
  bool? isLoggedIn;
  User? user;
  String? userId;
  String? sessionId;

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        cookie: Cookie.fromJson(json["cookie"]),
        isLoggedIn: json["isLoggedIn"],
        user: User.fromJson(json["user"]),
        userId: json["userId"],
        sessionId: json["session_id"],
      );

  Map<String, dynamic> toJson() => {
        "cookie": cookie?.toJson(),
        "isLoggedIn": isLoggedIn,
        "user": user?.toJson(),
        "userId": userId,
        "session_id": sessionId,
      };
}

class Cookie {
  Cookie({
    this.originalMaxAge,
    this.expires,
    this.secure,
    this.httpOnly,
    this.domain,
    this.path,
    this.sameSite,
  });

  int? originalMaxAge;
  DateTime? expires;
  dynamic secure;
  bool? httpOnly;
  dynamic domain;
  String? path;
  dynamic sameSite;

  factory Cookie.fromJson(Map<String, dynamic> json) => Cookie(
        originalMaxAge: json["originalMaxAge"],
        expires: DateTime.parse(json["expires"]),
        secure: json["secure"],
        httpOnly: json["httpOnly"],
        domain: json["domain"],
        path: json["path"],
        sameSite: json["sameSite"],
      );

  Map<String, dynamic> toJson() => {
        "originalMaxAge": originalMaxAge,
        "expires": expires?.toIso8601String(),
        "secure": secure,
        "httpOnly": httpOnly,
        "domain": domain,
        "path": path,
        "sameSite": sameSite,
      };
}

// class User {
//   User({
//     this.dateOfBirth,
//     this.contact,
//     this.images,
//     this.role,
//     this.tokenVerified,
//     this.phoneVerified,
//     this.verifiedAccount,
//     this.accountStatus,
//     this.accountType,
//     this.id,
//     this.firstname,
//     this.lastname,
//     this.username,
//     this.fullname,
//     this.email,
//     this.encryptedPassword,
//     this.gender,
//     this.verificationTokenCode,
//     this.verificationTokenCodeExpiration,
//     this.follower,
//     this.following,
//     this.subscriptions,
//     this.createdAt,
//     this.updatedAt,
//     this.v,
//   });
//
//   DateOfBirth? dateOfBirth;
//   Contact? contact;
//   Images? images;
//   String? role;
//   bool? tokenVerified;
//   bool? phoneVerified;
//   bool? verifiedAccount;
//   String? accountStatus;
//   String? accountType;
//   String? id;
//   String? firstname;
//   String? lastname;
//   String? username;
//   String? fullname;
//   String? email;
//   String? encryptedPassword;
//   String? gender;
//   String? verificationTokenCode;
//   DateTime? verificationTokenCodeExpiration;
//   List<dynamic>? follower;
//   List<dynamic>? following;
//   List<dynamic>? subscriptions;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//   int? v;
//
//   factory User.fromJson(Map<String, dynamic> json) => User(
//         dateOfBirth: DateOfBirth.fromJson(json["date_of_birth"]),
//         contact: Contact.fromJson(json["contact"]),
//         images: Images.fromJson(json["images"]),
//         role: json["role"],
//         tokenVerified: json["token_verified"],
//         phoneVerified: json["phone_verified"],
//         verifiedAccount: json["verified_account"],
//         accountStatus: json["account_status"],
//         accountType: json["account_type"],
//         id: json["_id"],
//         firstname: json["firstname"],
//         lastname: json["lastname"],
//         username: json["username"],
//         fullname: json["fullname"],
//         email: json["email"],
//         encryptedPassword: json["encrypted_password"],
//         gender: json["gender"],
//         verificationTokenCode: json["verification_token_code"],
//         verificationTokenCodeExpiration:
//             DateTime.parse(json["verification_token_code_expiration"]),
//         follower: List<dynamic>.from(json["follower"].map((x) => x)),
//         following: List<dynamic>.from(json["following"].map((x) => x)),
//         subscriptions: List<dynamic>.from(json["subscriptions"].map((x) => x)),
//         createdAt: DateTime.parse(json["createdAt"]),
//         updatedAt: DateTime.parse(json["updatedAt"]),
//         v: json["__v"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "date_of_birth": dateOfBirth?.toJson(),
//         "contact": contact?.toJson(),
//         "images": images?.toJson(),
//         "role": role,
//         "token_verified": tokenVerified,
//         "phone_verified": phoneVerified,
//         "verified_account": verifiedAccount,
//         "account_status": accountStatus,
//         "account_type": accountType,
//         "_id": id,
//         "firstname": firstname,
//         "lastname": lastname,
//         "username": username,
//         "fullname": fullname,
//         "email": email,
//         "encrypted_password": encryptedPassword,
//         "gender": gender,
//         "verification_token_code": verificationTokenCode,
//         "verification_token_code_expiration":
//             verificationTokenCodeExpiration?.toIso8601String(),
//         "follower": List<dynamic>.from(follower!.map((x) => x)),
//         "following": List<dynamic>.from(following!.map((x) => x)),
//         "subscriptions": List<dynamic>.from(subscriptions!.map((x) => x)),
//         "createdAt": createdAt?.toIso8601String(),
//         "updatedAt": updatedAt?.toIso8601String(),
//         "__v": v,
//       };
// }

// class Contact {
//   Contact({
//     this.countrycode,
//     this.number,
//     this.phone,
//   });
//
//   String? countrycode;
//   String? number;
//   String? phone;
//
//   factory Contact.fromJson(Map<String, dynamic> json) => Contact(
//         countrycode: json["countrycode"],
//         number: json["number"],
//         phone: json["phone"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "countrycode": countrycode,
//         "number": number,
//         "phone": phone,
//       };
// }
//
// class DateOfBirth {
//   DateOfBirth({
//     this.day,
//     this.month,
//     this.year,
//   });
//
//   int? day;
//   int? month;
//   int? year;
//
//   factory DateOfBirth.fromJson(Map<String, dynamic> json) => DateOfBirth(
//         day: json["day"],
//         month: json["month"],
//         year: json["year"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "day": day,
//         "month": month,
//         "year": year,
//       };
// }
//
// class Images {
//   Images({
//     this.profile,
//     this.cover,
//   });
//
//   Cover? profile;
//   Cover? cover;
//
//   factory Images.fromJson(Map<String, dynamic> json) => Images(
//         profile: Cover.fromJson(json["profile"]),
//         cover: Cover.fromJson(json["cover"]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "profile": profile?.toJson(),
//         "cover": cover?.toJson(),
//       };
// }
//
// class Cover {
//   Cover({
//     this.imageId,
//     this.imageFilename,
//   });
//
//   dynamic imageId;
//   dynamic imageFilename;
//
//   factory Cover.fromJson(Map<String, dynamic> json) => Cover(
//         imageId: json["image_id"],
//         imageFilename: json["image_filename"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "image_id": imageId,
//         "image_filename": imageFilename,
//       };
// }
