import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/data/app_store.dart';
import 'package:wisaal/data/models.dart';

void main() {
  test('adding, editing and deleting statements updates the group', () {
    final store = AppStore();
    store.saveEntry(
      kind: ManagerKind.quick,
      group: 'Emergencies',
      text: 'Call an ambulance',
    );
    expect(store.quick.groups['Emergencies']!.map((e) => e.text), [
      'Call an ambulance',
    ]);

    final added = store.quick.groups['Emergencies']!.single;
    store.saveEntry(
      kind: ManagerKind.quick,
      id: added.id,
      group: 'Directions',
      text: 'Where is the hospital?',
    );
    expect(store.quick.groups['Emergencies'], isEmpty);
    expect(
      store.quick.groups['Directions']!.last.text,
      'Where is the hospital?',
    );

    store.deleteEntry(
      kind: ManagerKind.quick,
      group: 'Directions',
      id: added.id,
    );
    expect(
      store.quick.groups['Directions']!.map((e) => e.id),
      isNot(contains(added.id)),
    );
  });

  test('creating a group rejects a duplicate name and nests subgroups', () {
    final store = AppStore();
    expect(
      store.createGroup(kind: ManagerKind.context, name: 'Health'),
      isNotNull,
    );
    expect(store.createGroup(kind: ManagerKind.context, name: 'Shops'), isNull);
    expect(store.contexts.roots, contains('Shops'));

    expect(
      store.createGroup(
        kind: ManagerKind.context,
        name: 'Clinics',
        parent: 'Health',
      ),
      isNull,
    );
    expect(store.contexts.nested['Health'], contains('Clinics'));
    expect(store.contexts.parentOf('Clinics'), 'Health');
  });

  test('reordering uses the final index that ReorderableListView reports', () {
    final store = AppStore();
    store.reorderGroups(kind: ManagerKind.context, oldIndex: 0, newIndex: 2);
    expect(store.contexts.roots, ['Travel', 'Money', 'Health']);

    store.reorderEntries(
      kind: ManagerKind.quick,
      group: 'About me',
      oldIndex: 0,
      newIndex: 3,
    );
    expect(store.quick.groups['About me']!.map((e) => e.id), [
      'about-2',
      'about-3',
      'about-4',
      'about-1',
    ]);
  });
}
