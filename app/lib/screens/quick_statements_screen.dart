import 'package:flutter/material.dart';

import '../data/models.dart';
import 'statements_manager_screen.dart';

/// Quick statements manager. Returns the text of a statement the person taps,
/// so the conversation can send it.
class QuickStatementsScreen extends StatelessWidget {
  const QuickStatementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StatementsManagerScreen(kind: ManagerKind.quick);
  }
}
