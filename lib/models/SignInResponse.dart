/// session : {"cookie":{"originalMaxAge":2592000000,"expires":"2022-07-30T07:26:01.088Z","httpOnly":true,"path":"/"},"isLoggedIn":true,"user":{"_id":"62bd49304aa30479aa335c53","username":"sirobcorp","email":"sirobcorpworld@gmail.com","fullname":"sirob corp"},"userId":"62bd49304aa30479aa335c53","session_id":"a605d50d-1bec-43e7-8ee6-85b05b0e73c3"}
/// status : 200

class SignInResponse {
  SignInResponse({
    this.session,
    this.status,
    this.error,
    this.userId,
    this.msg,
  });

  SignInResponse.fromJson(dynamic json) {
    session =
        json['session'] != null ? Session.fromJson(json['session']) : null;
    status = json['status'];
    error = json['error'];
    userId = json['userId'];
    msg = json['msg'];
  }
  Session? session;
  int? status;
  String? error;
  String? userId;
  String? msg;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (session != null) {
      map['session'] = session?.toJson();
    }
    map['status'] = status;
    map['userId'] = userId;
    map['error'] = error;
    map['msg'] = msg;

    return map;
  }
}

/// cookie : {"originalMaxAge":2592000000,"expires":"2022-07-30T07:26:01.088Z","httpOnly":true,"path":"/"}
/// isLoggedIn : true
/// user : {"_id":"62bd49304aa30479aa335c53","username":"sirobcorp","email":"sirobcorpworld@gmail.com","fullname":"sirob corp"}
/// userId : "62bd49304aa30479aa335c53"
/// session_id : "a605d50d-1bec-43e7-8ee6-85b05b0e73c3"

class Session {
  Session({
    this.cookie,
    this.isLoggedIn,
    this.user,
    this.userId,
    this.sessionId,
  });

  Session.fromJson(dynamic json) {
    cookie = json['cookie'] != null ? Cookie.fromJson(json['cookie']) : null;
    isLoggedIn = json['isLoggedIn'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    userId = json['userId'];
    sessionId = json['session_id'];
  }
  Cookie? cookie;
  bool? isLoggedIn;
  User? user;
  String? userId;
  String? sessionId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (cookie != null) {
      map['cookie'] = cookie?.toJson();
    }
    map['isLoggedIn'] = isLoggedIn;
    if (user != null) {
      map['user'] = user?.toJson();
    }
    map['userId'] = userId;
    map['session_id'] = sessionId;
    return map;
  }
}

/// _id : "62bd49304aa30479aa335c53"
/// username : "sirobcorp"
/// email : "sirobcorpworld@gmail.com"
/// fullname : "sirob corp"

class User {
  User({
    this.id,
    this.username,
    this.email,
    this.fullname,
    this.profileImg,
    this.coverImg,
  });

  User.fromJson(dynamic json) {
    id = json['_id'];
    username = json['username'];
    email = json['email'];
    fullname = json['fullname'];
    profileImg = json['profile_img'];
    coverImg = json['cover_img'];
  }
  String? id;
  String? username;
  String? email;
  String? fullname;
  String? profileImg;
  String? coverImg;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['_id'] = id;
    map['username'] = username;
    map['email'] = email;
    map['fullname'] = fullname;
    map['profile_img'] = profileImg;
    map['cover_img'] = coverImg;
    return map;
  }
}

/// originalMaxAge : 2592000000
/// expires : "2022-07-30T07:26:01.088Z"
/// httpOnly : true
/// path : "/"

class Cookie {
  Cookie({
    this.originalMaxAge,
    this.expires,
    this.httpOnly,
    this.path,
  });

  Cookie.fromJson(dynamic json) {
    originalMaxAge = json['originalMaxAge'];
    expires = json['expires'];
    httpOnly = json['httpOnly'];
    path = json['path'];
  }
  int? originalMaxAge;
  String? expires;
  bool? httpOnly;
  String? path;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['originalMaxAge'] = originalMaxAge;
    map['expires'] = expires;
    map['httpOnly'] = httpOnly;
    map['path'] = path;
    return map;
  }
}
