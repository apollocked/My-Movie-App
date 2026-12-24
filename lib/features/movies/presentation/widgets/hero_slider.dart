import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'featured_movie_hero.dart';

/// Full-bleed hero with story-style progress bars that auto-advance.
class HeroSlider extends StatefulWidget {
  final List<Movie> movies;
  /// Called with the title in view, after the frame that shows it.
  final ValueChanged<Movie>? onMovieShown;
  final Duration autoSwitchInterval;

  const HeroSlider({
    super.key,
    required this.movies,
    this.onMovieShown,
    this.autoSwitchInterval = const Duration(seconds: 6),
  });

  @override
  State<HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<HeroSlider>
    with SingleTickerProviderStateMixin {
  final _pageController = PageController();
  final _currentPage = ValueNotifier(0);
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: widget.autoSwitchInterval)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _goTo(_currentPage.value + 1);
        });

  @override
  void initState() {
    super.initState();
    _announce();
  }

  void _announce() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.movies.isNotEmpty) {
          widget.onMovieShown?.call(widget.movies[_currentPage.value]);
        }
      });

  bool get _autoPlay =>
      widget.movies.length > 1 && !MediaQuery.of(context).disableAnimations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_autoPlay && !_progress.isAnimating) _progress.forward(from: 0);
  }

  @override
  void didUpdateWidget(HeroSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.movies.length != widget.movies.length ||
        (widget.movies.isNotEmpty &&
            oldWidget.movies.isNotEmpty &&
            oldWidget.movies.first.id != widget.movies.first.id)) {
      _currentPage.value = 0;
      if (_pageController.hasClients) _pageController.jumpToPage(0);
      _restart();
      _announce();
    }
  }

  void _goTo(int index) {
    if (!mounted || !_pageController.hasClients || widget.movies.isEmpty) return;
    _pageController.animateToPage(index % widget.movies.length,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic);
  }

  void _restart() {
    if (_autoPlay) {
      _progress.forward(from: 0);
    } else {
      _progress.stop();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _currentPage.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizing.hp(context, 72).clamp(460.0, 680.0),
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (n) {
              // Hold the timer while the user is swiping.
              if (n is ScrollStartNotification && n.dragDetails != null) {
                _progress.stop();
              } else if (n is ScrollEndNotification && !_progress.isAnimating) {
                _restart();
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.movies.length,
              onPageChanged: (i) {
                _currentPage.value = i;
                _restart();
                _announce();
              },
              itemBuilder: (context, index) {
                final m = widget.movies[index];
                return RepaintBoundary(
                  child: FeaturedMovieHero(
                    movie: m,
                    onPlayPressed: () =>
                        context.push('${m.route}?autoPlay=true', extra: m),
                    onInfoPressed: () =>
                        context.push(m.route, extra: m),
                  ),
                );
              },
            ),
          ),
          if (widget.movies.length > 1)
            PositionedDirectional(
              start: AppSizing.safeHorizontal(context),
              end: AppSizing.safeHorizontal(context),
              bottom: 0,
              child: ExcludeSemantics(child: _buildBars()),
            ),
        ],
      ),
    );
  }

  Widget _buildBars() {
    return AnimatedBuilder(
      animation: Listenable.merge([_progress, _currentPage]),
      builder: (context, _) {
        final current = _currentPage.value;
        return Row(
          children: List.generate(widget.movies.length, (i) {
            final fill = i < current
                ? 1.0
                : i == current
                    ? (_autoPlay ? _progress.value : 1.0)
                    : 0.0;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _goTo(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: fill,
                      minHeight: 3,
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.28),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
