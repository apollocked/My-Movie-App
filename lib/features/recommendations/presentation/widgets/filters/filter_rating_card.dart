import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/recommendations/presentation/widgets/filters/filter_card.dart';
import 'package:my_movie/features/recommendations/presentation/widgets/filters/filter_section_header.dart';

class FilterRatingCard extends StatelessWidget {
  final double minRating;
  final double maxRating;
  final ValueChanged<RangeValues> onChanged;

  const FilterRatingCard({
    super.key,
    required this.minRating,
    required this.maxRating,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FilterCard(
      children: [
        FilterSectionHeader(
          icon: Icons.star_rounded,
          text: t.swipe.minimum_rating,
          trailing: '${minRating.toStringAsFixed(0)} - ${maxRating.toStringAsFixed(0)}',
        ),
        const SizedBox(height: 2),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
          ),
          child: RangeSlider(
            values: RangeValues(minRating, maxRating),
            min: 0,
            max: 10,
            divisions: 10,
            activeColor: theme.colorScheme.primary,
            inactiveColor: theme.colorScheme.outline,
            labels: RangeLabels(
              minRating.toStringAsFixed(0),
              maxRating.toStringAsFixed(0),
            ),
            onChanged: onChanged,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0',
                  style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.hintColor)),
              Text('${minRating.toStringAsFixed(0)} - ${maxRating.toStringAsFixed(0)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary)),
              Text('10',
                  style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.hintColor)),
            ],
          ),
        ),
      ],
    );
  }
}
