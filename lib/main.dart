import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:TanthaCinema/services/global.dart';
import 'package:TanthaCinema/views/authentication/register_email.dart';
import 'package:TanthaCinema/views/drawer/my_profile.dart';
import 'package:TanthaCinema/views/screens/splash_screen.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'models/movie_model.dart';
import 'views/authentication/sign_in_with_phone.dart';
import 'views/screens/welcome.dart';

// const Map<String, String> UNIT_ID = kReleaseMode
//     ? {
//         'ios': 'ca-app-pub-1717339431493488/9172688210',
//         'android': 'ca-app-pub-1717339431493488/7152669232',
//       }
//     : {
//         'ios': 'ca-app-pub-1717339431493488/9172688210',
//         'android': 'ca-app-pub-1717339431493488/7152669232',
//       };
Dio dio = Dio();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  WakelockPlus.enable();
  //Paint.enableDithering = true;
  await dotenv.load(fileName: '.env');
  await Hive.initFlutter();
  Hive.registerAdapter(DurationAdapter());
  Hive.registerAdapter(MovieAdapter());
  await openHiveBox('settings');
  await openHiveBox('Movies');
  await openHiveBox('downloads');
  await openHiveBox('Favorite Songs');
  await openHiveBox('cache', limit: true);
  await openHiveBox('movie last seen', limit: true);
  await openHiveBox('continue watching', limit: true);
  MobileAds.instance.initialize();
  sharedPreferences = await SharedPreferences.getInstance();
  termsNCondition =
      await rootBundle.loadString('assets/termsAndConditions.txt');
  privacyPolicy = await rootBundle.loadString('assets/privacyPolicy.txt');

  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class DurationAdapter extends TypeAdapter<Duration> {
  @override
  final int typeId = 2; // or whatever free id you have

  @override
  Duration read(BinaryReader reader) {
    return Duration(seconds: reader.read());
  }

  @override
  void write(BinaryWriter writer, Duration obj) {
    writer.write(obj.inSeconds);
  }
}

Future<void> openHiveBox(String boxName, {bool limit = false}) async {
  final box = await Hive.openBox(boxName).onError((error, stackTrace) async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final String dirPath = dir.path;
    File dbFile = File('$dirPath/$boxName.hive');
    File lockFile = File('$dirPath/$boxName.lock');
    await dbFile.delete();
    await lockFile.delete();
    await Hive.openBox(boxName);
    throw 'Failed to open $boxName Box\nError: $error';
  });
  // clear box if it grows large
  if (limit && box.length > 500) {
    box.clear();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  void enableScreenCapture() async {
    await ScreenProtector.preventScreenshotOn();
    if (Platform.isIOS) {
      await ScreenProtector.protectDataLeakageWithBlur();
    } else if (Platform.isAndroid) {
      await ScreenProtector.protectDataLeakageOn();
    }
  }

  @override
  void initState() {
    if (!kIsWeb) enableScreenCapture();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: backgroundColor,
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: 'splash',
      title: 'tantha cinema',
      routes: {
        'splash': (context) => const MySplashScreen(),
        'welcome': (context) => const WelcomePage(),
        'sign_up': (context) => const RegisterEmail(),
        'signup_with_phone': (context) => const SignInWithPhone(),
        'profile': (context) => const MyProfilePage(),
      },
    );
  }
}
