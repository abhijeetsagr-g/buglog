import 'package:buglog/feature/feedback/data/user_detail_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

part 'feedback_event.dart';
part 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc()
    : super(
        FeedbackState(
          userDetail: UserDetailModel(name: '', email: '', contact: ''),
        ),
      ) {
    on<UserDetailsSubmitted>((event, emit) {
      emit(FeedbackState(userDetail: event.userDetail));
    });

    on<BugDescriptionSubmitted>(
      (event, emit) => emit(state.copyWith(description: event.description)),
    );

    on<MediaAdded>(
      (event, emit) =>
          emit(state.copyWith(files: [...state.files, ...event.files])),
    );

    on<MediaRemoved>(
      (event, emit) => emit(
        state.copyWith(
          files: state.files.where((f) => f != event.file).toList(),
        ),
      ),
    );
  }
}
