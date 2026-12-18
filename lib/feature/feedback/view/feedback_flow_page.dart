import 'package:buglog/feature/feedback/bloc/feedback_bloc.dart';
import 'package:buglog/feature/feedback/view/description_page.dart';
import 'package:buglog/feature/feedback/view/media_page.dart';
import 'package:buglog/feature/feedback/view/user_details_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class FeedbackFlowPage extends StatelessWidget {
  const FeedbackFlowPage({super.key, this._imagePicker});

  final ImagePicker? _imagePicker;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FeedbackBloc(),
      child: _FeedbackFlow(imagePicker: _imagePicker ?? ImagePicker()),
    );
  }
}

class _FeedbackFlow extends StatefulWidget {
  const _FeedbackFlow({required this.imagePicker});

  final ImagePicker imagePicker;

  @override
  State<_FeedbackFlow> createState() => _FeedbackFlowState();
}

class _FeedbackFlowState extends State<_FeedbackFlow> {
  static const _titles = ['Your details', 'Add media', 'Describe the bug'];

  int _step = 0;

  void _next() => setState(() => _step++);

  void _back() {
    if (_step == 0) {
      Navigator.of(context).maybePop();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _step == 0
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _back,
                ),
          title: Text(_titles[_step]),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text('${_step + 1} of ${_titles.length}'),
              ),
            ),
          ],
        ),
        body: IndexedStack(
          index: _step,
          children: [
            UserDetailsPage(onNext: _next),
            MediaPage(imagePicker: widget.imagePicker, onNext: _next),
            const DescriptionPage(),
          ],
        ),
      ),
    );
  }
}
