import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:TanthaCinema/views/landing_page/home_page.dart';
import 'package:TanthaCinema/views/landing_page/movies_page.dart';
import 'package:TanthaCinema/views/landing_page/movie_search.dart';
import 'package:TanthaCinema/views/landing_page/my_favorites.dart';
import 'package:TanthaCinema/views/drawer/drawer.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';

class NavigationPage extends StatefulWidget {
  final List<Movie>? moviesModel;

  const NavigationPage({
    Key? key,
    this.moviesModel,
  }) : super(key: key);

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  late final PersistentTabController _controller;

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    _controller = PersistentTabController(initialIndex: 0);
  }

  /* -------------------- SCREENS -------------------- */

  List<Widget> _buildScreens() {
    return [
      HomePage(movies: widget.moviesModel),
      const MoviesPage(),
      const MovieSearch(),
    ];
  }

  /* -------------------- NAV ITEMS -------------------- */

  List<PersistentBottomNavBarItem> _navBarsItems() {
    return [
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.home),
        title: "Home",
        activeColorPrimary: tanthaRed,
        inactiveColorPrimary: Colors.white,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.theaters),
        title: "Movie",
        activeColorPrimary: tanthaRed,
        inactiveColorPrimary: Colors.white,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.search),
        title: "Search",
        activeColorPrimary: tanthaRed,
        inactiveColorPrimary: Colors.white,
      ),
    ];
  }

  /* -------------------- BACK PRESS -------------------- */

  Future<bool> _onBackPressed(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Really?',
            style: TextStyle(fontFamily: "GothamMedium", fontSize: 16),
          ),
          content: const Text(
            'Do you want to close the app?',
            style: TextStyle(fontFamily: "GothamMedium", fontSize: 12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'No',
                style: TextStyle(fontFamily: "GothamMedium"),
              ),
            ),
            TextButton(
              onPressed: () {
                WakelockPlus.disable();
                SystemNavigator.pop();
              },
              child: const Text(
                'Yes',
                style: TextStyle(fontFamily: "GothamMedium"),
              ),
            ),
          ],
        );
      },
    );

    return shouldExit ?? false;
  }

  /* -------------------- UI -------------------- */

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _onBackPressed(context),
      child: Scaffold(
        drawer: const MyDrawer(),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(color: tanthaRed),
          title: Text(
            "Tantha Cinema",
            style: TextStyle(
              fontSize: 28,
              fontFamily: "Pacifico",
              color: tanthaRed,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.favorite_border_outlined,
                color: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const MyFavorites(),
                  ),
                );
              },
            ),
          ],
        ),
        body: PersistentTabView(
          context,
          controller: _controller,
          screens: _buildScreens(),
          items: _navBarsItems(),
          backgroundColor: Colors.black54,
          handleAndroidBackButtonPress: true,
          stateManagement: true,
          decoration: NavBarDecoration(
            colorBehindNavBar: Colors.black54,
            borderRadius: BorderRadius.circular(0),
          ),
          navBarStyle: NavBarStyle.style1,
        ),
      ),
    );
  }
}
