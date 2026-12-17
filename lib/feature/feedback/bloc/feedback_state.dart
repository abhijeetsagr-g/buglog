part of 'feedback_bloc.dart';

class FeedbackState {
  final UserDetailModel userDetail;
  final String description;
  final List<XFile> files;

  FeedbackState({
    required this.userDetail,
    this.description = '',
    this.files = const [],
  });

  // to copy into new states
  FeedbackState copyWith({
    UserDetailModel? userDetail,
    String? description,
    List<XFile>? files,
  }) => FeedbackState(
    userDetail: userDetail ?? this.userDetail,
    description: description ?? this.description,
    files: files ?? this.files,
  );
}
