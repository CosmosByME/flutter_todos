import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeState(tab: HomeTab.todos));

  void setTab(HomeTab tab) => emit(HomeState(tab: tab));
}
