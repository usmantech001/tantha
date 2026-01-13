import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hive/hive.dart';
//import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:TanthaCinema/services/movie_api_service.dart';
import 'package:TanthaCinema/views/landing_page/my_movie_page.dart';
import 'package:TanthaCinema/widgets/successDialog.dart';
import 'package:http/http.dart' as http;

import '../models/login_request_model.dart';
import '../models/movie_model.dart';
import '../services/global.dart';
import '../services/user_api_service.dart';

class RentMovie extends StatefulWidget {
  final Movie? movie;
  const RentMovie({Key? key, this.movie}) : super(key: key);

  @override
  State<RentMovie> createState() => _RentMovieState();
}

class _RentMovieState extends State<RentMovie> {
  double? height;
  //late Razorpay _razorpay;
  @override
  initState() {
    // _razorpay = Razorpay();
    // _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    // _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    // _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    super.dispose();
    // _razorpay.clear();
  }

  void rentMovie() async {
    var options = {
      'key': 'rzp_test_BXgprUTDCnj4Ez',
      'amount': widget.movie!.rent_price! * 100,
      'name': 'tantha cinema',
      'description': widget.movie!.movieTitle!,
      'prefill': {
        'contact': '916009240091',
        'email': 'support@tanthaentertainment.com'
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      // _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: e');
    }
  }

  // ############ CashFree Payment Start ########
  Future<Map<String, dynamic>> startCashFreePayment() async {
    Map<String, String> status = {};
    String username = sharedPreferences!.getString('username')!;
    String user = username.replaceRange(0, 3, '');
    if (user.length != 10) {
      user = '9999999999';
    }
    print('UserName : $user');
    String? userId = sharedPreferences?.getString('userId');
    //var res = await http.post(Uri.parse('https://api.cashfree.com/pg/orders'),
      String api = kDebugMode? 'https://sandbox.cashfree.com/pg/orders': 'https://api.cashfree.com/pg/orders';
      
      String SANDBOX_PAYMENT_CLIENT_ID=  dotenv.env['SANDBOX_PAYMENT_CLIENT_ID']??"";
      String SANDBOX_PAYMENT_CLIENT_SECRET=  dotenv.env['SANDBOX_PAYMENT_CLIENT_SECRET']??"";
      String PRODUCTION_PAYMENT_CLIENT_ID=  dotenv.env['PRODUCTION_PAYMENT_CLIENT_ID']??"";
      String PRODUCTION_PAYMENT_CLIENT_SECRET=  dotenv.env['PRODUCTION_PAYMENT_CLIENT_SECRET']??"";


      final headers= kDebugMode?{
         'Content-Type': 'application/json',
          'x-client-id': SANDBOX_PAYMENT_CLIENT_ID,
          'x-client-secret': SANDBOX_PAYMENT_CLIENT_SECRET,
          'x-api-version': '2023-08-01',
      } : {
         'Content-Type': 'application/json',
          'x-client-id': PRODUCTION_PAYMENT_CLIENT_ID,
          'x-client-secret':PRODUCTION_PAYMENT_CLIENT_SECRET,
          'x-api-version': '2023-08-01',
      };
    var res = await http.post(Uri.parse(api),
       
        headers: headers,
        body: jsonEncode({
          "order_amount": widget.movie!.rent_price,
          "order_currency": "INR",
          "customer_details": {
            "customer_id": "$userId",
            "customer_name": "$user",
            "customer_email": "$user@gmail.com",
            "customer_phone": "+91$user"
          },
          "order_meta": {
            "return_url":
                "https://webhook.site/96b47a5f-34b7-45f3-93b2-4d5de58a86ad",
          }
        }));
    print(res.body);

    if (res.statusCode == 200) {
      print('#################### Response############');
      print(res.body);
      var response = jsonDecode(res.body);
      String order_id = response['order_id'];
      String session_id = response['payment_session_id'];
      //Start payment intent
      try {
        var session = CFSessionBuilder()
            .setEnvironment(CFEnvironment.PRODUCTION)
            .setOrderId(order_id)
            .setPaymentSessionId(session_id)
            .build();
        var cfWebCheckout =
            CFWebCheckoutPaymentBuilder().setSession(session).build();
        var cfPaymentGateway = CFPaymentGatewayService();
        cfPaymentGateway.setCallback((p0) async {
          LoginRequestModel model = LoginRequestModel(
            user_id: sharedPreferences?.getString("userId"),
            movie_id: widget.movie?.id,
            transaction_id: order_id,
            transaction_datetime: DateTime.now(),
          );
          await MovieApiService.rentMovie(model);
          List<Movie>? rentedMovies =
              await UserApiService.userRentMovies() ?? [];
          // Hive.box("Movies").put("userBuyMovies", widget.movie);
          for (var movie in rentedMovies) {
            userRentMovies?.add(movie);
          }

          print("Number of Rent movies are : ${userRentMovies?.length}");

          setState(() {
            userBuyMovies;
          });
          Navigator.pop(context);
          Navigator.pop(context);
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (c) => MyMoviePage(
                        movie: widget.movie,
                      )));

          showDialog(
              context: context,
              builder: (c) {
                return SuccessDialog(
                  title: widget.movie?.movieTitle,
                  paymentId: p0,
                  price: widget.movie?.sell_price,
                );
              });
        }, (p0, p1) {
          String? status = p0.getMessage();
          AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.cancel,
                      color: Colors.red,
                    ),
                    Text(
                      "Payment Failed. \nStatus: $status",
                      style: TextStyle(overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
            ),
          );
        });
        cfPaymentGateway.doPayment(cfWebCheckout);
      } on CFException catch (e) {
        if (kDebugMode) {
          print(e.message);
        }
      }

