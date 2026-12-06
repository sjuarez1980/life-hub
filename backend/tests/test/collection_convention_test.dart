@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Guards the base convention: every user-data collection on the server must
/// have been built with createOwnedCollection() (pb_hooks/lib/owned_collection.js).
/// A collection added any other way fails here.
void main() {
  const ownerRule = 'owner = @request.auth.id';
  const createRule =
      '@request.auth.id != "" && @request.body.owner = @request.auth.id';
  const updateRule =
      'owner = @request.auth.id && '
      '(@request.body.owner:isset = false || '
      '@request.body.owner = @request.auth.id)';

  late List<Map<String, Object?>> collections;

  setUpAll(() async {
    final superuser = await Pb.superuser(PbConfig.load());
    final res = await superuser.get('/api/collections', {'perPage': '500'});
    expect(res.status, 200, reason: '$res');
    collections = res.items;
  });

  Map<String, Object?> byName(String name) =>
      collections.firstWhere((c) => c['name'] == name);

  Map<String, Object?>? field(Map<String, Object?> collection, String name) =>
      (collection['fields']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .where((f) => f['name'] == name)
          .firstOrNull;

  test('sync_probe exists with a title field', () {
    final probe = byName('sync_probe');
    expect(field(probe, 'title')?['type'], 'text');
    expect(field(probe, 'title')?['required'], isTrue);
  });

  test('sync_probe has one optional attachment of at most 5 MB', () {
    final attachment = field(byName('sync_probe'), 'attachment');
    expect(attachment?['type'], 'file');
    expect(attachment?['maxSelect'], 1);
    expect(attachment?['maxSize'], 5 * 1024 * 1024);
    expect(attachment?['required'], isFalse);
  });

  test('categories, tags and tasks have their fields', () {
    String? type(String collection, String name) =>
        field(byName(collection), name)?['type'] as String?;

    expect(
      {for (final f in ['name', 'color', 'icon', 'section', 'sort']) f: type('categories', f)},
      {'name': 'text', 'color': 'text', 'icon': 'text', 'section': 'text', 'sort': 'number'},
    );
    expect(type('tags', 'name'), 'text');
    expect(type('tags', 'color'), 'text');
    expect({
      for (final f in [
        'title', 'notes', 'due_date', 'due_time', 'priority', 'status',
        'category', 'tags', 'recurrence', 'focus_date', 'section',
        'project_id', 'person_id', 'estimated_minutes', 'completed_at',
        'sort_order', 'rolled_from_date',
      ])
        f: type('tasks', f),
    }, {
      'title': 'text', 'notes': 'text', 'due_date': 'text', 'due_time': 'text',
      'priority': 'select', 'status': 'select', 'category': 'text',
      'tags': 'json', 'recurrence': 'text', 'focus_date': 'text',
      'section': 'text', 'project_id': 'text', 'person_id': 'text',
      'estimated_minutes': 'number', 'completed_at': 'date',
      'sort_order': 'number', 'rolled_from_date': 'text',
    });
    final tasks = byName('tasks');
    expect(field(tasks, 'title')?['required'], isTrue);
    expect(field(tasks, 'priority')?['values'], ['none', 'low', 'medium', 'high']);
    expect(field(tasks, 'status')?['values'], [
      'not_started', 'in_progress', 'completed', 'postponed', 'archived',
    ]);
  });

  test('events and user_settings have their fields', () {
    String? type(String collection, String name) =>
        field(byName(collection), name)?['type'] as String?;
    expect({
      for (final f in [
        'title', 'start_date', 'end_date', 'start_time', 'end_time', 'all_day',
        'category', 'person_id', 'location', 'notes', 'reminder_minutes',
        'recurrence', 'exception_dates', 'linked_type', 'linked_id',
        'time_zone', 'series_id', 'original_date',
      ])
        f: type('events', f),
    }, {
      'title': 'text', 'start_date': 'text', 'end_date': 'text',
      'start_time': 'text', 'end_time': 'text', 'all_day': 'bool',
      'category': 'text', 'person_id': 'text', 'location': 'text',
      'notes': 'text', 'reminder_minutes': 'json', 'recurrence': 'text',
      'exception_dates': 'json', 'linked_type': 'select', 'linked_id': 'text',
      'time_zone': 'text', 'series_id': 'text', 'original_date': 'text',
    });
    expect(field(byName('events'), 'linked_type')?['values'], [
      'task', 'appointment', 'bill', 'meal', 'workout', 'memory', 'activity',
    ]);
    expect(type('user_settings', 'time_zone'), 'text');
    expect(type('user_settings', 'show_us_holidays'), 'bool');
    expect(type('user_settings', 'week_start'), 'select');
    expect(field(byName('user_settings'), 'week_start')?['values'], [
      'sunday', 'monday', 'saturday',
    ]);
  });

  test('notes, lists, list_items and the task reminder have their fields', () {
    String? type(String collection, String name) =>
        field(byName(collection), name)?['type'] as String?;
    expect({
      for (final f in ['title', 'content', 'category', 'tags', 'pinned', 'archived'])
        f: type('notes', f),
    }, {
      'title': 'text', 'content': 'text', 'category': 'text', 'tags': 'json',
      'pinned': 'bool', 'archived': 'bool',
    });
    expect({
      for (final f in ['name', 'list_type', 'archived', 'sort_order']) f: type('lists', f),
    }, {'name': 'text', 'list_type': 'select', 'archived': 'bool', 'sort_order': 'number'});
    expect({
      for (final f in ['list_id', 'name', 'quantity', 'checked', 'notes', 'sort_order'])
        f: type('list_items', f),
    }, {
      'list_id': 'text', 'name': 'text', 'quantity': 'text', 'checked': 'bool',
      'notes': 'text', 'sort_order': 'number',
    });
    expect(type('tasks', 'reminder_minutes'), 'json');
  });

  test('daily_notes and the day hours have their fields', () {
    String? type(String collection, String name) =>
        field(byName(collection), name)?['type'] as String?;
    expect({
      for (final f in ['date', 'intention', 'notes', 'tomorrow_reminders'])
        f: type('daily_notes', f),
    }, {
      'date': 'text', 'intention': 'text', 'notes': 'text', 'tomorrow_reminders': 'json',
    });
    expect(type('user_settings', 'day_start'), 'text');
    expect(type('user_settings', 'day_end'), 'text');
  });

  test('notes have links, and note_attachments a protected file', () {
    expect(field(byName('notes'), 'links')?['type'], 'json');
    final attachments = byName('note_attachments');
    String? type(String name) => field(attachments, name)?['type'] as String?;
    expect({
      for (final f in ['note_id', 'name', 'mime_type', 'size', 'file']) f: type(f),
    }, {
      'note_id': 'text', 'name': 'text', 'mime_type': 'text', 'size': 'number', 'file': 'file',
    });
    final file = field(attachments, 'file')!;
    expect(file['protected'], isTrue, reason: 'downloads need a file token');
    expect(file['maxSelect'], 1);
    expect(file['maxSize'], 20 * 1024 * 1024);
  });

  test('lists have template and active-grocery flags; items the Lists fields', () {
    String? type(String collection, String name) =>
        field(byName(collection), name)?['type'] as String?;
    expect(type('lists', 'is_template'), 'bool');
    expect(type('lists', 'is_active_grocery'), 'bool');
    expect(
      (byName('lists')['indexes']! as List).any(
        (i) => '$i'.contains('UNIQUE') && '$i'.contains('is_active_grocery'),
      ),
      isTrue,
      reason: 'one active grocery list per account',
    );
    expect({
      for (final f in [
        'unit', 'category', 'priority', 'due_date', 'assigned_person_id',
        'source_type', 'source_id',
      ])
        f: type('list_items', f),
    }, {
      'unit': 'text', 'category': 'text', 'priority': 'select', 'due_date': 'text',
      'assigned_person_id': 'text', 'source_type': 'select', 'source_id': 'text',
    });
    expect(field(byName('list_items'), 'priority')?['values'], [
      'none', 'low', 'medium', 'high',
    ]);
    expect(field(byName('list_items'), 'source_type')?['values'], ['recipe', 'project']);
  });

  test('user_settings has the Settings fields and a protected profile photo', () {
    String? type(String name) => field(byName('user_settings'), name)?['type'] as String?;
    expect({
      for (final f in [
        'display_name', 'avatar', 'date_format', 'default_calendar_view',
        'default_reminder_minutes', 'theme_mode', 'font_size', 'weather_city',
        'weather_lat', 'weather_lon', 'notifications', 'dashboard_layout', 'privacy_mode',
        'dashboard_quote',
      ])
        f: type(f),
    }, {
      'display_name': 'text', 'avatar': 'file', 'date_format': 'select',
      'default_calendar_view': 'select', 'default_reminder_minutes': 'json',
      'theme_mode': 'select', 'font_size': 'select', 'weather_city': 'text',
      'weather_lat': 'number', 'weather_lon': 'number', 'notifications': 'json',
      'dashboard_layout': 'json', 'privacy_mode': 'bool', 'dashboard_quote': 'text',
    });
    final avatar = field(byName('user_settings'), 'avatar')!;
    expect(avatar['protected'], isTrue);
    expect(avatar['maxSize'], 5 * 1024 * 1024);
  });

  test('weekly_plans has its fields', () {
    String? type(String name) => field(byName('weekly_plans'), name)?['type'] as String?;
    expect({
      for (final f in ['week_start', 'top_priorities', 'focus', 'notes', 'reflection'])
        f: type(f),
    }, {
      'week_start': 'text', 'top_priorities': 'json', 'focus': 'text',
      'notes': 'text', 'reflection': 'text',
    });
  });

  test('users: no public sign-up, each user sees only themselves', () {
    final users = byName('users');
    expect(users['createRule'], isNull, reason: 'null = superusers only');
    expect(users['deleteRule'], isNull);
    expect(users['listRule'], 'id = @request.auth.id');
    expect(users['viewRule'], 'id = @request.auth.id');
    expect(
      users['updateRule'],
      'id = @request.auth.id && '
      '@request.body.password_change_required:isset = false',
    );
    expect(field(users, 'name')?['type'], 'text');
    expect(field(users, 'avatar')?['type'], 'file');
    expect(field(users, 'password_change_required')?['type'], 'bool');
  });

  test('every user-data collection follows the owned convention', () {
    final usersId = byName('users')['id'];
    final owned = collections
        .where((c) => c['type'] == 'base' && c['system'] != true)
        .toList();
    expect(owned, isNotEmpty);

    for (final c in owned) {
      final name = c['name'];
      final reason = 'collection "$name"';

      final owner = field(c, 'owner');
      expect(owner?['type'], 'relation', reason: reason);
      expect(owner?['collectionId'], usersId, reason: reason);
      expect(owner?['required'], isTrue, reason: reason);
      expect(owner?['maxSelect'], 1, reason: reason);

      expect(field(c, 'deleted')?['type'], 'bool', reason: reason);
      expect(field(c, 'client_updated')?['type'], 'date', reason: reason);
      final created = field(c, 'created');
      final updated = field(c, 'updated');
      expect(created?['type'], 'autodate', reason: reason);
      expect(created?['onCreate'], isTrue, reason: reason);
      expect(updated?['type'], 'autodate', reason: reason);
      expect(updated?['onUpdate'], isTrue, reason: reason);

      expect(c['listRule'], ownerRule, reason: reason);
      expect(c['viewRule'], ownerRule, reason: reason);
      expect(c['deleteRule'], ownerRule, reason: reason);
      expect(c['createRule'], createRule, reason: reason);
      expect(c['updateRule'], updateRule, reason: reason);
    }
  });

  test('no view collections or extra auth collections slip past the rules',
      () {
    final unexpected = collections
        .where(
          (c) =>
              c['system'] != true &&
              c['type'] != 'base' &&
              c['name'] != 'users',
        )
        .map((c) => c['name'])
        .toList();
    expect(
      unexpected,
      isEmpty,
      reason: 'view or auth collections need their own privacy review',
    );
  });
}
