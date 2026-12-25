import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';

class DisplayNameSheet extends ConsumerStatefulWidget {
  const DisplayNameSheet({super.key, required this.currentName});

  final String currentName;

  @override
  ConsumerState<DisplayNameSheet> createState() => _DisplayNameSheetState();
}

class _DisplayNameSheetState extends ConsumerState<DisplayNameSheet>
    with SaveFormState {
  late final TextEditingController _controller = TextEditingController(
    text: widget.currentName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      showFormError(AppStrings.enterName);
      return;
    }
    submitForm(
      (uid) => ref.read(userRepositoryProvider).updateDisplayName(uid, name),
    );
  }

  @override
  Widget build(BuildContext context) => AppSheet(
    title: AppStrings.yourName,
    footer: buildSaveFooter(onSave: _save),
    children: <Widget>[
      TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
      ),
    ],
  );
}
