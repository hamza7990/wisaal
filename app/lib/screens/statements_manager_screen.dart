import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../theme/colors.dart';
import '../widgets/app_scope.dart';
import '../widgets/conversation/sheets.dart';
import '../widgets/management/management_common.dart';
import '../widgets/tappable.dart';
import '../widgets/toast.dart';

const int _quickEditorLimit = 125;

/// Shared manager for quick statements and contexts. Groups nest, entries
/// sit inside groups, and everything can be added, edited, deleted and
/// rearranged. Quick statements also search and send to the conversation.
class StatementsManagerScreen extends StatefulWidget {
  const StatementsManagerScreen({super.key, required this.kind});

  final ManagerKind kind;

  @override
  State<StatementsManagerScreen> createState() =>
      _StatementsManagerScreenState();
}

/// An entry together with the group that holds it.
class _EntryRef {
  const _EntryRef(this.group, this.entry);

  final String group;
  final Entry entry;
}

/// The editor sheet: a new entry when [id] is null.
class _EditorState {
  const _EditorState({required this.group, this.id});

  final String group;
  final String? id;
}

class _StatementsManagerScreenState extends State<StatementsManagerScreen> {
  String? _group;
  bool _arranging = false;
  bool _searchOpen = false;
  String _query = '';
  _EntryRef? _actionTarget;
  _EntryRef? _deleteTarget;
  _EditorState? _editor;
  bool _addMenuOpen = false;
  bool _newGroupOpen = false;
  String? _newGroupParent;
  final TextEditingController _editorText = TextEditingController();
  final TextEditingController _groupName = TextEditingController();
  final TextEditingController _search = TextEditingController();
  String _editorGroup = '';

  bool get _isQuick => widget.kind == ManagerKind.quick;

  @override
  void dispose() {
    _editorText.dispose();
    _groupName.dispose();
    _search.dispose();
    super.dispose();
  }

  void _back(StatementTree tree) {
    if (_group != null) {
      setState(() => _group = tree.parentOf(_group!));
      return;
    }
    Navigator.of(context).pop();
  }

  void _openGroup(String name) => setState(() => _group = name);

  void _openEditor({required String group, Entry? entry}) {
    setState(() {
      _actionTarget = null;
      _addMenuOpen = false;
      _editor = _EditorState(group: group, id: entry?.id);
      _editorGroup = group;
      _editorText.text = entry?.text ?? '';
    });
  }

  void _saveEditor(AppStore store) {
    final editor = _editor;
    final text = _editorText.text.trim();
    if (editor == null || text.isEmpty || _editorGroup.isEmpty) return;
    store.saveEntry(
      kind: widget.kind,
      id: editor.id,
      group: _editorGroup,
      text: text,
    );
    setState(() => _editor = null);
  }

  void _confirmDelete(AppStore store) {
    final target = _deleteTarget;
    if (target == null) return;
    store.deleteEntry(
      kind: widget.kind,
      group: target.group,
      id: target.entry.id,
    );
    setState(() => _deleteTarget = null);
  }

  void _createGroup(AppStore store) {
    final name = _groupName.text.trim();
    if (name.isEmpty) return;
    final error = store.createGroup(
      kind: widget.kind,
      name: name,
      parent: _newGroupParent,
    );
    if (error != null) {
      showWisaalToast(context, error);
      return;
    }
    _groupName.clear();
    setState(() {
      _newGroupOpen = false;
      _newGroupParent = null;
    });
  }

