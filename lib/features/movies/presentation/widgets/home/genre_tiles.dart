import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/row_header.dart';

String? genreName(int id) => switch (id) {
      28 => t.genres.g_28,
      12 => t.genres.g_12,
      16 => t.genres.g_16,
      35 => t.genres.g_35,
      80 => t.genres.g_80,
      18 => t.genres.g_18,
      27 => t.genres.g_27,
      9648 => t.genres.g_9648,
      10749 => t.genres.g_10749,
      878 => t.genres.g_878,
      53 => t.genres.g_53,
      10759 => t.genres_tv.g_10759,
      10765 => t.genres_tv.g_10765,
      _ => null,
    };

const _action = (Color(0xFF7A1F2B), Color(0xFFD7263D));
const _adventure = (Color(0xFF7A4320), Color(0xFFD98A3D));
const _animation = (Color(0xFF5B3A99), Color(0xFFC77DCA));
const _comedy = (Color(0xFFA4481F), Color(0xFFE8913A));
const _crime = (Color(0xFF2A1E10), Color(0xFF7D5F33));
const _drama = (Color(0xFF0F3434), Color(0xFF2F7F76));
const _horror = (Color(0xFF14121C), Color(0xFF4A3F6B));
const _mystery = (Color(0xFF0E1C3A), Color(0xFF3B5C9A));
const _romance = (Color(0xFF5A1F3A), Color(0xFFC2507A));
const _sciFi = (Color(0xFF120F3A), Color(0xFF5B4BD6));
const _thriller = (Color(0xFF22040A), Color(0xFF8A1A2A));

// TMDB numbers some TV genres differently and has no TV horror, romance or thriller.
const _movieGenres = {
  28: _action,
  12: _adventure,
  16: _animation,
  35: _comedy,
  80: _crime,
  18: _drama,
  27: _horror,
  9648: _mystery,
  10749: _romance,
  878: _sciFi,
  53: _thriller,
};
const _tvGenres = {
  10759: _action,
  16: _animation,
  35: _comedy,
  80: _crime,
  18: _drama,
  9648: _mystery,
  10765: _sciFi,
};

/// Colour tiles that open every title of a genre.
class GenreTiles extends StatelessWidget {
  final bool tv;
  const GenreTiles({super.key, required this.tv});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final genres = (tv ? _tvGenres : _movieGenres).entries.toList();
    return Column(
      children: [
        RowHeader(title: t.home.browse_by_genre),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: genres.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final MapEntry(key: id, value: (dark, light)) = genres[i];
              final name = genreName(id)!;
              return PressScale(
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: () => context.push(
                        '/see-all/${Uri.encodeComponent('/discover/${tv ? 'tv' : 'movie'}?with_genres=$id')}',
                        extra: name),
                    child: Container(
                      width: 150,
                      padding: const EdgeInsets.all(14),
                      alignment: AlignmentDirectional.bottomStart,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [dark, light],
                        ),
                      ),
                      child: Text(name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              height: 1.2)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
