import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

import '../models/movie_model.dart';
import '../models/movie_page_data.dart';
import '../models/search_category.dart';
import '../services/movie_api_service.dart';

class MainPageDataController extends StateNotifier<MainPageData> {
  MainPageDataController([MainPageData? state])
      : super(state ?? MainPageData.inital()) {
    getMovies();
  }

  final MovieApiService _movieService = GetIt.instance.get<MovieApiService>();

  Future<void> getMovies() async {
    try {
      List<Movie>? _movies = [];

      if (state.searchText!.isEmpty) {
        if (state.searchCategory == SearchCategory.all) {
          _movies = await (_movieService.getPopularMovies(page: state.page));
        } else {
          _movies = await (_movieService.getUpcomingMovies(page: state.page));
        }
      } else {
        _movies = await (_movieService.searchMovies(state.searchText));
      }
      if (state.searchText == "") {
        state = state.copyWith(
            movies: [...state.movies!, ..._movies!],
            page: state.page,
            searchText: "");
      } else {
        state = state.copyWith(
            movies: [...state.movies!, ..._movies!], page: state.page! + 1);
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  void updateSearchCategory(String? _category) {
    try {
      state = state.copyWith(
          movies: [], page: 1, searchCategory: _category, searchText: '');
      getMovies();
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  void updateTextSearch(String _searchText) {
    try {
      state = state.copyWith(
        movies: [],
        page: 1,
        searchCategory: SearchCategory.none,
        searchText: _searchText,
      );
      getMovies();
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  void clearTextSearch() {
    try {
      state = state.copyWith(
        movies: [],
        page: 1,
        searchCategory: SearchCategory.none,
        searchText: "",
      );
      getMovies();
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }
}
