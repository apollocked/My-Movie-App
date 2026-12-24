import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/services/first_open_service.dart';
import 'package:my_movie/common/widgets/showcase_handler.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:my_movie/features/movies/presentation/widgets/nav/glass_nav_bar.dart';

class MainNavigationShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationShell({super.key, required this.navigationShell});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell>
    with SingleTickerProviderStateMixin {
  static final _tabKeys = List.generate(4, (_) => GlobalKey());
  final _showcaseKey = GlobalKey<ShowcaseHandlerState>();

  // Covers a newly opened tab and clears. Fading the page itself would redraw
  // all of it on every frame.
  late final _veil = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220), value: 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryShowcaseAfterAuth();
    });
  }

  @override
  void didUpdateWidget(MainNavigationShell old) {
    super.didUpdateWidget(old);
    if (old.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      _veil.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _veil.dispose();
    super.dispose();
  }

  void _tryShowcaseAfterAuth() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated || authState is AuthGuest) {
      _showcaseKey.currentState?.tryShowcase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final background = Theme.of(context).scaffoldBackgroundColor;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, cur) =>
          (prev is AuthInitial || prev is Unauthenticated) &&
          (cur is Authenticated || cur is AuthGuest),
      listener: (context, state) {
        _showcaseKey.currentState?.tryShowcase();
      },
        child: ShowcaseHandler(
          key: _showcaseKey,
          showcaseKeys: _tabKeys,
          child: Scaffold(
          extendBody: true,
          body: Stack(
            children: [
              widget.navigationShell,
              Positioned.fill(
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: ReverseAnimation(_veil),
                    child: ColoredBox(color: background),
                  ),
                ),
              ),
              // Out of the way while typing.
              if (MediaQuery.viewInsetsOf(context).bottom == 0) ...[
              // Fades the page out behind the bar, so no text is cut in half.
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 110.0 + bottom,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [background.withValues(alpha: 0), background],
                        stops: const [0, 0.8],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: bottom,
                left: 0,
                right: 0,
                child: GlassNavBar(
                  currentIndex: widget.navigationShell.currentIndex,
                  onItemTapped: (index) {
                    if (index == 2) {
                      FirstOpenService.showWhatToWatchDialog(context);
                    }
                    widget.navigationShell.goBranch(index);
                  },
                  showcaseKeys: _tabKeys,
                ),
              ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
