import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/recommendations/domain/repositories/recommendation_repository.dart';
import 'package:my_movie/features/recommendations/presentation/blocs/recommendation_bloc.dart';
import 'package:my_movie/features/recommendations/presentation/blocs/recommendation_event.dart';
import 'package:my_movie/features/recommendations/presentation/blocs/recommendation_state.dart';
import 'package:my_movie/features/recommendations/presentation/widgets/pick_filters_sheet.dart';

class _MockRepo extends Mock implements RecommendationRepository {}

/// Watch Later on a server that answers only when [network] completes.
class _SlowCollection extends Fake implements CollectionService {
  final saved = <int>{};
  var network = Completer<void>();

  @override
  Future<bool> isInCollection(int movieId, String type) async {
    await network.future;
    return saved.contains(movieId);
  }

  @override
  Future<void> toggleCollection(Movie movie, String type) async {
    await network.future;
    if (!saved.remove(movie.id)) saved.add(movie.id);
  }
}

Movie _movie(int id) => Movie(
    id: id,
    title: 'T$id',
    overview: '',
    posterPath: '',
    backdropPath: '',
    releaseDate: '',
    voteAverage: 0);

void main() {
  late _SlowCollection collection;
  late RecommendationBloc bloc;

  setUp(() async {
    final repo = _MockRepo();
    final filter = defaultPickFilter().copyWith(isShuffled: false);
    when(() => repo.getRecommendations(filter, 'en', page: 1))
        .thenAnswer((_) async => [_movie(1), _movie(2), _movie(3)]);
    collection = _SlowCollection();
    bloc = RecommendationBloc(repository: repo, collectionService: collection);
    bloc.add(LoadRecommendations(filter: filter, language: 'en'));
    await pumpEventQueue();
  });

  int index() => (bloc.state as RecommendationLoaded).currentIndex;
  Set<int> marked() => (bloc.state as RecommendationLoaded).watchLaterIds;

  Future<void> act(RecommendationEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('the next title does not wait for the save', () async {
    await act(const SwipeMovieRight(1));
    expect(index(), 1);
    expect(marked(), {1});
    expect(collection.saved, isEmpty);

    collection.network.complete();
    await pumpEventQueue();
    expect(collection.saved, {1});
  });

  test('undo before the save has finished still removes the title', () async {
    await act(const SwipeMovieRight(1));
    await act(const UndoSwipe());
    expect(index(), 0);
    expect(marked(), isEmpty);

    collection.network.complete();
    await pumpEventQueue();
    expect(collection.saved, isEmpty);
  });

  test('a quick save, undo, save ends up saved', () async {
    await act(const SwipeMovieRight(1));
    await act(const UndoSwipe());
    await act(const SwipeMovieRight(1));
    collection.network.complete();
    await pumpEventQueue();
    expect(collection.saved, {1});
  });

  test('undo keeps a title that was saved before the swipe', () async {
    collection.saved.add(1);
    collection.network.complete();
    await act(const SwipeMovieRight(1));
    await act(const UndoSwipe());
    expect(collection.saved, {1});
  });
}
