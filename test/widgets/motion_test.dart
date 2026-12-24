import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie/common/widgets/pop_icon.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/recommendations/presentation/widgets/movie_network_image.dart';
import 'package:my_movie/features/recommendations/presentation/widgets/swipe/movie_swipe_card.dart';
import 'package:my_movie/features/recommendations/presentation/widgets/swipe/swipe_card_stack.dart';
import 'package:my_movie/l10n/app_localizations.dart';

Movie _movie(int id) => Movie(
    id: id,
    title: 'Title $id',
    overview: '',
    posterPath: '',
    backdropPath: '',
    releaseDate: '',
    voteAverage: 0);

/// A deck that moves on when a card leaves, like the Tonight page.
class _Deck extends StatefulWidget {
  final GlobalKey<SwipeCardStackState> stack;
  final bool still;
  const _Deck({super.key, required this.stack, this.still = false});

  @override
  State<_Deck> createState() => _DeckState();
}

class _DeckState extends State<_Deck> {
  int index = 0;
  final swipes = <String>[];
  void move(int by) => setState(() => index += by);

  @override
  Widget build(BuildContext context) => MediaQuery(
        data: MediaQueryData(
            size: const Size(400, 800), disableAnimations: widget.still),
        child: SwipeCardStack(
          key: widget.stack,
          movie: _movie(index),
          next: _movie(index + 1),
          index: index,
          onSwipeLeft: () {
            swipes.add('skip');
            move(1);
          },
          onSwipeRight: () {
            swipes.add('save');
            move(1);
          },
          onTap: () => swipes.add('open'),
        ),
      );
}

void main() {
  final stack = GlobalKey<SwipeCardStackState>();
  final deck = GlobalKey<_DeckState>();

  Future<void> pumpDeck(WidgetTester tester, {bool still = false}) async {
    TranslationsManager.init(lookupAppLocalizations(const Locale('en')));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
                    width: 340,
                    height: 500,
                    child: _Deck(key: deck, stack: stack, still: still))))));
  }

  Offset top(WidgetTester tester) => tester.getTopLeft(find.ancestor(
      of: find.text('Title ${deck.currentState!.index}').last,
      matching: find.byType(MovieSwipeCard)));

  group('deck', () {
    testWidgets('a button throws the card before the deck moves on',
        (tester) async {
      await pumpDeck(tester);
      final rest = top(tester);
      stack.currentState!.fling(1);
      stack.currentState!.fling(1); // A second tap mid-flight is ignored.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(deck.currentState!.swipes, isEmpty);
      expect(top(tester).dx, greaterThan(rest.dx + 50));

      // The card waiting underneath becomes the top one without being rebuilt.
      final waiting = tester.element(find.byType(MovieNetworkImage).first);
      await tester.pumpAndSettle();
      expect(deck.currentState!.swipes, ['save']);
      expect(top(tester), rest);
      expect(tester.element(find.byType(MovieNetworkImage).last), waiting);
    });

    testWidgets('a long drag or a quick flick decides, a short drag does not',
        (tester) async {
      await pumpDeck(tester);
      final rest = top(tester);
      Finder card() => find.byType(SwipeCardStack);

      await tester.timedDrag(
          card(), const Offset(60, 0), const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(deck.currentState!.swipes, isEmpty);
      expect(top(tester), rest);

      await tester.timedDrag(
          card(), const Offset(-200, 0), const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(deck.currentState!.swipes, ['skip']);

      await tester.fling(card(), const Offset(80, 0), 1500);
      await tester.pumpAndSettle();
      expect(deck.currentState!.swipes, ['skip', 'save']);

      await tester.tap(card());
      expect(deck.currentState!.swipes.last, 'open');
    });

    testWidgets('undo brings the card back from the side it left by',
        (tester) async {
      await pumpDeck(tester);
      final rest = top(tester);
      stack.currentState!.fling(-1);
      await tester.pumpAndSettle();
      deck.currentState!.move(-1);
      await tester.pump();
      expect(top(tester).dx, lessThan(rest.dx - 200));
      await tester.pumpAndSettle();
      expect(top(tester), rest);
    });

    testWidgets('with animations off the card just changes', (tester) async {
      await pumpDeck(tester, still: true);
      stack.currentState!.fling(1);
      await tester.pump();
      expect(deck.currentState!.swipes, ['save']);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('an icon springs when turned on, not when a saved page opens',
      (tester) async {
    final buzzes = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') buzzes.add(call.arguments);
      return null;
    });
    Future<void> show(bool? active, {bool covered = false}) =>
        tester.pumpWidget(MaterialApp(
            home: TickerMode(
                enabled: !covered,
                child: PopIcon(Icons.favorite, active: active))));

    await show(null);
    await show(true);
    expect(buzzes, isEmpty);
    expect(tester.hasRunningAnimations, isFalse);

    await show(false);
    await show(true);
    expect(buzzes.length, 2);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();

    // Under another page the same title stays quiet.
    await show(false, covered: true);
    expect(buzzes.length, 2);
  });
}