      if (kDebugMode) {
        print('*****************Order ID **************************');
      }
      if (kDebugMode) {
        print(status['ORDERID']);
      }
      return status;
    }

    return status;
  }

  // Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
  //   Fluttertoast.showToast(
  //       msg: "SUCCESS: ${response.paymentId!}", timeInSecForIosWeb: 4);
  //   LoginRequestModel model = LoginRequestModel(
  //     user_id: sharedPreferences?.getString("userId"),
  //     movie_id: widget.movie?.id,
  //     transaction_id: response.paymentId,
  //     transaction_datetime: DateTime.now(),
  //   );
  //   await MovieApiService.rentMovie(model);
  //   Navigator.pop(context);
  //   showDialog(
  //       context: context,
  //       builder: (c) {
  //         return SuccessDialog(
  //           title: widget.movie?.movieTitle,
  //           paymentId: response.paymentId,
  //           price: widget.movie?.rent_price,
  //         );
  //       });
  //   userRentMovies = await UserApiService.userRentMovies() ?? [];
  //   Hive.box("Movies").put("userRentMovies", widget.movie);
  //   setState(() {
  //     userRentMovies;
  //   });
  // }

  // void _handlePaymentError(PaymentFailureResponse response) {
  //   Fluttertoast.showToast(
  //       msg: "ERROR: ${response.code} - ${response.message!}",
  //       timeInSecForIosWeb: 4);
  // }

  // void _handleExternalWallet(ExternalWalletResponse response) {
  //   Fluttertoast.showToast(
  //       msg: "EXTERNAL_WALLET: ${response.walletName!}", timeInSecForIosWeb: 4);
  // }

  @override
  Widget build(BuildContext context) {
    height = MediaQuery.of(context).size.height;
    return AlertDialog(
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20.0))),
      insetPadding:
          EdgeInsets.symmetric(vertical: height! * 0.15, horizontal: 0),
      content: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6,
          width: MediaQuery.of(context).size.width * 0.7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(width: 1, color: Colors.black12),
            gradient: LinearGradient(
                begin: FractionalOffset.topLeft,
                end: FractionalOffset.bottomRight,
                colors: [
                  tanthaRed.withOpacity(0.5),
                  tanthaRed.withOpacity(0.8),
                ],
                stops: const [
                  0,
                  0.8,
                ]),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  "Rent Movie",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontFamily: "GothamBold"),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 8, 0, 0),
                alignment: Alignment.topLeft,
                child: Text(
                  "₹ ${widget.movie?.rent_price}",
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w600),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(15, 8, 0, 0),
                alignment: Alignment.topLeft,
                child: Text(
                  " ${widget.movie?.movieTitle}",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              const ListTile(
                visualDensity: VisualDensity(vertical: -4),
                minLeadingWidth: 10,
                leading: Icon(
                  Icons.check_circle,
                  size: 16,
                ),
                title: Text("No Subscription needed"),
              ),
              const ListTile(
                visualDensity: VisualDensity(vertical: -4),
                minLeadingWidth: 10,
                leading: Icon(
                  Icons.check_circle,
                  size: 16,
                ),
                title: Text("One time payment"),
              ),
              const ListTile(
                visualDensity: VisualDensity(vertical: -4),
                minLeadingWidth: 10,
                leading: Icon(
                  Icons.check_circle,
                  size: 16,
                ),
                title: Text("Stream :  Unlimited"),
              ),
              const ListTile(
                visualDensity: VisualDensity(vertical: -4),
                minLeadingWidth: 10,
                leading: Icon(
                  Icons.check_circle,
                  size: 16,
                ),
                title: Text("Validity :  7 days"),
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: startCashFreePayment,
                    child: Container(
                      height: 25,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(width: 1, color: Colors.white60),
                      ),
                      child: const Center(
                        child: Text("Rent",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 25,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(width: 1, color: Colors.white60),
                      ),
                      child: const Center(
                        child: Text("Close",
                            style: TextStyle(
                              color: Colors.white,
                            )),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
