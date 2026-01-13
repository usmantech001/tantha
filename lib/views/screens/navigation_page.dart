import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../../models/movie_model.dart';
import '../../services/global.dart';
import 'drawer.dart';
import 'home_page.dart';
import 'movies_page.dart';
import 'movie_search.dart';
import 'my_favorites.dart';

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
    _controller = PersistentTabController(initialIndex: 0);
  }

  List<Widget> _screens() => [
        HomePage(movies: widget.moviesModel),
        const MoviesPage(),
        const MovieSearch(),
      ];

  List<PersistentBottomNavBarItem> _items() => [
        PersistentBottomNavBarItem(
          icon: const Icon(Icons.home),
          title: "Home",
          activeColorPrimary: tanthaRed,
          inactiveColorPrimary: Colors.white,
        ),
        PersistentBottomNavBarItem(
          icon: const Icon(Icons.theaters),
          title: "Movies",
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

  Future<bool> _onBackPressed() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Exit App"),
        content: const Text("Do you really want to close the app?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => SystemNavigator.pop(),
            child: const Text("Exit"),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onBackPressed,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          centerTitle: true,
          title: Text(
            "Tantha",
            style: TextStyle(
              fontSize: 32,
              fontFamily: "Pacifico",
              color: tanthaRed,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.favorite_border,
                color: tanthaRed,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MyFavorites(),
                  ),
                );
              },
            ),
          ],
        ),
        drawer: const MyDrawer(),
        body: PersistentTabView(
          context,
          controller: _controller,
          screens: _screens(),
          items: _items(),
          backgroundColor: Colors.black,
          handleAndroidBackButtonPress: false, // handled by WillPopScope
          resizeToAvoidBottomInset: true,
          navBarHeight: kBottomNavigationBarHeight,
          decoration: const NavBarDecoration(
            colorBehindNavBar: Colors.black,
          ),
          navBarStyle: NavBarStyle.style1,
        ),
      ),
    );
  }
}
