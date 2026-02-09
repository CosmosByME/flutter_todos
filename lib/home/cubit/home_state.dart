part of 'home_cubit.dart';

enum HomeTab { todos, stas }

class HomeState extends Equatable {
  final HomeTab tab;
  const HomeState({required this.tab});

  @override
  List<Object?> get props => [tab];
}
