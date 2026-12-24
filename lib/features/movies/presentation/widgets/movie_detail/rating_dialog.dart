import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/common/widgets/dialog_buttons.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_event.dart';
import '../../blocs/movie_bloc/movie_bloc.dart';
import '../../blocs/movie_bloc/movie_event.dart';

class RatingDialog extends StatefulWidget {
  final Movie movie;

  /// The rating given before, if any.
  final double? current;

  const RatingDialog({super.key, required this.movie, this.current});

  @override
  State<RatingDialog> createState() => _RatingDialogState();

  static void show(BuildContext context, Movie movie, {double? current}) {
    showDialog(
      context: context,
      builder: (context) => RatingDialog(movie: movie, current: current),
    );
  }
}

class _RatingDialogState extends State<RatingDialog> {
  late double _selectedRating =
      (widget.current ?? 5).roundToDouble().clamp(1, 10);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final number = theme.textTheme.displayMedium
        ?.copyWith(fontWeight: FontWeight.w800);
    return AlertDialog(
      title: Text(t.movie_detail.prompts.rate_title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: 0.7 + _selectedRating * 0.06,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: const Icon(Icons.star_rounded,
                    color: AppColors.ratingGold, size: 40),
              ),
              const SizedBox(width: 12),
              // Reads 8/10 in right-to-left languages too.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                            position: a.drive(Tween(
                                begin: const Offset(0, 0.5),
                                end: Offset.zero)),
                            child: child),
                      ),
                      child: Text('${_selectedRating.toInt()}',
                          key: ValueKey(_selectedRating), style: number),
                    ),
                    Text('/10', style: number),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Slider(
            value: _selectedRating,
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (val) {
              HapticFeedback.selectionClick();
              setState(() => _selectedRating = val);
            },
          ),
          Text(t.movie_detail.prompts.slide_to_rate,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.hintColor)),
        ],
      ),
      actions: [
        DialogButtons(
          confirmText: t.common.submit,
          onConfirm: () {
            if (!widget.movie.isShow) {
              context
                  .read<MovieBloc>()
                  .add(RateMovie(widget.movie, _selectedRating));
            } else {
              context
                  .read<ShowBloc>()
                  .add(RateShow(widget.movie, _selectedRating));
            }
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    '${t.movie_detail.saved_rating} ${_selectedRating.toInt()}/10')));
          },
        ),
      ],
    );
  }
}
