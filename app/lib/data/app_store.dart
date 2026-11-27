import 'package:flutter/foundation.dart';

import 'mock.dart';
import 'models.dart';

/// Groups of entries, the top-level group order, and the nested subgroups.
/// Mirrors the design's `wesal-quick-statements` and
/// `wesal-quick-group-structure` localStorage keys, held in memory instead.
class StatementTree {
  StatementTree({
    required Map<String, List<Entry>> groups,
    required List<String> roots,
    required Map<String, List<String>> nested,
  }) : groups = {
         for (final e in groups.entries) e.key: List<Entry>.of(e.value),
       },
       roots = List<String>.of(roots),
       nested = {
         for (final e in nested.entries) e.key: List<String>.of(e.value),
       };

  /// Entries per group, in display order.
  final Map<String, List<Entry>> groups;

  /// Top-level group names, in display order.
  final List<String> roots;

  /// Subgroup names per parent group, in display order.
  final Map<String, List<String>> nested;

  /// Items shown next to a group: its entries plus its subgroups.
  int countOf(String group) =>
      (groups[group]?.length ?? 0) + (nested[group]?.length ?? 0);

  /// The parent group of [name], or null for a top-level group.
  String? parentOf(String name) {
    for (final entry in nested.entries) {
      if (entry.value.contains(name)) return entry.key;
    }
    return null;
  }

  /// Every entry across all groups, in group order.
  List<Entry> get allEntries => [for (final list in groups.values) ...list];

  /// The group list that [parent] owns, or the top-level list when null.
  List<String> namesUnder(String? parent) =>
      parent == null ? roots : (nested[parent] ??= <String>[]);
}

/// App-wide state: both managers, the settings screen and the plan.
/// All data lives in memory; nothing is persisted or sent anywhere.
class AppStore extends ChangeNotifier {
  AppStore()
    : quick = StatementTree(
        groups: seedQuickGroups(),
        roots: seedQuickRoots,
        nested: seedQuickNested,
      ),
      contexts = StatementTree(
        groups: seedContextGroups(),
        roots: seedContextRoots,
        nested: seedContextNested,
      );

  final StatementTree quick;
  final StatementTree contexts;

  bool quickEnabled = true;
  bool suggestionsEnabled = true;
  String signLanguage = 'ASL';
  String appearance = 'System';
  bool hasAccount = true;
  String accountName = 'Omar Khaled';
  String plan = 'Free';

  int _idSeed = 0;

  StatementTree treeOf(ManagerKind kind) =>
      kind == ManagerKind.quick ? quick : contexts;

  bool get isPlus => plan == 'Plus';

  void setQuickEnabled(bool value) {
    quickEnabled = value;
    notifyListeners();
  }

  void setSuggestionsEnabled(bool value) {
    suggestionsEnabled = value;
    notifyListeners();
  }

  void setSignLanguage(String value) {
    signLanguage = value;
    notifyListeners();
  }

  void setAppearance(String value) {
    appearance = value;
    notifyListeners();
  }

  void setAccount({required bool signedIn, String? name}) {
    hasAccount = signedIn;
    if (name != null && name.isNotEmpty) accountName = name;
    if (!signedIn) plan = 'Free';
    notifyListeners();
  }

  void upgradeToPlus() {
    plan = 'Plus';
    notifyListeners();
  }

  /// Adds an entry to [group], or replaces the entry with [id] (removing it
  /// from every group first, as the design does) and appends it to [group].
  void saveEntry({
    required ManagerKind kind,
    String? id,
    required String group,
    required String text,
  }) {
    final tree = treeOf(kind);
    if (id != null) {
      for (final list in tree.groups.values) {
        list.removeWhere((entry) => entry.id == id);
      }
    }
    final entry = Entry(id: id ?? _newId(kind), text: text);
    tree.groups[group] = [...?tree.groups[group], entry];
    notifyListeners();
  }

  void deleteEntry({
    required ManagerKind kind,
    required String group,
    required String id,
  }) {
    treeOf(kind).groups[group]?.removeWhere((entry) => entry.id == id);
    notifyListeners();
  }

  /// Creates a group under [parent] (or at the top level when null).
  /// Returns an error message when the name is taken.
  String? createGroup({
    required ManagerKind kind,
    required String name,
    String? parent,
  }) {
    final tree = treeOf(kind);
    if (tree.groups.containsKey(name)) {
      return 'A group with this name already exists';
    }
    tree.groups[name] = <Entry>[];
    tree.namesUnder(parent).add(name);
    notifyListeners();
    return null;
  }

  /// Moves an entry inside [group]. Indexes are the final positions that
  /// ReorderableListView.onReorderItem reports.
  void reorderEntries({
    required ManagerKind kind,
    required String group,
    required int oldIndex,
    required int newIndex,
  }) {
    final list = treeOf(kind).groups[group];
    if (list == null) return;
    _move(list, oldIndex, newIndex);
    notifyListeners();
  }

  /// Moves a group name inside [parent] (or the top level when null).
  void reorderGroups({
    required ManagerKind kind,
    String? parent,
    required int oldIndex,
    required int newIndex,
  }) {
    _move(treeOf(kind).namesUnder(parent), oldIndex, newIndex);
    notifyListeners();
  }

  void _move<T>(List<T> list, int oldIndex, int newIndex) {
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
  }

  String _newId(ManagerKind kind) => '${kind.name}-${++_idSeed}';
}
