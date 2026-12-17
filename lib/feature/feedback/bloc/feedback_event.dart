part of 'feedback_bloc.dart';

sealed class FeedbackEvent {}

class UserDetailsSubmitted extends FeedbackEvent {
  final UserDetailModel userDetail;
  UserDetailsSubmitted({required this.userDetail});
}

class BugDescriptionSubmitted extends FeedbackEvent {
  final String description;
  BugDescriptionSubmitted({required this.description});
}

class MediaAdded extends FeedbackEvent {
  final List<XFile> files;
  MediaAdded({required this.files});
}

class MediaRemoved extends FeedbackEvent {
  final XFile file;
  MediaRemoved({required this.file});
}
