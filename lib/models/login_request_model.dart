class LoginRequestModel {
  LoginRequestModel({
    this.phone,
    this.password,
    this.country_code,
    this.otp,
    this.user_id,
    this.new_password,
    this.token_id,
    this.userId,
    this.email,
    this.username,
    this.year,
    this.month,
    this.day,
    this.confirm_password,
    this.otp_id,
    this.transaction_id,
    this.transaction_datetime,
    this.movie_id,
    this.movieId,
    this.datetime,
    this.mobile,
    this.lastname,
    this.firstname,
    this.gender,
    this.countrycode,
  });
  String? username;
  String? confirm_password;
  String? phone;
  String? password;
  String? country_code;
  String? otp;
  String? otp_id;
  String? new_password;
  String? user_id;
  String? token_id;
  String? userId;
  String? email;
  String? day;
  String? month;
  String? year;
  String? transaction_id;
  DateTime? transaction_datetime;
  String? movie_id;
  String? movieId;
  DateTime? datetime;
  String? firstname;
  String? lastname;
  String? mobile;
  String? gender;
  String? countrycode;

  LoginRequestModel.fromJson(Map<String, dynamic> json) {
    otp = json['otp'];
    countrycode = json['countrycode'];
    gender = json['gender'];
    mobile = json['mobile'];
    lastname = json['lastname'];
    firstname = json['firstname'];
    movie_id = json['movie_id'];
    transaction_datetime = DateTime.parse(json['transaction_datetime']);
    transaction_id = json['transaction_id'];
    otp_id = json['otp_id'];
    username = json['username'];
    confirm_password = json['confirm_password'];
    day = json['day'];
    month = json['month'];
    year = json['year'];
    email = json['email'];
    userId = json['userId'];
    token_id = json['token_id'];
    user_id = json['user_id'];
    new_password = json['new_password'];
    phone = json['phone'];
    password = json['password'];
    country_code = json['country_code'];
    movieId = json['movieId'];
    datetime = DateTime.parse(json['datetime']);
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['otp'] = otp;
    _data['countrycode'] = countrycode;
    _data['gender'] = gender;
    _data['mobile'] = mobile;
    _data['lastname'] = lastname;
    _data['firstname'] = firstname;
    _data['movie_id'] = movie_id;
    _data['transaction_datetime'] = transaction_datetime?.toIso8601String();
    _data['transaction_id'] = transaction_id;
    _data['otp_id'] = otp_id;
    _data['username'] = username;
    _data['confirm_password'] = confirm_password;
    _data['day'] = day;
    _data['month'] = month;
    _data['year'] = year;
    _data['email'] = email;
    _data['userId'] = userId;
    _data['token_id'] = token_id;
    _data['user_id'] = user_id;
    _data['new_password'] = new_password;
    _data['phone'] = phone;
    _data['password'] = password;
    _data['country_code'] = country_code;
    _data['movieId'] = movieId;
    _data['datetime'] = datetime?.toIso8601String();
    return _data;
  }
}
