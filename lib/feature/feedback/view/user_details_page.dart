import 'package:buglog/feature/feedback/bloc/feedback_bloc.dart';
import 'package:buglog/feature/feedback/data/user_detail_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _contact;

  @override
  void initState() {
    super.initState();
    final user = context.read<FeedbackBloc>().state.userDetail;
    _name = TextEditingController(text: user.name);
    _email = TextEditingController(text: user.email);
    _contact = TextEditingController(text: user.contact);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FeedbackBloc>().add(
      UserDetailsSubmitted(
        userDetail: UserDetailModel(
          name: _name.text.trim(),
          email: _email.text.trim(),
          contact: _contact.text.trim(),
        ),
      ),
    );
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Name is required'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Email is required';
                if (!email.contains('@')) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contact,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Contact number'),
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: _submit, child: const Text('Next')),
          ],
        ),
      ),
    );
  }
}
