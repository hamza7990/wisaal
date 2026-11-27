import 'package:flutter/material.dart';

import '../data/models.dart';
import 'statements_manager_screen.dart';

/// Contexts manager: groups and contexts used by the suggestions.
class ContextsScreen extends StatelessWidget {
  const ContextsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StatementsManagerScreen(kind: ManagerKind.context);
  }
}
