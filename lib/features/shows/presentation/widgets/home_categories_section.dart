import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/features/movies/presentation/widgets/category_row.dart';

class ShowHomeCategoriesSection extends StatelessWidget {
  final ApiClient apiClient;

  const ShowHomeCategoriesSection({super.key, required this.apiClient});

  @override
  Widget build(BuildContext context) {
    final titles = [
      t.tv.top_rated,
      t.tv.popular,
      t.tv.airing_today,
      t.tv.on_the_air,
      t.tv.action,
      t.tv.sci_fi_fantasy,
      t.tv.drama,
      t.tv.comedy,
      t.tv.mystery,
      t.tv.animation,
      t.tv.reality,
    ];

    final endpoints = [
      '/tv/top_rated',
      '/tv/popular',
      '/tv/airing_today',
      '/tv/on_the_air',
      '/discover/tv?with_genres=10759',
      '/discover/tv?with_genres=10765',
      '/discover/tv?with_genres=18',
      '/discover/tv?with_genres=35',
      '/discover/tv?with_genres=9648',
      '/discover/tv?with_genres=16',
      '/discover/tv?with_genres=10764',
    ];
    // Sliver: rows build (and fetch) only when scrolled near the screen.
    return SliverList.builder(
      itemCount: titles.length,
      itemBuilder: (_, i) => CategoryRow(
          key: ValueKey(endpoints[i]),
          apiClient: apiClient,
          title: titles[i],
          endpoint: endpoints[i]),
    );
  }
}
