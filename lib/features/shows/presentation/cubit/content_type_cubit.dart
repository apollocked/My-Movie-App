import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

enum ContentType {
  all,
  movies,
  shows;

  bool includes(Movie m) => this == all || m.isShow == (this == shows);
}

class ContentTypeCubit extends Cubit<ContentType> {
  ContentTypeCubit() : super(ContentType.all);

  void select(ContentType type) => emit(type);
}
