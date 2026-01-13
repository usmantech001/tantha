// To parse this JSON data, do
//
//     final signUpResponseModel = signUpResponseModelFromJson(jsonString);

import 'dart:convert';

SignUpResponseModel signUpResponseModelFromJson(String str) =>
    SignUpResponseModel.fromJson(json.decode(str));

String signUpResponseModelToJson(SignUpResponseModel data) =>
    json.encode(data.toJson());

class SignUpResponseModel {
  SignUpResponseModel({
    this.user_id,
    this.otp_id,
    this.msg,
    this.status,
    this.verification,
    this.error,
  });

  String? user_id;
  String? otp_id;
  String? msg;
  int? status;
  String? verification;
  List<Error>? error;

  factory SignUpResponseModel.fromJson(Map<String, dynamic> json) =>
      SignUpResponseModel(
        user_id: json["user_id"],
        otp_id: json["otp_id"],
        msg: json["msg"],
        status: json["status"],
        verification: json["verification"],
        error: json["error"] == null
            ? null
            : List<Error>.from(json["error"].map((x) => Error.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "user_id": user_id,
        "otp_id": otp_id,
        "msg": msg,
        "status": status,
        "verification": verification,
        "error": List<dynamic>.from(error!.map((x) => x.toJson())),
      };
}

class Error {
  Error({
    this.param,
    this.msg,
    this.status,
  });

  String? param;
  String? msg;
  int? status;

  factory Error.fromJson(Map<String, dynamic> json) => Error(
        param: json["param"],
        msg: json["msg"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "param": param,
        "msg": msg,
        "status": status,
      };
}
