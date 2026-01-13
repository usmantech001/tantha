import 'package:flutter/material.dart';

import '../models/movie_model.dart';
import '../widgets/buy_movie.dart';
import '../views/landing_page/my_movie_page.dart';
import '../services/global.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final int index;

  const MovieCard({
    super.key,
    required this.movie,
    required this.index,
  });

  bool _isPurchased() {
    return userBuyMovies?.any((m) => m.id == movie.id) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final bool purchased = _isPurchased();

    final double cardWidth = MediaQuery.of(context).size.width * 0.52;
    final double cardHeight = MediaQuery.of(context).size.height * 0.20;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            if (purchased) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MyMoviePage(movie: movie),
                ),
              );
            } else {
              showDialog(
                context: context,
                builder: (_) => BuyMovie(movie: movie),
              );
            }
          },
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              width: cardWidth,
              height: cardHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: AssetImage(movie.lgThumbnail ?? ''),
                  fit: BoxFit.cover,
                ),
              ),
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: purchased
                      ? Colors.green.withOpacity(0.85)
                      : Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  purchased ? "PLAY" : "BUY",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: cardWidth,
          child: Text(
            movie.movieTitle ?? "",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
