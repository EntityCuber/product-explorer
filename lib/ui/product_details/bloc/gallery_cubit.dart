import 'package:flutter_bloc/flutter_bloc.dart';

class GalleryCubit extends Cubit<int> {
  GalleryCubit() : super(0);

  void showPage(int page) => emit(page);
}
