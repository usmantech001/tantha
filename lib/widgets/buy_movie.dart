import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';

import 'package:hive/hive.dart';

import '../models/movie_model.dart';
import '../models/login_request_model.dart';
import '../services/movie_api_service.dart';
import '../services/user_api_service.dart';
import '../services/global.dart';

import '../views/landing_page/my_movie_page.dart';
import '../widgets/successDialog.dart';

class BuyMovie extends StatefulWidget {
  final Movie? movie;

  const BuyMovie({super.key, this.movie});

  @override
  State<BuyMovie> createState() => _BuyMovieState();
}

class _BuyMovieState extends State<BuyMovie> {
  double? height;
  bool _isProcessing = false;

  /// -------------------------
  /// CASHFREE PAYMENT
  /// -------------------------
  Future<void> startCashFreePayment() async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final username = sharedPreferences?.getString('username') ?? '';
      final userId = sharedPreferences?.getString('userId') ?? '';

      final phone = username.length >= 10
          ? username.substring(username.length - 10)
          : '9999999999';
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
      final orderID = "MOVIE_${DateTime.now().millisecondsSinceEpoch}";
      print('..the header is $headers');
      final res = await http.post(
        Uri.parse(api),
        headers: headers,
        body: jsonEncode({
          "order_id" : orderID,
          "order_amount": widget.movie?.sell_price ?? 0,
          "order_currency": "INR",
          "customer_details": {
            "customer_id": userId,
            "customer_name": phone,
            "customer_email": "$phone@gmail.com",
            "customer_phone": phone,
          }
        }),
      );

      if (res.statusCode != 200) {
        print(res.body);
        throw Exception("Order creation failed ${res.body}");
      }

      final data = jsonDecode(res.body);
      final orderId = data['order_id'];
      final sessionId = data['payment_session_id'];

      final session = CFSessionBuilder()
          .setEnvironment(kDebugMode? CFEnvironment.SANDBOX : CFEnvironment.PRODUCTION)
          .setOrderId(orderId)
          .setPaymentSessionId(sessionId)
          .build();

      final payment = CFWebCheckoutPaymentBuilder().setSession(session).build();

      CFPaymentGatewayService()
        ..setCallback(
          (paymentOrderId) async {
            await _onPaymentSuccess(orderId);
          },
          (error, _) {
            _showError(error.getMessage());
          },
        )
        ..doPayment(payment);
    } on CFException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(e.toString());
    } finally {
      _isProcessing = false;
    }
  }

  /// -------------------------
  /// PAYMENT SUCCESS
  /// -------------------------
  Future<void> _onPaymentSuccess(String orderId) async {
    await MovieApiService.buyMovie(
      LoginRequestModel(
        user_id: sharedPreferences?.getString("userId"),
        movie_id: widget.movie?.id,
        transaction_id: orderId,
        transaction_datetime: DateTime.now(),
      ),
    );

    userBuyMovies = await UserApiService.userBuyMovies() ?? [];
    Hive.box("Movies").put("userBuyMovies", userBuyMovies);

    if (!mounted) return;

    Navigator.of(context, rootNavigator: true).pop();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MyMoviePage(movie: widget.movie),
      ),
    );

    showDialog(
      context: context,
      builder: (_) => SuccessDialog(
        title: widget.movie?.movieTitle,
        paymentId: orderId,
        price: widget.movie?.sell_price,
      ),
    );
  }

  void _showError(String? message) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Payment Failed"),
        content: Text(message ?? "Something went wrong"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  /// -------------------------
  /// UI
  /// -------------------------
  @override
  Widget build(BuildContext context) {
    height = MediaQuery.of(context).size.height;

    return AlertDialog(
      backgroundColor: Colors.transparent,
      insetPadding:
          EdgeInsets.symmetric(vertical: height! * 0.15, horizontal: 0),
      content: Container(
        height: height! * 0.6,
        width: MediaQuery.of(context).size.width * 0.7,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              tanthaRed.withOpacity(0.6),
              tanthaRed.withOpacity(0.9),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Text(
              "Buy Movie",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              "₹ ${widget.movie?.sell_price}",
              style: const TextStyle(fontSize: 24),
            ),
            Text(
              widget.movie?.movieTitle ?? "",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 12),
            _feature("No Subscription needed"),
            _feature("One time payment"),
            _feature("Unlimited streaming"),
            _feature("Unlimited validity"),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: startCashFreePayment,
                  child: const Text("Buy"),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _feature(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text),
        ),
      ],
    );
  }
}