  void _pickEntry(_EntryRef ref) {
    if (_isQuick) {
      Navigator.of(context).pop(ref.entry.text);
      return;
    }
    showWisaalToast(context, '${ref.entry.text} context selected');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final tree = store.treeOf(widget.kind);
    final title = _isQuick ? 'Quick statements' : 'Contexts';
    final defaultRoot = tree.roots.isEmpty ? '' : tree.roots.first;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _isQuick
                    ? _QuickHeader(
                        showIntro: _group == null,
                        searchOpen: _searchOpen,
                        showSearch: _group == null && !_arranging,
                        arranging: _arranging,
                        onBack: () => _back(tree),
                        onToggleSearch: () => setState(() {
                          _searchOpen = !_searchOpen;
                          if (!_searchOpen) {
                            _query = '';
                            _search.clear();
                          }
                        }),
                        onToggleArrange: () =>
                            setState(() => _arranging = !_arranging),
                      )
                    : ManagementHeader(
                        title: _group ?? title,
                        onBack: () => _back(tree),
                        trailing: ArrangeButton(
                          arranging: _arranging,
                          onTap: () => setState(() => _arranging = !_arranging),
                        ),
                      ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    children: _group == null
                        ? _rootContent(store, tree)
                        : _groupContent(store, tree),
                  ),
                ),
              ],
            ),
            if (!_arranging)
              Positioned(
                right: 20,
                bottom: 24,
                child: _AddButton(
                  quick: _isQuick,
                  onTap: () => setState(() => _addMenuOpen = true),
                ),
              ),
            if (_addMenuOpen) _addMenu(store, tree, defaultRoot, title),
            if (_newGroupOpen) _newGroupSheet(store),
            if (_actionTarget != null) _itemMenu(),
            if (_deleteTarget != null) _deleteDialog(store),
            if (_editor != null) _editorSheet(store, tree),
          ],
        ),
      ),
    );
  }

  // ---- Page content ----

  List<Widget> _rootContent(AppStore store, StatementTree tree) {
    final query = _query.toLowerCase();
    final matching = _isQuick
        ? [
            for (final list in tree.groups.entries)
              for (final entry in list.value)
                if (entry.text.toLowerCase().contains(query))
                  _EntryRef(list.key, entry),
          ]
        : const <_EntryRef>[];
    final visible = _query.isEmpty ? matching.take(3).toList() : matching;

    return [
      if (_isQuick && _searchOpen) _searchField(),
      if (_isQuick && _searchOpen) const SizedBox(height: 4),
      _Section(
        title: 'Groups',
        trailing: '${tree.roots.length}',
        child: _groupList(store, tree, tree.roots, parent: null),
      ),
      if (_isQuick)
        _Section(
          title: 'Statements',
          topGap: 28,
          child: _StatementCard(
            children: [
              for (final ref in visible)
                _EntryTile(
                  key: ValueKey('root-${ref.group}-${ref.entry.id}'),
                  quick: true,
                  arranging: false,
                  showTopBorder: true,
                  entry: ref.entry,
                  onTap: () => _onEntryTap(ref),
                  onHold: () => _openEditor(group: ref.group, entry: ref.entry),
                  onMore: () => setState(() => _actionTarget = ref),
                  showMore: !_arranging,
                ),
              if (_query.isNotEmpty && matching.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(22),
                  child: Text(
                    'No statements found.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: WisaalColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _groupContent(AppStore store, StatementTree tree) {
    final group = _group!;
    final entries = tree.groups[group] ?? const <Entry>[];
    final subgroups = tree.nested[group] ?? const <String>[];
    final parent = tree.parentOf(group);
    final noun = _isQuick ? 'statements' : 'contexts';

    return [
      if (_isQuick)
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Tappable(
            label: parent ?? 'Quick statements',
            radius: BorderRadius.circular(8),
            onTap: () => _back(tree),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    parent ?? 'Quick statements',
                    style: const TextStyle(
                      color: WisaalColors.textBreadcrumb,
                      fontSize: 12,
                    ),
                  ),
                  const Icon(
                    Symbols.chevron_right,
                    size: 14,
                    color: WisaalColors.textBreadcrumb,
                  ),
                ],
              ),
            ),
          ),
        ),
      if (_isQuick)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 26),
          child: Text(
            group,
            style: const TextStyle(
              color: WisaalColors.inkTitle,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              height: 1.12,
            ),
          ),
        ),
      if (subgroups.isNotEmpty)
        _Section(
          title: 'Groups',
          child: _groupList(store, tree, subgroups, parent: group),
        ),
      if (entries.isNotEmpty)
        _Section(
          title: '${entries.length} $noun in this group',
          topGap: subgroups.isNotEmpty ? 28 : 0,
          child: _entryList(store, group, entries),
        ),
      if (entries.isEmpty && subgroups.isEmpty)
        _EmptyGroup(
          quick: _isQuick,
          noun: noun,
          onAdd: () => setState(() => _addMenuOpen = true),
        ),
    ];
  }

  Widget _searchField() {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: WisaalColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Symbols.search, size: 20, color: WisaalColors.textSearch),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: _search,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              style: const TextStyle(
                color: WisaalColors.inkPrimary,
                fontSize: 14,
              ),
              decoration: const InputDecoration(
                hintText: 'Search statements',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            Tappable(
              label: 'Clear search',
              radius: BorderRadius.circular(10),
              onTap: () => setState(() {
                _query = '';
                _search.clear();
              }),
              child: const SizedBox(
                width: 34,
                height: 34,
                child: Icon(
                  Symbols.close,
                  size: 20,
                  color: WisaalColors.textSearch,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _groupList(
    AppStore store,
    StatementTree tree,
    List<String> names, {
    required String? parent,
  }) {
    if (names.isEmpty) return const SizedBox.shrink();
    return _StatementCard(
      children: [
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          padding: EdgeInsets.zero,
          itemCount: names.length,
          onReorderItem: (oldIndex, newIndex) => store.reorderGroups(
            kind: widget.kind,
            parent: parent,
            oldIndex: oldIndex,
            newIndex: newIndex,
          ),
          itemBuilder: (context, index) {
            final name = names[index];
            return _GroupTile(
              key: ValueKey('group-$parent-$name'),
              index: index,
              showTopBorder: index > 0,
              name: name,
              count: tree.countOf(name),
              arranging: _arranging,
              onOpen: () => _openGroup(name),
            );
          },
        ),
      ],
    );
  }

  Widget _entryList(AppStore store, String group, List<Entry> entries) {
    return _StatementCard(
      children: [
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          padding: EdgeInsets.zero,
          itemCount: entries.length,
          onReorderItem: (oldIndex, newIndex) => store.reorderEntries(
            kind: widget.kind,
            group: group,
            oldIndex: oldIndex,
            newIndex: newIndex,
          ),
          itemBuilder: (context, index) {
            final entry = entries[index];
            return _EntryTile(
              key: ValueKey('entry-$group-${entry.id}'),
              index: index,
              quick: _isQuick,
              arranging: _arranging,
              showTopBorder: index > 0,
              entry: entry,
              showMore: !_arranging,
              onTap: () => _onEntryTap(_EntryRef(group, entry)),
              onHold: () => _openEditor(group: group, entry: entry),
              onMore: () =>
                  setState(() => _actionTarget = _EntryRef(group, entry)),
            );
          },
        ),
      ],
    );
  }

  void _onEntryTap(_EntryRef ref) {
    if (_arranging) return;
    _pickEntry(ref);
  }

  // ---- Overlays ----

  Widget _addMenu(
    AppStore store,
    StatementTree tree,
    String defaultRoot,
    String title,
  ) {
    final addLabel = _isQuick ? 'Add statement' : 'Add context';
    return Stack(
      children: [
        _Backdrop(
          label: 'Close add menu',
          onTap: () => setState(() => _addMenuOpen = false),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _SheetContainer(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            radius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
              bottomLeft: Radius.circular(34),
              bottomRight: Radius.circular(34),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: SheetHandle()),
                Text(
                  'Add to ${_group ?? title}',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _AddTile(
                        icon: Symbols.add_comment,
                        title: addLabel,
                        subtitle: 'Add an item to this group',
                        tint: WisaalColors.greenPale,
                        onTap: () => _openEditor(group: _group ?? defaultRoot),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _AddTile(
                        icon: Symbols.create_new_folder,
                        title: 'New group',
                        subtitle: _group != null
                            ? 'Create a subgroup here'
                            : 'Create a top-level group',
                        tint: WisaalColors.surfaceMuted,
                        onTap: () => setState(() {
                          _newGroupParent = _group;
                          _addMenuOpen = false;
                          _newGroupOpen = true;
                        }),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _newGroupSheet(AppStore store) {
    final canCreate = _groupName.text.trim().isNotEmpty;
    return Stack(
      children: [
        _Backdrop(
          label: 'Cancel new group',
          onTap: () => setState(() => _newGroupOpen = false),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _SheetContainer(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            radius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
              bottomLeft: Radius.circular(34),
              bottomRight: Radius.circular(34),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: SheetHandle()),
                const Text(
                  'New group',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Group name',
                  style: TextStyle(
                    color: WisaalColors.textLabel,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _groupName,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _createGroup(store),
                  decoration: InputDecoration(
                    hintText: 'Enter a group name',
                    isDense: true,
                    filled: true,
                    fillColor: WisaalColors.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 15,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SheetButton(
                        label: 'Cancel',
                        color: WisaalColors.surfaceMuted,
                        textColor: WisaalColors.inkPrimary,
                        onTap: () => setState(() => _newGroupOpen = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Opacity(
                        opacity: canCreate ? 1 : 0.45,
                        child: _SheetButton(
                          label: 'Create',
                          color: WisaalColors.green,
                          textColor: WisaalColors.white,
                          onTap: canCreate ? () => _createGroup(store) : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemMenu() {
    final target = _actionTarget!;
    return Stack(
      children: [
        _Backdrop(
          label: 'Close item menu',
          onTap: () => setState(() => _actionTarget = null),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: WisaalColors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33142218),
                  blurRadius: 50,
                  offset: Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MenuAction(
                  icon: Symbols.edit,
                  label: 'Edit',
                  onTap: () =>
                      _openEditor(group: target.group, entry: target.entry),
                ),
                _MenuAction(
                  icon: Symbols.delete,
                  label: 'Delete',
                  danger: true,
                  onTap: () => setState(() {
                    _deleteTarget = target;
                    _actionTarget = null;
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _deleteDialog(AppStore store) {
    final target = _deleteTarget!;
    final quick = _isQuick;
    return Stack(
      children: [
        _Backdrop(
          label: 'Cancel delete',
          onTap: () => setState(() => _deleteTarget = null),
        ),
        Center(
          child: Container(
            width: MediaQuery.sizeOf(context).width - 48,
            padding: EdgeInsets.all(quick ? 20 : 22),
            decoration: BoxDecoration(
              color: WisaalColors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x3D142218),
                  blurRadius: 60,
                  offset: Offset(0, 20),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: quick
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Container(
                  width: quick ? 40 : 52,
                  height: quick ? 40 : 52,
                  alignment: Alignment.center,
                  margin: EdgeInsets.only(bottom: quick ? 11 : 12),
                  decoration: BoxDecoration(
                    color: WisaalColors.dangerSoft,
                    borderRadius: BorderRadius.circular(quick ? 11 : 15),
                  ),
                  child: const Icon(
                    Symbols.delete,
                    size: 22,
                    color: WisaalColors.danger,
                  ),
                ),
                Text(
                  quick ? 'Delete this statement?' : 'Delete this item?',
                  style: TextStyle(
                    fontSize: quick ? 17 : 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (quick) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: WisaalColors.surfaceFlat,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      '“${target.entry.text}”',
                      style: const TextStyle(
                        color: WisaalColors.textQuote,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 9, 0, 18),
                    child: Text(
                      'It will be removed from “${target.group}”. You can add it again later.',
                      style: const TextStyle(
                        color: WisaalColors.textMuted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ),
                ] else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 7, 0, 18),
                    child: Text(
                      '“${target.entry.text}” will be permanently removed.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: WisaalColors.textCardMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: _SheetButton(
                        label: 'Cancel',
                        color: WisaalColors.surfaceMuted,
                        textColor: WisaalColors.inkPrimary,
                        onTap: () => setState(() => _deleteTarget = null),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SheetButton(
                        label: 'Delete',
                        color: WisaalColors.danger,
                        textColor: WisaalColors.white,
                        onTap: () => _confirmDelete(store),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _editorSheet(AppStore store, StatementTree tree) {
    final editing = _editor!.id != null;
    final quick = _isQuick;
    final groups = tree.groups.keys.toList();
    final canSave = _editorText.text.trim().isNotEmpty;
    final noun = quick ? 'statement' : 'context';

    return Stack(
      children: [
        _Backdrop(
          label: 'Close editor',
          onTap: () => setState(() => _editor = null),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _SheetContainer(
            padding: EdgeInsets.fromLTRB(
              20,
              quick ? 20 : 10,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            radius: BorderRadius.only(
              topLeft: const Radius.circular(26),
              topRight: const Radius.circular(26),
              bottomLeft: const Radius.circular(34),
              bottomRight: const Radius.circular(34),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (quick)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${editing ? 'Edit' : 'Add'} statement',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 38,
                        height: 38,
                        child: Tappable(
                          label: 'Close editor',
                          radius: BorderRadius.circular(11),
                          onTap: () => setState(() => _editor = null),
                          child: const Center(
                            child: Icon(
                              Symbols.close,
                              size: 20,
                              color: WisaalColors.textDialogBody,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                else ...[
                  const Center(child: SheetHandle()),
                  Text(
                    '${editing ? 'Edit' : 'Add'} context',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (quick) const SizedBox(height: 10),
                Text(
                  quick ? 'Statement' : 'Text',
                  style: const TextStyle(
                    color: WisaalColors.textLabel,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: quick ? 106 : 100,
                  child: TextField(
                    controller: _editorText,
                    autofocus: true,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    maxLength: quick ? _quickEditorLimit : null,
                    buildCounter: (
                      context, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                    textAlignVertical: TextAlignVertical.top,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      color: WisaalColors.inkPrimary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                    decoration: InputDecoration(
                      hintText: quick ? 'Type a statement' : 'Context name',
                      isDense: true,
                      filled: true,
                      fillColor: quick
                          ? WisaalColors.greenEditor
                          : WisaalColors.surfaceMuted,
                      contentPadding: const EdgeInsets.all(13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                if (quick)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${_editorText.text.length} / $_quickEditorLimit characters',
                      style: const TextStyle(
                        color: WisaalColors.textEditorCount,
                        fontSize: 9,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Group',
                  style: TextStyle(
                    color: WisaalColors.textLabel,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: WisaalColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: groups.contains(_editorGroup)
                          ? _editorGroup
                          : null,
                      isExpanded: true,
                      items: [
                        for (final group in groups)
                          DropdownMenuItem<String>(
                            value: group,
                            child: Text(group),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _editorGroup = value);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SheetButton(
                        label: 'Cancel',
                        color: WisaalColors.surfaceMuted,
                        textColor: WisaalColors.inkPrimary,
                        onTap: () => setState(() => _editor = null),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Opacity(
                        opacity: canSave ? 1 : 0.45,
                        child: _SheetButton(
                          label: 'Save',
                          color: WisaalColors.green,
                          textColor: WisaalColors.white,
                          onTap: canSave ? () => _saveEditor(store) : null,
                          semanticsLabel: 'Save $noun',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---- Small building blocks used by the manager ----

class _QuickHeader extends StatelessWidget {
  const _QuickHeader({
    required this.showIntro,
    required this.searchOpen,
    required this.showSearch,
    required this.arranging,
    required this.onBack,
    required this.onToggleSearch,
    required this.onToggleArrange,
  });

  final bool showIntro;
  final bool searchOpen;
  final bool showSearch;
  final bool arranging;
  final VoidCallback onBack;
  final VoidCallback onToggleSearch;
  final VoidCallback onToggleArrange;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 42,
                height: 42,
                child: Tappable(
                  label: 'Back',
                  radius: BorderRadius.circular(13),
                  onTap: onBack,
                  child: const Center(
                    child: Icon(
                      Symbols.arrow_back,
                      size: 20,
                      color: WisaalColors.inkPrimary,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              if (showSearch)
                SizedBox(
                  width: 42,
                  height: 42,
                  child: Tappable(
                    label: searchOpen ? 'Close search' : 'Search statements',
                    radius: BorderRadius.circular(13),
                    onTap: onToggleSearch,
                    child: Center(
                      child: Icon(
                        searchOpen ? Symbols.close : Symbols.search,
                        size: 20,
                        color: WisaalColors.inkPrimary,
                      ),
                    ),
                  ),
                ),
              ArrangeButton(arranging: arranging, onTap: onToggleArrange),
            ],
          ),
          if (showIntro) ...[
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Quick statements',
                style: TextStyle(
                  color: WisaalColors.inkTitle,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Text(
                'Tap to send. Hold to edit.',
                style: TextStyle(
                  color: WisaalColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.trailing,
    this.topGap = 22,
  });

  final String title;
  final String? trailing;
  final Widget child;
  final double topGap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title, trailing: trailing),
          child,
        ],
      ),
    );
  }
}

class _StatementCard extends StatelessWidget {
  const _StatementCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: WisaalColors.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    super.key,
    required this.index,
    required this.showTopBorder,
    required this.name,
    required this.count,
    required this.arranging,
    required this.onOpen,
  });

  final int index;
  final bool showTopBorder;
  final String name;
  final int count;
  final bool arranging;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: showTopBorder ? WisaalColors.white : Colors.transparent,
          ),
        ),
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        child: Row(
          children: [
            if (arranging) _DragHandle(index: index),
            Expanded(
              child: Tappable(
                label: name,
                radius: BorderRadius.zero,
                onTap: arranging ? null : onOpen,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 72),
                  padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: WisaalColors.inkPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$count ${count == 1 ? 'item' : 'items'}',
                              style: const TextStyle(
                                color: WisaalColors.textGroupSmall,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!arranging)
                        const Icon(
                          Symbols.chevron_right,
                          size: 19,
                          color: WisaalColors.textIconMuted,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    super.key,
    this.index = 0,
    required this.quick,
    required this.arranging,
    required this.showTopBorder,
    required this.entry,
    required this.onTap,
    required this.onHold,
    required this.onMore,
    required this.showMore,
  });

  final int index;
  final bool quick;
  final bool arranging;
  final bool showTopBorder;
  final Entry entry;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final VoidCallback onMore;
  final bool showMore;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: showTopBorder ? WisaalColors.white : Colors.transparent,
          ),
        ),
      ),
      child: Container(
        constraints: BoxConstraints(minHeight: quick ? 72 : 64),
        child: Row(
          children: [
            if (arranging) _DragHandle(index: index),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: arranging ? null : onTap,
                onLongPress: arranging ? null : onHold,
                child: Semantics(
                  button: true,
                  label: entry.text,
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.fromLTRB(
                      14,
                      quick ? 14 : 12,
                      8,
                      quick ? 14 : 12,
                    ),
                    child: Text(
                      entry.text,
                      style: TextStyle(
                        color: quick
                            ? WisaalColors.inkText
                            : WisaalColors.inkPrimary,
                        fontSize: quick ? 15 : 14,
                        fontWeight: quick ? FontWeight.w600 : FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (showMore)
              SizedBox(
                width: 50,
                child: Tappable(
                  label: 'More options for ${entry.text}',
                  radius: BorderRadius.zero,
                  onTap: onMore,
                  child: const Center(
                    child: Icon(
                      Symbols.more_vert,
                      size: 20,
                      color: WisaalColors.textIcon,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return ReorderableDragStartListener(
      index: index,
      child: const SizedBox(
        width: 42,
        height: 48,
        child: Center(
          child: Icon(
            Symbols.drag_indicator,
            size: 22,
            color: WisaalColors.textIconMuted,
          ),
        ),
      ),
    );
  }
}

class _EmptyGroup extends StatelessWidget {
  const _EmptyGroup({
    required this.quick,
    required this.noun,
    required this.onAdd,
  });

  final bool quick;
  final String noun;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 420,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(34, 20, 34, 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: WisaalColors.greenPale,
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 52,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: WisaalColors.greenLight,
                  border: Border.all(color: WisaalColors.greenBorder, width: 3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Symbols.add,
                  size: 32,
                  color: WisaalColors.green,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No $noun here yet',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 7),
            const Text(
              'Add an item or create a subgroup to organize this group.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: WisaalColors.textSecondary,
                fontSize: 11,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 44,
              child: Tappable(
                label: 'Add',
                color: WisaalColors.green,
                radius: BorderRadius.circular(12),
                onTap: onAdd,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Symbols.add, size: 16, color: WisaalColors.white),
                      SizedBox(width: 5),
                      Text(
                        'Add',
                        style: TextStyle(
                          color: WisaalColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.quick, required this.onTap});

  final bool quick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WisaalColors.green,
      borderRadius: BorderRadius.circular(quick ? 13 : 15),
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(quick ? 13 : 15),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3D21432A),
              blurRadius: 26,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Tappable(
          label: 'Add',
          color: WisaalColors.green,
          radius: BorderRadius.circular(quick ? 13 : 15),
          onTap: onTap,
          child: Container(
            height: quick ? 46 : 50,
            padding: EdgeInsets.symmetric(horizontal: quick ? 17 : 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Symbols.add, size: 20, color: WisaalColors.white),
                const SizedBox(width: 6),
                Text(
                  'Add',
                  style: TextStyle(
                    color: WisaalColors.white,
                    fontSize: quick ? 12 : 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: const ColoredBox(color: WisaalColors.scrimSheet),
        ),
      ),
    );
  }
}

class _SheetContainer extends StatelessWidget {
  const _SheetContainer({
    required this.child,
    required this.padding,
    required this.radius,
  });

  final Widget child;
  final EdgeInsets padding;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: WisaalColors.white,
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x33142218),
            blurRadius: 48,
            offset: Offset(0, -18),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 112),
      child: Tappable(
        label: title,
        color: tint,
        radius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: WisaalColors.green),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: WisaalColors.textHint,
                  fontSize: 10,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? WisaalColors.danger : WisaalColors.inkPrimary;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: Tappable(
        label: label,
        radius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
    this.semanticsLabel,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Tappable(
        label: semanticsLabel ?? label,
        enabled: onTap != null,
        color: color,
        radius: BorderRadius.circular(12),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
