// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class SearchFilterChips extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;

  const SearchFilterChips(
      {super.key, required this.selectedFilter, required this.onFilterChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: ['All', 'Movies', 'TV Shows', 'Actors'].map((filter) {
          final isSelected = selectedFilter == filter;
          String label = filter;
          if (filter == 'All') {
            label = t.search.filters.all;
          } else if (filter == 'Movies')
            label = t.search.filters.movies;
          else if (filter == 'TV Shows')
            label = t.search.filters.tv_shows;
          else if (filter == 'Actors') label = t.search.filters.actors;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: FilterChip(
              label: Text(label),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onFilterChanged(filter),
            ),
          );
        }).toList(),
      ),
    );
  }
}
