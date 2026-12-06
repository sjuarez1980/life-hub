// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SyncProbeTable extends SyncProbe
    with TableInfo<$SyncProbeTable, SyncProbeRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncProbeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($SyncProbeTable.$convertersyncState);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attachmentMeta = const VerificationMeta(
    'attachment',
  );
  @override
  late final GeneratedColumn<String> attachment = GeneratedColumn<String>(
    'attachment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    attachment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_probe';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncProbeRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('attachment')) {
      context.handle(
        _attachmentMeta,
        attachment.isAcceptableOrUnknown(data['attachment']!, _attachmentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncProbeRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncProbeRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $SyncProbeTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      attachment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment'],
      )!,
    );
  }

  @override
  $SyncProbeTable createAlias(String alias) {
    return $SyncProbeTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
}

class SyncProbeRecord extends DataClass implements Insertable<SyncProbeRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String title;

  /// The server file name of the optional attachment ('' when none).
  final String attachment;
  const SyncProbeRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.title,
    required this.attachment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $SyncProbeTable.$convertersyncState.toSql(syncState),
      );
    }
    map['title'] = Variable<String>(title);
    map['attachment'] = Variable<String>(attachment);
    return map;
  }

  SyncProbeCompanion toCompanion(bool nullToAbsent) {
    return SyncProbeCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      title: Value(title),
      attachment: Value(attachment),
    );
  }

  factory SyncProbeRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncProbeRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $SyncProbeTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      title: serializer.fromJson<String>(json['title']),
      attachment: serializer.fromJson<String>(json['attachment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $SyncProbeTable.$convertersyncState.toJson(syncState),
      ),
      'title': serializer.toJson<String>(title),
      'attachment': serializer.toJson<String>(attachment),
    };
  }

  SyncProbeRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? title,
    String? attachment,
  }) => SyncProbeRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    title: title ?? this.title,
    attachment: attachment ?? this.attachment,
  );
  SyncProbeRecord copyWithCompanion(SyncProbeCompanion data) {
    return SyncProbeRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      title: data.title.present ? data.title.value : this.title,
      attachment: data.attachment.present
          ? data.attachment.value
          : this.attachment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncProbeRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('attachment: $attachment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    attachment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncProbeRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.title == this.title &&
          other.attachment == this.attachment);
}

class SyncProbeCompanion extends UpdateCompanion<SyncProbeRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> title;
  final Value<String> attachment;
  final Value<int> rowid;
  const SyncProbeCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.title = const Value.absent(),
    this.attachment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncProbeCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String title,
    this.attachment = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       title = Value(title);
  static Insertable<SyncProbeRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? title,
    Expression<String>? attachment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (title != null) 'title': title,
      if (attachment != null) 'attachment': attachment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncProbeCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? title,
    Value<String>? attachment,
    Value<int>? rowid,
  }) {
    return SyncProbeCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      title: title ?? this.title,
      attachment: attachment ?? this.attachment,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $SyncProbeTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (attachment.present) {
      map['attachment'] = Variable<String>(attachment.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncProbeCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('attachment: $attachment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($CategoriesTable.$convertersyncState);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    color,
    icon,
    section,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $CategoriesTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
}

class CategoryRecord extends DataClass implements Insertable<CategoryRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String name;

  /// A category color name from the theme (PlannerCategory.name), such as
  /// "work". Never a color value: colors come only from the theme.
  final String color;

  /// A Material icon name, such as "work".
  final String? icon;

  /// The planner section it belongs to (work, home, family, personal).
  final String? section;
  final int sort;
  const CategoryRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.name,
    required this.color,
    this.icon,
    this.section,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $CategoriesTable.$convertersyncState.toSql(syncState),
      );
    }
    map['name'] = Variable<String>(name);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    if (!nullToAbsent || section != null) {
      map['section'] = Variable<String>(section);
    }
    map['sort'] = Variable<int>(sort);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      name: Value(name),
      color: Value(color),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      section: section == null && nullToAbsent
          ? const Value.absent()
          : Value(section),
      sort: Value(sort),
    );
  }

  factory CategoryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $CategoriesTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String>(json['color']),
      icon: serializer.fromJson<String?>(json['icon']),
      section: serializer.fromJson<String?>(json['section']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $CategoriesTable.$convertersyncState.toJson(syncState),
      ),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String>(color),
      'icon': serializer.toJson<String?>(icon),
      'section': serializer.toJson<String?>(section),
      'sort': serializer.toJson<int>(sort),
    };
  }

  CategoryRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? name,
    String? color,
    Value<String?> icon = const Value.absent(),
    Value<String?> section = const Value.absent(),
    int? sort,
  }) => CategoryRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    name: name ?? this.name,
    color: color ?? this.color,
    icon: icon.present ? icon.value : this.icon,
    section: section.present ? section.value : this.section,
    sort: sort ?? this.sort,
  );
  CategoryRecord copyWithCompanion(CategoriesCompanion data) {
    return CategoryRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      icon: data.icon.present ? data.icon.value : this.icon,
      section: data.section.present ? data.section.value : this.section,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('section: $section, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    color,
    icon,
    section,
    sort,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.name == this.name &&
          other.color == this.color &&
          other.icon == this.icon &&
          other.section == this.section &&
          other.sort == this.sort);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> name;
  final Value<String> color;
  final Value<String?> icon;
  final Value<String?> section;
  final Value<int> sort;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.section = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String name,
    required String color,
    this.icon = const Value.absent(),
    this.section = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       name = Value(name),
       color = Value(color);
  static Insertable<CategoryRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? name,
    Expression<String>? color,
    Expression<String>? icon,
    Expression<String>? section,
    Expression<int>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (icon != null) 'icon': icon,
      if (section != null) 'section': section,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? name,
    Value<String>? color,
    Value<String?>? icon,
    Value<String?>? section,
    Value<int>? sort,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      section: section ?? this.section,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $CategoriesTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('section: $section, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskTagsTable extends TaskTags
    with TableInfo<$TaskTagsTable, TagRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($TaskTagsTable.$convertersyncState);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    color,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $TaskTagsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
    );
  }

  @override
  $TaskTagsTable createAlias(String alias) {
    return $TaskTagsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
}

class TagRecord extends DataClass implements Insertable<TagRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String name;

  /// A category color name from the theme, or null for the default.
  final String? color;
  const TagRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.name,
    this.color,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $TaskTagsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    return map;
  }

  TaskTagsCompanion toCompanion(bool nullToAbsent) {
    return TaskTagsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      name: Value(name),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
    );
  }

  factory TagRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $TaskTagsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String?>(json['color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $TaskTagsTable.$convertersyncState.toJson(syncState),
      ),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String?>(color),
    };
  }

  TagRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? name,
    Value<String?> color = const Value.absent(),
  }) => TagRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    name: name ?? this.name,
    color: color.present ? color.value : this.color,
  );
  TagRecord copyWithCompanion(TaskTagsCompanion data) {
    return TagRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    color,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.name == this.name &&
          other.color == this.color);
}

class TaskTagsCompanion extends UpdateCompanion<TagRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> name;
  final Value<String?> color;
  final Value<int> rowid;
  const TaskTagsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskTagsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String name,
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       name = Value(name);
  static Insertable<TagRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? name,
    Expression<String>? color,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskTagsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? name,
    Value<String?>? color,
    Value<int>? rowid,
  }) {
    return TaskTagsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      name: name ?? this.name,
      color: color ?? this.color,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $TaskTagsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskTagsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($TasksTable.$convertersyncState);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($TasksTable.$converterdueDaten);
  static const VerificationMeta _dueTimeMeta = const VerificationMeta(
    'dueTime',
  );
  @override
  late final GeneratedColumn<String> dueTime = GeneratedColumn<String>(
    'due_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TaskPriority, String> priority =
      GeneratedColumn<String>(
        'priority',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TaskPriority.none.wire),
      ).withConverter<TaskPriority>($TasksTable.$converterpriority);
  @override
  late final GeneratedColumnWithTypeConverter<TaskStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TaskStatus.notStarted.wire),
      ).withConverter<TaskStatus>($TasksTable.$converterstatus);
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($TasksTable.$convertertags);
  static const VerificationMeta _recurrenceMeta = const VerificationMeta(
    'recurrence',
  );
  @override
  late final GeneratedColumn<String> recurrence = GeneratedColumn<String>(
    'recurrence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> focusDate =
      GeneratedColumn<String>(
        'focus_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($TasksTable.$converterfocusDaten);
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentTaskIdMeta = const VerificationMeta(
    'parentTaskId',
  );
  @override
  late final GeneratedColumn<String> parentTaskId = GeneratedColumn<String>(
    'parent_task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedMinutesMeta = const VerificationMeta(
    'estimatedMinutes',
  );
  @override
  late final GeneratedColumn<int> estimatedMinutes = GeneratedColumn<int>(
    'estimated_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String>
  rolledFromDate = GeneratedColumn<String>(
    'rolled_from_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<LocalDate?>($TasksTable.$converterrolledFromDaten);
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  reminderMinutes = GeneratedColumn<String>(
    'reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<int>>($TasksTable.$converterreminderMinutes);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    notes,
    dueDate,
    dueTime,
    priority,
    status,
    category,
    tags,
    recurrence,
    focusDate,
    section,
    projectId,
    personId,
    parentTaskId,
    estimatedMinutes,
    completedAt,
    sortOrder,
    rolledFromDate,
    reminderMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('due_time')) {
      context.handle(
        _dueTimeMeta,
        dueTime.isAcceptableOrUnknown(data['due_time']!, _dueTimeMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('recurrence')) {
      context.handle(
        _recurrenceMeta,
        recurrence.isAcceptableOrUnknown(data['recurrence']!, _recurrenceMeta),
      );
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('parent_task_id')) {
      context.handle(
        _parentTaskIdMeta,
        parentTaskId.isAcceptableOrUnknown(
          data['parent_task_id']!,
          _parentTaskIdMeta,
        ),
      );
    }
    if (data.containsKey('estimated_minutes')) {
      context.handle(
        _estimatedMinutesMeta,
        estimatedMinutes.isAcceptableOrUnknown(
          data['estimated_minutes']!,
          _estimatedMinutesMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $TasksTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      dueDate: $TasksTable.$converterdueDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        ),
      ),
      dueTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_time'],
      ),
      priority: $TasksTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        )!,
      ),
      status: $TasksTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      tags: $TasksTable.$convertertags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        )!,
      ),
      recurrence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence'],
      ),
      focusDate: $TasksTable.$converterfocusDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}focus_date'],
        ),
      ),
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      ),
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      parentTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_task_id'],
      ),
      estimatedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_minutes'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort_order'],
      )!,
      rolledFromDate: $TasksTable.$converterrolledFromDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rolled_from_date'],
        ),
      ),
      reminderMinutes: $TasksTable.$converterreminderMinutes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder_minutes'],
        )!,
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<LocalDate, String> $converterdueDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterdueDaten =
      NullAwareTypeConverter.wrap($converterdueDate);
  static TypeConverter<TaskPriority, String> $converterpriority =
      priorityConverter;
  static TypeConverter<TaskStatus, String> $converterstatus = statusConverter;
  static TypeConverter<List<String>, String> $convertertags =
      const IdListConverter();
  static TypeConverter<LocalDate, String> $converterfocusDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterfocusDaten =
      NullAwareTypeConverter.wrap($converterfocusDate);
  static TypeConverter<LocalDate, String> $converterrolledFromDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterrolledFromDaten =
      NullAwareTypeConverter.wrap($converterrolledFromDate);
  static TypeConverter<List<int>, String> $converterreminderMinutes =
      const IntListConverter();
}

class TaskRecord extends DataClass implements Insertable<TaskRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String title;
  final String? notes;
  final LocalDate? dueDate;

  /// Local wall-clock time "HH:MM" on [dueDate].
  final String? dueTime;
  final TaskPriority priority;
  final TaskStatus status;

  /// A category id.
  final String? category;

  /// Tag ids, as a JSON array.
  final List<String> tags;

  /// How it repeats: an RFC 5545 RRULE such as "RRULE:FREQ=WEEKLY;BYDAY=MO".
  final String? recurrence;

  /// The day it is on Today's Focus, if any.
  final LocalDate? focusDate;

  /// work, home, family, personal, ...
  final String? section;
  final String? projectId;
  final String? personId;

  /// The task this one is a subtask of (Step 2.4).
  final String? parentTaskId;

  /// 0 when there is no estimate.
  final int estimatedMinutes;

  /// When it was completed (UTC).
  final DateTime? completedAt;
  final double sortOrder;

  /// The date it was carried forward from, when unfinished work rolled over.
  final LocalDate? rolledFromDate;

  /// Reminders: minutes before the due time (0 = at the time), such as
  /// [0, 15]. Empty for no reminder. A quick-add Reminder is a task with
  /// [0].
  final List<int> reminderMinutes;
  const TaskRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.title,
    this.notes,
    this.dueDate,
    this.dueTime,
    required this.priority,
    required this.status,
    this.category,
    required this.tags,
    this.recurrence,
    this.focusDate,
    this.section,
    this.projectId,
    this.personId,
    this.parentTaskId,
    required this.estimatedMinutes,
    this.completedAt,
    required this.sortOrder,
    this.rolledFromDate,
    required this.reminderMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $TasksTable.$convertersyncState.toSql(syncState),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(
        $TasksTable.$converterdueDaten.toSql(dueDate),
      );
    }
    if (!nullToAbsent || dueTime != null) {
      map['due_time'] = Variable<String>(dueTime);
    }
    {
      map['priority'] = Variable<String>(
        $TasksTable.$converterpriority.toSql(priority),
      );
    }
    {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    {
      map['tags'] = Variable<String>($TasksTable.$convertertags.toSql(tags));
    }
    if (!nullToAbsent || recurrence != null) {
      map['recurrence'] = Variable<String>(recurrence);
    }
    if (!nullToAbsent || focusDate != null) {
      map['focus_date'] = Variable<String>(
        $TasksTable.$converterfocusDaten.toSql(focusDate),
      );
    }
    if (!nullToAbsent || section != null) {
      map['section'] = Variable<String>(section);
    }
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    if (!nullToAbsent || parentTaskId != null) {
      map['parent_task_id'] = Variable<String>(parentTaskId);
    }
    map['estimated_minutes'] = Variable<int>(estimatedMinutes);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['sort_order'] = Variable<double>(sortOrder);
    if (!nullToAbsent || rolledFromDate != null) {
      map['rolled_from_date'] = Variable<String>(
        $TasksTable.$converterrolledFromDaten.toSql(rolledFromDate),
      );
    }
    {
      map['reminder_minutes'] = Variable<String>(
        $TasksTable.$converterreminderMinutes.toSql(reminderMinutes),
      );
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      title: Value(title),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      dueTime: dueTime == null && nullToAbsent
          ? const Value.absent()
          : Value(dueTime),
      priority: Value(priority),
      status: Value(status),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      tags: Value(tags),
      recurrence: recurrence == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrence),
      focusDate: focusDate == null && nullToAbsent
          ? const Value.absent()
          : Value(focusDate),
      section: section == null && nullToAbsent
          ? const Value.absent()
          : Value(section),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      parentTaskId: parentTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentTaskId),
      estimatedMinutes: Value(estimatedMinutes),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      sortOrder: Value(sortOrder),
      rolledFromDate: rolledFromDate == null && nullToAbsent
          ? const Value.absent()
          : Value(rolledFromDate),
      reminderMinutes: Value(reminderMinutes),
    );
  }

  factory TaskRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $TasksTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      dueDate: serializer.fromJson<LocalDate?>(json['dueDate']),
      dueTime: serializer.fromJson<String?>(json['dueTime']),
      priority: serializer.fromJson<TaskPriority>(json['priority']),
      status: serializer.fromJson<TaskStatus>(json['status']),
      category: serializer.fromJson<String?>(json['category']),
      tags: serializer.fromJson<List<String>>(json['tags']),
      recurrence: serializer.fromJson<String?>(json['recurrence']),
      focusDate: serializer.fromJson<LocalDate?>(json['focusDate']),
      section: serializer.fromJson<String?>(json['section']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      personId: serializer.fromJson<String?>(json['personId']),
      parentTaskId: serializer.fromJson<String?>(json['parentTaskId']),
      estimatedMinutes: serializer.fromJson<int>(json['estimatedMinutes']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      sortOrder: serializer.fromJson<double>(json['sortOrder']),
      rolledFromDate: serializer.fromJson<LocalDate?>(json['rolledFromDate']),
      reminderMinutes: serializer.fromJson<List<int>>(json['reminderMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $TasksTable.$convertersyncState.toJson(syncState),
      ),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String?>(notes),
      'dueDate': serializer.toJson<LocalDate?>(dueDate),
      'dueTime': serializer.toJson<String?>(dueTime),
      'priority': serializer.toJson<TaskPriority>(priority),
      'status': serializer.toJson<TaskStatus>(status),
      'category': serializer.toJson<String?>(category),
      'tags': serializer.toJson<List<String>>(tags),
      'recurrence': serializer.toJson<String?>(recurrence),
      'focusDate': serializer.toJson<LocalDate?>(focusDate),
      'section': serializer.toJson<String?>(section),
      'projectId': serializer.toJson<String?>(projectId),
      'personId': serializer.toJson<String?>(personId),
      'parentTaskId': serializer.toJson<String?>(parentTaskId),
      'estimatedMinutes': serializer.toJson<int>(estimatedMinutes),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'sortOrder': serializer.toJson<double>(sortOrder),
      'rolledFromDate': serializer.toJson<LocalDate?>(rolledFromDate),
      'reminderMinutes': serializer.toJson<List<int>>(reminderMinutes),
    };
  }

  TaskRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? title,
    Value<String?> notes = const Value.absent(),
    Value<LocalDate?> dueDate = const Value.absent(),
    Value<String?> dueTime = const Value.absent(),
    TaskPriority? priority,
    TaskStatus? status,
    Value<String?> category = const Value.absent(),
    List<String>? tags,
    Value<String?> recurrence = const Value.absent(),
    Value<LocalDate?> focusDate = const Value.absent(),
    Value<String?> section = const Value.absent(),
    Value<String?> projectId = const Value.absent(),
    Value<String?> personId = const Value.absent(),
    Value<String?> parentTaskId = const Value.absent(),
    int? estimatedMinutes,
    Value<DateTime?> completedAt = const Value.absent(),
    double? sortOrder,
    Value<LocalDate?> rolledFromDate = const Value.absent(),
    List<int>? reminderMinutes,
  }) => TaskRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    title: title ?? this.title,
    notes: notes.present ? notes.value : this.notes,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    dueTime: dueTime.present ? dueTime.value : this.dueTime,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    category: category.present ? category.value : this.category,
    tags: tags ?? this.tags,
    recurrence: recurrence.present ? recurrence.value : this.recurrence,
    focusDate: focusDate.present ? focusDate.value : this.focusDate,
    section: section.present ? section.value : this.section,
    projectId: projectId.present ? projectId.value : this.projectId,
    personId: personId.present ? personId.value : this.personId,
    parentTaskId: parentTaskId.present ? parentTaskId.value : this.parentTaskId,
    estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    sortOrder: sortOrder ?? this.sortOrder,
    rolledFromDate: rolledFromDate.present
        ? rolledFromDate.value
        : this.rolledFromDate,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
  );
  TaskRecord copyWithCompanion(TasksCompanion data) {
    return TaskRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      dueTime: data.dueTime.present ? data.dueTime.value : this.dueTime,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      category: data.category.present ? data.category.value : this.category,
      tags: data.tags.present ? data.tags.value : this.tags,
      recurrence: data.recurrence.present
          ? data.recurrence.value
          : this.recurrence,
      focusDate: data.focusDate.present ? data.focusDate.value : this.focusDate,
      section: data.section.present ? data.section.value : this.section,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      personId: data.personId.present ? data.personId.value : this.personId,
      parentTaskId: data.parentTaskId.present
          ? data.parentTaskId.value
          : this.parentTaskId,
      estimatedMinutes: data.estimatedMinutes.present
          ? data.estimatedMinutes.value
          : this.estimatedMinutes,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      rolledFromDate: data.rolledFromDate.present
          ? data.rolledFromDate.value
          : this.rolledFromDate,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('dueDate: $dueDate, ')
          ..write('dueTime: $dueTime, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('category: $category, ')
          ..write('tags: $tags, ')
          ..write('recurrence: $recurrence, ')
          ..write('focusDate: $focusDate, ')
          ..write('section: $section, ')
          ..write('projectId: $projectId, ')
          ..write('personId: $personId, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('completedAt: $completedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rolledFromDate: $rolledFromDate, ')
          ..write('reminderMinutes: $reminderMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    notes,
    dueDate,
    dueTime,
    priority,
    status,
    category,
    tags,
    recurrence,
    focusDate,
    section,
    projectId,
    personId,
    parentTaskId,
    estimatedMinutes,
    completedAt,
    sortOrder,
    rolledFromDate,
    reminderMinutes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.dueDate == this.dueDate &&
          other.dueTime == this.dueTime &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.category == this.category &&
          other.tags == this.tags &&
          other.recurrence == this.recurrence &&
          other.focusDate == this.focusDate &&
          other.section == this.section &&
          other.projectId == this.projectId &&
          other.personId == this.personId &&
          other.parentTaskId == this.parentTaskId &&
          other.estimatedMinutes == this.estimatedMinutes &&
          other.completedAt == this.completedAt &&
          other.sortOrder == this.sortOrder &&
          other.rolledFromDate == this.rolledFromDate &&
          other.reminderMinutes == this.reminderMinutes);
}

class TasksCompanion extends UpdateCompanion<TaskRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> title;
  final Value<String?> notes;
  final Value<LocalDate?> dueDate;
  final Value<String?> dueTime;
  final Value<TaskPriority> priority;
  final Value<TaskStatus> status;
  final Value<String?> category;
  final Value<List<String>> tags;
  final Value<String?> recurrence;
  final Value<LocalDate?> focusDate;
  final Value<String?> section;
  final Value<String?> projectId;
  final Value<String?> personId;
  final Value<String?> parentTaskId;
  final Value<int> estimatedMinutes;
  final Value<DateTime?> completedAt;
  final Value<double> sortOrder;
  final Value<LocalDate?> rolledFromDate;
  final Value<List<int>> reminderMinutes;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.dueTime = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.category = const Value.absent(),
    this.tags = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.focusDate = const Value.absent(),
    this.section = const Value.absent(),
    this.projectId = const Value.absent(),
    this.personId = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rolledFromDate = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String title,
    this.notes = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.dueTime = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.category = const Value.absent(),
    this.tags = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.focusDate = const Value.absent(),
    this.section = const Value.absent(),
    this.projectId = const Value.absent(),
    this.personId = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rolledFromDate = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       title = Value(title);
  static Insertable<TaskRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? dueDate,
    Expression<String>? dueTime,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<String>? category,
    Expression<String>? tags,
    Expression<String>? recurrence,
    Expression<String>? focusDate,
    Expression<String>? section,
    Expression<String>? projectId,
    Expression<String>? personId,
    Expression<String>? parentTaskId,
    Expression<int>? estimatedMinutes,
    Expression<DateTime>? completedAt,
    Expression<double>? sortOrder,
    Expression<String>? rolledFromDate,
    Expression<String>? reminderMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (dueDate != null) 'due_date': dueDate,
      if (dueTime != null) 'due_time': dueTime,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (category != null) 'category': category,
      if (tags != null) 'tags': tags,
      if (recurrence != null) 'recurrence': recurrence,
      if (focusDate != null) 'focus_date': focusDate,
      if (section != null) 'section': section,
      if (projectId != null) 'project_id': projectId,
      if (personId != null) 'person_id': personId,
      if (parentTaskId != null) 'parent_task_id': parentTaskId,
      if (estimatedMinutes != null) 'estimated_minutes': estimatedMinutes,
      if (completedAt != null) 'completed_at': completedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rolledFromDate != null) 'rolled_from_date': rolledFromDate,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? title,
    Value<String?>? notes,
    Value<LocalDate?>? dueDate,
    Value<String?>? dueTime,
    Value<TaskPriority>? priority,
    Value<TaskStatus>? status,
    Value<String?>? category,
    Value<List<String>>? tags,
    Value<String?>? recurrence,
    Value<LocalDate?>? focusDate,
    Value<String?>? section,
    Value<String?>? projectId,
    Value<String?>? personId,
    Value<String?>? parentTaskId,
    Value<int>? estimatedMinutes,
    Value<DateTime?>? completedAt,
    Value<double>? sortOrder,
    Value<LocalDate?>? rolledFromDate,
    Value<List<int>>? reminderMinutes,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      recurrence: recurrence ?? this.recurrence,
      focusDate: focusDate ?? this.focusDate,
      section: section ?? this.section,
      projectId: projectId ?? this.projectId,
      personId: personId ?? this.personId,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      completedAt: completedAt ?? this.completedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      rolledFromDate: rolledFromDate ?? this.rolledFromDate,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $TasksTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $TasksTable.$converterdueDaten.toSql(dueDate.value),
      );
    }
    if (dueTime.present) {
      map['due_time'] = Variable<String>(dueTime.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $TasksTable.$converterpriority.toSql(priority.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status.value),
      );
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $TasksTable.$convertertags.toSql(tags.value),
      );
    }
    if (recurrence.present) {
      map['recurrence'] = Variable<String>(recurrence.value);
    }
    if (focusDate.present) {
      map['focus_date'] = Variable<String>(
        $TasksTable.$converterfocusDaten.toSql(focusDate.value),
      );
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (parentTaskId.present) {
      map['parent_task_id'] = Variable<String>(parentTaskId.value);
    }
    if (estimatedMinutes.present) {
      map['estimated_minutes'] = Variable<int>(estimatedMinutes.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rolledFromDate.present) {
      map['rolled_from_date'] = Variable<String>(
        $TasksTable.$converterrolledFromDaten.toSql(rolledFromDate.value),
      );
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<String>(
        $TasksTable.$converterreminderMinutes.toSql(reminderMinutes.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('dueDate: $dueDate, ')
          ..write('dueTime: $dueTime, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('category: $category, ')
          ..write('tags: $tags, ')
          ..write('recurrence: $recurrence, ')
          ..write('focusDate: $focusDate, ')
          ..write('section: $section, ')
          ..write('projectId: $projectId, ')
          ..write('personId: $personId, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('completedAt: $completedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rolledFromDate: $rolledFromDate, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarEventsTable extends CalendarEvents
    with TableInfo<$CalendarEventsTable, EventRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($CalendarEventsTable.$convertersyncState);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> startDate =
      GeneratedColumn<String>(
        'start_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($CalendarEventsTable.$converterstartDate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> endDate =
      GeneratedColumn<String>(
        'end_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($CalendarEventsTable.$converterendDaten);
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allDayMeta = const VerificationMeta('allDay');
  @override
  late final GeneratedColumn<bool> allDay = GeneratedColumn<bool>(
    'all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  reminderMinutes = GeneratedColumn<String>(
    'reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<int>>($CalendarEventsTable.$converterreminderMinutes);
  static const VerificationMeta _recurrenceMeta = const VerificationMeta(
    'recurrence',
  );
  @override
  late final GeneratedColumn<String> recurrence = GeneratedColumn<String>(
    'recurrence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<LocalDate>, String>
  exceptionDates =
      GeneratedColumn<String>(
        'exception_dates',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<LocalDate>>(
        $CalendarEventsTable.$converterexceptionDates,
      );
  @override
  late final GeneratedColumnWithTypeConverter<LinkedType?, String> linkedType =
      GeneratedColumn<String>(
        'linked_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LinkedType?>($CalendarEventsTable.$converterlinkedTypen);
  static const VerificationMeta _linkedIdMeta = const VerificationMeta(
    'linkedId',
  );
  @override
  late final GeneratedColumn<String> linkedId = GeneratedColumn<String>(
    'linked_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> originalDate =
      GeneratedColumn<String>(
        'original_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($CalendarEventsTable.$converteroriginalDaten);
  @override
  late final GeneratedColumnWithTypeConverter<EventType?, String> eventType =
      GeneratedColumn<String>(
        'event_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<EventType?>($CalendarEventsTable.$convertereventTypen);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    startDate,
    endDate,
    startTime,
    endTime,
    allDay,
    category,
    personId,
    location,
    notes,
    reminderMinutes,
    recurrence,
    exceptionDates,
    linkedType,
    linkedId,
    timeZone,
    seriesId,
    originalDate,
    eventType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('all_day')) {
      context.handle(
        _allDayMeta,
        allDay.isAcceptableOrUnknown(data['all_day']!, _allDayMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('recurrence')) {
      context.handle(
        _recurrenceMeta,
        recurrence.isAcceptableOrUnknown(data['recurrence']!, _recurrenceMeta),
      );
    }
    if (data.containsKey('linked_id')) {
      context.handle(
        _linkedIdMeta,
        linkedId.isAcceptableOrUnknown(data['linked_id']!, _linkedIdMeta),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $CalendarEventsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDate: $CalendarEventsTable.$converterstartDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_date'],
        )!,
      ),
      endDate: $CalendarEventsTable.$converterendDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_date'],
        ),
      ),
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      ),
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      ),
      allDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}all_day'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      reminderMinutes: $CalendarEventsTable.$converterreminderMinutes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder_minutes'],
        )!,
      ),
      recurrence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence'],
      ),
      exceptionDates: $CalendarEventsTable.$converterexceptionDates.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exception_dates'],
        )!,
      ),
      linkedType: $CalendarEventsTable.$converterlinkedTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}linked_type'],
        ),
      ),
      linkedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_id'],
      ),
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      ),
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      ),
      originalDate: $CalendarEventsTable.$converteroriginalDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}original_date'],
        ),
      ),
      eventType: $CalendarEventsTable.$convertereventTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}event_type'],
        ),
      ),
    );
  }

  @override
  $CalendarEventsTable createAlias(String alias) {
    return $CalendarEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<LocalDate, String> $converterstartDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate, String> $converterendDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterendDaten =
      NullAwareTypeConverter.wrap($converterendDate);
  static TypeConverter<List<int>, String> $converterreminderMinutes =
      const IntListConverter();
  static TypeConverter<List<LocalDate>, String> $converterexceptionDates =
      const DateListConverter();
  static TypeConverter<LinkedType, String> $converterlinkedType =
      linkedTypeConverter;
  static TypeConverter<LinkedType?, String?> $converterlinkedTypen =
      NullAwareTypeConverter.wrap($converterlinkedType);
  static TypeConverter<LocalDate, String> $converteroriginalDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converteroriginalDaten =
      NullAwareTypeConverter.wrap($converteroriginalDate);
  static TypeConverter<EventType, String> $convertereventType =
      eventTypeConverter;
  static TypeConverter<EventType?, String?> $convertereventTypen =
      NullAwareTypeConverter.wrap($convertereventType);
}

class EventRecord extends DataClass implements Insertable<EventRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String title;
  final LocalDate startDate;

  /// The last day (inclusive) of an event spanning days; null for one day.
  final LocalDate? endDate;
  final String? startTime;
  final String? endTime;
  final bool allDay;
  final String? category;
  final String? personId;
  final String? location;
  final String? notes;

  /// Minutes before the start, such as [10, 60].
  final List<int> reminderMinutes;
  final String? recurrence;

  /// Occurrence dates left out of the repeat.
  final List<LocalDate> exceptionDates;
  final LinkedType? linkedType;
  final String? linkedId;

  /// The IANA zone the times are written in, such as "America/Denver".
  /// Null means the planner's time zone setting.
  final String? timeZone;

  /// For a changed occurrence: the repeating event it belongs to...
  final String? seriesId;

  /// ...and the occurrence date it replaces.
  final LocalDate? originalDate;

  /// School, practice, game... (Step 2.2); null for none.
  final EventType? eventType;
  const EventRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.title,
    required this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    required this.allDay,
    this.category,
    this.personId,
    this.location,
    this.notes,
    required this.reminderMinutes,
    this.recurrence,
    required this.exceptionDates,
    this.linkedType,
    this.linkedId,
    this.timeZone,
    this.seriesId,
    this.originalDate,
    this.eventType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $CalendarEventsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['title'] = Variable<String>(title);
    {
      map['start_date'] = Variable<String>(
        $CalendarEventsTable.$converterstartDate.toSql(startDate),
      );
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(
        $CalendarEventsTable.$converterendDaten.toSql(endDate),
      );
    }
    if (!nullToAbsent || startTime != null) {
      map['start_time'] = Variable<String>(startTime);
    }
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<String>(endTime);
    }
    map['all_day'] = Variable<bool>(allDay);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['reminder_minutes'] = Variable<String>(
        $CalendarEventsTable.$converterreminderMinutes.toSql(reminderMinutes),
      );
    }
    if (!nullToAbsent || recurrence != null) {
      map['recurrence'] = Variable<String>(recurrence);
    }
    {
      map['exception_dates'] = Variable<String>(
        $CalendarEventsTable.$converterexceptionDates.toSql(exceptionDates),
      );
    }
    if (!nullToAbsent || linkedType != null) {
      map['linked_type'] = Variable<String>(
        $CalendarEventsTable.$converterlinkedTypen.toSql(linkedType),
      );
    }
    if (!nullToAbsent || linkedId != null) {
      map['linked_id'] = Variable<String>(linkedId);
    }
    if (!nullToAbsent || timeZone != null) {
      map['time_zone'] = Variable<String>(timeZone);
    }
    if (!nullToAbsent || seriesId != null) {
      map['series_id'] = Variable<String>(seriesId);
    }
    if (!nullToAbsent || originalDate != null) {
      map['original_date'] = Variable<String>(
        $CalendarEventsTable.$converteroriginalDaten.toSql(originalDate),
      );
    }
    if (!nullToAbsent || eventType != null) {
      map['event_type'] = Variable<String>(
        $CalendarEventsTable.$convertereventTypen.toSql(eventType),
      );
    }
    return map;
  }

  CalendarEventsCompanion toCompanion(bool nullToAbsent) {
    return CalendarEventsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      title: Value(title),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      startTime: startTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      allDay: Value(allDay),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      reminderMinutes: Value(reminderMinutes),
      recurrence: recurrence == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrence),
      exceptionDates: Value(exceptionDates),
      linkedType: linkedType == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedType),
      linkedId: linkedId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedId),
      timeZone: timeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(timeZone),
      seriesId: seriesId == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesId),
      originalDate: originalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(originalDate),
      eventType: eventType == null && nullToAbsent
          ? const Value.absent()
          : Value(eventType),
    );
  }

  factory EventRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $CalendarEventsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      title: serializer.fromJson<String>(json['title']),
      startDate: serializer.fromJson<LocalDate>(json['startDate']),
      endDate: serializer.fromJson<LocalDate?>(json['endDate']),
      startTime: serializer.fromJson<String?>(json['startTime']),
      endTime: serializer.fromJson<String?>(json['endTime']),
      allDay: serializer.fromJson<bool>(json['allDay']),
      category: serializer.fromJson<String?>(json['category']),
      personId: serializer.fromJson<String?>(json['personId']),
      location: serializer.fromJson<String?>(json['location']),
      notes: serializer.fromJson<String?>(json['notes']),
      reminderMinutes: serializer.fromJson<List<int>>(json['reminderMinutes']),
      recurrence: serializer.fromJson<String?>(json['recurrence']),
      exceptionDates: serializer.fromJson<List<LocalDate>>(
        json['exceptionDates'],
      ),
      linkedType: serializer.fromJson<LinkedType?>(json['linkedType']),
      linkedId: serializer.fromJson<String?>(json['linkedId']),
      timeZone: serializer.fromJson<String?>(json['timeZone']),
      seriesId: serializer.fromJson<String?>(json['seriesId']),
      originalDate: serializer.fromJson<LocalDate?>(json['originalDate']),
      eventType: serializer.fromJson<EventType?>(json['eventType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $CalendarEventsTable.$convertersyncState.toJson(syncState),
      ),
      'title': serializer.toJson<String>(title),
      'startDate': serializer.toJson<LocalDate>(startDate),
      'endDate': serializer.toJson<LocalDate?>(endDate),
      'startTime': serializer.toJson<String?>(startTime),
      'endTime': serializer.toJson<String?>(endTime),
      'allDay': serializer.toJson<bool>(allDay),
      'category': serializer.toJson<String?>(category),
      'personId': serializer.toJson<String?>(personId),
      'location': serializer.toJson<String?>(location),
      'notes': serializer.toJson<String?>(notes),
      'reminderMinutes': serializer.toJson<List<int>>(reminderMinutes),
      'recurrence': serializer.toJson<String?>(recurrence),
      'exceptionDates': serializer.toJson<List<LocalDate>>(exceptionDates),
      'linkedType': serializer.toJson<LinkedType?>(linkedType),
      'linkedId': serializer.toJson<String?>(linkedId),
      'timeZone': serializer.toJson<String?>(timeZone),
      'seriesId': serializer.toJson<String?>(seriesId),
      'originalDate': serializer.toJson<LocalDate?>(originalDate),
      'eventType': serializer.toJson<EventType?>(eventType),
    };
  }

  EventRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? title,
    LocalDate? startDate,
    Value<LocalDate?> endDate = const Value.absent(),
    Value<String?> startTime = const Value.absent(),
    Value<String?> endTime = const Value.absent(),
    bool? allDay,
    Value<String?> category = const Value.absent(),
    Value<String?> personId = const Value.absent(),
    Value<String?> location = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    List<int>? reminderMinutes,
    Value<String?> recurrence = const Value.absent(),
    List<LocalDate>? exceptionDates,
    Value<LinkedType?> linkedType = const Value.absent(),
    Value<String?> linkedId = const Value.absent(),
    Value<String?> timeZone = const Value.absent(),
    Value<String?> seriesId = const Value.absent(),
    Value<LocalDate?> originalDate = const Value.absent(),
    Value<EventType?> eventType = const Value.absent(),
  }) => EventRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    title: title ?? this.title,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    startTime: startTime.present ? startTime.value : this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    allDay: allDay ?? this.allDay,
    category: category.present ? category.value : this.category,
    personId: personId.present ? personId.value : this.personId,
    location: location.present ? location.value : this.location,
    notes: notes.present ? notes.value : this.notes,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    recurrence: recurrence.present ? recurrence.value : this.recurrence,
    exceptionDates: exceptionDates ?? this.exceptionDates,
    linkedType: linkedType.present ? linkedType.value : this.linkedType,
    linkedId: linkedId.present ? linkedId.value : this.linkedId,
    timeZone: timeZone.present ? timeZone.value : this.timeZone,
    seriesId: seriesId.present ? seriesId.value : this.seriesId,
    originalDate: originalDate.present ? originalDate.value : this.originalDate,
    eventType: eventType.present ? eventType.value : this.eventType,
  );
  EventRecord copyWithCompanion(CalendarEventsCompanion data) {
    return EventRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      title: data.title.present ? data.title.value : this.title,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      allDay: data.allDay.present ? data.allDay.value : this.allDay,
      category: data.category.present ? data.category.value : this.category,
      personId: data.personId.present ? data.personId.value : this.personId,
      location: data.location.present ? data.location.value : this.location,
      notes: data.notes.present ? data.notes.value : this.notes,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      recurrence: data.recurrence.present
          ? data.recurrence.value
          : this.recurrence,
      exceptionDates: data.exceptionDates.present
          ? data.exceptionDates.value
          : this.exceptionDates,
      linkedType: data.linkedType.present
          ? data.linkedType.value
          : this.linkedType,
      linkedId: data.linkedId.present ? data.linkedId.value : this.linkedId,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      originalDate: data.originalDate.present
          ? data.originalDate.value
          : this.originalDate,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('allDay: $allDay, ')
          ..write('category: $category, ')
          ..write('personId: $personId, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('recurrence: $recurrence, ')
          ..write('exceptionDates: $exceptionDates, ')
          ..write('linkedType: $linkedType, ')
          ..write('linkedId: $linkedId, ')
          ..write('timeZone: $timeZone, ')
          ..write('seriesId: $seriesId, ')
          ..write('originalDate: $originalDate, ')
          ..write('eventType: $eventType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    startDate,
    endDate,
    startTime,
    endTime,
    allDay,
    category,
    personId,
    location,
    notes,
    reminderMinutes,
    recurrence,
    exceptionDates,
    linkedType,
    linkedId,
    timeZone,
    seriesId,
    originalDate,
    eventType,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.title == this.title &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.allDay == this.allDay &&
          other.category == this.category &&
          other.personId == this.personId &&
          other.location == this.location &&
          other.notes == this.notes &&
          other.reminderMinutes == this.reminderMinutes &&
          other.recurrence == this.recurrence &&
          other.exceptionDates == this.exceptionDates &&
          other.linkedType == this.linkedType &&
          other.linkedId == this.linkedId &&
          other.timeZone == this.timeZone &&
          other.seriesId == this.seriesId &&
          other.originalDate == this.originalDate &&
          other.eventType == this.eventType);
}

class CalendarEventsCompanion extends UpdateCompanion<EventRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> title;
  final Value<LocalDate> startDate;
  final Value<LocalDate?> endDate;
  final Value<String?> startTime;
  final Value<String?> endTime;
  final Value<bool> allDay;
  final Value<String?> category;
  final Value<String?> personId;
  final Value<String?> location;
  final Value<String?> notes;
  final Value<List<int>> reminderMinutes;
  final Value<String?> recurrence;
  final Value<List<LocalDate>> exceptionDates;
  final Value<LinkedType?> linkedType;
  final Value<String?> linkedId;
  final Value<String?> timeZone;
  final Value<String?> seriesId;
  final Value<LocalDate?> originalDate;
  final Value<EventType?> eventType;
  final Value<int> rowid;
  const CalendarEventsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.title = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.allDay = const Value.absent(),
    this.category = const Value.absent(),
    this.personId = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.exceptionDates = const Value.absent(),
    this.linkedType = const Value.absent(),
    this.linkedId = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.eventType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarEventsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String title,
    required LocalDate startDate,
    this.endDate = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.allDay = const Value.absent(),
    this.category = const Value.absent(),
    this.personId = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.exceptionDates = const Value.absent(),
    this.linkedType = const Value.absent(),
    this.linkedId = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.eventType = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       title = Value(title),
       startDate = Value(startDate);
  static Insertable<EventRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? title,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? startTime,
    Expression<String>? endTime,
    Expression<bool>? allDay,
    Expression<String>? category,
    Expression<String>? personId,
    Expression<String>? location,
    Expression<String>? notes,
    Expression<String>? reminderMinutes,
    Expression<String>? recurrence,
    Expression<String>? exceptionDates,
    Expression<String>? linkedType,
    Expression<String>? linkedId,
    Expression<String>? timeZone,
    Expression<String>? seriesId,
    Expression<String>? originalDate,
    Expression<String>? eventType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (title != null) 'title': title,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (allDay != null) 'all_day': allDay,
      if (category != null) 'category': category,
      if (personId != null) 'person_id': personId,
      if (location != null) 'location': location,
      if (notes != null) 'notes': notes,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (recurrence != null) 'recurrence': recurrence,
      if (exceptionDates != null) 'exception_dates': exceptionDates,
      if (linkedType != null) 'linked_type': linkedType,
      if (linkedId != null) 'linked_id': linkedId,
      if (timeZone != null) 'time_zone': timeZone,
      if (seriesId != null) 'series_id': seriesId,
      if (originalDate != null) 'original_date': originalDate,
      if (eventType != null) 'event_type': eventType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? title,
    Value<LocalDate>? startDate,
    Value<LocalDate?>? endDate,
    Value<String?>? startTime,
    Value<String?>? endTime,
    Value<bool>? allDay,
    Value<String?>? category,
    Value<String?>? personId,
    Value<String?>? location,
    Value<String?>? notes,
    Value<List<int>>? reminderMinutes,
    Value<String?>? recurrence,
    Value<List<LocalDate>>? exceptionDates,
    Value<LinkedType?>? linkedType,
    Value<String?>? linkedId,
    Value<String?>? timeZone,
    Value<String?>? seriesId,
    Value<LocalDate?>? originalDate,
    Value<EventType?>? eventType,
    Value<int>? rowid,
  }) {
    return CalendarEventsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      allDay: allDay ?? this.allDay,
      category: category ?? this.category,
      personId: personId ?? this.personId,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      recurrence: recurrence ?? this.recurrence,
      exceptionDates: exceptionDates ?? this.exceptionDates,
      linkedType: linkedType ?? this.linkedType,
      linkedId: linkedId ?? this.linkedId,
      timeZone: timeZone ?? this.timeZone,
      seriesId: seriesId ?? this.seriesId,
      originalDate: originalDate ?? this.originalDate,
      eventType: eventType ?? this.eventType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $CalendarEventsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(
        $CalendarEventsTable.$converterstartDate.toSql(startDate.value),
      );
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(
        $CalendarEventsTable.$converterendDaten.toSql(endDate.value),
      );
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    if (allDay.present) {
      map['all_day'] = Variable<bool>(allDay.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<String>(
        $CalendarEventsTable.$converterreminderMinutes.toSql(
          reminderMinutes.value,
        ),
      );
    }
    if (recurrence.present) {
      map['recurrence'] = Variable<String>(recurrence.value);
    }
    if (exceptionDates.present) {
      map['exception_dates'] = Variable<String>(
        $CalendarEventsTable.$converterexceptionDates.toSql(
          exceptionDates.value,
        ),
      );
    }
    if (linkedType.present) {
      map['linked_type'] = Variable<String>(
        $CalendarEventsTable.$converterlinkedTypen.toSql(linkedType.value),
      );
    }
    if (linkedId.present) {
      map['linked_id'] = Variable<String>(linkedId.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (originalDate.present) {
      map['original_date'] = Variable<String>(
        $CalendarEventsTable.$converteroriginalDaten.toSql(originalDate.value),
      );
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(
        $CalendarEventsTable.$convertereventTypen.toSql(eventType.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEventsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('allDay: $allDay, ')
          ..write('category: $category, ')
          ..write('personId: $personId, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('recurrence: $recurrence, ')
          ..write('exceptionDates: $exceptionDates, ')
          ..write('linkedType: $linkedType, ')
          ..write('linkedId: $linkedId, ')
          ..write('timeZone: $timeZone, ')
          ..write('seriesId: $seriesId, ')
          ..write('originalDate: $originalDate, ')
          ..write('eventType: $eventType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSettingsRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($UserSettingsTable.$convertersyncState);
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showUsHolidaysMeta = const VerificationMeta(
    'showUsHolidays',
  );
  @override
  late final GeneratedColumn<bool> showUsHolidays = GeneratedColumn<bool>(
    'show_us_holidays',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_us_holidays" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayStartMeta = const VerificationMeta(
    'dayStart',
  );
  @override
  late final GeneratedColumn<String> dayStart = GeneratedColumn<String>(
    'day_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayEndMeta = const VerificationMeta('dayEnd');
  @override
  late final GeneratedColumn<String> dayEnd = GeneratedColumn<String>(
    'day_end',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateFormatMeta = const VerificationMeta(
    'dateFormat',
  );
  @override
  late final GeneratedColumn<String> dateFormat = GeneratedColumn<String>(
    'date_format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultCalendarViewMeta =
      const VerificationMeta('defaultCalendarView');
  @override
  late final GeneratedColumn<String> defaultCalendarView =
      GeneratedColumn<String>(
        'default_calendar_view',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  defaultReminderMinutes =
      GeneratedColumn<String>(
        'default_reminder_minutes',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<int>>(
        $UserSettingsTable.$converterdefaultReminderMinutes,
      );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fontSizeMeta = const VerificationMeta(
    'fontSize',
  );
  @override
  late final GeneratedColumn<String> fontSize = GeneratedColumn<String>(
    'font_size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherCityMeta = const VerificationMeta(
    'weatherCity',
  );
  @override
  late final GeneratedColumn<String> weatherCity = GeneratedColumn<String>(
    'weather_city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherLatMeta = const VerificationMeta(
    'weatherLat',
  );
  @override
  late final GeneratedColumn<double> weatherLat = GeneratedColumn<double>(
    'weather_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherLonMeta = const VerificationMeta(
    'weatherLon',
  );
  @override
  late final GeneratedColumn<double> weatherLon = GeneratedColumn<double>(
    'weather_lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationsMeta = const VerificationMeta(
    'notifications',
  );
  @override
  late final GeneratedColumn<String> notifications = GeneratedColumn<String>(
    'notifications',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _dashboardLayoutMeta = const VerificationMeta(
    'dashboardLayout',
  );
  @override
  late final GeneratedColumn<String> dashboardLayout = GeneratedColumn<String>(
    'dashboard_layout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _privacyModeMeta = const VerificationMeta(
    'privacyMode',
  );
  @override
  late final GeneratedColumn<bool> privacyMode = GeneratedColumn<bool>(
    'privacy_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("privacy_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dashboardQuoteMeta = const VerificationMeta(
    'dashboardQuote',
  );
  @override
  late final GeneratedColumn<String> dashboardQuote = GeneratedColumn<String>(
    'dashboard_quote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    timeZone,
    showUsHolidays,
    weekStart,
    dayStart,
    dayEnd,
    displayName,
    avatar,
    dateFormat,
    defaultCalendarView,
    defaultReminderMinutes,
    themeMode,
    fontSize,
    weatherCity,
    weatherLat,
    weatherLon,
    notifications,
    dashboardLayout,
    privacyMode,
    dashboardQuote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSettingsRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    }
    if (data.containsKey('show_us_holidays')) {
      context.handle(
        _showUsHolidaysMeta,
        showUsHolidays.isAcceptableOrUnknown(
          data['show_us_holidays']!,
          _showUsHolidaysMeta,
        ),
      );
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    }
    if (data.containsKey('day_start')) {
      context.handle(
        _dayStartMeta,
        dayStart.isAcceptableOrUnknown(data['day_start']!, _dayStartMeta),
      );
    }
    if (data.containsKey('day_end')) {
      context.handle(
        _dayEndMeta,
        dayEnd.isAcceptableOrUnknown(data['day_end']!, _dayEndMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('date_format')) {
      context.handle(
        _dateFormatMeta,
        dateFormat.isAcceptableOrUnknown(data['date_format']!, _dateFormatMeta),
      );
    }
    if (data.containsKey('default_calendar_view')) {
      context.handle(
        _defaultCalendarViewMeta,
        defaultCalendarView.isAcceptableOrUnknown(
          data['default_calendar_view']!,
          _defaultCalendarViewMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('font_size')) {
      context.handle(
        _fontSizeMeta,
        fontSize.isAcceptableOrUnknown(data['font_size']!, _fontSizeMeta),
      );
    }
    if (data.containsKey('weather_city')) {
      context.handle(
        _weatherCityMeta,
        weatherCity.isAcceptableOrUnknown(
          data['weather_city']!,
          _weatherCityMeta,
        ),
      );
    }
    if (data.containsKey('weather_lat')) {
      context.handle(
        _weatherLatMeta,
        weatherLat.isAcceptableOrUnknown(data['weather_lat']!, _weatherLatMeta),
      );
    }
    if (data.containsKey('weather_lon')) {
      context.handle(
        _weatherLonMeta,
        weatherLon.isAcceptableOrUnknown(data['weather_lon']!, _weatherLonMeta),
      );
    }
    if (data.containsKey('notifications')) {
      context.handle(
        _notificationsMeta,
        notifications.isAcceptableOrUnknown(
          data['notifications']!,
          _notificationsMeta,
        ),
      );
    }
    if (data.containsKey('dashboard_layout')) {
      context.handle(
        _dashboardLayoutMeta,
        dashboardLayout.isAcceptableOrUnknown(
          data['dashboard_layout']!,
          _dashboardLayoutMeta,
        ),
      );
    }
    if (data.containsKey('privacy_mode')) {
      context.handle(
        _privacyModeMeta,
        privacyMode.isAcceptableOrUnknown(
          data['privacy_mode']!,
          _privacyModeMeta,
        ),
      );
    }
    if (data.containsKey('dashboard_quote')) {
      context.handle(
        _dashboardQuoteMeta,
        dashboardQuote.isAcceptableOrUnknown(
          data['dashboard_quote']!,
          _dashboardQuoteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSettingsRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingsRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $UserSettingsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      ),
      showUsHolidays: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_us_holidays'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      ),
      dayStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_start'],
      ),
      dayEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_end'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      )!,
      dateFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_format'],
      ),
      defaultCalendarView: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_calendar_view'],
      ),
      defaultReminderMinutes: $UserSettingsTable
          .$converterdefaultReminderMinutes
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}default_reminder_minutes'],
            )!,
          ),
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      ),
      fontSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}font_size'],
      ),
      weatherCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather_city'],
      ),
      weatherLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weather_lat'],
      ),
      weatherLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weather_lon'],
      ),
      notifications: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notifications'],
      )!,
      dashboardLayout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dashboard_layout'],
      )!,
      privacyMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}privacy_mode'],
      )!,
      dashboardQuote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dashboard_quote'],
      )!,
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<List<int>, String> $converterdefaultReminderMinutes =
      const IntListConverter();
}

class UserSettingsRecord extends DataClass
    implements Insertable<UserSettingsRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;

  /// The IANA zone the calendar shows; null means America/Denver.
  final String? timeZone;
  final bool showUsHolidays;

  /// "sunday", "monday" or "saturday"; null means Sunday.
  final String? weekStart;

  /// The hours the Daily schedule shows, as "HH:00" ("24:00" is the end of
  /// the day); null means 06:00 and 22:00.
  final String? dayStart;
  final String? dayEnd;
  final String? displayName;

  /// The profile photo's stored file name (a file field; empty for none).
  final String avatar;
  final String? dateFormat;
  final String? defaultCalendarView;

  /// Minutes before, as a JSON array, that new tasks and events start with.
  final List<int> defaultReminderMinutes;
  final String? themeMode;
  final String? fontSize;
  final String? weatherCity;
  final double? weatherLat;
  final double? weatherLon;

  /// Which reminders are on, as a JSON object of kind → bool.
  final String notifications;

  /// The dashboard's cards and Quick Links (JSON; Step 1.10).
  final String dashboardLayout;
  final bool privacyMode;

  /// The line at the foot of the Dashboard; empty means the default.
  final String dashboardQuote;
  const UserSettingsRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    this.timeZone,
    required this.showUsHolidays,
    this.weekStart,
    this.dayStart,
    this.dayEnd,
    this.displayName,
    required this.avatar,
    this.dateFormat,
    this.defaultCalendarView,
    required this.defaultReminderMinutes,
    this.themeMode,
    this.fontSize,
    this.weatherCity,
    this.weatherLat,
    this.weatherLon,
    required this.notifications,
    required this.dashboardLayout,
    required this.privacyMode,
    required this.dashboardQuote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $UserSettingsTable.$convertersyncState.toSql(syncState),
      );
    }
    if (!nullToAbsent || timeZone != null) {
      map['time_zone'] = Variable<String>(timeZone);
    }
    map['show_us_holidays'] = Variable<bool>(showUsHolidays);
    if (!nullToAbsent || weekStart != null) {
      map['week_start'] = Variable<String>(weekStart);
    }
    if (!nullToAbsent || dayStart != null) {
      map['day_start'] = Variable<String>(dayStart);
    }
    if (!nullToAbsent || dayEnd != null) {
      map['day_end'] = Variable<String>(dayEnd);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['avatar'] = Variable<String>(avatar);
    if (!nullToAbsent || dateFormat != null) {
      map['date_format'] = Variable<String>(dateFormat);
    }
    if (!nullToAbsent || defaultCalendarView != null) {
      map['default_calendar_view'] = Variable<String>(defaultCalendarView);
    }
    {
      map['default_reminder_minutes'] = Variable<String>(
        $UserSettingsTable.$converterdefaultReminderMinutes.toSql(
          defaultReminderMinutes,
        ),
      );
    }
    if (!nullToAbsent || themeMode != null) {
      map['theme_mode'] = Variable<String>(themeMode);
    }
    if (!nullToAbsent || fontSize != null) {
      map['font_size'] = Variable<String>(fontSize);
    }
    if (!nullToAbsent || weatherCity != null) {
      map['weather_city'] = Variable<String>(weatherCity);
    }
    if (!nullToAbsent || weatherLat != null) {
      map['weather_lat'] = Variable<double>(weatherLat);
    }
    if (!nullToAbsent || weatherLon != null) {
      map['weather_lon'] = Variable<double>(weatherLon);
    }
    map['notifications'] = Variable<String>(notifications);
    map['dashboard_layout'] = Variable<String>(dashboardLayout);
    map['privacy_mode'] = Variable<bool>(privacyMode);
    map['dashboard_quote'] = Variable<String>(dashboardQuote);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      timeZone: timeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(timeZone),
      showUsHolidays: Value(showUsHolidays),
      weekStart: weekStart == null && nullToAbsent
          ? const Value.absent()
          : Value(weekStart),
      dayStart: dayStart == null && nullToAbsent
          ? const Value.absent()
          : Value(dayStart),
      dayEnd: dayEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(dayEnd),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatar: Value(avatar),
      dateFormat: dateFormat == null && nullToAbsent
          ? const Value.absent()
          : Value(dateFormat),
      defaultCalendarView: defaultCalendarView == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultCalendarView),
      defaultReminderMinutes: Value(defaultReminderMinutes),
      themeMode: themeMode == null && nullToAbsent
          ? const Value.absent()
          : Value(themeMode),
      fontSize: fontSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fontSize),
      weatherCity: weatherCity == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherCity),
      weatherLat: weatherLat == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherLat),
      weatherLon: weatherLon == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherLon),
      notifications: Value(notifications),
      dashboardLayout: Value(dashboardLayout),
      privacyMode: Value(privacyMode),
      dashboardQuote: Value(dashboardQuote),
    );
  }

  factory UserSettingsRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingsRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $UserSettingsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      timeZone: serializer.fromJson<String?>(json['timeZone']),
      showUsHolidays: serializer.fromJson<bool>(json['showUsHolidays']),
      weekStart: serializer.fromJson<String?>(json['weekStart']),
      dayStart: serializer.fromJson<String?>(json['dayStart']),
      dayEnd: serializer.fromJson<String?>(json['dayEnd']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatar: serializer.fromJson<String>(json['avatar']),
      dateFormat: serializer.fromJson<String?>(json['dateFormat']),
      defaultCalendarView: serializer.fromJson<String?>(
        json['defaultCalendarView'],
      ),
      defaultReminderMinutes: serializer.fromJson<List<int>>(
        json['defaultReminderMinutes'],
      ),
      themeMode: serializer.fromJson<String?>(json['themeMode']),
      fontSize: serializer.fromJson<String?>(json['fontSize']),
      weatherCity: serializer.fromJson<String?>(json['weatherCity']),
      weatherLat: serializer.fromJson<double?>(json['weatherLat']),
      weatherLon: serializer.fromJson<double?>(json['weatherLon']),
      notifications: serializer.fromJson<String>(json['notifications']),
      dashboardLayout: serializer.fromJson<String>(json['dashboardLayout']),
      privacyMode: serializer.fromJson<bool>(json['privacyMode']),
      dashboardQuote: serializer.fromJson<String>(json['dashboardQuote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $UserSettingsTable.$convertersyncState.toJson(syncState),
      ),
      'timeZone': serializer.toJson<String?>(timeZone),
      'showUsHolidays': serializer.toJson<bool>(showUsHolidays),
      'weekStart': serializer.toJson<String?>(weekStart),
      'dayStart': serializer.toJson<String?>(dayStart),
      'dayEnd': serializer.toJson<String?>(dayEnd),
      'displayName': serializer.toJson<String?>(displayName),
      'avatar': serializer.toJson<String>(avatar),
      'dateFormat': serializer.toJson<String?>(dateFormat),
      'defaultCalendarView': serializer.toJson<String?>(defaultCalendarView),
      'defaultReminderMinutes': serializer.toJson<List<int>>(
        defaultReminderMinutes,
      ),
      'themeMode': serializer.toJson<String?>(themeMode),
      'fontSize': serializer.toJson<String?>(fontSize),
      'weatherCity': serializer.toJson<String?>(weatherCity),
      'weatherLat': serializer.toJson<double?>(weatherLat),
      'weatherLon': serializer.toJson<double?>(weatherLon),
      'notifications': serializer.toJson<String>(notifications),
      'dashboardLayout': serializer.toJson<String>(dashboardLayout),
      'privacyMode': serializer.toJson<bool>(privacyMode),
      'dashboardQuote': serializer.toJson<String>(dashboardQuote),
    };
  }

  UserSettingsRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    Value<String?> timeZone = const Value.absent(),
    bool? showUsHolidays,
    Value<String?> weekStart = const Value.absent(),
    Value<String?> dayStart = const Value.absent(),
    Value<String?> dayEnd = const Value.absent(),
    Value<String?> displayName = const Value.absent(),
    String? avatar,
    Value<String?> dateFormat = const Value.absent(),
    Value<String?> defaultCalendarView = const Value.absent(),
    List<int>? defaultReminderMinutes,
    Value<String?> themeMode = const Value.absent(),
    Value<String?> fontSize = const Value.absent(),
    Value<String?> weatherCity = const Value.absent(),
    Value<double?> weatherLat = const Value.absent(),
    Value<double?> weatherLon = const Value.absent(),
    String? notifications,
    String? dashboardLayout,
    bool? privacyMode,
    String? dashboardQuote,
  }) => UserSettingsRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    timeZone: timeZone.present ? timeZone.value : this.timeZone,
    showUsHolidays: showUsHolidays ?? this.showUsHolidays,
    weekStart: weekStart.present ? weekStart.value : this.weekStart,
    dayStart: dayStart.present ? dayStart.value : this.dayStart,
    dayEnd: dayEnd.present ? dayEnd.value : this.dayEnd,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatar: avatar ?? this.avatar,
    dateFormat: dateFormat.present ? dateFormat.value : this.dateFormat,
    defaultCalendarView: defaultCalendarView.present
        ? defaultCalendarView.value
        : this.defaultCalendarView,
    defaultReminderMinutes:
        defaultReminderMinutes ?? this.defaultReminderMinutes,
    themeMode: themeMode.present ? themeMode.value : this.themeMode,
    fontSize: fontSize.present ? fontSize.value : this.fontSize,
    weatherCity: weatherCity.present ? weatherCity.value : this.weatherCity,
    weatherLat: weatherLat.present ? weatherLat.value : this.weatherLat,
    weatherLon: weatherLon.present ? weatherLon.value : this.weatherLon,
    notifications: notifications ?? this.notifications,
    dashboardLayout: dashboardLayout ?? this.dashboardLayout,
    privacyMode: privacyMode ?? this.privacyMode,
    dashboardQuote: dashboardQuote ?? this.dashboardQuote,
  );
  UserSettingsRecord copyWithCompanion(UserSettingsCompanion data) {
    return UserSettingsRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      showUsHolidays: data.showUsHolidays.present
          ? data.showUsHolidays.value
          : this.showUsHolidays,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      dayStart: data.dayStart.present ? data.dayStart.value : this.dayStart,
      dayEnd: data.dayEnd.present ? data.dayEnd.value : this.dayEnd,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      dateFormat: data.dateFormat.present
          ? data.dateFormat.value
          : this.dateFormat,
      defaultCalendarView: data.defaultCalendarView.present
          ? data.defaultCalendarView.value
          : this.defaultCalendarView,
      defaultReminderMinutes: data.defaultReminderMinutes.present
          ? data.defaultReminderMinutes.value
          : this.defaultReminderMinutes,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      fontSize: data.fontSize.present ? data.fontSize.value : this.fontSize,
      weatherCity: data.weatherCity.present
          ? data.weatherCity.value
          : this.weatherCity,
      weatherLat: data.weatherLat.present
          ? data.weatherLat.value
          : this.weatherLat,
      weatherLon: data.weatherLon.present
          ? data.weatherLon.value
          : this.weatherLon,
      notifications: data.notifications.present
          ? data.notifications.value
          : this.notifications,
      dashboardLayout: data.dashboardLayout.present
          ? data.dashboardLayout.value
          : this.dashboardLayout,
      privacyMode: data.privacyMode.present
          ? data.privacyMode.value
          : this.privacyMode,
      dashboardQuote: data.dashboardQuote.present
          ? data.dashboardQuote.value
          : this.dashboardQuote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('timeZone: $timeZone, ')
          ..write('showUsHolidays: $showUsHolidays, ')
          ..write('weekStart: $weekStart, ')
          ..write('dayStart: $dayStart, ')
          ..write('dayEnd: $dayEnd, ')
          ..write('displayName: $displayName, ')
          ..write('avatar: $avatar, ')
          ..write('dateFormat: $dateFormat, ')
          ..write('defaultCalendarView: $defaultCalendarView, ')
          ..write('defaultReminderMinutes: $defaultReminderMinutes, ')
          ..write('themeMode: $themeMode, ')
          ..write('fontSize: $fontSize, ')
          ..write('weatherCity: $weatherCity, ')
          ..write('weatherLat: $weatherLat, ')
          ..write('weatherLon: $weatherLon, ')
          ..write('notifications: $notifications, ')
          ..write('dashboardLayout: $dashboardLayout, ')
          ..write('privacyMode: $privacyMode, ')
          ..write('dashboardQuote: $dashboardQuote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    timeZone,
    showUsHolidays,
    weekStart,
    dayStart,
    dayEnd,
    displayName,
    avatar,
    dateFormat,
    defaultCalendarView,
    defaultReminderMinutes,
    themeMode,
    fontSize,
    weatherCity,
    weatherLat,
    weatherLon,
    notifications,
    dashboardLayout,
    privacyMode,
    dashboardQuote,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingsRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.timeZone == this.timeZone &&
          other.showUsHolidays == this.showUsHolidays &&
          other.weekStart == this.weekStart &&
          other.dayStart == this.dayStart &&
          other.dayEnd == this.dayEnd &&
          other.displayName == this.displayName &&
          other.avatar == this.avatar &&
          other.dateFormat == this.dateFormat &&
          other.defaultCalendarView == this.defaultCalendarView &&
          other.defaultReminderMinutes == this.defaultReminderMinutes &&
          other.themeMode == this.themeMode &&
          other.fontSize == this.fontSize &&
          other.weatherCity == this.weatherCity &&
          other.weatherLat == this.weatherLat &&
          other.weatherLon == this.weatherLon &&
          other.notifications == this.notifications &&
          other.dashboardLayout == this.dashboardLayout &&
          other.privacyMode == this.privacyMode &&
          other.dashboardQuote == this.dashboardQuote);
}

class UserSettingsCompanion extends UpdateCompanion<UserSettingsRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String?> timeZone;
  final Value<bool> showUsHolidays;
  final Value<String?> weekStart;
  final Value<String?> dayStart;
  final Value<String?> dayEnd;
  final Value<String?> displayName;
  final Value<String> avatar;
  final Value<String?> dateFormat;
  final Value<String?> defaultCalendarView;
  final Value<List<int>> defaultReminderMinutes;
  final Value<String?> themeMode;
  final Value<String?> fontSize;
  final Value<String?> weatherCity;
  final Value<double?> weatherLat;
  final Value<double?> weatherLon;
  final Value<String> notifications;
  final Value<String> dashboardLayout;
  final Value<bool> privacyMode;
  final Value<String> dashboardQuote;
  final Value<int> rowid;
  const UserSettingsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.showUsHolidays = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.dayStart = const Value.absent(),
    this.dayEnd = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatar = const Value.absent(),
    this.dateFormat = const Value.absent(),
    this.defaultCalendarView = const Value.absent(),
    this.defaultReminderMinutes = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.weatherCity = const Value.absent(),
    this.weatherLat = const Value.absent(),
    this.weatherLon = const Value.absent(),
    this.notifications = const Value.absent(),
    this.dashboardLayout = const Value.absent(),
    this.privacyMode = const Value.absent(),
    this.dashboardQuote = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.showUsHolidays = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.dayStart = const Value.absent(),
    this.dayEnd = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatar = const Value.absent(),
    this.dateFormat = const Value.absent(),
    this.defaultCalendarView = const Value.absent(),
    this.defaultReminderMinutes = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.weatherCity = const Value.absent(),
    this.weatherLat = const Value.absent(),
    this.weatherLon = const Value.absent(),
    this.notifications = const Value.absent(),
    this.dashboardLayout = const Value.absent(),
    this.privacyMode = const Value.absent(),
    this.dashboardQuote = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated);
  static Insertable<UserSettingsRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? timeZone,
    Expression<bool>? showUsHolidays,
    Expression<String>? weekStart,
    Expression<String>? dayStart,
    Expression<String>? dayEnd,
    Expression<String>? displayName,
    Expression<String>? avatar,
    Expression<String>? dateFormat,
    Expression<String>? defaultCalendarView,
    Expression<String>? defaultReminderMinutes,
    Expression<String>? themeMode,
    Expression<String>? fontSize,
    Expression<String>? weatherCity,
    Expression<double>? weatherLat,
    Expression<double>? weatherLon,
    Expression<String>? notifications,
    Expression<String>? dashboardLayout,
    Expression<bool>? privacyMode,
    Expression<String>? dashboardQuote,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (timeZone != null) 'time_zone': timeZone,
      if (showUsHolidays != null) 'show_us_holidays': showUsHolidays,
      if (weekStart != null) 'week_start': weekStart,
      if (dayStart != null) 'day_start': dayStart,
      if (dayEnd != null) 'day_end': dayEnd,
      if (displayName != null) 'display_name': displayName,
      if (avatar != null) 'avatar': avatar,
      if (dateFormat != null) 'date_format': dateFormat,
      if (defaultCalendarView != null)
        'default_calendar_view': defaultCalendarView,
      if (defaultReminderMinutes != null)
        'default_reminder_minutes': defaultReminderMinutes,
      if (themeMode != null) 'theme_mode': themeMode,
      if (fontSize != null) 'font_size': fontSize,
      if (weatherCity != null) 'weather_city': weatherCity,
      if (weatherLat != null) 'weather_lat': weatherLat,
      if (weatherLon != null) 'weather_lon': weatherLon,
      if (notifications != null) 'notifications': notifications,
      if (dashboardLayout != null) 'dashboard_layout': dashboardLayout,
      if (privacyMode != null) 'privacy_mode': privacyMode,
      if (dashboardQuote != null) 'dashboard_quote': dashboardQuote,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserSettingsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String?>? timeZone,
    Value<bool>? showUsHolidays,
    Value<String?>? weekStart,
    Value<String?>? dayStart,
    Value<String?>? dayEnd,
    Value<String?>? displayName,
    Value<String>? avatar,
    Value<String?>? dateFormat,
    Value<String?>? defaultCalendarView,
    Value<List<int>>? defaultReminderMinutes,
    Value<String?>? themeMode,
    Value<String?>? fontSize,
    Value<String?>? weatherCity,
    Value<double?>? weatherLat,
    Value<double?>? weatherLon,
    Value<String>? notifications,
    Value<String>? dashboardLayout,
    Value<bool>? privacyMode,
    Value<String>? dashboardQuote,
    Value<int>? rowid,
  }) {
    return UserSettingsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      timeZone: timeZone ?? this.timeZone,
      showUsHolidays: showUsHolidays ?? this.showUsHolidays,
      weekStart: weekStart ?? this.weekStart,
      dayStart: dayStart ?? this.dayStart,
      dayEnd: dayEnd ?? this.dayEnd,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      dateFormat: dateFormat ?? this.dateFormat,
      defaultCalendarView: defaultCalendarView ?? this.defaultCalendarView,
      defaultReminderMinutes:
          defaultReminderMinutes ?? this.defaultReminderMinutes,
      themeMode: themeMode ?? this.themeMode,
      fontSize: fontSize ?? this.fontSize,
      weatherCity: weatherCity ?? this.weatherCity,
      weatherLat: weatherLat ?? this.weatherLat,
      weatherLon: weatherLon ?? this.weatherLon,
      notifications: notifications ?? this.notifications,
      dashboardLayout: dashboardLayout ?? this.dashboardLayout,
      privacyMode: privacyMode ?? this.privacyMode,
      dashboardQuote: dashboardQuote ?? this.dashboardQuote,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $UserSettingsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (showUsHolidays.present) {
      map['show_us_holidays'] = Variable<bool>(showUsHolidays.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (dayStart.present) {
      map['day_start'] = Variable<String>(dayStart.value);
    }
    if (dayEnd.present) {
      map['day_end'] = Variable<String>(dayEnd.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (dateFormat.present) {
      map['date_format'] = Variable<String>(dateFormat.value);
    }
    if (defaultCalendarView.present) {
      map['default_calendar_view'] = Variable<String>(
        defaultCalendarView.value,
      );
    }
    if (defaultReminderMinutes.present) {
      map['default_reminder_minutes'] = Variable<String>(
        $UserSettingsTable.$converterdefaultReminderMinutes.toSql(
          defaultReminderMinutes.value,
        ),
      );
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (fontSize.present) {
      map['font_size'] = Variable<String>(fontSize.value);
    }
    if (weatherCity.present) {
      map['weather_city'] = Variable<String>(weatherCity.value);
    }
    if (weatherLat.present) {
      map['weather_lat'] = Variable<double>(weatherLat.value);
    }
    if (weatherLon.present) {
      map['weather_lon'] = Variable<double>(weatherLon.value);
    }
    if (notifications.present) {
      map['notifications'] = Variable<String>(notifications.value);
    }
    if (dashboardLayout.present) {
      map['dashboard_layout'] = Variable<String>(dashboardLayout.value);
    }
    if (privacyMode.present) {
      map['privacy_mode'] = Variable<bool>(privacyMode.value);
    }
    if (dashboardQuote.present) {
      map['dashboard_quote'] = Variable<String>(dashboardQuote.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('timeZone: $timeZone, ')
          ..write('showUsHolidays: $showUsHolidays, ')
          ..write('weekStart: $weekStart, ')
          ..write('dayStart: $dayStart, ')
          ..write('dayEnd: $dayEnd, ')
          ..write('displayName: $displayName, ')
          ..write('avatar: $avatar, ')
          ..write('dateFormat: $dateFormat, ')
          ..write('defaultCalendarView: $defaultCalendarView, ')
          ..write('defaultReminderMinutes: $defaultReminderMinutes, ')
          ..write('themeMode: $themeMode, ')
          ..write('fontSize: $fontSize, ')
          ..write('weatherCity: $weatherCity, ')
          ..write('weatherLat: $weatherLat, ')
          ..write('weatherLon: $weatherLon, ')
          ..write('notifications: $notifications, ')
          ..write('dashboardLayout: $dashboardLayout, ')
          ..write('privacyMode: $privacyMode, ')
          ..write('dashboardQuote: $dashboardQuote, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, NoteRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($NotesTable.$convertersyncState);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($NotesTable.$convertertags);
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<NoteLink>, String> links =
      GeneratedColumn<String>(
        'links',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<NoteLink>>($NotesTable.$converterlinks);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    content,
    category,
    tags,
    pinned,
    archived,
    links,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $NotesTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      tags: $NotesTable.$convertertags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        )!,
      ),
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      links: $NotesTable.$converterlinks.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}links'],
        )!,
      ),
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<List<String>, String> $convertertags =
      const IdListConverter();
  static TypeConverter<List<NoteLink>, String> $converterlinks =
      const NoteLinkListConverter();
}

class NoteRecord extends DataClass implements Insertable<NoteRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String title;
  final String? content;

  /// A category id.
  final String? category;

  /// Tag ids, as a JSON array.
  final List<String> tags;
  final bool pinned;
  final bool archived;

  /// Linked tasks, events, projects and recipes, as a JSON array.
  final List<NoteLink> links;
  const NoteRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.title,
    this.content,
    this.category,
    required this.tags,
    required this.pinned,
    required this.archived,
    required this.links,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $NotesTable.$convertersyncState.toSql(syncState),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    {
      map['tags'] = Variable<String>($NotesTable.$convertertags.toSql(tags));
    }
    map['pinned'] = Variable<bool>(pinned);
    map['archived'] = Variable<bool>(archived);
    {
      map['links'] = Variable<String>($NotesTable.$converterlinks.toSql(links));
    }
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      title: Value(title),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      tags: Value(tags),
      pinned: Value(pinned),
      archived: Value(archived),
      links: Value(links),
    );
  }

  factory NoteRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $NotesTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String?>(json['content']),
      category: serializer.fromJson<String?>(json['category']),
      tags: serializer.fromJson<List<String>>(json['tags']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      archived: serializer.fromJson<bool>(json['archived']),
      links: serializer.fromJson<List<NoteLink>>(json['links']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $NotesTable.$convertersyncState.toJson(syncState),
      ),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String?>(content),
      'category': serializer.toJson<String?>(category),
      'tags': serializer.toJson<List<String>>(tags),
      'pinned': serializer.toJson<bool>(pinned),
      'archived': serializer.toJson<bool>(archived),
      'links': serializer.toJson<List<NoteLink>>(links),
    };
  }

  NoteRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? title,
    Value<String?> content = const Value.absent(),
    Value<String?> category = const Value.absent(),
    List<String>? tags,
    bool? pinned,
    bool? archived,
    List<NoteLink>? links,
  }) => NoteRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    title: title ?? this.title,
    content: content.present ? content.value : this.content,
    category: category.present ? category.value : this.category,
    tags: tags ?? this.tags,
    pinned: pinned ?? this.pinned,
    archived: archived ?? this.archived,
    links: links ?? this.links,
  );
  NoteRecord copyWithCompanion(NotesCompanion data) {
    return NoteRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      category: data.category.present ? data.category.value : this.category,
      tags: data.tags.present ? data.tags.value : this.tags,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      archived: data.archived.present ? data.archived.value : this.archived,
      links: data.links.present ? data.links.value : this.links,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('category: $category, ')
          ..write('tags: $tags, ')
          ..write('pinned: $pinned, ')
          ..write('archived: $archived, ')
          ..write('links: $links')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    title,
    content,
    category,
    tags,
    pinned,
    archived,
    links,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.title == this.title &&
          other.content == this.content &&
          other.category == this.category &&
          other.tags == this.tags &&
          other.pinned == this.pinned &&
          other.archived == this.archived &&
          other.links == this.links);
}

class NotesCompanion extends UpdateCompanion<NoteRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> title;
  final Value<String?> content;
  final Value<String?> category;
  final Value<List<String>> tags;
  final Value<bool> pinned;
  final Value<bool> archived;
  final Value<List<NoteLink>> links;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.category = const Value.absent(),
    this.tags = const Value.absent(),
    this.pinned = const Value.absent(),
    this.archived = const Value.absent(),
    this.links = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String title,
    this.content = const Value.absent(),
    this.category = const Value.absent(),
    this.tags = const Value.absent(),
    this.pinned = const Value.absent(),
    this.archived = const Value.absent(),
    this.links = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       title = Value(title);
  static Insertable<NoteRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? category,
    Expression<String>? tags,
    Expression<bool>? pinned,
    Expression<bool>? archived,
    Expression<String>? links,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (category != null) 'category': category,
      if (tags != null) 'tags': tags,
      if (pinned != null) 'pinned': pinned,
      if (archived != null) 'archived': archived,
      if (links != null) 'links': links,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? title,
    Value<String?>? content,
    Value<String?>? category,
    Value<List<String>>? tags,
    Value<bool>? pinned,
    Value<bool>? archived,
    Value<List<NoteLink>>? links,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      pinned: pinned ?? this.pinned,
      archived: archived ?? this.archived,
      links: links ?? this.links,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $NotesTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $NotesTable.$convertertags.toSql(tags.value),
      );
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (links.present) {
      map['links'] = Variable<String>(
        $NotesTable.$converterlinks.toSql(links.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('category: $category, ')
          ..write('tags: $tags, ')
          ..write('pinned: $pinned, ')
          ..write('archived: $archived, ')
          ..write('links: $links, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannerListsTable extends PlannerLists
    with TableInfo<$PlannerListsTable, ListRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannerListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($PlannerListsTable.$convertersyncState);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ListType, String> listType =
      GeneratedColumn<String>(
        'list_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ListType.todo.wire),
      ).withConverter<ListType>($PlannerListsTable.$converterlistType);
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isTemplateMeta = const VerificationMeta(
    'isTemplate',
  );
  @override
  late final GeneratedColumn<bool> isTemplate = GeneratedColumn<bool>(
    'is_template',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_template" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActiveGroceryMeta = const VerificationMeta(
    'isActiveGrocery',
  );
  @override
  late final GeneratedColumn<bool> isActiveGrocery = GeneratedColumn<bool>(
    'is_active_grocery',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active_grocery" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    listType,
    archived,
    sortOrder,
    isTemplate,
    isActiveGrocery,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_template')) {
      context.handle(
        _isTemplateMeta,
        isTemplate.isAcceptableOrUnknown(data['is_template']!, _isTemplateMeta),
      );
    }
    if (data.containsKey('is_active_grocery')) {
      context.handle(
        _isActiveGroceryMeta,
        isActiveGrocery.isAcceptableOrUnknown(
          data['is_active_grocery']!,
          _isActiveGroceryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $PlannerListsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      listType: $PlannerListsTable.$converterlistType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}list_type'],
        )!,
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort_order'],
      )!,
      isTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_template'],
      )!,
      isActiveGrocery: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active_grocery'],
      )!,
    );
  }

  @override
  $PlannerListsTable createAlias(String alias) {
    return $PlannerListsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<ListType, String> $converterlistType = listTypeConverter;
}

class ListRecord extends DataClass implements Insertable<ListRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String name;
  final ListType listType;
  final bool archived;
  final double sortOrder;

  /// Kept to start new lists from; not shown with the everyday lists.
  final bool isTemplate;

  /// The account's one grocery list, the one the dashboard and Recipes add
  /// to (see `ListRepository.activeGroceryList`).
  final bool isActiveGrocery;
  const ListRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.name,
    required this.listType,
    required this.archived,
    required this.sortOrder,
    required this.isTemplate,
    required this.isActiveGrocery,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $PlannerListsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['name'] = Variable<String>(name);
    {
      map['list_type'] = Variable<String>(
        $PlannerListsTable.$converterlistType.toSql(listType),
      );
    }
    map['archived'] = Variable<bool>(archived);
    map['sort_order'] = Variable<double>(sortOrder);
    map['is_template'] = Variable<bool>(isTemplate);
    map['is_active_grocery'] = Variable<bool>(isActiveGrocery);
    return map;
  }

  PlannerListsCompanion toCompanion(bool nullToAbsent) {
    return PlannerListsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      name: Value(name),
      listType: Value(listType),
      archived: Value(archived),
      sortOrder: Value(sortOrder),
      isTemplate: Value(isTemplate),
      isActiveGrocery: Value(isActiveGrocery),
    );
  }

  factory ListRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $PlannerListsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      name: serializer.fromJson<String>(json['name']),
      listType: serializer.fromJson<ListType>(json['listType']),
      archived: serializer.fromJson<bool>(json['archived']),
      sortOrder: serializer.fromJson<double>(json['sortOrder']),
      isTemplate: serializer.fromJson<bool>(json['isTemplate']),
      isActiveGrocery: serializer.fromJson<bool>(json['isActiveGrocery']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $PlannerListsTable.$convertersyncState.toJson(syncState),
      ),
      'name': serializer.toJson<String>(name),
      'listType': serializer.toJson<ListType>(listType),
      'archived': serializer.toJson<bool>(archived),
      'sortOrder': serializer.toJson<double>(sortOrder),
      'isTemplate': serializer.toJson<bool>(isTemplate),
      'isActiveGrocery': serializer.toJson<bool>(isActiveGrocery),
    };
  }

  ListRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? name,
    ListType? listType,
    bool? archived,
    double? sortOrder,
    bool? isTemplate,
    bool? isActiveGrocery,
  }) => ListRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    name: name ?? this.name,
    listType: listType ?? this.listType,
    archived: archived ?? this.archived,
    sortOrder: sortOrder ?? this.sortOrder,
    isTemplate: isTemplate ?? this.isTemplate,
    isActiveGrocery: isActiveGrocery ?? this.isActiveGrocery,
  );
  ListRecord copyWithCompanion(PlannerListsCompanion data) {
    return ListRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      name: data.name.present ? data.name.value : this.name,
      listType: data.listType.present ? data.listType.value : this.listType,
      archived: data.archived.present ? data.archived.value : this.archived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isTemplate: data.isTemplate.present
          ? data.isTemplate.value
          : this.isTemplate,
      isActiveGrocery: data.isActiveGrocery.present
          ? data.isActiveGrocery.value
          : this.isActiveGrocery,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('listType: $listType, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isTemplate: $isTemplate, ')
          ..write('isActiveGrocery: $isActiveGrocery')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    listType,
    archived,
    sortOrder,
    isTemplate,
    isActiveGrocery,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.name == this.name &&
          other.listType == this.listType &&
          other.archived == this.archived &&
          other.sortOrder == this.sortOrder &&
          other.isTemplate == this.isTemplate &&
          other.isActiveGrocery == this.isActiveGrocery);
}

class PlannerListsCompanion extends UpdateCompanion<ListRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> name;
  final Value<ListType> listType;
  final Value<bool> archived;
  final Value<double> sortOrder;
  final Value<bool> isTemplate;
  final Value<bool> isActiveGrocery;
  final Value<int> rowid;
  const PlannerListsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.name = const Value.absent(),
    this.listType = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isTemplate = const Value.absent(),
    this.isActiveGrocery = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannerListsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String name,
    this.listType = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isTemplate = const Value.absent(),
    this.isActiveGrocery = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       name = Value(name);
  static Insertable<ListRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? name,
    Expression<String>? listType,
    Expression<bool>? archived,
    Expression<double>? sortOrder,
    Expression<bool>? isTemplate,
    Expression<bool>? isActiveGrocery,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (name != null) 'name': name,
      if (listType != null) 'list_type': listType,
      if (archived != null) 'archived': archived,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isTemplate != null) 'is_template': isTemplate,
      if (isActiveGrocery != null) 'is_active_grocery': isActiveGrocery,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannerListsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? name,
    Value<ListType>? listType,
    Value<bool>? archived,
    Value<double>? sortOrder,
    Value<bool>? isTemplate,
    Value<bool>? isActiveGrocery,
    Value<int>? rowid,
  }) {
    return PlannerListsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      name: name ?? this.name,
      listType: listType ?? this.listType,
      archived: archived ?? this.archived,
      sortOrder: sortOrder ?? this.sortOrder,
      isTemplate: isTemplate ?? this.isTemplate,
      isActiveGrocery: isActiveGrocery ?? this.isActiveGrocery,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $PlannerListsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (listType.present) {
      map['list_type'] = Variable<String>(
        $PlannerListsTable.$converterlistType.toSql(listType.value),
      );
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (isTemplate.present) {
      map['is_template'] = Variable<bool>(isTemplate.value);
    }
    if (isActiveGrocery.present) {
      map['is_active_grocery'] = Variable<bool>(isActiveGrocery.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannerListsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('listType: $listType, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isTemplate: $isTemplate, ')
          ..write('isActiveGrocery: $isActiveGrocery, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListItemsTable extends ListItems
    with TableInfo<$ListItemsTable, ListItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($ListItemsTable.$convertersyncState);
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TaskPriority, String> priority =
      GeneratedColumn<String>(
        'priority',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TaskPriority.none.wire),
      ).withConverter<TaskPriority>($ListItemsTable.$converterpriority);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($ListItemsTable.$converterdueDaten);
  static const VerificationMeta _assignedPersonIdMeta = const VerificationMeta(
    'assignedPersonId',
  );
  @override
  late final GeneratedColumn<String> assignedPersonId = GeneratedColumn<String>(
    'assigned_person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ListItemSource?, String>
  sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ListItemSource?>($ListItemsTable.$convertersourceTypen);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    listId,
    name,
    quantity,
    checked,
    notes,
    sortOrder,
    unit,
    category,
    priority,
    dueDate,
    assignedPersonId,
    sourceType,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('assigned_person_id')) {
      context.handle(
        _assignedPersonIdMeta,
        assignedPersonId.isAcceptableOrUnknown(
          data['assigned_person_id']!,
          _assignedPersonIdMeta,
        ),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListItemRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $ListItemsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity'],
      ),
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort_order'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      priority: $ListItemsTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        )!,
      ),
      dueDate: $ListItemsTable.$converterdueDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        ),
      ),
      assignedPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_person_id'],
      ),
      sourceType: $ListItemsTable.$convertersourceTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source_type'],
        ),
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
    );
  }

  @override
  $ListItemsTable createAlias(String alias) {
    return $ListItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<TaskPriority, String> $converterpriority =
      priorityConverter;
  static TypeConverter<LocalDate, String> $converterdueDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterdueDaten =
      NullAwareTypeConverter.wrap($converterdueDate);
  static TypeConverter<ListItemSource, String> $convertersourceType =
      listItemSourceConverter;
  static TypeConverter<ListItemSource?, String?> $convertersourceTypen =
      NullAwareTypeConverter.wrap($convertersourceType);
}

class ListItemRecord extends DataClass implements Insertable<ListItemRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String listId;
  final String name;
  final String? quantity;
  final bool checked;
  final String? notes;
  final double sortOrder;

  /// "lb", "cans".
  final String? unit;

  /// A grocery aisle ("Produce") or any group name. Null: not grouped.
  final String? category;
  final TaskPriority priority;
  final LocalDate? dueDate;

  /// A person's id, for when People exist.
  final String? assignedPersonId;

  /// What added the item (a recipe or a project) and its id; null when it
  /// was typed in.
  final ListItemSource? sourceType;
  final String? sourceId;
  const ListItemRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.listId,
    required this.name,
    this.quantity,
    required this.checked,
    this.notes,
    required this.sortOrder,
    this.unit,
    this.category,
    required this.priority,
    this.dueDate,
    this.assignedPersonId,
    this.sourceType,
    this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $ListItemsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['list_id'] = Variable<String>(listId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<String>(quantity);
    }
    map['checked'] = Variable<bool>(checked);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['sort_order'] = Variable<double>(sortOrder);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    {
      map['priority'] = Variable<String>(
        $ListItemsTable.$converterpriority.toSql(priority),
      );
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(
        $ListItemsTable.$converterdueDaten.toSql(dueDate),
      );
    }
    if (!nullToAbsent || assignedPersonId != null) {
      map['assigned_person_id'] = Variable<String>(assignedPersonId);
    }
    if (!nullToAbsent || sourceType != null) {
      map['source_type'] = Variable<String>(
        $ListItemsTable.$convertersourceTypen.toSql(sourceType),
      );
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    return map;
  }

  ListItemsCompanion toCompanion(bool nullToAbsent) {
    return ListItemsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      listId: Value(listId),
      name: Value(name),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      checked: Value(checked),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      sortOrder: Value(sortOrder),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      priority: Value(priority),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      assignedPersonId: assignedPersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedPersonId),
      sourceType: sourceType == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
    );
  }

  factory ListItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListItemRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $ListItemsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      listId: serializer.fromJson<String>(json['listId']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<String?>(json['quantity']),
      checked: serializer.fromJson<bool>(json['checked']),
      notes: serializer.fromJson<String?>(json['notes']),
      sortOrder: serializer.fromJson<double>(json['sortOrder']),
      unit: serializer.fromJson<String?>(json['unit']),
      category: serializer.fromJson<String?>(json['category']),
      priority: serializer.fromJson<TaskPriority>(json['priority']),
      dueDate: serializer.fromJson<LocalDate?>(json['dueDate']),
      assignedPersonId: serializer.fromJson<String?>(json['assignedPersonId']),
      sourceType: serializer.fromJson<ListItemSource?>(json['sourceType']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $ListItemsTable.$convertersyncState.toJson(syncState),
      ),
      'listId': serializer.toJson<String>(listId),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<String?>(quantity),
      'checked': serializer.toJson<bool>(checked),
      'notes': serializer.toJson<String?>(notes),
      'sortOrder': serializer.toJson<double>(sortOrder),
      'unit': serializer.toJson<String?>(unit),
      'category': serializer.toJson<String?>(category),
      'priority': serializer.toJson<TaskPriority>(priority),
      'dueDate': serializer.toJson<LocalDate?>(dueDate),
      'assignedPersonId': serializer.toJson<String?>(assignedPersonId),
      'sourceType': serializer.toJson<ListItemSource?>(sourceType),
      'sourceId': serializer.toJson<String?>(sourceId),
    };
  }

  ListItemRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? listId,
    String? name,
    Value<String?> quantity = const Value.absent(),
    bool? checked,
    Value<String?> notes = const Value.absent(),
    double? sortOrder,
    Value<String?> unit = const Value.absent(),
    Value<String?> category = const Value.absent(),
    TaskPriority? priority,
    Value<LocalDate?> dueDate = const Value.absent(),
    Value<String?> assignedPersonId = const Value.absent(),
    Value<ListItemSource?> sourceType = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
  }) => ListItemRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    listId: listId ?? this.listId,
    name: name ?? this.name,
    quantity: quantity.present ? quantity.value : this.quantity,
    checked: checked ?? this.checked,
    notes: notes.present ? notes.value : this.notes,
    sortOrder: sortOrder ?? this.sortOrder,
    unit: unit.present ? unit.value : this.unit,
    category: category.present ? category.value : this.category,
    priority: priority ?? this.priority,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    assignedPersonId: assignedPersonId.present
        ? assignedPersonId.value
        : this.assignedPersonId,
    sourceType: sourceType.present ? sourceType.value : this.sourceType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
  );
  ListItemRecord copyWithCompanion(ListItemsCompanion data) {
    return ListItemRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      listId: data.listId.present ? data.listId.value : this.listId,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      checked: data.checked.present ? data.checked.value : this.checked,
      notes: data.notes.present ? data.notes.value : this.notes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      unit: data.unit.present ? data.unit.value : this.unit,
      category: data.category.present ? data.category.value : this.category,
      priority: data.priority.present ? data.priority.value : this.priority,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      assignedPersonId: data.assignedPersonId.present
          ? data.assignedPersonId.value
          : this.assignedPersonId,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListItemRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('listId: $listId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('checked: $checked, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('unit: $unit, ')
          ..write('category: $category, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('assignedPersonId: $assignedPersonId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    listId,
    name,
    quantity,
    checked,
    notes,
    sortOrder,
    unit,
    category,
    priority,
    dueDate,
    assignedPersonId,
    sourceType,
    sourceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListItemRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.listId == this.listId &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.checked == this.checked &&
          other.notes == this.notes &&
          other.sortOrder == this.sortOrder &&
          other.unit == this.unit &&
          other.category == this.category &&
          other.priority == this.priority &&
          other.dueDate == this.dueDate &&
          other.assignedPersonId == this.assignedPersonId &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId);
}

class ListItemsCompanion extends UpdateCompanion<ListItemRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> listId;
  final Value<String> name;
  final Value<String?> quantity;
  final Value<bool> checked;
  final Value<String?> notes;
  final Value<double> sortOrder;
  final Value<String?> unit;
  final Value<String?> category;
  final Value<TaskPriority> priority;
  final Value<LocalDate?> dueDate;
  final Value<String?> assignedPersonId;
  final Value<ListItemSource?> sourceType;
  final Value<String?> sourceId;
  final Value<int> rowid;
  const ListItemsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.listId = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.checked = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.unit = const Value.absent(),
    this.category = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.assignedPersonId = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListItemsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String listId,
    required String name,
    this.quantity = const Value.absent(),
    this.checked = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.unit = const Value.absent(),
    this.category = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.assignedPersonId = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       listId = Value(listId),
       name = Value(name);
  static Insertable<ListItemRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? listId,
    Expression<String>? name,
    Expression<String>? quantity,
    Expression<bool>? checked,
    Expression<String>? notes,
    Expression<double>? sortOrder,
    Expression<String>? unit,
    Expression<String>? category,
    Expression<String>? priority,
    Expression<String>? dueDate,
    Expression<String>? assignedPersonId,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (listId != null) 'list_id': listId,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (checked != null) 'checked': checked,
      if (notes != null) 'notes': notes,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (unit != null) 'unit': unit,
      if (category != null) 'category': category,
      if (priority != null) 'priority': priority,
      if (dueDate != null) 'due_date': dueDate,
      if (assignedPersonId != null) 'assigned_person_id': assignedPersonId,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? listId,
    Value<String>? name,
    Value<String?>? quantity,
    Value<bool>? checked,
    Value<String?>? notes,
    Value<double>? sortOrder,
    Value<String?>? unit,
    Value<String?>? category,
    Value<TaskPriority>? priority,
    Value<LocalDate?>? dueDate,
    Value<String?>? assignedPersonId,
    Value<ListItemSource?>? sourceType,
    Value<String?>? sourceId,
    Value<int>? rowid,
  }) {
    return ListItemsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      checked: checked ?? this.checked,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      assignedPersonId: assignedPersonId ?? this.assignedPersonId,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $ListItemsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $ListItemsTable.$converterpriority.toSql(priority.value),
      );
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $ListItemsTable.$converterdueDaten.toSql(dueDate.value),
      );
    }
    if (assignedPersonId.present) {
      map['assigned_person_id'] = Variable<String>(assignedPersonId.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(
        $ListItemsTable.$convertersourceTypen.toSql(sourceType.value),
      );
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListItemsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('listId: $listId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('checked: $checked, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('unit: $unit, ')
          ..write('category: $category, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('assignedPersonId: $assignedPersonId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeeklyPlansTable extends WeeklyPlans
    with TableInfo<$WeeklyPlansTable, WeeklyPlanRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklyPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($WeeklyPlansTable.$convertersyncState);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> weekStart =
      GeneratedColumn<String>(
        'week_start',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($WeeklyPlansTable.$converterweekStart);
  @override
  late final GeneratedColumnWithTypeConverter<List<WeeklyPriority>, String>
  topPriorities =
      GeneratedColumn<String>(
        'top_priorities',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<WeeklyPriority>>(
        $WeeklyPlansTable.$convertertopPriorities,
      );
  static const VerificationMeta _focusMeta = const VerificationMeta('focus');
  @override
  late final GeneratedColumn<String> focus = GeneratedColumn<String>(
    'focus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reflectionMeta = const VerificationMeta(
    'reflection',
  );
  @override
  late final GeneratedColumn<String> reflection = GeneratedColumn<String>(
    'reflection',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    weekStart,
    topPriorities,
    focus,
    notes,
    reflection,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeeklyPlanRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('focus')) {
      context.handle(
        _focusMeta,
        focus.isAcceptableOrUnknown(data['focus']!, _focusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('reflection')) {
      context.handle(
        _reflectionMeta,
        reflection.isAcceptableOrUnknown(data['reflection']!, _reflectionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeeklyPlanRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklyPlanRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $WeeklyPlansTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      weekStart: $WeeklyPlansTable.$converterweekStart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}week_start'],
        )!,
      ),
      topPriorities: $WeeklyPlansTable.$convertertopPriorities.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}top_priorities'],
        )!,
      ),
      focus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      reflection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reflection'],
      ),
    );
  }

  @override
  $WeeklyPlansTable createAlias(String alias) {
    return $WeeklyPlansTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<LocalDate, String> $converterweekStart =
      const LocalDateConverter();
  static TypeConverter<List<WeeklyPriority>, String> $convertertopPriorities =
      const WeeklyPriorityListConverter();
}

class WeeklyPlanRecord extends DataClass
    implements Insertable<WeeklyPlanRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;

  /// The week's first day.
  final LocalDate weekStart;

  /// Up to three, as a JSON array.
  final List<WeeklyPriority> topPriorities;
  final String? focus;
  final String? notes;
  final String? reflection;
  const WeeklyPlanRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.weekStart,
    required this.topPriorities,
    this.focus,
    this.notes,
    this.reflection,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $WeeklyPlansTable.$convertersyncState.toSql(syncState),
      );
    }
    {
      map['week_start'] = Variable<String>(
        $WeeklyPlansTable.$converterweekStart.toSql(weekStart),
      );
    }
    {
      map['top_priorities'] = Variable<String>(
        $WeeklyPlansTable.$convertertopPriorities.toSql(topPriorities),
      );
    }
    if (!nullToAbsent || focus != null) {
      map['focus'] = Variable<String>(focus);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || reflection != null) {
      map['reflection'] = Variable<String>(reflection);
    }
    return map;
  }

  WeeklyPlansCompanion toCompanion(bool nullToAbsent) {
    return WeeklyPlansCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      weekStart: Value(weekStart),
      topPriorities: Value(topPriorities),
      focus: focus == null && nullToAbsent
          ? const Value.absent()
          : Value(focus),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      reflection: reflection == null && nullToAbsent
          ? const Value.absent()
          : Value(reflection),
    );
  }

  factory WeeklyPlanRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklyPlanRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $WeeklyPlansTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      weekStart: serializer.fromJson<LocalDate>(json['weekStart']),
      topPriorities: serializer.fromJson<List<WeeklyPriority>>(
        json['topPriorities'],
      ),
      focus: serializer.fromJson<String?>(json['focus']),
      notes: serializer.fromJson<String?>(json['notes']),
      reflection: serializer.fromJson<String?>(json['reflection']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $WeeklyPlansTable.$convertersyncState.toJson(syncState),
      ),
      'weekStart': serializer.toJson<LocalDate>(weekStart),
      'topPriorities': serializer.toJson<List<WeeklyPriority>>(topPriorities),
      'focus': serializer.toJson<String?>(focus),
      'notes': serializer.toJson<String?>(notes),
      'reflection': serializer.toJson<String?>(reflection),
    };
  }

  WeeklyPlanRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    LocalDate? weekStart,
    List<WeeklyPriority>? topPriorities,
    Value<String?> focus = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> reflection = const Value.absent(),
  }) => WeeklyPlanRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    weekStart: weekStart ?? this.weekStart,
    topPriorities: topPriorities ?? this.topPriorities,
    focus: focus.present ? focus.value : this.focus,
    notes: notes.present ? notes.value : this.notes,
    reflection: reflection.present ? reflection.value : this.reflection,
  );
  WeeklyPlanRecord copyWithCompanion(WeeklyPlansCompanion data) {
    return WeeklyPlanRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      topPriorities: data.topPriorities.present
          ? data.topPriorities.value
          : this.topPriorities,
      focus: data.focus.present ? data.focus.value : this.focus,
      notes: data.notes.present ? data.notes.value : this.notes,
      reflection: data.reflection.present
          ? data.reflection.value
          : this.reflection,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyPlanRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('weekStart: $weekStart, ')
          ..write('topPriorities: $topPriorities, ')
          ..write('focus: $focus, ')
          ..write('notes: $notes, ')
          ..write('reflection: $reflection')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    weekStart,
    topPriorities,
    focus,
    notes,
    reflection,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklyPlanRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.weekStart == this.weekStart &&
          other.topPriorities == this.topPriorities &&
          other.focus == this.focus &&
          other.notes == this.notes &&
          other.reflection == this.reflection);
}

class WeeklyPlansCompanion extends UpdateCompanion<WeeklyPlanRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<LocalDate> weekStart;
  final Value<List<WeeklyPriority>> topPriorities;
  final Value<String?> focus;
  final Value<String?> notes;
  final Value<String?> reflection;
  final Value<int> rowid;
  const WeeklyPlansCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.topPriorities = const Value.absent(),
    this.focus = const Value.absent(),
    this.notes = const Value.absent(),
    this.reflection = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklyPlansCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required LocalDate weekStart,
    this.topPriorities = const Value.absent(),
    this.focus = const Value.absent(),
    this.notes = const Value.absent(),
    this.reflection = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       weekStart = Value(weekStart);
  static Insertable<WeeklyPlanRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? weekStart,
    Expression<String>? topPriorities,
    Expression<String>? focus,
    Expression<String>? notes,
    Expression<String>? reflection,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (weekStart != null) 'week_start': weekStart,
      if (topPriorities != null) 'top_priorities': topPriorities,
      if (focus != null) 'focus': focus,
      if (notes != null) 'notes': notes,
      if (reflection != null) 'reflection': reflection,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklyPlansCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<LocalDate>? weekStart,
    Value<List<WeeklyPriority>>? topPriorities,
    Value<String?>? focus,
    Value<String?>? notes,
    Value<String?>? reflection,
    Value<int>? rowid,
  }) {
    return WeeklyPlansCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      weekStart: weekStart ?? this.weekStart,
      topPriorities: topPriorities ?? this.topPriorities,
      focus: focus ?? this.focus,
      notes: notes ?? this.notes,
      reflection: reflection ?? this.reflection,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $WeeklyPlansTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(
        $WeeklyPlansTable.$converterweekStart.toSql(weekStart.value),
      );
    }
    if (topPriorities.present) {
      map['top_priorities'] = Variable<String>(
        $WeeklyPlansTable.$convertertopPriorities.toSql(topPriorities.value),
      );
    }
    if (focus.present) {
      map['focus'] = Variable<String>(focus.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reflection.present) {
      map['reflection'] = Variable<String>(reflection.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyPlansCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('weekStart: $weekStart, ')
          ..write('topPriorities: $topPriorities, ')
          ..write('focus: $focus, ')
          ..write('notes: $notes, ')
          ..write('reflection: $reflection, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyNotesTable extends DailyNotes
    with TableInfo<$DailyNotesTable, DailyNoteRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($DailyNotesTable.$convertersyncState);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($DailyNotesTable.$converterdate);
  static const VerificationMeta _intentionMeta = const VerificationMeta(
    'intention',
  );
  @override
  late final GeneratedColumn<String> intention = GeneratedColumn<String>(
    'intention',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  tomorrowReminders = GeneratedColumn<String>(
    'tomorrow_reminders',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($DailyNotesTable.$convertertomorrowReminders);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    date,
    intention,
    notes,
    tomorrowReminders,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyNoteRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('intention')) {
      context.handle(
        _intentionMeta,
        intention.isAcceptableOrUnknown(data['intention']!, _intentionMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyNoteRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyNoteRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $DailyNotesTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      date: $DailyNotesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      intention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intention'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      tomorrowReminders: $DailyNotesTable.$convertertomorrowReminders.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tomorrow_reminders'],
        )!,
      ),
    );
  }

  @override
  $DailyNotesTable createAlias(String alias) {
    return $DailyNotesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<List<String>, String> $convertertomorrowReminders =
      const IdListConverter();
}

class DailyNoteRecord extends DataClass implements Insertable<DailyNoteRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final LocalDate date;
  final String? intention;
  final String? notes;

  /// Reminders for the next day, as a JSON array of short texts. The next
  /// day's page reads them from this record.
  final List<String> tomorrowReminders;
  const DailyNoteRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.date,
    this.intention,
    this.notes,
    required this.tomorrowReminders,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $DailyNotesTable.$convertersyncState.toSql(syncState),
      );
    }
    {
      map['date'] = Variable<String>(
        $DailyNotesTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || intention != null) {
      map['intention'] = Variable<String>(intention);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['tomorrow_reminders'] = Variable<String>(
        $DailyNotesTable.$convertertomorrowReminders.toSql(tomorrowReminders),
      );
    }
    return map;
  }

  DailyNotesCompanion toCompanion(bool nullToAbsent) {
    return DailyNotesCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      date: Value(date),
      intention: intention == null && nullToAbsent
          ? const Value.absent()
          : Value(intention),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      tomorrowReminders: Value(tomorrowReminders),
    );
  }

  factory DailyNoteRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyNoteRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $DailyNotesTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      date: serializer.fromJson<LocalDate>(json['date']),
      intention: serializer.fromJson<String?>(json['intention']),
      notes: serializer.fromJson<String?>(json['notes']),
      tomorrowReminders: serializer.fromJson<List<String>>(
        json['tomorrowReminders'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $DailyNotesTable.$convertersyncState.toJson(syncState),
      ),
      'date': serializer.toJson<LocalDate>(date),
      'intention': serializer.toJson<String?>(intention),
      'notes': serializer.toJson<String?>(notes),
      'tomorrowReminders': serializer.toJson<List<String>>(tomorrowReminders),
    };
  }

  DailyNoteRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    LocalDate? date,
    Value<String?> intention = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    List<String>? tomorrowReminders,
  }) => DailyNoteRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    date: date ?? this.date,
    intention: intention.present ? intention.value : this.intention,
    notes: notes.present ? notes.value : this.notes,
    tomorrowReminders: tomorrowReminders ?? this.tomorrowReminders,
  );
  DailyNoteRecord copyWithCompanion(DailyNotesCompanion data) {
    return DailyNoteRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      date: data.date.present ? data.date.value : this.date,
      intention: data.intention.present ? data.intention.value : this.intention,
      notes: data.notes.present ? data.notes.value : this.notes,
      tomorrowReminders: data.tomorrowReminders.present
          ? data.tomorrowReminders.value
          : this.tomorrowReminders,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyNoteRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('date: $date, ')
          ..write('intention: $intention, ')
          ..write('notes: $notes, ')
          ..write('tomorrowReminders: $tomorrowReminders')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    date,
    intention,
    notes,
    tomorrowReminders,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyNoteRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.date == this.date &&
          other.intention == this.intention &&
          other.notes == this.notes &&
          other.tomorrowReminders == this.tomorrowReminders);
}

class DailyNotesCompanion extends UpdateCompanion<DailyNoteRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<LocalDate> date;
  final Value<String?> intention;
  final Value<String?> notes;
  final Value<List<String>> tomorrowReminders;
  final Value<int> rowid;
  const DailyNotesCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.date = const Value.absent(),
    this.intention = const Value.absent(),
    this.notes = const Value.absent(),
    this.tomorrowReminders = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyNotesCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required LocalDate date,
    this.intention = const Value.absent(),
    this.notes = const Value.absent(),
    this.tomorrowReminders = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       date = Value(date);
  static Insertable<DailyNoteRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? date,
    Expression<String>? intention,
    Expression<String>? notes,
    Expression<String>? tomorrowReminders,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (date != null) 'date': date,
      if (intention != null) 'intention': intention,
      if (notes != null) 'notes': notes,
      if (tomorrowReminders != null) 'tomorrow_reminders': tomorrowReminders,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<LocalDate>? date,
    Value<String?>? intention,
    Value<String?>? notes,
    Value<List<String>>? tomorrowReminders,
    Value<int>? rowid,
  }) {
    return DailyNotesCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      date: date ?? this.date,
      intention: intention ?? this.intention,
      notes: notes ?? this.notes,
      tomorrowReminders: tomorrowReminders ?? this.tomorrowReminders,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $DailyNotesTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $DailyNotesTable.$converterdate.toSql(date.value),
      );
    }
    if (intention.present) {
      map['intention'] = Variable<String>(intention.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (tomorrowReminders.present) {
      map['tomorrow_reminders'] = Variable<String>(
        $DailyNotesTable.$convertertomorrowReminders.toSql(
          tomorrowReminders.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyNotesCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('date: $date, ')
          ..write('intention: $intention, ')
          ..write('notes: $notes, ')
          ..write('tomorrowReminders: $tomorrowReminders, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteAttachmentsTable extends NoteAttachments
    with TableInfo<$NoteAttachmentsTable, NoteAttachmentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteAttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($NoteAttachmentsTable.$convertersyncState);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    noteId,
    name,
    mimeType,
    size,
    file,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteAttachmentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteAttachmentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteAttachmentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $NoteAttachmentsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      ),
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
    );
  }

  @override
  $NoteAttachmentsTable createAlias(String alias) {
    return $NoteAttachmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
}

class NoteAttachmentRecord extends DataClass
    implements Insertable<NoteAttachmentRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;

  /// The note's id.
  final String noteId;

  /// The file's name as picked, such as "receipt.jpg".
  final String name;
  final String? mimeType;

  /// Bytes.
  final int? size;

  /// The server's file name ('' until uploaded, then set by the server).
  final String file;
  const NoteAttachmentRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.noteId,
    required this.name,
    this.mimeType,
    this.size,
    required this.file,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $NoteAttachmentsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['note_id'] = Variable<String>(noteId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<int>(size);
    }
    map['file'] = Variable<String>(file);
    return map;
  }

  NoteAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return NoteAttachmentsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      noteId: Value(noteId),
      name: Value(name),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      file: Value(file),
    );
  }

  factory NoteAttachmentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteAttachmentRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $NoteAttachmentsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      noteId: serializer.fromJson<String>(json['noteId']),
      name: serializer.fromJson<String>(json['name']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      size: serializer.fromJson<int?>(json['size']),
      file: serializer.fromJson<String>(json['file']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $NoteAttachmentsTable.$convertersyncState.toJson(syncState),
      ),
      'noteId': serializer.toJson<String>(noteId),
      'name': serializer.toJson<String>(name),
      'mimeType': serializer.toJson<String?>(mimeType),
      'size': serializer.toJson<int?>(size),
      'file': serializer.toJson<String>(file),
    };
  }

  NoteAttachmentRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? noteId,
    String? name,
    Value<String?> mimeType = const Value.absent(),
    Value<int?> size = const Value.absent(),
    String? file,
  }) => NoteAttachmentRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    noteId: noteId ?? this.noteId,
    name: name ?? this.name,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    size: size.present ? size.value : this.size,
    file: file ?? this.file,
  );
  NoteAttachmentRecord copyWithCompanion(NoteAttachmentsCompanion data) {
    return NoteAttachmentRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      name: data.name.present ? data.name.value : this.name,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      size: data.size.present ? data.size.value : this.size,
      file: data.file.present ? data.file.value : this.file,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteAttachmentRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('noteId: $noteId, ')
          ..write('name: $name, ')
          ..write('mimeType: $mimeType, ')
          ..write('size: $size, ')
          ..write('file: $file')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    noteId,
    name,
    mimeType,
    size,
    file,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteAttachmentRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.noteId == this.noteId &&
          other.name == this.name &&
          other.mimeType == this.mimeType &&
          other.size == this.size &&
          other.file == this.file);
}

class NoteAttachmentsCompanion extends UpdateCompanion<NoteAttachmentRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> noteId;
  final Value<String> name;
  final Value<String?> mimeType;
  final Value<int?> size;
  final Value<String> file;
  final Value<int> rowid;
  const NoteAttachmentsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.noteId = const Value.absent(),
    this.name = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.size = const Value.absent(),
    this.file = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteAttachmentsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String noteId,
    required String name,
    this.mimeType = const Value.absent(),
    this.size = const Value.absent(),
    this.file = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       noteId = Value(noteId),
       name = Value(name);
  static Insertable<NoteAttachmentRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? noteId,
    Expression<String>? name,
    Expression<String>? mimeType,
    Expression<int>? size,
    Expression<String>? file,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (noteId != null) 'note_id': noteId,
      if (name != null) 'name': name,
      if (mimeType != null) 'mime_type': mimeType,
      if (size != null) 'size': size,
      if (file != null) 'file': file,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteAttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? noteId,
    Value<String>? name,
    Value<String?>? mimeType,
    Value<int?>? size,
    Value<String>? file,
    Value<int>? rowid,
  }) {
    return NoteAttachmentsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      noteId: noteId ?? this.noteId,
      name: name ?? this.name,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
      file: file ?? this.file,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $NoteAttachmentsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteAttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('noteId: $noteId, ')
          ..write('name: $name, ')
          ..write('mimeType: $mimeType, ')
          ..write('size: $size, ')
          ..write('file: $file, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FamilyMembersTable extends FamilyMembers
    with TableInfo<$FamilyMembersTable, FamilyMemberRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($FamilyMembersTable.$convertersyncState);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> birthday =
      GeneratedColumn<String>(
        'birthday',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($FamilyMembersTable.$converterbirthdayn);
  static const VerificationMeta _showAgeMeta = const VerificationMeta(
    'showAge',
  );
  @override
  late final GeneratedColumn<bool> showAge = GeneratedColumn<bool>(
    'show_age',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_age" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schoolMeta = const VerificationMeta('school');
  @override
  late final GeneratedColumn<String> school = GeneratedColumn<String>(
    'school',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> activities =
      GeneratedColumn<String>(
        'activities',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($FamilyMembersTable.$converteractivities);
  static const VerificationMeta _interestsMeta = const VerificationMeta(
    'interests',
  );
  @override
  late final GeneratedColumn<String> interests = GeneratedColumn<String>(
    'interests',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<FamilyContact>, String>
  contacts = GeneratedColumn<String>(
    'contacts',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<FamilyContact>>($FamilyMembersTable.$convertercontacts);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<DashboardField>?, String>
  dashboardFields =
      GeneratedColumn<String>(
        'dashboard_fields',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Set<DashboardField>?>(
        $FamilyMembersTable.$converterdashboardFieldsn,
      );
  static const VerificationMeta _birthdayReminderMeta = const VerificationMeta(
    'birthdayReminder',
  );
  @override
  late final GeneratedColumn<int> birthdayReminder = GeneratedColumn<int>(
    'birthday_reminder',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SchoolInfo?, String> schoolInfo =
      GeneratedColumn<String>(
        'school_info',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SchoolInfo?>($FamilyMembersTable.$converterschoolInfon);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    nickname,
    photo,
    birthday,
    showAge,
    grade,
    school,
    color,
    activities,
    interests,
    contacts,
    notes,
    sortOrder,
    dashboardFields,
    birthdayReminder,
    schoolInfo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyMemberRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('show_age')) {
      context.handle(
        _showAgeMeta,
        showAge.isAcceptableOrUnknown(data['show_age']!, _showAgeMeta),
      );
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    }
    if (data.containsKey('school')) {
      context.handle(
        _schoolMeta,
        school.isAcceptableOrUnknown(data['school']!, _schoolMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('interests')) {
      context.handle(
        _interestsMeta,
        interests.isAcceptableOrUnknown(data['interests']!, _interestsMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('birthday_reminder')) {
      context.handle(
        _birthdayReminderMeta,
        birthdayReminder.isAcceptableOrUnknown(
          data['birthday_reminder']!,
          _birthdayReminderMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyMemberRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyMemberRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $FamilyMembersTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      ),
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      )!,
      birthday: $FamilyMembersTable.$converterbirthdayn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}birthday'],
        ),
      ),
      showAge: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_age'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      ),
      school: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      activities: $FamilyMembersTable.$converteractivities.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}activities'],
        )!,
      ),
      interests: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interests'],
      ),
      contacts: $FamilyMembersTable.$convertercontacts.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}contacts'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort_order'],
      )!,
      dashboardFields: $FamilyMembersTable.$converterdashboardFieldsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dashboard_fields'],
        ),
      ),
      birthdayReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birthday_reminder'],
      ),
      schoolInfo: $FamilyMembersTable.$converterschoolInfon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}school_info'],
        ),
      ),
    );
  }

  @override
  $FamilyMembersTable createAlias(String alias) {
    return $FamilyMembersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<LocalDate, String> $converterbirthday =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterbirthdayn =
      NullAwareTypeConverter.wrap($converterbirthday);
  static TypeConverter<List<String>, String> $converteractivities =
      const IdListConverter();
  static TypeConverter<List<FamilyContact>, String> $convertercontacts =
      const FamilyContactListConverter();
  static TypeConverter<Set<DashboardField>, String> $converterdashboardFields =
      const DashboardFieldsConverter();
  static TypeConverter<Set<DashboardField>?, String?>
  $converterdashboardFieldsn = NullAwareTypeConverter.wrap(
    $converterdashboardFields,
  );
  static TypeConverter<SchoolInfo, String> $converterschoolInfo =
      const SchoolInfoConverter();
  static TypeConverter<SchoolInfo?, String?> $converterschoolInfon =
      NullAwareTypeConverter.wrap($converterschoolInfo);
}

class FamilyMemberRecord extends DataClass
    implements Insertable<FamilyMemberRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String name;

  /// "Boob", "Aves".
  final String? nickname;

  /// The photo's stored file name (a protected file field; empty for none).
  final String photo;

  /// A plain date. Age is worked out from it, never stored.
  final LocalDate? birthday;
  final bool showAge;
  final String? grade;
  final String? school;

  /// A theme color name (PlannerCategory.name), never a color value.
  final String? color;

  /// "Soccer", "Piano", as a JSON array.
  final List<String> activities;
  final String? interests;
  final List<FamilyContact> contacts;
  final String? notes;
  final double sortOrder;

  /// What the Dashboard's Family card shows besides the name; null means
  /// [DashboardField.defaults].
  final Set<DashboardField>? dashboardFields;

  /// Minutes before the birthday (from 9 AM on the day) to remind; null
  /// for no reminder (Step 2.2).
  final int? birthdayReminder;

  /// Teacher, room, school phone, hours and notes; null for none
  /// (Step 2.3).
  final SchoolInfo? schoolInfo;
  const FamilyMemberRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.name,
    this.nickname,
    required this.photo,
    this.birthday,
    required this.showAge,
    this.grade,
    this.school,
    this.color,
    required this.activities,
    this.interests,
    required this.contacts,
    this.notes,
    required this.sortOrder,
    this.dashboardFields,
    this.birthdayReminder,
    this.schoolInfo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $FamilyMembersTable.$convertersyncState.toSql(syncState),
      );
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nickname != null) {
      map['nickname'] = Variable<String>(nickname);
    }
    map['photo'] = Variable<String>(photo);
    if (!nullToAbsent || birthday != null) {
      map['birthday'] = Variable<String>(
        $FamilyMembersTable.$converterbirthdayn.toSql(birthday),
      );
    }
    map['show_age'] = Variable<bool>(showAge);
    if (!nullToAbsent || grade != null) {
      map['grade'] = Variable<String>(grade);
    }
    if (!nullToAbsent || school != null) {
      map['school'] = Variable<String>(school);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    {
      map['activities'] = Variable<String>(
        $FamilyMembersTable.$converteractivities.toSql(activities),
      );
    }
    if (!nullToAbsent || interests != null) {
      map['interests'] = Variable<String>(interests);
    }
    {
      map['contacts'] = Variable<String>(
        $FamilyMembersTable.$convertercontacts.toSql(contacts),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['sort_order'] = Variable<double>(sortOrder);
    if (!nullToAbsent || dashboardFields != null) {
      map['dashboard_fields'] = Variable<String>(
        $FamilyMembersTable.$converterdashboardFieldsn.toSql(dashboardFields),
      );
    }
    if (!nullToAbsent || birthdayReminder != null) {
      map['birthday_reminder'] = Variable<int>(birthdayReminder);
    }
    if (!nullToAbsent || schoolInfo != null) {
      map['school_info'] = Variable<String>(
        $FamilyMembersTable.$converterschoolInfon.toSql(schoolInfo),
      );
    }
    return map;
  }

  FamilyMembersCompanion toCompanion(bool nullToAbsent) {
    return FamilyMembersCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      name: Value(name),
      nickname: nickname == null && nullToAbsent
          ? const Value.absent()
          : Value(nickname),
      photo: Value(photo),
      birthday: birthday == null && nullToAbsent
          ? const Value.absent()
          : Value(birthday),
      showAge: Value(showAge),
      grade: grade == null && nullToAbsent
          ? const Value.absent()
          : Value(grade),
      school: school == null && nullToAbsent
          ? const Value.absent()
          : Value(school),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      activities: Value(activities),
      interests: interests == null && nullToAbsent
          ? const Value.absent()
          : Value(interests),
      contacts: Value(contacts),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      sortOrder: Value(sortOrder),
      dashboardFields: dashboardFields == null && nullToAbsent
          ? const Value.absent()
          : Value(dashboardFields),
      birthdayReminder: birthdayReminder == null && nullToAbsent
          ? const Value.absent()
          : Value(birthdayReminder),
      schoolInfo: schoolInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(schoolInfo),
    );
  }

  factory FamilyMemberRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyMemberRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $FamilyMembersTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      name: serializer.fromJson<String>(json['name']),
      nickname: serializer.fromJson<String?>(json['nickname']),
      photo: serializer.fromJson<String>(json['photo']),
      birthday: serializer.fromJson<LocalDate?>(json['birthday']),
      showAge: serializer.fromJson<bool>(json['showAge']),
      grade: serializer.fromJson<String?>(json['grade']),
      school: serializer.fromJson<String?>(json['school']),
      color: serializer.fromJson<String?>(json['color']),
      activities: serializer.fromJson<List<String>>(json['activities']),
      interests: serializer.fromJson<String?>(json['interests']),
      contacts: serializer.fromJson<List<FamilyContact>>(json['contacts']),
      notes: serializer.fromJson<String?>(json['notes']),
      sortOrder: serializer.fromJson<double>(json['sortOrder']),
      dashboardFields: serializer.fromJson<Set<DashboardField>?>(
        json['dashboardFields'],
      ),
      birthdayReminder: serializer.fromJson<int?>(json['birthdayReminder']),
      schoolInfo: serializer.fromJson<SchoolInfo?>(json['schoolInfo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $FamilyMembersTable.$convertersyncState.toJson(syncState),
      ),
      'name': serializer.toJson<String>(name),
      'nickname': serializer.toJson<String?>(nickname),
      'photo': serializer.toJson<String>(photo),
      'birthday': serializer.toJson<LocalDate?>(birthday),
      'showAge': serializer.toJson<bool>(showAge),
      'grade': serializer.toJson<String?>(grade),
      'school': serializer.toJson<String?>(school),
      'color': serializer.toJson<String?>(color),
      'activities': serializer.toJson<List<String>>(activities),
      'interests': serializer.toJson<String?>(interests),
      'contacts': serializer.toJson<List<FamilyContact>>(contacts),
      'notes': serializer.toJson<String?>(notes),
      'sortOrder': serializer.toJson<double>(sortOrder),
      'dashboardFields': serializer.toJson<Set<DashboardField>?>(
        dashboardFields,
      ),
      'birthdayReminder': serializer.toJson<int?>(birthdayReminder),
      'schoolInfo': serializer.toJson<SchoolInfo?>(schoolInfo),
    };
  }

  FamilyMemberRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? name,
    Value<String?> nickname = const Value.absent(),
    String? photo,
    Value<LocalDate?> birthday = const Value.absent(),
    bool? showAge,
    Value<String?> grade = const Value.absent(),
    Value<String?> school = const Value.absent(),
    Value<String?> color = const Value.absent(),
    List<String>? activities,
    Value<String?> interests = const Value.absent(),
    List<FamilyContact>? contacts,
    Value<String?> notes = const Value.absent(),
    double? sortOrder,
    Value<Set<DashboardField>?> dashboardFields = const Value.absent(),
    Value<int?> birthdayReminder = const Value.absent(),
    Value<SchoolInfo?> schoolInfo = const Value.absent(),
  }) => FamilyMemberRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    name: name ?? this.name,
    nickname: nickname.present ? nickname.value : this.nickname,
    photo: photo ?? this.photo,
    birthday: birthday.present ? birthday.value : this.birthday,
    showAge: showAge ?? this.showAge,
    grade: grade.present ? grade.value : this.grade,
    school: school.present ? school.value : this.school,
    color: color.present ? color.value : this.color,
    activities: activities ?? this.activities,
    interests: interests.present ? interests.value : this.interests,
    contacts: contacts ?? this.contacts,
    notes: notes.present ? notes.value : this.notes,
    sortOrder: sortOrder ?? this.sortOrder,
    dashboardFields: dashboardFields.present
        ? dashboardFields.value
        : this.dashboardFields,
    birthdayReminder: birthdayReminder.present
        ? birthdayReminder.value
        : this.birthdayReminder,
    schoolInfo: schoolInfo.present ? schoolInfo.value : this.schoolInfo,
  );
  FamilyMemberRecord copyWithCompanion(FamilyMembersCompanion data) {
    return FamilyMemberRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      name: data.name.present ? data.name.value : this.name,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      photo: data.photo.present ? data.photo.value : this.photo,
      birthday: data.birthday.present ? data.birthday.value : this.birthday,
      showAge: data.showAge.present ? data.showAge.value : this.showAge,
      grade: data.grade.present ? data.grade.value : this.grade,
      school: data.school.present ? data.school.value : this.school,
      color: data.color.present ? data.color.value : this.color,
      activities: data.activities.present
          ? data.activities.value
          : this.activities,
      interests: data.interests.present ? data.interests.value : this.interests,
      contacts: data.contacts.present ? data.contacts.value : this.contacts,
      notes: data.notes.present ? data.notes.value : this.notes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      dashboardFields: data.dashboardFields.present
          ? data.dashboardFields.value
          : this.dashboardFields,
      birthdayReminder: data.birthdayReminder.present
          ? data.birthdayReminder.value
          : this.birthdayReminder,
      schoolInfo: data.schoolInfo.present
          ? data.schoolInfo.value
          : this.schoolInfo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyMemberRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('nickname: $nickname, ')
          ..write('photo: $photo, ')
          ..write('birthday: $birthday, ')
          ..write('showAge: $showAge, ')
          ..write('grade: $grade, ')
          ..write('school: $school, ')
          ..write('color: $color, ')
          ..write('activities: $activities, ')
          ..write('interests: $interests, ')
          ..write('contacts: $contacts, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('dashboardFields: $dashboardFields, ')
          ..write('birthdayReminder: $birthdayReminder, ')
          ..write('schoolInfo: $schoolInfo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    nickname,
    photo,
    birthday,
    showAge,
    grade,
    school,
    color,
    activities,
    interests,
    contacts,
    notes,
    sortOrder,
    dashboardFields,
    birthdayReminder,
    schoolInfo,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyMemberRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.name == this.name &&
          other.nickname == this.nickname &&
          other.photo == this.photo &&
          other.birthday == this.birthday &&
          other.showAge == this.showAge &&
          other.grade == this.grade &&
          other.school == this.school &&
          other.color == this.color &&
          other.activities == this.activities &&
          other.interests == this.interests &&
          other.contacts == this.contacts &&
          other.notes == this.notes &&
          other.sortOrder == this.sortOrder &&
          other.dashboardFields == this.dashboardFields &&
          other.birthdayReminder == this.birthdayReminder &&
          other.schoolInfo == this.schoolInfo);
}

class FamilyMembersCompanion extends UpdateCompanion<FamilyMemberRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> name;
  final Value<String?> nickname;
  final Value<String> photo;
  final Value<LocalDate?> birthday;
  final Value<bool> showAge;
  final Value<String?> grade;
  final Value<String?> school;
  final Value<String?> color;
  final Value<List<String>> activities;
  final Value<String?> interests;
  final Value<List<FamilyContact>> contacts;
  final Value<String?> notes;
  final Value<double> sortOrder;
  final Value<Set<DashboardField>?> dashboardFields;
  final Value<int?> birthdayReminder;
  final Value<SchoolInfo?> schoolInfo;
  final Value<int> rowid;
  const FamilyMembersCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.name = const Value.absent(),
    this.nickname = const Value.absent(),
    this.photo = const Value.absent(),
    this.birthday = const Value.absent(),
    this.showAge = const Value.absent(),
    this.grade = const Value.absent(),
    this.school = const Value.absent(),
    this.color = const Value.absent(),
    this.activities = const Value.absent(),
    this.interests = const Value.absent(),
    this.contacts = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.dashboardFields = const Value.absent(),
    this.birthdayReminder = const Value.absent(),
    this.schoolInfo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamilyMembersCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String name,
    this.nickname = const Value.absent(),
    this.photo = const Value.absent(),
    this.birthday = const Value.absent(),
    this.showAge = const Value.absent(),
    this.grade = const Value.absent(),
    this.school = const Value.absent(),
    this.color = const Value.absent(),
    this.activities = const Value.absent(),
    this.interests = const Value.absent(),
    this.contacts = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.dashboardFields = const Value.absent(),
    this.birthdayReminder = const Value.absent(),
    this.schoolInfo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       name = Value(name);
  static Insertable<FamilyMemberRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? name,
    Expression<String>? nickname,
    Expression<String>? photo,
    Expression<String>? birthday,
    Expression<bool>? showAge,
    Expression<String>? grade,
    Expression<String>? school,
    Expression<String>? color,
    Expression<String>? activities,
    Expression<String>? interests,
    Expression<String>? contacts,
    Expression<String>? notes,
    Expression<double>? sortOrder,
    Expression<String>? dashboardFields,
    Expression<int>? birthdayReminder,
    Expression<String>? schoolInfo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (name != null) 'name': name,
      if (nickname != null) 'nickname': nickname,
      if (photo != null) 'photo': photo,
      if (birthday != null) 'birthday': birthday,
      if (showAge != null) 'show_age': showAge,
      if (grade != null) 'grade': grade,
      if (school != null) 'school': school,
      if (color != null) 'color': color,
      if (activities != null) 'activities': activities,
      if (interests != null) 'interests': interests,
      if (contacts != null) 'contacts': contacts,
      if (notes != null) 'notes': notes,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (dashboardFields != null) 'dashboard_fields': dashboardFields,
      if (birthdayReminder != null) 'birthday_reminder': birthdayReminder,
      if (schoolInfo != null) 'school_info': schoolInfo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamilyMembersCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? name,
    Value<String?>? nickname,
    Value<String>? photo,
    Value<LocalDate?>? birthday,
    Value<bool>? showAge,
    Value<String?>? grade,
    Value<String?>? school,
    Value<String?>? color,
    Value<List<String>>? activities,
    Value<String?>? interests,
    Value<List<FamilyContact>>? contacts,
    Value<String?>? notes,
    Value<double>? sortOrder,
    Value<Set<DashboardField>?>? dashboardFields,
    Value<int?>? birthdayReminder,
    Value<SchoolInfo?>? schoolInfo,
    Value<int>? rowid,
  }) {
    return FamilyMembersCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      photo: photo ?? this.photo,
      birthday: birthday ?? this.birthday,
      showAge: showAge ?? this.showAge,
      grade: grade ?? this.grade,
      school: school ?? this.school,
      color: color ?? this.color,
      activities: activities ?? this.activities,
      interests: interests ?? this.interests,
      contacts: contacts ?? this.contacts,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
      dashboardFields: dashboardFields ?? this.dashboardFields,
      birthdayReminder: birthdayReminder ?? this.birthdayReminder,
      schoolInfo: schoolInfo ?? this.schoolInfo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $FamilyMembersTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (birthday.present) {
      map['birthday'] = Variable<String>(
        $FamilyMembersTable.$converterbirthdayn.toSql(birthday.value),
      );
    }
    if (showAge.present) {
      map['show_age'] = Variable<bool>(showAge.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    if (school.present) {
      map['school'] = Variable<String>(school.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (activities.present) {
      map['activities'] = Variable<String>(
        $FamilyMembersTable.$converteractivities.toSql(activities.value),
      );
    }
    if (interests.present) {
      map['interests'] = Variable<String>(interests.value);
    }
    if (contacts.present) {
      map['contacts'] = Variable<String>(
        $FamilyMembersTable.$convertercontacts.toSql(contacts.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (dashboardFields.present) {
      map['dashboard_fields'] = Variable<String>(
        $FamilyMembersTable.$converterdashboardFieldsn.toSql(
          dashboardFields.value,
        ),
      );
    }
    if (birthdayReminder.present) {
      map['birthday_reminder'] = Variable<int>(birthdayReminder.value);
    }
    if (schoolInfo.present) {
      map['school_info'] = Variable<String>(
        $FamilyMembersTable.$converterschoolInfon.toSql(schoolInfo.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyMembersCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('nickname: $nickname, ')
          ..write('photo: $photo, ')
          ..write('birthday: $birthday, ')
          ..write('showAge: $showAge, ')
          ..write('grade: $grade, ')
          ..write('school: $school, ')
          ..write('color: $color, ')
          ..write('activities: $activities, ')
          ..write('interests: $interests, ')
          ..write('contacts: $contacts, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('dashboardFields: $dashboardFields, ')
          ..write('birthdayReminder: $birthdayReminder, ')
          ..write('schoolInfo: $schoolInfo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($ActivitiesTable.$convertersyncState);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> seasonStart =
      GeneratedColumn<String>(
        'season_start',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($ActivitiesTable.$converterseasonStart);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> seasonEnd =
      GeneratedColumn<String>(
        'season_end',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($ActivitiesTable.$converterseasonEnd);
  @override
  late final GeneratedColumnWithTypeConverter<List<ScheduleSlot>, String>
  schedule = GeneratedColumn<String>(
    'schedule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<ScheduleSlot>>($ActivitiesTable.$converterschedule);
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FamilyContact?, String> coach =
      GeneratedColumn<String>(
        'coach',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<FamilyContact?>($ActivitiesTable.$convertercoachn);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  reminderMinutes = GeneratedColumn<String>(
    'reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<int>>($ActivitiesTable.$converterreminderMinutes);
  static const VerificationMeta _packingListIdMeta = const VerificationMeta(
    'packingListId',
  );
  @override
  late final GeneratedColumn<String> packingListId = GeneratedColumn<String>(
    'packing_list_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    personId,
    name,
    seasonStart,
    seasonEnd,
    schedule,
    location,
    coach,
    notes,
    category,
    reminderMinutes,
    packingListId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('packing_list_id')) {
      context.handle(
        _packingListIdMeta,
        packingListId.isAcceptableOrUnknown(
          data['packing_list_id']!,
          _packingListIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $ActivitiesTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      seasonStart: $ActivitiesTable.$converterseasonStart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}season_start'],
        )!,
      ),
      seasonEnd: $ActivitiesTable.$converterseasonEnd.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}season_end'],
        )!,
      ),
      schedule: $ActivitiesTable.$converterschedule.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}schedule'],
        )!,
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      coach: $ActivitiesTable.$convertercoachn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}coach'],
        ),
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      reminderMinutes: $ActivitiesTable.$converterreminderMinutes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder_minutes'],
        )!,
      ),
      packingListId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}packing_list_id'],
      ),
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<LocalDate, String> $converterseasonStart =
      const LocalDateConverter();
  static TypeConverter<LocalDate, String> $converterseasonEnd =
      const LocalDateConverter();
  static TypeConverter<List<ScheduleSlot>, String> $converterschedule =
      const ScheduleConverter();
  static TypeConverter<FamilyContact, String> $convertercoach =
      const CoachConverter();
  static TypeConverter<FamilyContact?, String?> $convertercoachn =
      NullAwareTypeConverter.wrap($convertercoach);
  static TypeConverter<List<int>, String> $converterreminderMinutes =
      const IntListConverter();
}

class ActivityRecord extends DataClass implements Insertable<ActivityRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;

  /// The family member.
  final String? personId;
  final String name;
  final LocalDate seasonStart;
  final LocalDate seasonEnd;
  final List<ScheduleSlot> schedule;
  final String? location;
  final FamilyContact? coach;
  final String? notes;

  /// A category id for its events.
  final String? category;

  /// Reminders for its events, minutes before.
  final List<int> reminderMinutes;

  /// A list to take along (usually a packing list).
  final String? packingListId;
  const ActivityRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    this.personId,
    required this.name,
    required this.seasonStart,
    required this.seasonEnd,
    required this.schedule,
    this.location,
    this.coach,
    this.notes,
    this.category,
    required this.reminderMinutes,
    this.packingListId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $ActivitiesTable.$convertersyncState.toSql(syncState),
      );
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    map['name'] = Variable<String>(name);
    {
      map['season_start'] = Variable<String>(
        $ActivitiesTable.$converterseasonStart.toSql(seasonStart),
      );
    }
    {
      map['season_end'] = Variable<String>(
        $ActivitiesTable.$converterseasonEnd.toSql(seasonEnd),
      );
    }
    {
      map['schedule'] = Variable<String>(
        $ActivitiesTable.$converterschedule.toSql(schedule),
      );
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || coach != null) {
      map['coach'] = Variable<String>(
        $ActivitiesTable.$convertercoachn.toSql(coach),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    {
      map['reminder_minutes'] = Variable<String>(
        $ActivitiesTable.$converterreminderMinutes.toSql(reminderMinutes),
      );
    }
    if (!nullToAbsent || packingListId != null) {
      map['packing_list_id'] = Variable<String>(packingListId);
    }
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      name: Value(name),
      seasonStart: Value(seasonStart),
      seasonEnd: Value(seasonEnd),
      schedule: Value(schedule),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      coach: coach == null && nullToAbsent
          ? const Value.absent()
          : Value(coach),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      reminderMinutes: Value(reminderMinutes),
      packingListId: packingListId == null && nullToAbsent
          ? const Value.absent()
          : Value(packingListId),
    );
  }

  factory ActivityRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $ActivitiesTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      personId: serializer.fromJson<String?>(json['personId']),
      name: serializer.fromJson<String>(json['name']),
      seasonStart: serializer.fromJson<LocalDate>(json['seasonStart']),
      seasonEnd: serializer.fromJson<LocalDate>(json['seasonEnd']),
      schedule: serializer.fromJson<List<ScheduleSlot>>(json['schedule']),
      location: serializer.fromJson<String?>(json['location']),
      coach: serializer.fromJson<FamilyContact?>(json['coach']),
      notes: serializer.fromJson<String?>(json['notes']),
      category: serializer.fromJson<String?>(json['category']),
      reminderMinutes: serializer.fromJson<List<int>>(json['reminderMinutes']),
      packingListId: serializer.fromJson<String?>(json['packingListId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $ActivitiesTable.$convertersyncState.toJson(syncState),
      ),
      'personId': serializer.toJson<String?>(personId),
      'name': serializer.toJson<String>(name),
      'seasonStart': serializer.toJson<LocalDate>(seasonStart),
      'seasonEnd': serializer.toJson<LocalDate>(seasonEnd),
      'schedule': serializer.toJson<List<ScheduleSlot>>(schedule),
      'location': serializer.toJson<String?>(location),
      'coach': serializer.toJson<FamilyContact?>(coach),
      'notes': serializer.toJson<String?>(notes),
      'category': serializer.toJson<String?>(category),
      'reminderMinutes': serializer.toJson<List<int>>(reminderMinutes),
      'packingListId': serializer.toJson<String?>(packingListId),
    };
  }

  ActivityRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    Value<String?> personId = const Value.absent(),
    String? name,
    LocalDate? seasonStart,
    LocalDate? seasonEnd,
    List<ScheduleSlot>? schedule,
    Value<String?> location = const Value.absent(),
    Value<FamilyContact?> coach = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> category = const Value.absent(),
    List<int>? reminderMinutes,
    Value<String?> packingListId = const Value.absent(),
  }) => ActivityRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    personId: personId.present ? personId.value : this.personId,
    name: name ?? this.name,
    seasonStart: seasonStart ?? this.seasonStart,
    seasonEnd: seasonEnd ?? this.seasonEnd,
    schedule: schedule ?? this.schedule,
    location: location.present ? location.value : this.location,
    coach: coach.present ? coach.value : this.coach,
    notes: notes.present ? notes.value : this.notes,
    category: category.present ? category.value : this.category,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    packingListId: packingListId.present
        ? packingListId.value
        : this.packingListId,
  );
  ActivityRecord copyWithCompanion(ActivitiesCompanion data) {
    return ActivityRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      personId: data.personId.present ? data.personId.value : this.personId,
      name: data.name.present ? data.name.value : this.name,
      seasonStart: data.seasonStart.present
          ? data.seasonStart.value
          : this.seasonStart,
      seasonEnd: data.seasonEnd.present ? data.seasonEnd.value : this.seasonEnd,
      schedule: data.schedule.present ? data.schedule.value : this.schedule,
      location: data.location.present ? data.location.value : this.location,
      coach: data.coach.present ? data.coach.value : this.coach,
      notes: data.notes.present ? data.notes.value : this.notes,
      category: data.category.present ? data.category.value : this.category,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      packingListId: data.packingListId.present
          ? data.packingListId.value
          : this.packingListId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('seasonStart: $seasonStart, ')
          ..write('seasonEnd: $seasonEnd, ')
          ..write('schedule: $schedule, ')
          ..write('location: $location, ')
          ..write('coach: $coach, ')
          ..write('notes: $notes, ')
          ..write('category: $category, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('packingListId: $packingListId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    personId,
    name,
    seasonStart,
    seasonEnd,
    schedule,
    location,
    coach,
    notes,
    category,
    reminderMinutes,
    packingListId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.personId == this.personId &&
          other.name == this.name &&
          other.seasonStart == this.seasonStart &&
          other.seasonEnd == this.seasonEnd &&
          other.schedule == this.schedule &&
          other.location == this.location &&
          other.coach == this.coach &&
          other.notes == this.notes &&
          other.category == this.category &&
          other.reminderMinutes == this.reminderMinutes &&
          other.packingListId == this.packingListId);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String?> personId;
  final Value<String> name;
  final Value<LocalDate> seasonStart;
  final Value<LocalDate> seasonEnd;
  final Value<List<ScheduleSlot>> schedule;
  final Value<String?> location;
  final Value<FamilyContact?> coach;
  final Value<String?> notes;
  final Value<String?> category;
  final Value<List<int>> reminderMinutes;
  final Value<String?> packingListId;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.personId = const Value.absent(),
    this.name = const Value.absent(),
    this.seasonStart = const Value.absent(),
    this.seasonEnd = const Value.absent(),
    this.schedule = const Value.absent(),
    this.location = const Value.absent(),
    this.coach = const Value.absent(),
    this.notes = const Value.absent(),
    this.category = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.packingListId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.personId = const Value.absent(),
    required String name,
    required LocalDate seasonStart,
    required LocalDate seasonEnd,
    this.schedule = const Value.absent(),
    this.location = const Value.absent(),
    this.coach = const Value.absent(),
    this.notes = const Value.absent(),
    this.category = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.packingListId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       name = Value(name),
       seasonStart = Value(seasonStart),
       seasonEnd = Value(seasonEnd);
  static Insertable<ActivityRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? personId,
    Expression<String>? name,
    Expression<String>? seasonStart,
    Expression<String>? seasonEnd,
    Expression<String>? schedule,
    Expression<String>? location,
    Expression<String>? coach,
    Expression<String>? notes,
    Expression<String>? category,
    Expression<String>? reminderMinutes,
    Expression<String>? packingListId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (personId != null) 'person_id': personId,
      if (name != null) 'name': name,
      if (seasonStart != null) 'season_start': seasonStart,
      if (seasonEnd != null) 'season_end': seasonEnd,
      if (schedule != null) 'schedule': schedule,
      if (location != null) 'location': location,
      if (coach != null) 'coach': coach,
      if (notes != null) 'notes': notes,
      if (category != null) 'category': category,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (packingListId != null) 'packing_list_id': packingListId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String?>? personId,
    Value<String>? name,
    Value<LocalDate>? seasonStart,
    Value<LocalDate>? seasonEnd,
    Value<List<ScheduleSlot>>? schedule,
    Value<String?>? location,
    Value<FamilyContact?>? coach,
    Value<String?>? notes,
    Value<String?>? category,
    Value<List<int>>? reminderMinutes,
    Value<String?>? packingListId,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      personId: personId ?? this.personId,
      name: name ?? this.name,
      seasonStart: seasonStart ?? this.seasonStart,
      seasonEnd: seasonEnd ?? this.seasonEnd,
      schedule: schedule ?? this.schedule,
      location: location ?? this.location,
      coach: coach ?? this.coach,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      packingListId: packingListId ?? this.packingListId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $ActivitiesTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (seasonStart.present) {
      map['season_start'] = Variable<String>(
        $ActivitiesTable.$converterseasonStart.toSql(seasonStart.value),
      );
    }
    if (seasonEnd.present) {
      map['season_end'] = Variable<String>(
        $ActivitiesTable.$converterseasonEnd.toSql(seasonEnd.value),
      );
    }
    if (schedule.present) {
      map['schedule'] = Variable<String>(
        $ActivitiesTable.$converterschedule.toSql(schedule.value),
      );
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (coach.present) {
      map['coach'] = Variable<String>(
        $ActivitiesTable.$convertercoachn.toSql(coach.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<String>(
        $ActivitiesTable.$converterreminderMinutes.toSql(reminderMinutes.value),
      );
    }
    if (packingListId.present) {
      map['packing_list_id'] = Variable<String>(packingListId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('seasonStart: $seasonStart, ')
          ..write('seasonEnd: $seasonEnd, ')
          ..write('schedule: $schedule, ')
          ..write('location: $location, ')
          ..write('coach: $coach, ')
          ..write('notes: $notes, ')
          ..write('category: $category, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('packingListId: $packingListId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HomeProjectsTable extends HomeProjects
    with TableInfo<$HomeProjectsTable, HomeProjectRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HomeProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($HomeProjectsTable.$convertersyncState);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<String> area = GeneratedColumn<String>(
    'area',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TaskPriority, String> priority =
      GeneratedColumn<String>(
        'priority',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TaskPriority.none.wire),
      ).withConverter<TaskPriority>($HomeProjectsTable.$converterpriority);
  static const VerificationMeta _budgetCentsMeta = const VerificationMeta(
    'budgetCents',
  );
  @override
  late final GeneratedColumn<int> budgetCents = GeneratedColumn<int>(
    'budget_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> startDate =
      GeneratedColumn<String>(
        'start_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($HomeProjectsTable.$converterstartDaten);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> targetDate =
      GeneratedColumn<String>(
        'target_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($HomeProjectsTable.$convertertargetDaten);
  @override
  late final GeneratedColumnWithTypeConverter<ProjectStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ProjectStatus.idea.wire),
      ).withConverter<ProjectStatus>($HomeProjectsTable.$converterstatus);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _materialsListIdMeta = const VerificationMeta(
    'materialsListId',
  );
  @override
  late final GeneratedColumn<String> materialsListId = GeneratedColumn<String>(
    'materials_list_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    area,
    description,
    priority,
    budgetCents,
    startDate,
    targetDate,
    status,
    notes,
    materialsListId,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'home_projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<HomeProjectRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('area')) {
      context.handle(
        _areaMeta,
        area.isAcceptableOrUnknown(data['area']!, _areaMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('budget_cents')) {
      context.handle(
        _budgetCentsMeta,
        budgetCents.isAcceptableOrUnknown(
          data['budget_cents']!,
          _budgetCentsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('materials_list_id')) {
      context.handle(
        _materialsListIdMeta,
        materialsListId.isAcceptableOrUnknown(
          data['materials_list_id']!,
          _materialsListIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HomeProjectRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HomeProjectRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $HomeProjectsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      area: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      priority: $HomeProjectsTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        )!,
      ),
      budgetCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}budget_cents'],
      ),
      startDate: $HomeProjectsTable.$converterstartDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_date'],
        ),
      ),
      targetDate: $HomeProjectsTable.$convertertargetDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}target_date'],
        ),
      ),
      status: $HomeProjectsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      materialsListId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}materials_list_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $HomeProjectsTable createAlias(String alias) {
    return $HomeProjectsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<TaskPriority, String> $converterpriority =
      priorityConverter;
  static TypeConverter<LocalDate, String> $converterstartDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterstartDaten =
      NullAwareTypeConverter.wrap($converterstartDate);
  static TypeConverter<LocalDate, String> $convertertargetDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $convertertargetDaten =
      NullAwareTypeConverter.wrap($convertertargetDate);
  static TypeConverter<ProjectStatus, String> $converterstatus =
      projectStatusConverter;
}

class HomeProjectRecord extends DataClass
    implements Insertable<HomeProjectRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String name;

  /// The room or area: "Kitchen", "Yard".
  final String? area;
  final String? description;
  final TaskPriority priority;

  /// The budget estimate in whole cents; null for none.
  final int? budgetCents;
  final LocalDate? startDate;
  final LocalDate? targetDate;
  final ProjectStatus status;
  final String? notes;

  /// The materials list in Lists (type home projects), once made.
  final String? materialsListId;

  /// Order within its board column.
  final double sortOrder;
  const HomeProjectRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.name,
    this.area,
    this.description,
    required this.priority,
    this.budgetCents,
    this.startDate,
    this.targetDate,
    required this.status,
    this.notes,
    this.materialsListId,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $HomeProjectsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || area != null) {
      map['area'] = Variable<String>(area);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['priority'] = Variable<String>(
        $HomeProjectsTable.$converterpriority.toSql(priority),
      );
    }
    if (!nullToAbsent || budgetCents != null) {
      map['budget_cents'] = Variable<int>(budgetCents);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(
        $HomeProjectsTable.$converterstartDaten.toSql(startDate),
      );
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(
        $HomeProjectsTable.$convertertargetDaten.toSql(targetDate),
      );
    }
    {
      map['status'] = Variable<String>(
        $HomeProjectsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || materialsListId != null) {
      map['materials_list_id'] = Variable<String>(materialsListId);
    }
    map['sort_order'] = Variable<double>(sortOrder);
    return map;
  }

  HomeProjectsCompanion toCompanion(bool nullToAbsent) {
    return HomeProjectsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      name: Value(name),
      area: area == null && nullToAbsent ? const Value.absent() : Value(area),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      priority: Value(priority),
      budgetCents: budgetCents == null && nullToAbsent
          ? const Value.absent()
          : Value(budgetCents),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      materialsListId: materialsListId == null && nullToAbsent
          ? const Value.absent()
          : Value(materialsListId),
      sortOrder: Value(sortOrder),
    );
  }

  factory HomeProjectRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HomeProjectRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $HomeProjectsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      name: serializer.fromJson<String>(json['name']),
      area: serializer.fromJson<String?>(json['area']),
      description: serializer.fromJson<String?>(json['description']),
      priority: serializer.fromJson<TaskPriority>(json['priority']),
      budgetCents: serializer.fromJson<int?>(json['budgetCents']),
      startDate: serializer.fromJson<LocalDate?>(json['startDate']),
      targetDate: serializer.fromJson<LocalDate?>(json['targetDate']),
      status: serializer.fromJson<ProjectStatus>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      materialsListId: serializer.fromJson<String?>(json['materialsListId']),
      sortOrder: serializer.fromJson<double>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $HomeProjectsTable.$convertersyncState.toJson(syncState),
      ),
      'name': serializer.toJson<String>(name),
      'area': serializer.toJson<String?>(area),
      'description': serializer.toJson<String?>(description),
      'priority': serializer.toJson<TaskPriority>(priority),
      'budgetCents': serializer.toJson<int?>(budgetCents),
      'startDate': serializer.toJson<LocalDate?>(startDate),
      'targetDate': serializer.toJson<LocalDate?>(targetDate),
      'status': serializer.toJson<ProjectStatus>(status),
      'notes': serializer.toJson<String?>(notes),
      'materialsListId': serializer.toJson<String?>(materialsListId),
      'sortOrder': serializer.toJson<double>(sortOrder),
    };
  }

  HomeProjectRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? name,
    Value<String?> area = const Value.absent(),
    Value<String?> description = const Value.absent(),
    TaskPriority? priority,
    Value<int?> budgetCents = const Value.absent(),
    Value<LocalDate?> startDate = const Value.absent(),
    Value<LocalDate?> targetDate = const Value.absent(),
    ProjectStatus? status,
    Value<String?> notes = const Value.absent(),
    Value<String?> materialsListId = const Value.absent(),
    double? sortOrder,
  }) => HomeProjectRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    name: name ?? this.name,
    area: area.present ? area.value : this.area,
    description: description.present ? description.value : this.description,
    priority: priority ?? this.priority,
    budgetCents: budgetCents.present ? budgetCents.value : this.budgetCents,
    startDate: startDate.present ? startDate.value : this.startDate,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    materialsListId: materialsListId.present
        ? materialsListId.value
        : this.materialsListId,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  HomeProjectRecord copyWithCompanion(HomeProjectsCompanion data) {
    return HomeProjectRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      name: data.name.present ? data.name.value : this.name,
      area: data.area.present ? data.area.value : this.area,
      description: data.description.present
          ? data.description.value
          : this.description,
      priority: data.priority.present ? data.priority.value : this.priority,
      budgetCents: data.budgetCents.present
          ? data.budgetCents.value
          : this.budgetCents,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      materialsListId: data.materialsListId.present
          ? data.materialsListId.value
          : this.materialsListId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HomeProjectRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('area: $area, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('budgetCents: $budgetCents, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('materialsListId: $materialsListId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    area,
    description,
    priority,
    budgetCents,
    startDate,
    targetDate,
    status,
    notes,
    materialsListId,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HomeProjectRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.name == this.name &&
          other.area == this.area &&
          other.description == this.description &&
          other.priority == this.priority &&
          other.budgetCents == this.budgetCents &&
          other.startDate == this.startDate &&
          other.targetDate == this.targetDate &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.materialsListId == this.materialsListId &&
          other.sortOrder == this.sortOrder);
}

class HomeProjectsCompanion extends UpdateCompanion<HomeProjectRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> name;
  final Value<String?> area;
  final Value<String?> description;
  final Value<TaskPriority> priority;
  final Value<int?> budgetCents;
  final Value<LocalDate?> startDate;
  final Value<LocalDate?> targetDate;
  final Value<ProjectStatus> status;
  final Value<String?> notes;
  final Value<String?> materialsListId;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const HomeProjectsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.name = const Value.absent(),
    this.area = const Value.absent(),
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.budgetCents = const Value.absent(),
    this.startDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.materialsListId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HomeProjectsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String name,
    this.area = const Value.absent(),
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.budgetCents = const Value.absent(),
    this.startDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.materialsListId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       name = Value(name);
  static Insertable<HomeProjectRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? name,
    Expression<String>? area,
    Expression<String>? description,
    Expression<String>? priority,
    Expression<int>? budgetCents,
    Expression<String>? startDate,
    Expression<String>? targetDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<String>? materialsListId,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (name != null) 'name': name,
      if (area != null) 'area': area,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (budgetCents != null) 'budget_cents': budgetCents,
      if (startDate != null) 'start_date': startDate,
      if (targetDate != null) 'target_date': targetDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (materialsListId != null) 'materials_list_id': materialsListId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HomeProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? name,
    Value<String?>? area,
    Value<String?>? description,
    Value<TaskPriority>? priority,
    Value<int?>? budgetCents,
    Value<LocalDate?>? startDate,
    Value<LocalDate?>? targetDate,
    Value<ProjectStatus>? status,
    Value<String?>? notes,
    Value<String?>? materialsListId,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return HomeProjectsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      name: name ?? this.name,
      area: area ?? this.area,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      budgetCents: budgetCents ?? this.budgetCents,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      materialsListId: materialsListId ?? this.materialsListId,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $HomeProjectsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(area.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $HomeProjectsTable.$converterpriority.toSql(priority.value),
      );
    }
    if (budgetCents.present) {
      map['budget_cents'] = Variable<int>(budgetCents.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(
        $HomeProjectsTable.$converterstartDaten.toSql(startDate.value),
      );
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(
        $HomeProjectsTable.$convertertargetDaten.toSql(targetDate.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $HomeProjectsTable.$converterstatus.toSql(status.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (materialsListId.present) {
      map['materials_list_id'] = Variable<String>(materialsListId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HomeProjectsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('area: $area, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('budgetCents: $budgetCents, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('materialsListId: $materialsListId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectPhotosTable extends ProjectPhotos
    with TableInfo<$ProjectPhotosTable, ProjectPhotoRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($ProjectPhotosTable.$convertersyncState);
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PhotoLabel, String> label =
      GeneratedColumn<String>(
        'label',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PhotoLabel.other.wire),
      ).withConverter<PhotoLabel>($ProjectPhotosTable.$converterlabel);
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    projectId,
    label,
    caption,
    name,
    mimeType,
    size,
    file,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectPhotoRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectPhotoRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectPhotoRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $ProjectPhotosTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      label: $ProjectPhotosTable.$converterlabel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}label'],
        )!,
      ),
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      ),
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
    );
  }

  @override
  $ProjectPhotosTable createAlias(String alias) {
    return $ProjectPhotosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<PhotoLabel, String> $converterlabel =
      photoLabelConverter;
}

class ProjectPhotoRecord extends DataClass
    implements Insertable<ProjectPhotoRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String projectId;
  final PhotoLabel label;
  final String? caption;

  /// The file's name as picked.
  final String name;
  final String? mimeType;
  final int? size;

  /// The server's file name ('' until uploaded).
  final String file;
  const ProjectPhotoRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.projectId,
    required this.label,
    this.caption,
    required this.name,
    this.mimeType,
    this.size,
    required this.file,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $ProjectPhotosTable.$convertersyncState.toSql(syncState),
      );
    }
    map['project_id'] = Variable<String>(projectId);
    {
      map['label'] = Variable<String>(
        $ProjectPhotosTable.$converterlabel.toSql(label),
      );
    }
    if (!nullToAbsent || caption != null) {
      map['caption'] = Variable<String>(caption);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<int>(size);
    }
    map['file'] = Variable<String>(file);
    return map;
  }

  ProjectPhotosCompanion toCompanion(bool nullToAbsent) {
    return ProjectPhotosCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      projectId: Value(projectId),
      label: Value(label),
      caption: caption == null && nullToAbsent
          ? const Value.absent()
          : Value(caption),
      name: Value(name),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      file: Value(file),
    );
  }

  factory ProjectPhotoRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectPhotoRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $ProjectPhotosTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      projectId: serializer.fromJson<String>(json['projectId']),
      label: serializer.fromJson<PhotoLabel>(json['label']),
      caption: serializer.fromJson<String?>(json['caption']),
      name: serializer.fromJson<String>(json['name']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      size: serializer.fromJson<int?>(json['size']),
      file: serializer.fromJson<String>(json['file']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $ProjectPhotosTable.$convertersyncState.toJson(syncState),
      ),
      'projectId': serializer.toJson<String>(projectId),
      'label': serializer.toJson<PhotoLabel>(label),
      'caption': serializer.toJson<String?>(caption),
      'name': serializer.toJson<String>(name),
      'mimeType': serializer.toJson<String?>(mimeType),
      'size': serializer.toJson<int?>(size),
      'file': serializer.toJson<String>(file),
    };
  }

  ProjectPhotoRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? projectId,
    PhotoLabel? label,
    Value<String?> caption = const Value.absent(),
    String? name,
    Value<String?> mimeType = const Value.absent(),
    Value<int?> size = const Value.absent(),
    String? file,
  }) => ProjectPhotoRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    projectId: projectId ?? this.projectId,
    label: label ?? this.label,
    caption: caption.present ? caption.value : this.caption,
    name: name ?? this.name,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    size: size.present ? size.value : this.size,
    file: file ?? this.file,
  );
  ProjectPhotoRecord copyWithCompanion(ProjectPhotosCompanion data) {
    return ProjectPhotoRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      label: data.label.present ? data.label.value : this.label,
      caption: data.caption.present ? data.caption.value : this.caption,
      name: data.name.present ? data.name.value : this.name,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      size: data.size.present ? data.size.value : this.size,
      file: data.file.present ? data.file.value : this.file,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectPhotoRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('projectId: $projectId, ')
          ..write('label: $label, ')
          ..write('caption: $caption, ')
          ..write('name: $name, ')
          ..write('mimeType: $mimeType, ')
          ..write('size: $size, ')
          ..write('file: $file')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    projectId,
    label,
    caption,
    name,
    mimeType,
    size,
    file,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectPhotoRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.projectId == this.projectId &&
          other.label == this.label &&
          other.caption == this.caption &&
          other.name == this.name &&
          other.mimeType == this.mimeType &&
          other.size == this.size &&
          other.file == this.file);
}

class ProjectPhotosCompanion extends UpdateCompanion<ProjectPhotoRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> projectId;
  final Value<PhotoLabel> label;
  final Value<String?> caption;
  final Value<String> name;
  final Value<String?> mimeType;
  final Value<int?> size;
  final Value<String> file;
  final Value<int> rowid;
  const ProjectPhotosCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.projectId = const Value.absent(),
    this.label = const Value.absent(),
    this.caption = const Value.absent(),
    this.name = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.size = const Value.absent(),
    this.file = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectPhotosCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String projectId,
    this.label = const Value.absent(),
    this.caption = const Value.absent(),
    required String name,
    this.mimeType = const Value.absent(),
    this.size = const Value.absent(),
    this.file = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       projectId = Value(projectId),
       name = Value(name);
  static Insertable<ProjectPhotoRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? projectId,
    Expression<String>? label,
    Expression<String>? caption,
    Expression<String>? name,
    Expression<String>? mimeType,
    Expression<int>? size,
    Expression<String>? file,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (projectId != null) 'project_id': projectId,
      if (label != null) 'label': label,
      if (caption != null) 'caption': caption,
      if (name != null) 'name': name,
      if (mimeType != null) 'mime_type': mimeType,
      if (size != null) 'size': size,
      if (file != null) 'file': file,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? projectId,
    Value<PhotoLabel>? label,
    Value<String?>? caption,
    Value<String>? name,
    Value<String?>? mimeType,
    Value<int?>? size,
    Value<String>? file,
    Value<int>? rowid,
  }) {
    return ProjectPhotosCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      projectId: projectId ?? this.projectId,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      name: name ?? this.name,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
      file: file ?? this.file,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $ProjectPhotosTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(
        $ProjectPhotosTable.$converterlabel.toSql(label.value),
      );
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectPhotosCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('projectId: $projectId, ')
          ..write('label: $label, ')
          ..write('caption: $caption, ')
          ..write('name: $name, ')
          ..write('mimeType: $mimeType, ')
          ..write('size: $size, ')
          ..write('file: $file, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceItemsTable extends MaintenanceItems
    with TableInfo<$MaintenanceItemsTable, MaintenanceItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($MaintenanceItemsTable.$convertersyncState);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalCountMeta = const VerificationMeta(
    'intervalCount',
  );
  @override
  late final GeneratedColumn<int> intervalCount = GeneratedColumn<int>(
    'interval_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<IntervalUnit, String>
  intervalUnit = GeneratedColumn<String>(
    'interval_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(IntervalUnit.years.wire),
  ).withConverter<IntervalUnit>($MaintenanceItemsTable.$converterintervalUnit);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String>
  lastCompleted = GeneratedColumn<String>(
    'last_completed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<LocalDate?>($MaintenanceItemsTable.$converterlastCompletedn);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> nextDue =
      GeneratedColumn<String>(
        'next_due',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($MaintenanceItemsTable.$converternextDuen);
  static const VerificationMeta _providerNameMeta = const VerificationMeta(
    'providerName',
  );
  @override
  late final GeneratedColumn<String> providerName = GeneratedColumn<String>(
    'provider_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _providerPhoneMeta = const VerificationMeta(
    'providerPhone',
  );
  @override
  late final GeneratedColumn<String> providerPhone = GeneratedColumn<String>(
    'provider_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _starterKeyMeta = const VerificationMeta(
    'starterKey',
  );
  @override
  late final GeneratedColumn<String> starterKey = GeneratedColumn<String>(
    'starter_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    intervalCount,
    intervalUnit,
    lastCompleted,
    nextDue,
    providerName,
    providerPhone,
    notes,
    starterKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('interval_count')) {
      context.handle(
        _intervalCountMeta,
        intervalCount.isAcceptableOrUnknown(
          data['interval_count']!,
          _intervalCountMeta,
        ),
      );
    }
    if (data.containsKey('provider_name')) {
      context.handle(
        _providerNameMeta,
        providerName.isAcceptableOrUnknown(
          data['provider_name']!,
          _providerNameMeta,
        ),
      );
    }
    if (data.containsKey('provider_phone')) {
      context.handle(
        _providerPhoneMeta,
        providerPhone.isAcceptableOrUnknown(
          data['provider_phone']!,
          _providerPhoneMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('starter_key')) {
      context.handle(
        _starterKeyMeta,
        starterKey.isAcceptableOrUnknown(data['starter_key']!, _starterKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceItemRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $MaintenanceItemsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      intervalCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_count'],
      )!,
      intervalUnit: $MaintenanceItemsTable.$converterintervalUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}interval_unit'],
        )!,
      ),
      lastCompleted: $MaintenanceItemsTable.$converterlastCompletedn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_completed'],
        ),
      ),
      nextDue: $MaintenanceItemsTable.$converternextDuen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}next_due'],
        ),
      ),
      providerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_name'],
      ),
      providerPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_phone'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      starterKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starter_key'],
      ),
    );
  }

  @override
  $MaintenanceItemsTable createAlias(String alias) {
    return $MaintenanceItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<IntervalUnit, String> $converterintervalUnit =
      intervalUnitConverter;
  static TypeConverter<LocalDate, String> $converterlastCompleted =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterlastCompletedn =
      NullAwareTypeConverter.wrap($converterlastCompleted);
  static TypeConverter<LocalDate, String> $converternextDue =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converternextDuen =
      NullAwareTypeConverter.wrap($converternextDue);
}

class MaintenanceItemRecord extends DataClass
    implements Insertable<MaintenanceItemRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String name;

  /// How often: every [intervalCount] [intervalUnit].
  final int intervalCount;
  final IntervalUnit intervalUnit;

  /// The latest day it was done.
  final LocalDate? lastCompleted;

  /// When it is next due: worked out from [lastCompleted] and the
  /// interval, or the first due day for something never done here.
  final LocalDate? nextDue;
  final String? providerName;
  final String? providerPhone;
  final String? notes;

  /// The starter checklist entry it came from, if any.
  final String? starterKey;
  const MaintenanceItemRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.name,
    required this.intervalCount,
    required this.intervalUnit,
    this.lastCompleted,
    this.nextDue,
    this.providerName,
    this.providerPhone,
    this.notes,
    this.starterKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $MaintenanceItemsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['name'] = Variable<String>(name);
    map['interval_count'] = Variable<int>(intervalCount);
    {
      map['interval_unit'] = Variable<String>(
        $MaintenanceItemsTable.$converterintervalUnit.toSql(intervalUnit),
      );
    }
    if (!nullToAbsent || lastCompleted != null) {
      map['last_completed'] = Variable<String>(
        $MaintenanceItemsTable.$converterlastCompletedn.toSql(lastCompleted),
      );
    }
    if (!nullToAbsent || nextDue != null) {
      map['next_due'] = Variable<String>(
        $MaintenanceItemsTable.$converternextDuen.toSql(nextDue),
      );
    }
    if (!nullToAbsent || providerName != null) {
      map['provider_name'] = Variable<String>(providerName);
    }
    if (!nullToAbsent || providerPhone != null) {
      map['provider_phone'] = Variable<String>(providerPhone);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || starterKey != null) {
      map['starter_key'] = Variable<String>(starterKey);
    }
    return map;
  }

  MaintenanceItemsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceItemsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      name: Value(name),
      intervalCount: Value(intervalCount),
      intervalUnit: Value(intervalUnit),
      lastCompleted: lastCompleted == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCompleted),
      nextDue: nextDue == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDue),
      providerName: providerName == null && nullToAbsent
          ? const Value.absent()
          : Value(providerName),
      providerPhone: providerPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(providerPhone),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      starterKey: starterKey == null && nullToAbsent
          ? const Value.absent()
          : Value(starterKey),
    );
  }

  factory MaintenanceItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceItemRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $MaintenanceItemsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      name: serializer.fromJson<String>(json['name']),
      intervalCount: serializer.fromJson<int>(json['intervalCount']),
      intervalUnit: serializer.fromJson<IntervalUnit>(json['intervalUnit']),
      lastCompleted: serializer.fromJson<LocalDate?>(json['lastCompleted']),
      nextDue: serializer.fromJson<LocalDate?>(json['nextDue']),
      providerName: serializer.fromJson<String?>(json['providerName']),
      providerPhone: serializer.fromJson<String?>(json['providerPhone']),
      notes: serializer.fromJson<String?>(json['notes']),
      starterKey: serializer.fromJson<String?>(json['starterKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $MaintenanceItemsTable.$convertersyncState.toJson(syncState),
      ),
      'name': serializer.toJson<String>(name),
      'intervalCount': serializer.toJson<int>(intervalCount),
      'intervalUnit': serializer.toJson<IntervalUnit>(intervalUnit),
      'lastCompleted': serializer.toJson<LocalDate?>(lastCompleted),
      'nextDue': serializer.toJson<LocalDate?>(nextDue),
      'providerName': serializer.toJson<String?>(providerName),
      'providerPhone': serializer.toJson<String?>(providerPhone),
      'notes': serializer.toJson<String?>(notes),
      'starterKey': serializer.toJson<String?>(starterKey),
    };
  }

  MaintenanceItemRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? name,
    int? intervalCount,
    IntervalUnit? intervalUnit,
    Value<LocalDate?> lastCompleted = const Value.absent(),
    Value<LocalDate?> nextDue = const Value.absent(),
    Value<String?> providerName = const Value.absent(),
    Value<String?> providerPhone = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> starterKey = const Value.absent(),
  }) => MaintenanceItemRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    name: name ?? this.name,
    intervalCount: intervalCount ?? this.intervalCount,
    intervalUnit: intervalUnit ?? this.intervalUnit,
    lastCompleted: lastCompleted.present
        ? lastCompleted.value
        : this.lastCompleted,
    nextDue: nextDue.present ? nextDue.value : this.nextDue,
    providerName: providerName.present ? providerName.value : this.providerName,
    providerPhone: providerPhone.present
        ? providerPhone.value
        : this.providerPhone,
    notes: notes.present ? notes.value : this.notes,
    starterKey: starterKey.present ? starterKey.value : this.starterKey,
  );
  MaintenanceItemRecord copyWithCompanion(MaintenanceItemsCompanion data) {
    return MaintenanceItemRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      name: data.name.present ? data.name.value : this.name,
      intervalCount: data.intervalCount.present
          ? data.intervalCount.value
          : this.intervalCount,
      intervalUnit: data.intervalUnit.present
          ? data.intervalUnit.value
          : this.intervalUnit,
      lastCompleted: data.lastCompleted.present
          ? data.lastCompleted.value
          : this.lastCompleted,
      nextDue: data.nextDue.present ? data.nextDue.value : this.nextDue,
      providerName: data.providerName.present
          ? data.providerName.value
          : this.providerName,
      providerPhone: data.providerPhone.present
          ? data.providerPhone.value
          : this.providerPhone,
      notes: data.notes.present ? data.notes.value : this.notes,
      starterKey: data.starterKey.present
          ? data.starterKey.value
          : this.starterKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceItemRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('intervalCount: $intervalCount, ')
          ..write('intervalUnit: $intervalUnit, ')
          ..write('lastCompleted: $lastCompleted, ')
          ..write('nextDue: $nextDue, ')
          ..write('providerName: $providerName, ')
          ..write('providerPhone: $providerPhone, ')
          ..write('notes: $notes, ')
          ..write('starterKey: $starterKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    name,
    intervalCount,
    intervalUnit,
    lastCompleted,
    nextDue,
    providerName,
    providerPhone,
    notes,
    starterKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceItemRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.name == this.name &&
          other.intervalCount == this.intervalCount &&
          other.intervalUnit == this.intervalUnit &&
          other.lastCompleted == this.lastCompleted &&
          other.nextDue == this.nextDue &&
          other.providerName == this.providerName &&
          other.providerPhone == this.providerPhone &&
          other.notes == this.notes &&
          other.starterKey == this.starterKey);
}

class MaintenanceItemsCompanion extends UpdateCompanion<MaintenanceItemRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> name;
  final Value<int> intervalCount;
  final Value<IntervalUnit> intervalUnit;
  final Value<LocalDate?> lastCompleted;
  final Value<LocalDate?> nextDue;
  final Value<String?> providerName;
  final Value<String?> providerPhone;
  final Value<String?> notes;
  final Value<String?> starterKey;
  final Value<int> rowid;
  const MaintenanceItemsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.name = const Value.absent(),
    this.intervalCount = const Value.absent(),
    this.intervalUnit = const Value.absent(),
    this.lastCompleted = const Value.absent(),
    this.nextDue = const Value.absent(),
    this.providerName = const Value.absent(),
    this.providerPhone = const Value.absent(),
    this.notes = const Value.absent(),
    this.starterKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceItemsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String name,
    this.intervalCount = const Value.absent(),
    this.intervalUnit = const Value.absent(),
    this.lastCompleted = const Value.absent(),
    this.nextDue = const Value.absent(),
    this.providerName = const Value.absent(),
    this.providerPhone = const Value.absent(),
    this.notes = const Value.absent(),
    this.starterKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       name = Value(name);
  static Insertable<MaintenanceItemRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? name,
    Expression<int>? intervalCount,
    Expression<String>? intervalUnit,
    Expression<String>? lastCompleted,
    Expression<String>? nextDue,
    Expression<String>? providerName,
    Expression<String>? providerPhone,
    Expression<String>? notes,
    Expression<String>? starterKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (name != null) 'name': name,
      if (intervalCount != null) 'interval_count': intervalCount,
      if (intervalUnit != null) 'interval_unit': intervalUnit,
      if (lastCompleted != null) 'last_completed': lastCompleted,
      if (nextDue != null) 'next_due': nextDue,
      if (providerName != null) 'provider_name': providerName,
      if (providerPhone != null) 'provider_phone': providerPhone,
      if (notes != null) 'notes': notes,
      if (starterKey != null) 'starter_key': starterKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? name,
    Value<int>? intervalCount,
    Value<IntervalUnit>? intervalUnit,
    Value<LocalDate?>? lastCompleted,
    Value<LocalDate?>? nextDue,
    Value<String?>? providerName,
    Value<String?>? providerPhone,
    Value<String?>? notes,
    Value<String?>? starterKey,
    Value<int>? rowid,
  }) {
    return MaintenanceItemsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      name: name ?? this.name,
      intervalCount: intervalCount ?? this.intervalCount,
      intervalUnit: intervalUnit ?? this.intervalUnit,
      lastCompleted: lastCompleted ?? this.lastCompleted,
      nextDue: nextDue ?? this.nextDue,
      providerName: providerName ?? this.providerName,
      providerPhone: providerPhone ?? this.providerPhone,
      notes: notes ?? this.notes,
      starterKey: starterKey ?? this.starterKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $MaintenanceItemsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (intervalCount.present) {
      map['interval_count'] = Variable<int>(intervalCount.value);
    }
    if (intervalUnit.present) {
      map['interval_unit'] = Variable<String>(
        $MaintenanceItemsTable.$converterintervalUnit.toSql(intervalUnit.value),
      );
    }
    if (lastCompleted.present) {
      map['last_completed'] = Variable<String>(
        $MaintenanceItemsTable.$converterlastCompletedn.toSql(
          lastCompleted.value,
        ),
      );
    }
    if (nextDue.present) {
      map['next_due'] = Variable<String>(
        $MaintenanceItemsTable.$converternextDuen.toSql(nextDue.value),
      );
    }
    if (providerName.present) {
      map['provider_name'] = Variable<String>(providerName.value);
    }
    if (providerPhone.present) {
      map['provider_phone'] = Variable<String>(providerPhone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (starterKey.present) {
      map['starter_key'] = Variable<String>(starterKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceItemsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('intervalCount: $intervalCount, ')
          ..write('intervalUnit: $intervalUnit, ')
          ..write('lastCompleted: $lastCompleted, ')
          ..write('nextDue: $nextDue, ')
          ..write('providerName: $providerName, ')
          ..write('providerPhone: $providerPhone, ')
          ..write('notes: $notes, ')
          ..write('starterKey: $starterKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceLogsTable extends MaintenanceLogs
    with TableInfo<$MaintenanceLogsTable, MaintenanceLogRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($MaintenanceLogsTable.$convertersyncState);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($MaintenanceLogsTable.$converterdate);
  static const VerificationMeta _costCentsMeta = const VerificationMeta(
    'costCents',
  );
  @override
  late final GeneratedColumn<int> costCents = GeneratedColumn<int>(
    'cost_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    itemId,
    date,
    costCents,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceLogRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('cost_cents')) {
      context.handle(
        _costCentsMeta,
        costCents.isAcceptableOrUnknown(data['cost_cents']!, _costCentsMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceLogRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceLogRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $MaintenanceLogsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      date: $MaintenanceLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      costCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_cents'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MaintenanceLogsTable createAlias(String alias) {
    return $MaintenanceLogsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
}

class MaintenanceLogRecord extends DataClass
    implements Insertable<MaintenanceLogRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String itemId;
  final LocalDate date;

  /// What it cost, in whole cents; null when not recorded.
  final int? costCents;
  final String? notes;
  const MaintenanceLogRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.itemId,
    required this.date,
    this.costCents,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $MaintenanceLogsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['item_id'] = Variable<String>(itemId);
    {
      map['date'] = Variable<String>(
        $MaintenanceLogsTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || costCents != null) {
      map['cost_cents'] = Variable<int>(costCents);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MaintenanceLogsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceLogsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      itemId: Value(itemId),
      date: Value(date),
      costCents: costCents == null && nullToAbsent
          ? const Value.absent()
          : Value(costCents),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MaintenanceLogRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceLogRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $MaintenanceLogsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      itemId: serializer.fromJson<String>(json['itemId']),
      date: serializer.fromJson<LocalDate>(json['date']),
      costCents: serializer.fromJson<int?>(json['costCents']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $MaintenanceLogsTable.$convertersyncState.toJson(syncState),
      ),
      'itemId': serializer.toJson<String>(itemId),
      'date': serializer.toJson<LocalDate>(date),
      'costCents': serializer.toJson<int?>(costCents),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MaintenanceLogRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? itemId,
    LocalDate? date,
    Value<int?> costCents = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => MaintenanceLogRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    itemId: itemId ?? this.itemId,
    date: date ?? this.date,
    costCents: costCents.present ? costCents.value : this.costCents,
    notes: notes.present ? notes.value : this.notes,
  );
  MaintenanceLogRecord copyWithCompanion(MaintenanceLogsCompanion data) {
    return MaintenanceLogRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      date: data.date.present ? data.date.value : this.date,
      costCents: data.costCents.present ? data.costCents.value : this.costCents,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceLogRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('itemId: $itemId, ')
          ..write('date: $date, ')
          ..write('costCents: $costCents, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    itemId,
    date,
    costCents,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceLogRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.itemId == this.itemId &&
          other.date == this.date &&
          other.costCents == this.costCents &&
          other.notes == this.notes);
}

class MaintenanceLogsCompanion extends UpdateCompanion<MaintenanceLogRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> itemId;
  final Value<LocalDate> date;
  final Value<int?> costCents;
  final Value<String?> notes;
  final Value<int> rowid;
  const MaintenanceLogsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.itemId = const Value.absent(),
    this.date = const Value.absent(),
    this.costCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceLogsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String itemId,
    required LocalDate date,
    this.costCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       itemId = Value(itemId),
       date = Value(date);
  static Insertable<MaintenanceLogRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? itemId,
    Expression<String>? date,
    Expression<int>? costCents,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (itemId != null) 'item_id': itemId,
      if (date != null) 'date': date,
      if (costCents != null) 'cost_cents': costCents,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? itemId,
    Value<LocalDate>? date,
    Value<int?>? costCents,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return MaintenanceLogsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      itemId: itemId ?? this.itemId,
      date: date ?? this.date,
      costCents: costCents ?? this.costCents,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $MaintenanceLogsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $MaintenanceLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (costCents.present) {
      map['cost_cents'] = Variable<int>(costCents.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceLogsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('itemId: $itemId, ')
          ..write('date: $date, ')
          ..write('costCents: $costCents, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceReceiptsTable extends MaintenanceReceipts
    with TableInfo<$MaintenanceReceiptsTable, MaintenanceReceiptRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 15,
      maxTextLength: 15,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientUpdatedMeta = const VerificationMeta(
    'clientUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdated =
      GeneratedColumn<DateTime>(
        'client_updated',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serverUpdatedMeta = const VerificationMeta(
    'serverUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdated =
      GeneratedColumn<DateTime>(
        'server_updated',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SyncState.pending.name),
      ).withConverter<SyncState>($MaintenanceReceiptsTable.$convertersyncState);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logIdMeta = const VerificationMeta('logId');
  @override
  late final GeneratedColumn<String> logId = GeneratedColumn<String>(
    'log_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    itemId,
    logId,
    name,
    mimeType,
    size,
    file,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceReceiptRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('client_updated')) {
      context.handle(
        _clientUpdatedMeta,
        clientUpdated.isAcceptableOrUnknown(
          data['client_updated']!,
          _clientUpdatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedMeta);
    }
    if (data.containsKey('server_updated')) {
      context.handle(
        _serverUpdatedMeta,
        serverUpdated.isAcceptableOrUnknown(
          data['server_updated']!,
          _serverUpdatedMeta,
        ),
      );
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('log_id')) {
      context.handle(
        _logIdMeta,
        logId.isAcceptableOrUnknown(data['log_id']!, _logIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceReceiptRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceReceiptRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      clientUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated'],
      )!,
      serverUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated'],
      ),
      syncState: $MaintenanceReceiptsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      logId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      ),
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
    );
  }

  @override
  $MaintenanceReceiptsTable createAlias(String alias) {
    return $MaintenanceReceiptsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncState, String, String> $convertersyncState =
      const EnumNameConverter<SyncState>(SyncState.values);
}

class MaintenanceReceiptRecord extends DataClass
    implements Insertable<MaintenanceReceiptRecord> {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  final String id;

  /// The account id, or the local profile id in device-only mode.
  final String owner;

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  final bool deleted;

  /// When this record last changed on a device (UTC).
  final DateTime clientUpdated;

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  final DateTime? serverUpdated;
  final SyncState syncState;
  final String itemId;
  final String? logId;

  /// The file's name as picked.
  final String name;
  final String? mimeType;
  final int? size;

  /// The server's file name ('' until uploaded).
  final String file;
  const MaintenanceReceiptRecord({
    required this.id,
    required this.owner,
    required this.deleted,
    required this.clientUpdated,
    this.serverUpdated,
    required this.syncState,
    required this.itemId,
    this.logId,
    required this.name,
    this.mimeType,
    this.size,
    required this.file,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner'] = Variable<String>(owner);
    map['deleted'] = Variable<bool>(deleted);
    map['client_updated'] = Variable<DateTime>(clientUpdated);
    if (!nullToAbsent || serverUpdated != null) {
      map['server_updated'] = Variable<DateTime>(serverUpdated);
    }
    {
      map['sync_state'] = Variable<String>(
        $MaintenanceReceiptsTable.$convertersyncState.toSql(syncState),
      );
    }
    map['item_id'] = Variable<String>(itemId);
    if (!nullToAbsent || logId != null) {
      map['log_id'] = Variable<String>(logId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<int>(size);
    }
    map['file'] = Variable<String>(file);
    return map;
  }

  MaintenanceReceiptsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceReceiptsCompanion(
      id: Value(id),
      owner: Value(owner),
      deleted: Value(deleted),
      clientUpdated: Value(clientUpdated),
      serverUpdated: serverUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdated),
      syncState: Value(syncState),
      itemId: Value(itemId),
      logId: logId == null && nullToAbsent
          ? const Value.absent()
          : Value(logId),
      name: Value(name),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      file: Value(file),
    );
  }

  factory MaintenanceReceiptRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceReceiptRecord(
      id: serializer.fromJson<String>(json['id']),
      owner: serializer.fromJson<String>(json['owner']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      clientUpdated: serializer.fromJson<DateTime>(json['clientUpdated']),
      serverUpdated: serializer.fromJson<DateTime?>(json['serverUpdated']),
      syncState: $MaintenanceReceiptsTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
      itemId: serializer.fromJson<String>(json['itemId']),
      logId: serializer.fromJson<String?>(json['logId']),
      name: serializer.fromJson<String>(json['name']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      size: serializer.fromJson<int?>(json['size']),
      file: serializer.fromJson<String>(json['file']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner': serializer.toJson<String>(owner),
      'deleted': serializer.toJson<bool>(deleted),
      'clientUpdated': serializer.toJson<DateTime>(clientUpdated),
      'serverUpdated': serializer.toJson<DateTime?>(serverUpdated),
      'syncState': serializer.toJson<String>(
        $MaintenanceReceiptsTable.$convertersyncState.toJson(syncState),
      ),
      'itemId': serializer.toJson<String>(itemId),
      'logId': serializer.toJson<String?>(logId),
      'name': serializer.toJson<String>(name),
      'mimeType': serializer.toJson<String?>(mimeType),
      'size': serializer.toJson<int?>(size),
      'file': serializer.toJson<String>(file),
    };
  }

  MaintenanceReceiptRecord copyWith({
    String? id,
    String? owner,
    bool? deleted,
    DateTime? clientUpdated,
    Value<DateTime?> serverUpdated = const Value.absent(),
    SyncState? syncState,
    String? itemId,
    Value<String?> logId = const Value.absent(),
    String? name,
    Value<String?> mimeType = const Value.absent(),
    Value<int?> size = const Value.absent(),
    String? file,
  }) => MaintenanceReceiptRecord(
    id: id ?? this.id,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
    clientUpdated: clientUpdated ?? this.clientUpdated,
    serverUpdated: serverUpdated.present
        ? serverUpdated.value
        : this.serverUpdated,
    syncState: syncState ?? this.syncState,
    itemId: itemId ?? this.itemId,
    logId: logId.present ? logId.value : this.logId,
    name: name ?? this.name,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    size: size.present ? size.value : this.size,
    file: file ?? this.file,
  );
  MaintenanceReceiptRecord copyWithCompanion(
    MaintenanceReceiptsCompanion data,
  ) {
    return MaintenanceReceiptRecord(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      clientUpdated: data.clientUpdated.present
          ? data.clientUpdated.value
          : this.clientUpdated,
      serverUpdated: data.serverUpdated.present
          ? data.serverUpdated.value
          : this.serverUpdated,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      logId: data.logId.present ? data.logId.value : this.logId,
      name: data.name.present ? data.name.value : this.name,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      size: data.size.present ? data.size.value : this.size,
      file: data.file.present ? data.file.value : this.file,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceReceiptRecord(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('itemId: $itemId, ')
          ..write('logId: $logId, ')
          ..write('name: $name, ')
          ..write('mimeType: $mimeType, ')
          ..write('size: $size, ')
          ..write('file: $file')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    deleted,
    clientUpdated,
    serverUpdated,
    syncState,
    itemId,
    logId,
    name,
    mimeType,
    size,
    file,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceReceiptRecord &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.deleted == this.deleted &&
          other.clientUpdated == this.clientUpdated &&
          other.serverUpdated == this.serverUpdated &&
          other.syncState == this.syncState &&
          other.itemId == this.itemId &&
          other.logId == this.logId &&
          other.name == this.name &&
          other.mimeType == this.mimeType &&
          other.size == this.size &&
          other.file == this.file);
}

class MaintenanceReceiptsCompanion
    extends UpdateCompanion<MaintenanceReceiptRecord> {
  final Value<String> id;
  final Value<String> owner;
  final Value<bool> deleted;
  final Value<DateTime> clientUpdated;
  final Value<DateTime?> serverUpdated;
  final Value<SyncState> syncState;
  final Value<String> itemId;
  final Value<String?> logId;
  final Value<String> name;
  final Value<String?> mimeType;
  final Value<int?> size;
  final Value<String> file;
  final Value<int> rowid;
  const MaintenanceReceiptsCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.deleted = const Value.absent(),
    this.clientUpdated = const Value.absent(),
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    this.itemId = const Value.absent(),
    this.logId = const Value.absent(),
    this.name = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.size = const Value.absent(),
    this.file = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceReceiptsCompanion.insert({
    required String id,
    required String owner,
    this.deleted = const Value.absent(),
    required DateTime clientUpdated,
    this.serverUpdated = const Value.absent(),
    this.syncState = const Value.absent(),
    required String itemId,
    this.logId = const Value.absent(),
    required String name,
    this.mimeType = const Value.absent(),
    this.size = const Value.absent(),
    this.file = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       owner = Value(owner),
       clientUpdated = Value(clientUpdated),
       itemId = Value(itemId),
       name = Value(name);
  static Insertable<MaintenanceReceiptRecord> custom({
    Expression<String>? id,
    Expression<String>? owner,
    Expression<bool>? deleted,
    Expression<DateTime>? clientUpdated,
    Expression<DateTime>? serverUpdated,
    Expression<String>? syncState,
    Expression<String>? itemId,
    Expression<String>? logId,
    Expression<String>? name,
    Expression<String>? mimeType,
    Expression<int>? size,
    Expression<String>? file,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (deleted != null) 'deleted': deleted,
      if (clientUpdated != null) 'client_updated': clientUpdated,
      if (serverUpdated != null) 'server_updated': serverUpdated,
      if (syncState != null) 'sync_state': syncState,
      if (itemId != null) 'item_id': itemId,
      if (logId != null) 'log_id': logId,
      if (name != null) 'name': name,
      if (mimeType != null) 'mime_type': mimeType,
      if (size != null) 'size': size,
      if (file != null) 'file': file,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceReceiptsCompanion copyWith({
    Value<String>? id,
    Value<String>? owner,
    Value<bool>? deleted,
    Value<DateTime>? clientUpdated,
    Value<DateTime?>? serverUpdated,
    Value<SyncState>? syncState,
    Value<String>? itemId,
    Value<String?>? logId,
    Value<String>? name,
    Value<String?>? mimeType,
    Value<int?>? size,
    Value<String>? file,
    Value<int>? rowid,
  }) {
    return MaintenanceReceiptsCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      deleted: deleted ?? this.deleted,
      clientUpdated: clientUpdated ?? this.clientUpdated,
      serverUpdated: serverUpdated ?? this.serverUpdated,
      syncState: syncState ?? this.syncState,
      itemId: itemId ?? this.itemId,
      logId: logId ?? this.logId,
      name: name ?? this.name,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
      file: file ?? this.file,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (clientUpdated.present) {
      map['client_updated'] = Variable<DateTime>(clientUpdated.value);
    }
    if (serverUpdated.present) {
      map['server_updated'] = Variable<DateTime>(serverUpdated.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $MaintenanceReceiptsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (logId.present) {
      map['log_id'] = Variable<String>(logId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('deleted: $deleted, ')
          ..write('clientUpdated: $clientUpdated, ')
          ..write('serverUpdated: $serverUpdated, ')
          ..write('syncState: $syncState, ')
          ..write('itemId: $itemId, ')
          ..write('logId: $logId, ')
          ..write('name: $name, ')
          ..write('mimeType: $mimeType, ')
          ..write('size: $size, ')
          ..write('file: $file, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FileCacheTable extends FileCache
    with TableInfo<$FileCacheTable, CachedFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  @override
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
    'field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [collection, recordId, field, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('field')) {
      context.handle(
        _fieldMeta,
        field.isAcceptableOrUnknown(data['field']!, _fieldMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection, recordId, field};
  @override
  CachedFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedFile(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      field: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $FileCacheTable createAlias(String alias) {
    return $FileCacheTable(attachedDatabase, alias);
  }
}

class CachedFile extends DataClass implements Insertable<CachedFile> {
  final String collection;
  final String recordId;
  final String field;
  final Uint8List bytes;
  const CachedFile({
    required this.collection,
    required this.recordId,
    required this.field,
    required this.bytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['record_id'] = Variable<String>(recordId);
    map['field'] = Variable<String>(field);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  FileCacheCompanion toCompanion(bool nullToAbsent) {
    return FileCacheCompanion(
      collection: Value(collection),
      recordId: Value(recordId),
      field: Value(field),
      bytes: Value(bytes),
    );
  }

  factory CachedFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedFile(
      collection: serializer.fromJson<String>(json['collection']),
      recordId: serializer.fromJson<String>(json['recordId']),
      field: serializer.fromJson<String>(json['field']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'recordId': serializer.toJson<String>(recordId),
      'field': serializer.toJson<String>(field),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  CachedFile copyWith({
    String? collection,
    String? recordId,
    String? field,
    Uint8List? bytes,
  }) => CachedFile(
    collection: collection ?? this.collection,
    recordId: recordId ?? this.recordId,
    field: field ?? this.field,
    bytes: bytes ?? this.bytes,
  );
  CachedFile copyWithCompanion(FileCacheCompanion data) {
    return CachedFile(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      field: data.field.present ? data.field.value : this.field,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedFile(')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('field: $field, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(collection, recordId, field, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedFile &&
          other.collection == this.collection &&
          other.recordId == this.recordId &&
          other.field == this.field &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class FileCacheCompanion extends UpdateCompanion<CachedFile> {
  final Value<String> collection;
  final Value<String> recordId;
  final Value<String> field;
  final Value<Uint8List> bytes;
  final Value<int> rowid;
  const FileCacheCompanion({
    this.collection = const Value.absent(),
    this.recordId = const Value.absent(),
    this.field = const Value.absent(),
    this.bytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FileCacheCompanion.insert({
    required String collection,
    required String recordId,
    required String field,
    required Uint8List bytes,
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       recordId = Value(recordId),
       field = Value(field),
       bytes = Value(bytes);
  static Insertable<CachedFile> custom({
    Expression<String>? collection,
    Expression<String>? recordId,
    Expression<String>? field,
    Expression<Uint8List>? bytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (recordId != null) 'record_id': recordId,
      if (field != null) 'field': field,
      if (bytes != null) 'bytes': bytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FileCacheCompanion copyWith({
    Value<String>? collection,
    Value<String>? recordId,
    Value<String>? field,
    Value<Uint8List>? bytes,
    Value<int>? rowid,
  }) {
    return FileCacheCompanion(
      collection: collection ?? this.collection,
      recordId: recordId ?? this.recordId,
      field: field ?? this.field,
      bytes: bytes ?? this.bytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FileCacheCompanion(')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('field: $field, ')
          ..write('bytes: $bytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    collection,
    recordId,
    queuedAt,
    attempts,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {collection, recordId},
  ];
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int seq;
  final String collection;
  final String recordId;
  final DateTime queuedAt;
  final int attempts;
  final String? lastError;
  const OutboxEntry({
    required this.seq,
    required this.collection,
    required this.recordId,
    required this.queuedAt,
    required this.attempts,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['collection'] = Variable<String>(collection);
    map['record_id'] = Variable<String>(recordId);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      collection: Value(collection),
      recordId: Value(recordId),
      queuedAt: Value(queuedAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      seq: serializer.fromJson<int>(json['seq']),
      collection: serializer.fromJson<String>(json['collection']),
      recordId: serializer.fromJson<String>(json['recordId']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'collection': serializer.toJson<String>(collection),
      'recordId': serializer.toJson<String>(recordId),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  OutboxEntry copyWith({
    int? seq,
    String? collection,
    String? recordId,
    DateTime? queuedAt,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
  }) => OutboxEntry(
    seq: seq ?? this.seq,
    collection: collection ?? this.collection,
    recordId: recordId ?? this.recordId,
    queuedAt: queuedAt ?? this.queuedAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  OutboxEntry copyWithCompanion(OutboxCompanion data) {
    return OutboxEntry(
      seq: data.seq.present ? data.seq.value : this.seq,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('seq: $seq, ')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, collection, recordId, queuedAt, attempts, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.seq == this.seq &&
          other.collection == this.collection &&
          other.recordId == this.recordId &&
          other.queuedAt == this.queuedAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError);
}

class OutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> seq;
  final Value<String> collection;
  final Value<String> recordId;
  final Value<DateTime> queuedAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.collection = const Value.absent(),
    this.recordId = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String collection,
    required String recordId,
    required DateTime queuedAt,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : collection = Value(collection),
       recordId = Value(recordId),
       queuedAt = Value(queuedAt);
  static Insertable<OutboxEntry> custom({
    Expression<int>? seq,
    Expression<String>? collection,
    Expression<String>? recordId,
    Expression<DateTime>? queuedAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (collection != null) 'collection': collection,
      if (recordId != null) 'record_id': recordId,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? collection,
    Value<String>? recordId,
    Value<DateTime>? queuedAt,
    Value<int>? attempts,
    Value<String?>? lastError,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      collection: collection ?? this.collection,
      recordId: recordId ?? this.recordId,
      queuedAt: queuedAt ?? this.queuedAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorsTable extends SyncCursors
    with TableInfo<$SyncCursorsTable, SyncCursorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedMeta = const VerificationMeta(
    'updated',
  );
  @override
  late final GeneratedColumn<String> updated = GeneratedColumn<String>(
    'updated',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastIdMeta = const VerificationMeta('lastId');
  @override
  late final GeneratedColumn<String> lastId = GeneratedColumn<String>(
    'last_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [collection, updated, lastId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCursorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('updated')) {
      context.handle(
        _updatedMeta,
        updated.isAcceptableOrUnknown(data['updated']!, _updatedMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedMeta);
    }
    if (data.containsKey('last_id')) {
      context.handle(
        _lastIdMeta,
        lastId.isAcceptableOrUnknown(data['last_id']!, _lastIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lastIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection};
  @override
  SyncCursorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCursorRow(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      updated: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated'],
      )!,
      lastId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_id'],
      )!,
    );
  }

  @override
  $SyncCursorsTable createAlias(String alias) {
    return $SyncCursorsTable(attachedDatabase, alias);
  }
}

class SyncCursorRow extends DataClass implements Insertable<SyncCursorRow> {
  final String collection;
  final String updated;
  final String lastId;
  const SyncCursorRow({
    required this.collection,
    required this.updated,
    required this.lastId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['updated'] = Variable<String>(updated);
    map['last_id'] = Variable<String>(lastId);
    return map;
  }

  SyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorsCompanion(
      collection: Value(collection),
      updated: Value(updated),
      lastId: Value(lastId),
    );
  }

  factory SyncCursorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCursorRow(
      collection: serializer.fromJson<String>(json['collection']),
      updated: serializer.fromJson<String>(json['updated']),
      lastId: serializer.fromJson<String>(json['lastId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'updated': serializer.toJson<String>(updated),
      'lastId': serializer.toJson<String>(lastId),
    };
  }

  SyncCursorRow copyWith({
    String? collection,
    String? updated,
    String? lastId,
  }) => SyncCursorRow(
    collection: collection ?? this.collection,
    updated: updated ?? this.updated,
    lastId: lastId ?? this.lastId,
  );
  SyncCursorRow copyWithCompanion(SyncCursorsCompanion data) {
    return SyncCursorRow(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      updated: data.updated.present ? data.updated.value : this.updated,
      lastId: data.lastId.present ? data.lastId.value : this.lastId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorRow(')
          ..write('collection: $collection, ')
          ..write('updated: $updated, ')
          ..write('lastId: $lastId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collection, updated, lastId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCursorRow &&
          other.collection == this.collection &&
          other.updated == this.updated &&
          other.lastId == this.lastId);
}

class SyncCursorsCompanion extends UpdateCompanion<SyncCursorRow> {
  final Value<String> collection;
  final Value<String> updated;
  final Value<String> lastId;
  final Value<int> rowid;
  const SyncCursorsCompanion({
    this.collection = const Value.absent(),
    this.updated = const Value.absent(),
    this.lastId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCursorsCompanion.insert({
    required String collection,
    required String updated,
    required String lastId,
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       updated = Value(updated),
       lastId = Value(lastId);
  static Insertable<SyncCursorRow> custom({
    Expression<String>? collection,
    Expression<String>? updated,
    Expression<String>? lastId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (updated != null) 'updated': updated,
      if (lastId != null) 'last_id': lastId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCursorsCompanion copyWith({
    Value<String>? collection,
    Value<String>? updated,
    Value<String>? lastId,
    Value<int>? rowid,
  }) {
    return SyncCursorsCompanion(
      collection: collection ?? this.collection,
      updated: updated ?? this.updated,
      lastId: lastId ?? this.lastId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (updated.present) {
      map['updated'] = Variable<String>(updated.value);
    }
    if (lastId.present) {
      map['last_id'] = Variable<String>(lastId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorsCompanion(')
          ..write('collection: $collection, ')
          ..write('updated: $updated, ')
          ..write('lastId: $lastId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingFilesTable extends PendingFiles
    with TableInfo<$PendingFilesTable, PendingFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  @override
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
    'field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    collection,
    recordId,
    field,
    fileName,
    bytes,
    attempts,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('field')) {
      context.handle(
        _fieldMeta,
        field.isAcceptableOrUnknown(data['field']!, _fieldMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  PendingFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingFile(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      field: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $PendingFilesTable createAlias(String alias) {
    return $PendingFilesTable(attachedDatabase, alias);
  }
}

class PendingFile extends DataClass implements Insertable<PendingFile> {
  final int seq;
  final String collection;
  final String recordId;
  final String field;
  final String fileName;
  final Uint8List bytes;
  final int attempts;
  final String? lastError;
  const PendingFile({
    required this.seq,
    required this.collection,
    required this.recordId,
    required this.field,
    required this.fileName,
    required this.bytes,
    required this.attempts,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['collection'] = Variable<String>(collection);
    map['record_id'] = Variable<String>(recordId);
    map['field'] = Variable<String>(field);
    map['file_name'] = Variable<String>(fileName);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  PendingFilesCompanion toCompanion(bool nullToAbsent) {
    return PendingFilesCompanion(
      seq: Value(seq),
      collection: Value(collection),
      recordId: Value(recordId),
      field: Value(field),
      fileName: Value(fileName),
      bytes: Value(bytes),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory PendingFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingFile(
      seq: serializer.fromJson<int>(json['seq']),
      collection: serializer.fromJson<String>(json['collection']),
      recordId: serializer.fromJson<String>(json['recordId']),
      field: serializer.fromJson<String>(json['field']),
      fileName: serializer.fromJson<String>(json['fileName']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'collection': serializer.toJson<String>(collection),
      'recordId': serializer.toJson<String>(recordId),
      'field': serializer.toJson<String>(field),
      'fileName': serializer.toJson<String>(fileName),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  PendingFile copyWith({
    int? seq,
    String? collection,
    String? recordId,
    String? field,
    String? fileName,
    Uint8List? bytes,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
  }) => PendingFile(
    seq: seq ?? this.seq,
    collection: collection ?? this.collection,
    recordId: recordId ?? this.recordId,
    field: field ?? this.field,
    fileName: fileName ?? this.fileName,
    bytes: bytes ?? this.bytes,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  PendingFile copyWithCompanion(PendingFilesCompanion data) {
    return PendingFile(
      seq: data.seq.present ? data.seq.value : this.seq,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      field: data.field.present ? data.field.value : this.field,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingFile(')
          ..write('seq: $seq, ')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('field: $field, ')
          ..write('fileName: $fileName, ')
          ..write('bytes: $bytes, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    collection,
    recordId,
    field,
    fileName,
    $driftBlobEquality.hash(bytes),
    attempts,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingFile &&
          other.seq == this.seq &&
          other.collection == this.collection &&
          other.recordId == this.recordId &&
          other.field == this.field &&
          other.fileName == this.fileName &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError);
}

class PendingFilesCompanion extends UpdateCompanion<PendingFile> {
  final Value<int> seq;
  final Value<String> collection;
  final Value<String> recordId;
  final Value<String> field;
  final Value<String> fileName;
  final Value<Uint8List> bytes;
  final Value<int> attempts;
  final Value<String?> lastError;
  const PendingFilesCompanion({
    this.seq = const Value.absent(),
    this.collection = const Value.absent(),
    this.recordId = const Value.absent(),
    this.field = const Value.absent(),
    this.fileName = const Value.absent(),
    this.bytes = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  PendingFilesCompanion.insert({
    this.seq = const Value.absent(),
    required String collection,
    required String recordId,
    required String field,
    required String fileName,
    required Uint8List bytes,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : collection = Value(collection),
       recordId = Value(recordId),
       field = Value(field),
       fileName = Value(fileName),
       bytes = Value(bytes);
  static Insertable<PendingFile> custom({
    Expression<int>? seq,
    Expression<String>? collection,
    Expression<String>? recordId,
    Expression<String>? field,
    Expression<String>? fileName,
    Expression<Uint8List>? bytes,
    Expression<int>? attempts,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (collection != null) 'collection': collection,
      if (recordId != null) 'record_id': recordId,
      if (field != null) 'field': field,
      if (fileName != null) 'file_name': fileName,
      if (bytes != null) 'bytes': bytes,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
    });
  }

  PendingFilesCompanion copyWith({
    Value<int>? seq,
    Value<String>? collection,
    Value<String>? recordId,
    Value<String>? field,
    Value<String>? fileName,
    Value<Uint8List>? bytes,
    Value<int>? attempts,
    Value<String?>? lastError,
  }) {
    return PendingFilesCompanion(
      seq: seq ?? this.seq,
      collection: collection ?? this.collection,
      recordId: recordId ?? this.recordId,
      field: field ?? this.field,
      fileName: fileName ?? this.fileName,
      bytes: bytes ?? this.bytes,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingFilesCompanion(')
          ..write('seq: $seq, ')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('field: $field, ')
          ..write('fileName: $fileName, ')
          ..write('bytes: $bytes, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $SyncMetaTable extends SyncMeta
    with TableInfo<$SyncMetaTable, SyncMetaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetaEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncMetaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncMetaTable createAlias(String alias) {
    return $SyncMetaTable(attachedDatabase, alias);
  }
}

class SyncMetaEntry extends DataClass implements Insertable<SyncMetaEntry> {
  final String key;
  final String value;
  const SyncMetaEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncMetaCompanion toCompanion(bool nullToAbsent) {
    return SyncMetaCompanion(key: Value(key), value: Value(value));
  }

  factory SyncMetaEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaEntry(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncMetaEntry copyWith({String? key, String? value}) =>
      SyncMetaEntry(key: key ?? this.key, value: value ?? this.value);
  SyncMetaEntry copyWithCompanion(SyncMetaCompanion data) {
    return SyncMetaEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaEntry(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetaEntry &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncMetaCompanion extends UpdateCompanion<SyncMetaEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SyncMetaEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SyncMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SyncProbeTable syncProbe = $SyncProbeTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TaskTagsTable taskTags = $TaskTagsTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $CalendarEventsTable calendarEvents = $CalendarEventsTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $PlannerListsTable plannerLists = $PlannerListsTable(this);
  late final $ListItemsTable listItems = $ListItemsTable(this);
  late final $WeeklyPlansTable weeklyPlans = $WeeklyPlansTable(this);
  late final $DailyNotesTable dailyNotes = $DailyNotesTable(this);
  late final $NoteAttachmentsTable noteAttachments = $NoteAttachmentsTable(
    this,
  );
  late final $FamilyMembersTable familyMembers = $FamilyMembersTable(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $HomeProjectsTable homeProjects = $HomeProjectsTable(this);
  late final $ProjectPhotosTable projectPhotos = $ProjectPhotosTable(this);
  late final $MaintenanceItemsTable maintenanceItems = $MaintenanceItemsTable(
    this,
  );
  late final $MaintenanceLogsTable maintenanceLogs = $MaintenanceLogsTable(
    this,
  );
  late final $MaintenanceReceiptsTable maintenanceReceipts =
      $MaintenanceReceiptsTable(this);
  late final $FileCacheTable fileCache = $FileCacheTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncCursorsTable syncCursors = $SyncCursorsTable(this);
  late final $PendingFilesTable pendingFiles = $PendingFilesTable(this);
  late final $SyncMetaTable syncMeta = $SyncMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    syncProbe,
    categories,
    taskTags,
    tasks,
    calendarEvents,
    userSettings,
    notes,
    plannerLists,
    listItems,
    weeklyPlans,
    dailyNotes,
    noteAttachments,
    familyMembers,
    activities,
    homeProjects,
    projectPhotos,
    maintenanceItems,
    maintenanceLogs,
    maintenanceReceipts,
    fileCache,
    outbox,
    syncCursors,
    pendingFiles,
    syncMeta,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$SyncProbeTableCreateCompanionBuilder = SyncProbeCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  required String title,
  Value<String> attachment,
  Value<int> rowid,
});
typedef $$SyncProbeTableUpdateCompanionBuilder = SyncProbeCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String> title,
  Value<String> attachment,
  Value<int> rowid,
});

class $$SyncProbeTableFilterComposer
    extends Composer<_$AppDatabase, $SyncProbeTable> {
  $$SyncProbeTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachment => $composableBuilder(
    column: $table.attachment,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncProbeTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncProbeTable> {
  $$SyncProbeTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachment => $composableBuilder(
    column: $table.attachment,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncProbeTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncProbeTable> {
  $$SyncProbeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get attachment => $composableBuilder(
    column: $table.attachment,
    builder: (column) => column,
  );
}

class $$SyncProbeTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncProbeTable,
          SyncProbeRecord,
          $$SyncProbeTableFilterComposer,
          $$SyncProbeTableOrderingComposer,
          $$SyncProbeTableAnnotationComposer,
          $$SyncProbeTableCreateCompanionBuilder,
          $$SyncProbeTableUpdateCompanionBuilder,
          (
            SyncProbeRecord,
            BaseReferences<_$AppDatabase, $SyncProbeTable, SyncProbeRecord>,
          ),
          SyncProbeRecord,
          PrefetchHooks Function()
        > {
  $$SyncProbeTableTableManager(_$AppDatabase db, $SyncProbeTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncProbeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncProbeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncProbeTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> attachment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncProbeCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                attachment: attachment,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String title,
                Value<String> attachment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncProbeCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                attachment: attachment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncProbeTable, SyncProbeRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncProbeTable,
                    SyncProbeRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncProbeTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncProbeTable,
      SyncProbeRecord,
      $$SyncProbeTableFilterComposer,
      $$SyncProbeTableOrderingComposer,
      $$SyncProbeTableAnnotationComposer,
      $$SyncProbeTableCreateCompanionBuilder,
      $$SyncProbeTableUpdateCompanionBuilder,
      (
        SyncProbeRecord,
        BaseReferences<_$AppDatabase, $SyncProbeTable, SyncProbeRecord>,
      ),
      SyncProbeRecord,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  required String name,
  required String color,
  Value<String?> icon,
  Value<String?> section,
  Value<int> sort,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String> name,
  Value<String> color,
  Value<String?> icon,
  Value<String?> section,
  Value<int> sort,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryRecord,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (
            CategoryRecord,
            BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRecord>,
          ),
          CategoryRecord,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                color: color,
                icon: icon,
                section: section,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String name,
                required String color,
                Value<String?> icon = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                color: color,
                icon: icon,
                section: section,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoriesTable,
                    CategoryRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryRecord,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (
        CategoryRecord,
        BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRecord>,
      ),
      CategoryRecord,
      PrefetchHooks Function()
    >;
typedef $$TaskTagsTableCreateCompanionBuilder = TaskTagsCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  required String name,
  Value<String?> color,
  Value<int> rowid,
});
typedef $$TaskTagsTableUpdateCompanionBuilder = TaskTagsCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String> name,
  Value<String?> color,
  Value<int> rowid,
});

class $$TaskTagsTableFilterComposer
    extends Composer<_$AppDatabase, $TaskTagsTable> {
  $$TaskTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaskTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskTagsTable> {
  $$TaskTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskTagsTable> {
  $$TaskTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);
}

class $$TaskTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskTagsTable,
          TagRecord,
          $$TaskTagsTableFilterComposer,
          $$TaskTagsTableOrderingComposer,
          $$TaskTagsTableAnnotationComposer,
          $$TaskTagsTableCreateCompanionBuilder,
          $$TaskTagsTableUpdateCompanionBuilder,
          (TagRecord, BaseReferences<_$AppDatabase, $TaskTagsTable, TagRecord>),
          TagRecord,
          PrefetchHooks Function()
        > {
  $$TaskTagsTableTableManager(_$AppDatabase db, $TaskTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskTagsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                color: color,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String name,
                Value<String?> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskTagsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                color: color,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskTagsTable, TagRecord>(table),
                  BaseReferences<_$AppDatabase, $TaskTagsTable, TagRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaskTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskTagsTable,
      TagRecord,
      $$TaskTagsTableFilterComposer,
      $$TaskTagsTableOrderingComposer,
      $$TaskTagsTableAnnotationComposer,
      $$TaskTagsTableCreateCompanionBuilder,
      $$TaskTagsTableUpdateCompanionBuilder,
      (TagRecord, BaseReferences<_$AppDatabase, $TaskTagsTable, TagRecord>),
      TagRecord,
      PrefetchHooks Function()
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  required String title,
  Value<String?> notes,
  Value<LocalDate?> dueDate,
  Value<String?> dueTime,
  Value<TaskPriority> priority,
  Value<TaskStatus> status,
  Value<String?> category,
  Value<List<String>> tags,
  Value<String?> recurrence,
  Value<LocalDate?> focusDate,
  Value<String?> section,
  Value<String?> projectId,
  Value<String?> personId,
  Value<String?> parentTaskId,
  Value<int> estimatedMinutes,
  Value<DateTime?> completedAt,
  Value<double> sortOrder,
  Value<LocalDate?> rolledFromDate,
  Value<List<int>> reminderMinutes,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String> title,
  Value<String?> notes,
  Value<LocalDate?> dueDate,
  Value<String?> dueTime,
  Value<TaskPriority> priority,
  Value<TaskStatus> status,
  Value<String?> category,
  Value<List<String>> tags,
  Value<String?> recurrence,
  Value<LocalDate?> focusDate,
  Value<String?> section,
  Value<String?> projectId,
  Value<String?> personId,
  Value<String?> parentTaskId,
  Value<int> estimatedMinutes,
  Value<DateTime?> completedAt,
  Value<double> sortOrder,
  Value<LocalDate?> rolledFromDate,
  Value<List<int>> reminderMinutes,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get dueDate =>
      $composableBuilder(
        column: $table.dueDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get dueTime => $composableBuilder(
    column: $table.dueTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TaskPriority, TaskPriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<TaskStatus, TaskStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
        column: $table.tags,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get focusDate =>
      $composableBuilder(
        column: $table.focusDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentTaskId => $composableBuilder(
    column: $table.parentTaskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedMinutes => $composableBuilder(
    column: $table.estimatedMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get rolledFromDate => $composableBuilder(
    column: $table.rolledFromDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueTime => $composableBuilder(
    column: $table.dueTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusDate => $composableBuilder(
    column: $table.focusDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentTaskId => $composableBuilder(
    column: $table.parentTaskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedMinutes => $composableBuilder(
    column: $table.estimatedMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rolledFromDate => $composableBuilder(
    column: $table.rolledFromDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get dueTime =>
      $composableBuilder(column: $table.dueTime, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TaskPriority, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TaskStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get focusDate =>
      $composableBuilder(column: $table.focusDate, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get parentTaskId => $composableBuilder(
    column: $table.parentTaskId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimatedMinutes => $composableBuilder(
    column: $table.estimatedMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get rolledFromDate =>
      $composableBuilder(
        column: $table.rolledFromDate,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<int>, String> get reminderMinutes =>
      $composableBuilder(
        column: $table.reminderMinutes,
        builder: (column) => column,
      );
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          TaskRecord,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (TaskRecord, BaseReferences<_$AppDatabase, $TasksTable, TaskRecord>),
          TaskRecord,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<LocalDate?> dueDate = const Value.absent(),
                Value<String?> dueTime = const Value.absent(),
                Value<TaskPriority> priority = const Value.absent(),
                Value<TaskStatus> status = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<String?> recurrence = const Value.absent(),
                Value<LocalDate?> focusDate = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> parentTaskId = const Value.absent(),
                Value<int> estimatedMinutes = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<LocalDate?> rolledFromDate = const Value.absent(),
                Value<List<int>> reminderMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                notes: notes,
                dueDate: dueDate,
                dueTime: dueTime,
                priority: priority,
                status: status,
                category: category,
                tags: tags,
                recurrence: recurrence,
                focusDate: focusDate,
                section: section,
                projectId: projectId,
                personId: personId,
                parentTaskId: parentTaskId,
                estimatedMinutes: estimatedMinutes,
                completedAt: completedAt,
                sortOrder: sortOrder,
                rolledFromDate: rolledFromDate,
                reminderMinutes: reminderMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String title,
                Value<String?> notes = const Value.absent(),
                Value<LocalDate?> dueDate = const Value.absent(),
                Value<String?> dueTime = const Value.absent(),
                Value<TaskPriority> priority = const Value.absent(),
                Value<TaskStatus> status = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<String?> recurrence = const Value.absent(),
                Value<LocalDate?> focusDate = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> parentTaskId = const Value.absent(),
                Value<int> estimatedMinutes = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<LocalDate?> rolledFromDate = const Value.absent(),
                Value<List<int>> reminderMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                notes: notes,
                dueDate: dueDate,
                dueTime: dueTime,
                priority: priority,
                status: status,
                category: category,
                tags: tags,
                recurrence: recurrence,
                focusDate: focusDate,
                section: section,
                projectId: projectId,
                personId: personId,
                parentTaskId: parentTaskId,
                estimatedMinutes: estimatedMinutes,
                completedAt: completedAt,
                sortOrder: sortOrder,
                rolledFromDate: rolledFromDate,
                reminderMinutes: reminderMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, TaskRecord>(table),
                  BaseReferences<_$AppDatabase, $TasksTable, TaskRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      TaskRecord,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (TaskRecord, BaseReferences<_$AppDatabase, $TasksTable, TaskRecord>),
      TaskRecord,
      PrefetchHooks Function()
    >;
typedef $$CalendarEventsTableCreateCompanionBuilder =
    CalendarEventsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String title,
      required LocalDate startDate,
      Value<LocalDate?> endDate,
      Value<String?> startTime,
      Value<String?> endTime,
      Value<bool> allDay,
      Value<String?> category,
      Value<String?> personId,
      Value<String?> location,
      Value<String?> notes,
      Value<List<int>> reminderMinutes,
      Value<String?> recurrence,
      Value<List<LocalDate>> exceptionDates,
      Value<LinkedType?> linkedType,
      Value<String?> linkedId,
      Value<String?> timeZone,
      Value<String?> seriesId,
      Value<LocalDate?> originalDate,
      Value<EventType?> eventType,
      Value<int> rowid,
    });
typedef $$CalendarEventsTableUpdateCompanionBuilder =
    CalendarEventsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> title,
      Value<LocalDate> startDate,
      Value<LocalDate?> endDate,
      Value<String?> startTime,
      Value<String?> endTime,
      Value<bool> allDay,
      Value<String?> category,
      Value<String?> personId,
      Value<String?> location,
      Value<String?> notes,
      Value<List<int>> reminderMinutes,
      Value<String?> recurrence,
      Value<List<LocalDate>> exceptionDates,
      Value<LinkedType?> linkedType,
      Value<String?> linkedId,
      Value<String?> timeZone,
      Value<String?> seriesId,
      Value<LocalDate?> originalDate,
      Value<EventType?> eventType,
      Value<int> rowid,
    });

class $$CalendarEventsTableFilterComposer
    extends Composer<_$AppDatabase, $CalendarEventsTable> {
  $$CalendarEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get startDate =>
      $composableBuilder(
        column: $table.startDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get endDate =>
      $composableBuilder(
        column: $table.endDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<LocalDate>, List<LocalDate>, String>
  get exceptionDates => $composableBuilder(
    column: $table.exceptionDates,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LinkedType?, LinkedType, String>
  get linkedType => $composableBuilder(
    column: $table.linkedType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get linkedId => $composableBuilder(
    column: $table.linkedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EventType?, EventType, String> get eventType =>
      $composableBuilder(
        column: $table.eventType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CalendarEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $CalendarEventsTable> {
  $$CalendarEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exceptionDates => $composableBuilder(
    column: $table.exceptionDates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedType => $composableBuilder(
    column: $table.linkedType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedId => $composableBuilder(
    column: $table.linkedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalendarEventsTable> {
  $$CalendarEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<bool> get allDay =>
      $composableBuilder(column: $table.allDay, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get reminderMinutes =>
      $composableBuilder(
        column: $table.reminderMinutes,
        builder: (column) => column,
      );

  GeneratedColumn<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<LocalDate>, String>
  get exceptionDates => $composableBuilder(
    column: $table.exceptionDates,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LinkedType?, String> get linkedType =>
      $composableBuilder(
        column: $table.linkedType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get linkedId =>
      $composableBuilder(column: $table.linkedId, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get originalDate =>
      $composableBuilder(
        column: $table.originalDate,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<EventType?, String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);
}

class $$CalendarEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalendarEventsTable,
          EventRecord,
          $$CalendarEventsTableFilterComposer,
          $$CalendarEventsTableOrderingComposer,
          $$CalendarEventsTableAnnotationComposer,
          $$CalendarEventsTableCreateCompanionBuilder,
          $$CalendarEventsTableUpdateCompanionBuilder,
          (
            EventRecord,
            BaseReferences<_$AppDatabase, $CalendarEventsTable, EventRecord>,
          ),
          EventRecord,
          PrefetchHooks Function()
        > {
  $$CalendarEventsTableTableManager(
    _$AppDatabase db,
    $CalendarEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<LocalDate> startDate = const Value.absent(),
                Value<LocalDate?> endDate = const Value.absent(),
                Value<String?> startTime = const Value.absent(),
                Value<String?> endTime = const Value.absent(),
                Value<bool> allDay = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<List<int>> reminderMinutes = const Value.absent(),
                Value<String?> recurrence = const Value.absent(),
                Value<List<LocalDate>> exceptionDates = const Value.absent(),
                Value<LinkedType?> linkedType = const Value.absent(),
                Value<String?> linkedId = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<String?> seriesId = const Value.absent(),
                Value<LocalDate?> originalDate = const Value.absent(),
                Value<EventType?> eventType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarEventsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                startDate: startDate,
                endDate: endDate,
                startTime: startTime,
                endTime: endTime,
                allDay: allDay,
                category: category,
                personId: personId,
                location: location,
                notes: notes,
                reminderMinutes: reminderMinutes,
                recurrence: recurrence,
                exceptionDates: exceptionDates,
                linkedType: linkedType,
                linkedId: linkedId,
                timeZone: timeZone,
                seriesId: seriesId,
                originalDate: originalDate,
                eventType: eventType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String title,
                required LocalDate startDate,
                Value<LocalDate?> endDate = const Value.absent(),
                Value<String?> startTime = const Value.absent(),
                Value<String?> endTime = const Value.absent(),
                Value<bool> allDay = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<List<int>> reminderMinutes = const Value.absent(),
                Value<String?> recurrence = const Value.absent(),
                Value<List<LocalDate>> exceptionDates = const Value.absent(),
                Value<LinkedType?> linkedType = const Value.absent(),
                Value<String?> linkedId = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<String?> seriesId = const Value.absent(),
                Value<LocalDate?> originalDate = const Value.absent(),
                Value<EventType?> eventType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarEventsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                startDate: startDate,
                endDate: endDate,
                startTime: startTime,
                endTime: endTime,
                allDay: allDay,
                category: category,
                personId: personId,
                location: location,
                notes: notes,
                reminderMinutes: reminderMinutes,
                recurrence: recurrence,
                exceptionDates: exceptionDates,
                linkedType: linkedType,
                linkedId: linkedId,
                timeZone: timeZone,
                seriesId: seriesId,
                originalDate: originalDate,
                eventType: eventType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalendarEventsTable, EventRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CalendarEventsTable,
                    EventRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalendarEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalendarEventsTable,
      EventRecord,
      $$CalendarEventsTableFilterComposer,
      $$CalendarEventsTableOrderingComposer,
      $$CalendarEventsTableAnnotationComposer,
      $$CalendarEventsTableCreateCompanionBuilder,
      $$CalendarEventsTableUpdateCompanionBuilder,
      (
        EventRecord,
        BaseReferences<_$AppDatabase, $CalendarEventsTable, EventRecord>,
      ),
      EventRecord,
      PrefetchHooks Function()
    >;
typedef $$UserSettingsTableCreateCompanionBuilder =
    UserSettingsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String?> timeZone,
      Value<bool> showUsHolidays,
      Value<String?> weekStart,
      Value<String?> dayStart,
      Value<String?> dayEnd,
      Value<String?> displayName,
      Value<String> avatar,
      Value<String?> dateFormat,
      Value<String?> defaultCalendarView,
      Value<List<int>> defaultReminderMinutes,
      Value<String?> themeMode,
      Value<String?> fontSize,
      Value<String?> weatherCity,
      Value<double?> weatherLat,
      Value<double?> weatherLon,
      Value<String> notifications,
      Value<String> dashboardLayout,
      Value<bool> privacyMode,
      Value<String> dashboardQuote,
      Value<int> rowid,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String?> timeZone,
      Value<bool> showUsHolidays,
      Value<String?> weekStart,
      Value<String?> dayStart,
      Value<String?> dayEnd,
      Value<String?> displayName,
      Value<String> avatar,
      Value<String?> dateFormat,
      Value<String?> defaultCalendarView,
      Value<List<int>> defaultReminderMinutes,
      Value<String?> themeMode,
      Value<String?> fontSize,
      Value<String?> weatherCity,
      Value<double?> weatherLat,
      Value<double?> weatherLon,
      Value<String> notifications,
      Value<String> dashboardLayout,
      Value<bool> privacyMode,
      Value<String> dashboardQuote,
      Value<int> rowid,
    });

class $$UserSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showUsHolidays => $composableBuilder(
    column: $table.showUsHolidays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayStart => $composableBuilder(
    column: $table.dayStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayEnd => $composableBuilder(
    column: $table.dayEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateFormat => $composableBuilder(
    column: $table.dateFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultCalendarView => $composableBuilder(
    column: $table.defaultCalendarView,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get defaultReminderMinutes => $composableBuilder(
    column: $table.defaultReminderMinutes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weatherCity => $composableBuilder(
    column: $table.weatherCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weatherLat => $composableBuilder(
    column: $table.weatherLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weatherLon => $composableBuilder(
    column: $table.weatherLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifications => $composableBuilder(
    column: $table.notifications,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dashboardLayout => $composableBuilder(
    column: $table.dashboardLayout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dashboardQuote => $composableBuilder(
    column: $table.dashboardQuote,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showUsHolidays => $composableBuilder(
    column: $table.showUsHolidays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayStart => $composableBuilder(
    column: $table.dayStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayEnd => $composableBuilder(
    column: $table.dayEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateFormat => $composableBuilder(
    column: $table.dateFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCalendarView => $composableBuilder(
    column: $table.defaultCalendarView,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultReminderMinutes => $composableBuilder(
    column: $table.defaultReminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weatherCity => $composableBuilder(
    column: $table.weatherCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weatherLat => $composableBuilder(
    column: $table.weatherLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weatherLon => $composableBuilder(
    column: $table.weatherLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifications => $composableBuilder(
    column: $table.notifications,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dashboardLayout => $composableBuilder(
    column: $table.dashboardLayout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dashboardQuote => $composableBuilder(
    column: $table.dashboardQuote,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<bool> get showUsHolidays => $composableBuilder(
    column: $table.showUsHolidays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get dayStart =>
      $composableBuilder(column: $table.dayStart, builder: (column) => column);

  GeneratedColumn<String> get dayEnd =>
      $composableBuilder(column: $table.dayEnd, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<String> get dateFormat => $composableBuilder(
    column: $table.dateFormat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultCalendarView => $composableBuilder(
    column: $table.defaultCalendarView,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<int>, String>
  get defaultReminderMinutes => $composableBuilder(
    column: $table.defaultReminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get fontSize =>
      $composableBuilder(column: $table.fontSize, builder: (column) => column);

  GeneratedColumn<String> get weatherCity => $composableBuilder(
    column: $table.weatherCity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weatherLat => $composableBuilder(
    column: $table.weatherLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weatherLon => $composableBuilder(
    column: $table.weatherLon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notifications => $composableBuilder(
    column: $table.notifications,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dashboardLayout => $composableBuilder(
    column: $table.dashboardLayout,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dashboardQuote => $composableBuilder(
    column: $table.dashboardQuote,
    builder: (column) => column,
  );
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSettingsRecord,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (
            UserSettingsRecord,
            BaseReferences<
              _$AppDatabase,
              $UserSettingsTable,
              UserSettingsRecord
            >,
          ),
          UserSettingsRecord,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<bool> showUsHolidays = const Value.absent(),
                Value<String?> weekStart = const Value.absent(),
                Value<String?> dayStart = const Value.absent(),
                Value<String?> dayEnd = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> avatar = const Value.absent(),
                Value<String?> dateFormat = const Value.absent(),
                Value<String?> defaultCalendarView = const Value.absent(),
                Value<List<int>> defaultReminderMinutes = const Value.absent(),
                Value<String?> themeMode = const Value.absent(),
                Value<String?> fontSize = const Value.absent(),
                Value<String?> weatherCity = const Value.absent(),
                Value<double?> weatherLat = const Value.absent(),
                Value<double?> weatherLon = const Value.absent(),
                Value<String> notifications = const Value.absent(),
                Value<String> dashboardLayout = const Value.absent(),
                Value<bool> privacyMode = const Value.absent(),
                Value<String> dashboardQuote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                timeZone: timeZone,
                showUsHolidays: showUsHolidays,
                weekStart: weekStart,
                dayStart: dayStart,
                dayEnd: dayEnd,
                displayName: displayName,
                avatar: avatar,
                dateFormat: dateFormat,
                defaultCalendarView: defaultCalendarView,
                defaultReminderMinutes: defaultReminderMinutes,
                themeMode: themeMode,
                fontSize: fontSize,
                weatherCity: weatherCity,
                weatherLat: weatherLat,
                weatherLon: weatherLon,
                notifications: notifications,
                dashboardLayout: dashboardLayout,
                privacyMode: privacyMode,
                dashboardQuote: dashboardQuote,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<bool> showUsHolidays = const Value.absent(),
                Value<String?> weekStart = const Value.absent(),
                Value<String?> dayStart = const Value.absent(),
                Value<String?> dayEnd = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> avatar = const Value.absent(),
                Value<String?> dateFormat = const Value.absent(),
                Value<String?> defaultCalendarView = const Value.absent(),
                Value<List<int>> defaultReminderMinutes = const Value.absent(),
                Value<String?> themeMode = const Value.absent(),
                Value<String?> fontSize = const Value.absent(),
                Value<String?> weatherCity = const Value.absent(),
                Value<double?> weatherLat = const Value.absent(),
                Value<double?> weatherLon = const Value.absent(),
                Value<String> notifications = const Value.absent(),
                Value<String> dashboardLayout = const Value.absent(),
                Value<bool> privacyMode = const Value.absent(),
                Value<String> dashboardQuote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                timeZone: timeZone,
                showUsHolidays: showUsHolidays,
                weekStart: weekStart,
                dayStart: dayStart,
                dayEnd: dayEnd,
                displayName: displayName,
                avatar: avatar,
                dateFormat: dateFormat,
                defaultCalendarView: defaultCalendarView,
                defaultReminderMinutes: defaultReminderMinutes,
                themeMode: themeMode,
                fontSize: fontSize,
                weatherCity: weatherCity,
                weatherLat: weatherLat,
                weatherLon: weatherLon,
                notifications: notifications,
                dashboardLayout: dashboardLayout,
                privacyMode: privacyMode,
                dashboardQuote: dashboardQuote,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTable, UserSettingsRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserSettingsTable,
                    UserSettingsRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSettingsRecord,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (
        UserSettingsRecord,
        BaseReferences<_$AppDatabase, $UserSettingsTable, UserSettingsRecord>,
      ),
      UserSettingsRecord,
      PrefetchHooks Function()
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  required String title,
  Value<String?> content,
  Value<String?> category,
  Value<List<String>> tags,
  Value<bool> pinned,
  Value<bool> archived,
  Value<List<NoteLink>> links,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String> title,
  Value<String?> content,
  Value<String?> category,
  Value<List<String>> tags,
  Value<bool> pinned,
  Value<bool> archived,
  Value<List<NoteLink>> links,
  Value<int> rowid,
});

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
        column: $table.tags,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<NoteLink>, List<NoteLink>, String>
  get links => $composableBuilder(
    column: $table.links,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get links => $composableBuilder(
    column: $table.links,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<NoteLink>, String> get links =>
      $composableBuilder(column: $table.links, builder: (column) => column);
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          NoteRecord,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (NoteRecord, BaseReferences<_$AppDatabase, $NotesTable, NoteRecord>),
          NoteRecord,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<List<NoteLink>> links = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                content: content,
                category: category,
                tags: tags,
                pinned: pinned,
                archived: archived,
                links: links,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String title,
                Value<String?> content = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<List<NoteLink>> links = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                title: title,
                content: content,
                category: category,
                tags: tags,
                pinned: pinned,
                archived: archived,
                links: links,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, NoteRecord>(table),
                  BaseReferences<_$AppDatabase, $NotesTable, NoteRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      NoteRecord,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (NoteRecord, BaseReferences<_$AppDatabase, $NotesTable, NoteRecord>),
      NoteRecord,
      PrefetchHooks Function()
    >;
typedef $$PlannerListsTableCreateCompanionBuilder =
    PlannerListsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String name,
      Value<ListType> listType,
      Value<bool> archived,
      Value<double> sortOrder,
      Value<bool> isTemplate,
      Value<bool> isActiveGrocery,
      Value<int> rowid,
    });
typedef $$PlannerListsTableUpdateCompanionBuilder =
    PlannerListsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> name,
      Value<ListType> listType,
      Value<bool> archived,
      Value<double> sortOrder,
      Value<bool> isTemplate,
      Value<bool> isActiveGrocery,
      Value<int> rowid,
    });

class $$PlannerListsTableFilterComposer
    extends Composer<_$AppDatabase, $PlannerListsTable> {
  $$PlannerListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ListType, ListType, String> get listType =>
      $composableBuilder(
        column: $table.listType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTemplate => $composableBuilder(
    column: $table.isTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActiveGrocery => $composableBuilder(
    column: $table.isActiveGrocery,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannerListsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannerListsTable> {
  $$PlannerListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listType => $composableBuilder(
    column: $table.listType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTemplate => $composableBuilder(
    column: $table.isTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActiveGrocery => $composableBuilder(
    column: $table.isActiveGrocery,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannerListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannerListsTable> {
  $$PlannerListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ListType, String> get listType =>
      $composableBuilder(column: $table.listType, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<double> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isTemplate => $composableBuilder(
    column: $table.isTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActiveGrocery => $composableBuilder(
    column: $table.isActiveGrocery,
    builder: (column) => column,
  );
}

class $$PlannerListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannerListsTable,
          ListRecord,
          $$PlannerListsTableFilterComposer,
          $$PlannerListsTableOrderingComposer,
          $$PlannerListsTableAnnotationComposer,
          $$PlannerListsTableCreateCompanionBuilder,
          $$PlannerListsTableUpdateCompanionBuilder,
          (
            ListRecord,
            BaseReferences<_$AppDatabase, $PlannerListsTable, ListRecord>,
          ),
          ListRecord,
          PrefetchHooks Function()
        > {
  $$PlannerListsTableTableManager(_$AppDatabase db, $PlannerListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannerListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannerListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannerListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<ListType> listType = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<bool> isTemplate = const Value.absent(),
                Value<bool> isActiveGrocery = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannerListsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                listType: listType,
                archived: archived,
                sortOrder: sortOrder,
                isTemplate: isTemplate,
                isActiveGrocery: isActiveGrocery,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String name,
                Value<ListType> listType = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<bool> isTemplate = const Value.absent(),
                Value<bool> isActiveGrocery = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannerListsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                listType: listType,
                archived: archived,
                sortOrder: sortOrder,
                isTemplate: isTemplate,
                isActiveGrocery: isActiveGrocery,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannerListsTable, ListRecord>(table),
                  BaseReferences<_$AppDatabase, $PlannerListsTable, ListRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannerListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannerListsTable,
      ListRecord,
      $$PlannerListsTableFilterComposer,
      $$PlannerListsTableOrderingComposer,
      $$PlannerListsTableAnnotationComposer,
      $$PlannerListsTableCreateCompanionBuilder,
      $$PlannerListsTableUpdateCompanionBuilder,
      (
        ListRecord,
        BaseReferences<_$AppDatabase, $PlannerListsTable, ListRecord>,
      ),
      ListRecord,
      PrefetchHooks Function()
    >;
typedef $$ListItemsTableCreateCompanionBuilder = ListItemsCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  required String listId,
  required String name,
  Value<String?> quantity,
  Value<bool> checked,
  Value<String?> notes,
  Value<double> sortOrder,
  Value<String?> unit,
  Value<String?> category,
  Value<TaskPriority> priority,
  Value<LocalDate?> dueDate,
  Value<String?> assignedPersonId,
  Value<ListItemSource?> sourceType,
  Value<String?> sourceId,
  Value<int> rowid,
});
typedef $$ListItemsTableUpdateCompanionBuilder = ListItemsCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String> listId,
  Value<String> name,
  Value<String?> quantity,
  Value<bool> checked,
  Value<String?> notes,
  Value<double> sortOrder,
  Value<String?> unit,
  Value<String?> category,
  Value<TaskPriority> priority,
  Value<LocalDate?> dueDate,
  Value<String?> assignedPersonId,
  Value<ListItemSource?> sourceType,
  Value<String?> sourceId,
  Value<int> rowid,
});

class $$ListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TaskPriority, TaskPriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get dueDate =>
      $composableBuilder(
        column: $table.dueDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get assignedPersonId => $composableBuilder(
    column: $table.assignedPersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ListItemSource?, ListItemSource, String>
  get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignedPersonId => $composableBuilder(
    column: $table.assignedPersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get listId =>
      $composableBuilder(column: $table.listId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TaskPriority, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get assignedPersonId => $composableBuilder(
    column: $table.assignedPersonId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ListItemSource?, String> get sourceType =>
      $composableBuilder(
        column: $table.sourceType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $$ListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListItemsTable,
          ListItemRecord,
          $$ListItemsTableFilterComposer,
          $$ListItemsTableOrderingComposer,
          $$ListItemsTableAnnotationComposer,
          $$ListItemsTableCreateCompanionBuilder,
          $$ListItemsTableUpdateCompanionBuilder,
          (
            ListItemRecord,
            BaseReferences<_$AppDatabase, $ListItemsTable, ListItemRecord>,
          ),
          ListItemRecord,
          PrefetchHooks Function()
        > {
  $$ListItemsTableTableManager(_$AppDatabase db, $ListItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> listId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> quantity = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<TaskPriority> priority = const Value.absent(),
                Value<LocalDate?> dueDate = const Value.absent(),
                Value<String?> assignedPersonId = const Value.absent(),
                Value<ListItemSource?> sourceType = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                listId: listId,
                name: name,
                quantity: quantity,
                checked: checked,
                notes: notes,
                sortOrder: sortOrder,
                unit: unit,
                category: category,
                priority: priority,
                dueDate: dueDate,
                assignedPersonId: assignedPersonId,
                sourceType: sourceType,
                sourceId: sourceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String listId,
                required String name,
                Value<String?> quantity = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<TaskPriority> priority = const Value.absent(),
                Value<LocalDate?> dueDate = const Value.absent(),
                Value<String?> assignedPersonId = const Value.absent(),
                Value<ListItemSource?> sourceType = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                listId: listId,
                name: name,
                quantity: quantity,
                checked: checked,
                notes: notes,
                sortOrder: sortOrder,
                unit: unit,
                category: category,
                priority: priority,
                dueDate: dueDate,
                assignedPersonId: assignedPersonId,
                sourceType: sourceType,
                sourceId: sourceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListItemsTable, ListItemRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ListItemsTable,
                    ListItemRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListItemsTable,
      ListItemRecord,
      $$ListItemsTableFilterComposer,
      $$ListItemsTableOrderingComposer,
      $$ListItemsTableAnnotationComposer,
      $$ListItemsTableCreateCompanionBuilder,
      $$ListItemsTableUpdateCompanionBuilder,
      (
        ListItemRecord,
        BaseReferences<_$AppDatabase, $ListItemsTable, ListItemRecord>,
      ),
      ListItemRecord,
      PrefetchHooks Function()
    >;
typedef $$WeeklyPlansTableCreateCompanionBuilder =
    WeeklyPlansCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required LocalDate weekStart,
      Value<List<WeeklyPriority>> topPriorities,
      Value<String?> focus,
      Value<String?> notes,
      Value<String?> reflection,
      Value<int> rowid,
    });
typedef $$WeeklyPlansTableUpdateCompanionBuilder =
    WeeklyPlansCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<LocalDate> weekStart,
      Value<List<WeeklyPriority>> topPriorities,
      Value<String?> focus,
      Value<String?> notes,
      Value<String?> reflection,
      Value<int> rowid,
    });

class $$WeeklyPlansTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklyPlansTable> {
  $$WeeklyPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get weekStart =>
      $composableBuilder(
        column: $table.weekStart,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<
    List<WeeklyPriority>,
    List<WeeklyPriority>,
    String
  >
  get topPriorities => $composableBuilder(
    column: $table.topPriorities,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reflection => $composableBuilder(
    column: $table.reflection,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeklyPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklyPlansTable> {
  $$WeeklyPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topPriorities => $composableBuilder(
    column: $table.topPriorities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reflection => $composableBuilder(
    column: $table.reflection,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeklyPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklyPlansTable> {
  $$WeeklyPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<WeeklyPriority>, String>
  get topPriorities => $composableBuilder(
    column: $table.topPriorities,
    builder: (column) => column,
  );

  GeneratedColumn<String> get focus =>
      $composableBuilder(column: $table.focus, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get reflection => $composableBuilder(
    column: $table.reflection,
    builder: (column) => column,
  );
}

class $$WeeklyPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeklyPlansTable,
          WeeklyPlanRecord,
          $$WeeklyPlansTableFilterComposer,
          $$WeeklyPlansTableOrderingComposer,
          $$WeeklyPlansTableAnnotationComposer,
          $$WeeklyPlansTableCreateCompanionBuilder,
          $$WeeklyPlansTableUpdateCompanionBuilder,
          (
            WeeklyPlanRecord,
            BaseReferences<_$AppDatabase, $WeeklyPlansTable, WeeklyPlanRecord>,
          ),
          WeeklyPlanRecord,
          PrefetchHooks Function()
        > {
  $$WeeklyPlansTableTableManager(_$AppDatabase db, $WeeklyPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklyPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklyPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklyPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<LocalDate> weekStart = const Value.absent(),
                Value<List<WeeklyPriority>> topPriorities =
                    const Value.absent(),
                Value<String?> focus = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> reflection = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyPlansCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                weekStart: weekStart,
                topPriorities: topPriorities,
                focus: focus,
                notes: notes,
                reflection: reflection,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required LocalDate weekStart,
                Value<List<WeeklyPriority>> topPriorities =
                    const Value.absent(),
                Value<String?> focus = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> reflection = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyPlansCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                weekStart: weekStart,
                topPriorities: topPriorities,
                focus: focus,
                notes: notes,
                reflection: reflection,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeeklyPlansTable, WeeklyPlanRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WeeklyPlansTable,
                    WeeklyPlanRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeklyPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeklyPlansTable,
      WeeklyPlanRecord,
      $$WeeklyPlansTableFilterComposer,
      $$WeeklyPlansTableOrderingComposer,
      $$WeeklyPlansTableAnnotationComposer,
      $$WeeklyPlansTableCreateCompanionBuilder,
      $$WeeklyPlansTableUpdateCompanionBuilder,
      (
        WeeklyPlanRecord,
        BaseReferences<_$AppDatabase, $WeeklyPlansTable, WeeklyPlanRecord>,
      ),
      WeeklyPlanRecord,
      PrefetchHooks Function()
    >;
typedef $$DailyNotesTableCreateCompanionBuilder = DailyNotesCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  required LocalDate date,
  Value<String?> intention,
  Value<String?> notes,
  Value<List<String>> tomorrowReminders,
  Value<int> rowid,
});
typedef $$DailyNotesTableUpdateCompanionBuilder = DailyNotesCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<LocalDate> date,
  Value<String?> intention,
  Value<String?> notes,
  Value<List<String>> tomorrowReminders,
  Value<int> rowid,
});

class $$DailyNotesTableFilterComposer
    extends Composer<_$AppDatabase, $DailyNotesTable> {
  $$DailyNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get intention => $composableBuilder(
    column: $table.intention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get tomorrowReminders => $composableBuilder(
    column: $table.tomorrowReminders,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$DailyNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyNotesTable> {
  $$DailyNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intention => $composableBuilder(
    column: $table.intention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tomorrowReminders => $composableBuilder(
    column: $table.tomorrowReminders,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyNotesTable> {
  $$DailyNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get intention =>
      $composableBuilder(column: $table.intention, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String>
  get tomorrowReminders => $composableBuilder(
    column: $table.tomorrowReminders,
    builder: (column) => column,
  );
}

class $$DailyNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyNotesTable,
          DailyNoteRecord,
          $$DailyNotesTableFilterComposer,
          $$DailyNotesTableOrderingComposer,
          $$DailyNotesTableAnnotationComposer,
          $$DailyNotesTableCreateCompanionBuilder,
          $$DailyNotesTableUpdateCompanionBuilder,
          (
            DailyNoteRecord,
            BaseReferences<_$AppDatabase, $DailyNotesTable, DailyNoteRecord>,
          ),
          DailyNoteRecord,
          PrefetchHooks Function()
        > {
  $$DailyNotesTableTableManager(_$AppDatabase db, $DailyNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<String?> intention = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<List<String>> tomorrowReminders = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyNotesCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                date: date,
                intention: intention,
                notes: notes,
                tomorrowReminders: tomorrowReminders,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required LocalDate date,
                Value<String?> intention = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<List<String>> tomorrowReminders = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyNotesCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                date: date,
                intention: intention,
                notes: notes,
                tomorrowReminders: tomorrowReminders,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyNotesTable, DailyNoteRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyNotesTable,
                    DailyNoteRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyNotesTable,
      DailyNoteRecord,
      $$DailyNotesTableFilterComposer,
      $$DailyNotesTableOrderingComposer,
      $$DailyNotesTableAnnotationComposer,
      $$DailyNotesTableCreateCompanionBuilder,
      $$DailyNotesTableUpdateCompanionBuilder,
      (
        DailyNoteRecord,
        BaseReferences<_$AppDatabase, $DailyNotesTable, DailyNoteRecord>,
      ),
      DailyNoteRecord,
      PrefetchHooks Function()
    >;
typedef $$NoteAttachmentsTableCreateCompanionBuilder =
    NoteAttachmentsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String noteId,
      required String name,
      Value<String?> mimeType,
      Value<int?> size,
      Value<String> file,
      Value<int> rowid,
    });
typedef $$NoteAttachmentsTableUpdateCompanionBuilder =
    NoteAttachmentsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> noteId,
      Value<String> name,
      Value<String?> mimeType,
      Value<int?> size,
      Value<String> file,
      Value<int> rowid,
    });

class $$NoteAttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteAttachmentsTable> {
  $$NoteAttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteAttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteAttachmentsTable> {
  $$NoteAttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteAttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteAttachmentsTable> {
  $$NoteAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);
}

class $$NoteAttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteAttachmentsTable,
          NoteAttachmentRecord,
          $$NoteAttachmentsTableFilterComposer,
          $$NoteAttachmentsTableOrderingComposer,
          $$NoteAttachmentsTableAnnotationComposer,
          $$NoteAttachmentsTableCreateCompanionBuilder,
          $$NoteAttachmentsTableUpdateCompanionBuilder,
          (
            NoteAttachmentRecord,
            BaseReferences<
              _$AppDatabase,
              $NoteAttachmentsTable,
              NoteAttachmentRecord
            >,
          ),
          NoteAttachmentRecord,
          PrefetchHooks Function()
        > {
  $$NoteAttachmentsTableTableManager(
    _$AppDatabase db,
    $NoteAttachmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteAttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteAttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteAttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteAttachmentsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                noteId: noteId,
                name: name,
                mimeType: mimeType,
                size: size,
                file: file,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String noteId,
                required String name,
                Value<String?> mimeType = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteAttachmentsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                noteId: noteId,
                name: name,
                mimeType: mimeType,
                size: size,
                file: file,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteAttachmentsTable, NoteAttachmentRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $NoteAttachmentsTable,
                    NoteAttachmentRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteAttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteAttachmentsTable,
      NoteAttachmentRecord,
      $$NoteAttachmentsTableFilterComposer,
      $$NoteAttachmentsTableOrderingComposer,
      $$NoteAttachmentsTableAnnotationComposer,
      $$NoteAttachmentsTableCreateCompanionBuilder,
      $$NoteAttachmentsTableUpdateCompanionBuilder,
      (
        NoteAttachmentRecord,
        BaseReferences<
          _$AppDatabase,
          $NoteAttachmentsTable,
          NoteAttachmentRecord
        >,
      ),
      NoteAttachmentRecord,
      PrefetchHooks Function()
    >;
typedef $$FamilyMembersTableCreateCompanionBuilder =
    FamilyMembersCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String name,
      Value<String?> nickname,
      Value<String> photo,
      Value<LocalDate?> birthday,
      Value<bool> showAge,
      Value<String?> grade,
      Value<String?> school,
      Value<String?> color,
      Value<List<String>> activities,
      Value<String?> interests,
      Value<List<FamilyContact>> contacts,
      Value<String?> notes,
      Value<double> sortOrder,
      Value<Set<DashboardField>?> dashboardFields,
      Value<int?> birthdayReminder,
      Value<SchoolInfo?> schoolInfo,
      Value<int> rowid,
    });
typedef $$FamilyMembersTableUpdateCompanionBuilder =
    FamilyMembersCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> name,
      Value<String?> nickname,
      Value<String> photo,
      Value<LocalDate?> birthday,
      Value<bool> showAge,
      Value<String?> grade,
      Value<String?> school,
      Value<String?> color,
      Value<List<String>> activities,
      Value<String?> interests,
      Value<List<FamilyContact>> contacts,
      Value<String?> notes,
      Value<double> sortOrder,
      Value<Set<DashboardField>?> dashboardFields,
      Value<int?> birthdayReminder,
      Value<SchoolInfo?> schoolInfo,
      Value<int> rowid,
    });

class $$FamilyMembersTableFilterComposer
    extends Composer<_$AppDatabase, $FamilyMembersTable> {
  $$FamilyMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get birthday =>
      $composableBuilder(
        column: $table.birthday,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get showAge => $composableBuilder(
    column: $table.showAge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get school => $composableBuilder(
    column: $table.school,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get activities => $composableBuilder(
    column: $table.activities,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get interests => $composableBuilder(
    column: $table.interests,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<FamilyContact>,
    List<FamilyContact>,
    String
  >
  get contacts => $composableBuilder(
    column: $table.contacts,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Set<DashboardField>?,
    Set<DashboardField>,
    String
  >
  get dashboardFields => $composableBuilder(
    column: $table.dashboardFields,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get birthdayReminder => $composableBuilder(
    column: $table.birthdayReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SchoolInfo?, SchoolInfo, String>
  get schoolInfo => $composableBuilder(
    column: $table.schoolInfo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$FamilyMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $FamilyMembersTable> {
  $$FamilyMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthday => $composableBuilder(
    column: $table.birthday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showAge => $composableBuilder(
    column: $table.showAge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get school => $composableBuilder(
    column: $table.school,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activities => $composableBuilder(
    column: $table.activities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interests => $composableBuilder(
    column: $table.interests,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contacts => $composableBuilder(
    column: $table.contacts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dashboardFields => $composableBuilder(
    column: $table.dashboardFields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get birthdayReminder => $composableBuilder(
    column: $table.birthdayReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolInfo => $composableBuilder(
    column: $table.schoolInfo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamilyMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamilyMembersTable> {
  $$FamilyMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get birthday =>
      $composableBuilder(column: $table.birthday, builder: (column) => column);

  GeneratedColumn<bool> get showAge =>
      $composableBuilder(column: $table.showAge, builder: (column) => column);

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<String> get school =>
      $composableBuilder(column: $table.school, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get activities =>
      $composableBuilder(
        column: $table.activities,
        builder: (column) => column,
      );

  GeneratedColumn<String> get interests =>
      $composableBuilder(column: $table.interests, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<FamilyContact>, String> get contacts =>
      $composableBuilder(column: $table.contacts, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<DashboardField>?, String>
  get dashboardFields => $composableBuilder(
    column: $table.dashboardFields,
    builder: (column) => column,
  );

  GeneratedColumn<int> get birthdayReminder => $composableBuilder(
    column: $table.birthdayReminder,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SchoolInfo?, String> get schoolInfo =>
      $composableBuilder(
        column: $table.schoolInfo,
        builder: (column) => column,
      );
}

class $$FamilyMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamilyMembersTable,
          FamilyMemberRecord,
          $$FamilyMembersTableFilterComposer,
          $$FamilyMembersTableOrderingComposer,
          $$FamilyMembersTableAnnotationComposer,
          $$FamilyMembersTableCreateCompanionBuilder,
          $$FamilyMembersTableUpdateCompanionBuilder,
          (
            FamilyMemberRecord,
            BaseReferences<
              _$AppDatabase,
              $FamilyMembersTable,
              FamilyMemberRecord
            >,
          ),
          FamilyMemberRecord,
          PrefetchHooks Function()
        > {
  $$FamilyMembersTableTableManager(_$AppDatabase db, $FamilyMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilyMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nickname = const Value.absent(),
                Value<String> photo = const Value.absent(),
                Value<LocalDate?> birthday = const Value.absent(),
                Value<bool> showAge = const Value.absent(),
                Value<String?> grade = const Value.absent(),
                Value<String?> school = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<List<String>> activities = const Value.absent(),
                Value<String?> interests = const Value.absent(),
                Value<List<FamilyContact>> contacts = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<Set<DashboardField>?> dashboardFields =
                    const Value.absent(),
                Value<int?> birthdayReminder = const Value.absent(),
                Value<SchoolInfo?> schoolInfo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyMembersCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                nickname: nickname,
                photo: photo,
                birthday: birthday,
                showAge: showAge,
                grade: grade,
                school: school,
                color: color,
                activities: activities,
                interests: interests,
                contacts: contacts,
                notes: notes,
                sortOrder: sortOrder,
                dashboardFields: dashboardFields,
                birthdayReminder: birthdayReminder,
                schoolInfo: schoolInfo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String name,
                Value<String?> nickname = const Value.absent(),
                Value<String> photo = const Value.absent(),
                Value<LocalDate?> birthday = const Value.absent(),
                Value<bool> showAge = const Value.absent(),
                Value<String?> grade = const Value.absent(),
                Value<String?> school = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<List<String>> activities = const Value.absent(),
                Value<String?> interests = const Value.absent(),
                Value<List<FamilyContact>> contacts = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<Set<DashboardField>?> dashboardFields =
                    const Value.absent(),
                Value<int?> birthdayReminder = const Value.absent(),
                Value<SchoolInfo?> schoolInfo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyMembersCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                nickname: nickname,
                photo: photo,
                birthday: birthday,
                showAge: showAge,
                grade: grade,
                school: school,
                color: color,
                activities: activities,
                interests: interests,
                contacts: contacts,
                notes: notes,
                sortOrder: sortOrder,
                dashboardFields: dashboardFields,
                birthdayReminder: birthdayReminder,
                schoolInfo: schoolInfo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilyMembersTable, FamilyMemberRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FamilyMembersTable,
                    FamilyMemberRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamilyMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamilyMembersTable,
      FamilyMemberRecord,
      $$FamilyMembersTableFilterComposer,
      $$FamilyMembersTableOrderingComposer,
      $$FamilyMembersTableAnnotationComposer,
      $$FamilyMembersTableCreateCompanionBuilder,
      $$FamilyMembersTableUpdateCompanionBuilder,
      (
        FamilyMemberRecord,
        BaseReferences<_$AppDatabase, $FamilyMembersTable, FamilyMemberRecord>,
      ),
      FamilyMemberRecord,
      PrefetchHooks Function()
    >;
typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  required String id,
  required String owner,
  Value<bool> deleted,
  required DateTime clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String?> personId,
  required String name,
  required LocalDate seasonStart,
  required LocalDate seasonEnd,
  Value<List<ScheduleSlot>> schedule,
  Value<String?> location,
  Value<FamilyContact?> coach,
  Value<String?> notes,
  Value<String?> category,
  Value<List<int>> reminderMinutes,
  Value<String?> packingListId,
  Value<int> rowid,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<String> id,
  Value<String> owner,
  Value<bool> deleted,
  Value<DateTime> clientUpdated,
  Value<DateTime?> serverUpdated,
  Value<SyncState> syncState,
  Value<String?> personId,
  Value<String> name,
  Value<LocalDate> seasonStart,
  Value<LocalDate> seasonEnd,
  Value<List<ScheduleSlot>> schedule,
  Value<String?> location,
  Value<FamilyContact?> coach,
  Value<String?> notes,
  Value<String?> category,
  Value<List<int>> reminderMinutes,
  Value<String?> packingListId,
  Value<int> rowid,
});

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String>
  get seasonStart => $composableBuilder(
    column: $table.seasonStart,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get seasonEnd =>
      $composableBuilder(
        column: $table.seasonEnd,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<ScheduleSlot>, List<ScheduleSlot>, String>
  get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FamilyContact?, FamilyContact, String>
  get coach => $composableBuilder(
    column: $table.coach,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get packingListId => $composableBuilder(
    column: $table.packingListId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seasonStart => $composableBuilder(
    column: $table.seasonStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seasonEnd => $composableBuilder(
    column: $table.seasonEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coach => $composableBuilder(
    column: $table.coach,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packingListId => $composableBuilder(
    column: $table.packingListId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get seasonStart =>
      $composableBuilder(
        column: $table.seasonStart,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<LocalDate, String> get seasonEnd =>
      $composableBuilder(column: $table.seasonEnd, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<ScheduleSlot>, String> get schedule =>
      $composableBuilder(column: $table.schedule, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FamilyContact?, String> get coach =>
      $composableBuilder(column: $table.coach, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get reminderMinutes =>
      $composableBuilder(
        column: $table.reminderMinutes,
        builder: (column) => column,
      );

  GeneratedColumn<String> get packingListId => $composableBuilder(
    column: $table.packingListId,
    builder: (column) => column,
  );
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          ActivityRecord,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (
            ActivityRecord,
            BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRecord>,
          ),
          ActivityRecord,
          PrefetchHooks Function()
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<LocalDate> seasonStart = const Value.absent(),
                Value<LocalDate> seasonEnd = const Value.absent(),
                Value<List<ScheduleSlot>> schedule = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<FamilyContact?> coach = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<List<int>> reminderMinutes = const Value.absent(),
                Value<String?> packingListId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                personId: personId,
                name: name,
                seasonStart: seasonStart,
                seasonEnd: seasonEnd,
                schedule: schedule,
                location: location,
                coach: coach,
                notes: notes,
                category: category,
                reminderMinutes: reminderMinutes,
                packingListId: packingListId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                required String name,
                required LocalDate seasonStart,
                required LocalDate seasonEnd,
                Value<List<ScheduleSlot>> schedule = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<FamilyContact?> coach = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<List<int>> reminderMinutes = const Value.absent(),
                Value<String?> packingListId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                personId: personId,
                name: name,
                seasonStart: seasonStart,
                seasonEnd: seasonEnd,
                schedule: schedule,
                location: location,
                coach: coach,
                notes: notes,
                category: category,
                reminderMinutes: reminderMinutes,
                packingListId: packingListId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, ActivityRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ActivitiesTable,
                    ActivityRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      ActivityRecord,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (
        ActivityRecord,
        BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRecord>,
      ),
      ActivityRecord,
      PrefetchHooks Function()
    >;
typedef $$HomeProjectsTableCreateCompanionBuilder =
    HomeProjectsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String name,
      Value<String?> area,
      Value<String?> description,
      Value<TaskPriority> priority,
      Value<int?> budgetCents,
      Value<LocalDate?> startDate,
      Value<LocalDate?> targetDate,
      Value<ProjectStatus> status,
      Value<String?> notes,
      Value<String?> materialsListId,
      Value<double> sortOrder,
      Value<int> rowid,
    });
typedef $$HomeProjectsTableUpdateCompanionBuilder =
    HomeProjectsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> name,
      Value<String?> area,
      Value<String?> description,
      Value<TaskPriority> priority,
      Value<int?> budgetCents,
      Value<LocalDate?> startDate,
      Value<LocalDate?> targetDate,
      Value<ProjectStatus> status,
      Value<String?> notes,
      Value<String?> materialsListId,
      Value<double> sortOrder,
      Value<int> rowid,
    });

class $$HomeProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $HomeProjectsTable> {
  $$HomeProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TaskPriority, TaskPriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get budgetCents => $composableBuilder(
    column: $table.budgetCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get startDate =>
      $composableBuilder(
        column: $table.startDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ProjectStatus, ProjectStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialsListId => $composableBuilder(
    column: $table.materialsListId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HomeProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $HomeProjectsTable> {
  $$HomeProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get budgetCents => $composableBuilder(
    column: $table.budgetCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialsListId => $composableBuilder(
    column: $table.materialsListId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HomeProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HomeProjectsTable> {
  $$HomeProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TaskPriority, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get budgetCents => $composableBuilder(
    column: $table.budgetCents,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get targetDate =>
      $composableBuilder(
        column: $table.targetDate,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ProjectStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get materialsListId => $composableBuilder(
    column: $table.materialsListId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$HomeProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HomeProjectsTable,
          HomeProjectRecord,
          $$HomeProjectsTableFilterComposer,
          $$HomeProjectsTableOrderingComposer,
          $$HomeProjectsTableAnnotationComposer,
          $$HomeProjectsTableCreateCompanionBuilder,
          $$HomeProjectsTableUpdateCompanionBuilder,
          (
            HomeProjectRecord,
            BaseReferences<
              _$AppDatabase,
              $HomeProjectsTable,
              HomeProjectRecord
            >,
          ),
          HomeProjectRecord,
          PrefetchHooks Function()
        > {
  $$HomeProjectsTableTableManager(_$AppDatabase db, $HomeProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HomeProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HomeProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HomeProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> area = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<TaskPriority> priority = const Value.absent(),
                Value<int?> budgetCents = const Value.absent(),
                Value<LocalDate?> startDate = const Value.absent(),
                Value<LocalDate?> targetDate = const Value.absent(),
                Value<ProjectStatus> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> materialsListId = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HomeProjectsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                area: area,
                description: description,
                priority: priority,
                budgetCents: budgetCents,
                startDate: startDate,
                targetDate: targetDate,
                status: status,
                notes: notes,
                materialsListId: materialsListId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String name,
                Value<String?> area = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<TaskPriority> priority = const Value.absent(),
                Value<int?> budgetCents = const Value.absent(),
                Value<LocalDate?> startDate = const Value.absent(),
                Value<LocalDate?> targetDate = const Value.absent(),
                Value<ProjectStatus> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> materialsListId = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HomeProjectsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                area: area,
                description: description,
                priority: priority,
                budgetCents: budgetCents,
                startDate: startDate,
                targetDate: targetDate,
                status: status,
                notes: notes,
                materialsListId: materialsListId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HomeProjectsTable, HomeProjectRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HomeProjectsTable,
                    HomeProjectRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HomeProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HomeProjectsTable,
      HomeProjectRecord,
      $$HomeProjectsTableFilterComposer,
      $$HomeProjectsTableOrderingComposer,
      $$HomeProjectsTableAnnotationComposer,
      $$HomeProjectsTableCreateCompanionBuilder,
      $$HomeProjectsTableUpdateCompanionBuilder,
      (
        HomeProjectRecord,
        BaseReferences<_$AppDatabase, $HomeProjectsTable, HomeProjectRecord>,
      ),
      HomeProjectRecord,
      PrefetchHooks Function()
    >;
typedef $$ProjectPhotosTableCreateCompanionBuilder =
    ProjectPhotosCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String projectId,
      Value<PhotoLabel> label,
      Value<String?> caption,
      required String name,
      Value<String?> mimeType,
      Value<int?> size,
      Value<String> file,
      Value<int> rowid,
    });
typedef $$ProjectPhotosTableUpdateCompanionBuilder =
    ProjectPhotosCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> projectId,
      Value<PhotoLabel> label,
      Value<String?> caption,
      Value<String> name,
      Value<String?> mimeType,
      Value<int?> size,
      Value<String> file,
      Value<int> rowid,
    });

class $$ProjectPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectPhotosTable> {
  $$ProjectPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PhotoLabel, PhotoLabel, String> get label =>
      $composableBuilder(
        column: $table.label,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectPhotosTable> {
  $$ProjectPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectPhotosTable> {
  $$ProjectPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PhotoLabel, String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);
}

class $$ProjectPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectPhotosTable,
          ProjectPhotoRecord,
          $$ProjectPhotosTableFilterComposer,
          $$ProjectPhotosTableOrderingComposer,
          $$ProjectPhotosTableAnnotationComposer,
          $$ProjectPhotosTableCreateCompanionBuilder,
          $$ProjectPhotosTableUpdateCompanionBuilder,
          (
            ProjectPhotoRecord,
            BaseReferences<
              _$AppDatabase,
              $ProjectPhotosTable,
              ProjectPhotoRecord
            >,
          ),
          ProjectPhotoRecord,
          PrefetchHooks Function()
        > {
  $$ProjectPhotosTableTableManager(_$AppDatabase db, $ProjectPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<PhotoLabel> label = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectPhotosCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                projectId: projectId,
                label: label,
                caption: caption,
                name: name,
                mimeType: mimeType,
                size: size,
                file: file,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String projectId,
                Value<PhotoLabel> label = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                required String name,
                Value<String?> mimeType = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectPhotosCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                projectId: projectId,
                label: label,
                caption: caption,
                name: name,
                mimeType: mimeType,
                size: size,
                file: file,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectPhotosTable, ProjectPhotoRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProjectPhotosTable,
                    ProjectPhotoRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectPhotosTable,
      ProjectPhotoRecord,
      $$ProjectPhotosTableFilterComposer,
      $$ProjectPhotosTableOrderingComposer,
      $$ProjectPhotosTableAnnotationComposer,
      $$ProjectPhotosTableCreateCompanionBuilder,
      $$ProjectPhotosTableUpdateCompanionBuilder,
      (
        ProjectPhotoRecord,
        BaseReferences<_$AppDatabase, $ProjectPhotosTable, ProjectPhotoRecord>,
      ),
      ProjectPhotoRecord,
      PrefetchHooks Function()
    >;
typedef $$MaintenanceItemsTableCreateCompanionBuilder =
    MaintenanceItemsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String name,
      Value<int> intervalCount,
      Value<IntervalUnit> intervalUnit,
      Value<LocalDate?> lastCompleted,
      Value<LocalDate?> nextDue,
      Value<String?> providerName,
      Value<String?> providerPhone,
      Value<String?> notes,
      Value<String?> starterKey,
      Value<int> rowid,
    });
typedef $$MaintenanceItemsTableUpdateCompanionBuilder =
    MaintenanceItemsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> name,
      Value<int> intervalCount,
      Value<IntervalUnit> intervalUnit,
      Value<LocalDate?> lastCompleted,
      Value<LocalDate?> nextDue,
      Value<String?> providerName,
      Value<String?> providerPhone,
      Value<String?> notes,
      Value<String?> starterKey,
      Value<int> rowid,
    });

class $$MaintenanceItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceItemsTable> {
  $$MaintenanceItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalCount => $composableBuilder(
    column: $table.intervalCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<IntervalUnit, IntervalUnit, String>
  get intervalUnit => $composableBuilder(
    column: $table.intervalUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get lastCompleted => $composableBuilder(
    column: $table.lastCompleted,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get nextDue =>
      $composableBuilder(
        column: $table.nextDue,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerPhone => $composableBuilder(
    column: $table.providerPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get starterKey => $composableBuilder(
    column: $table.starterKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MaintenanceItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceItemsTable> {
  $$MaintenanceItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalCount => $composableBuilder(
    column: $table.intervalCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervalUnit => $composableBuilder(
    column: $table.intervalUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCompleted => $composableBuilder(
    column: $table.lastCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextDue => $composableBuilder(
    column: $table.nextDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerPhone => $composableBuilder(
    column: $table.providerPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get starterKey => $composableBuilder(
    column: $table.starterKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MaintenanceItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceItemsTable> {
  $$MaintenanceItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get intervalCount => $composableBuilder(
    column: $table.intervalCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<IntervalUnit, String> get intervalUnit =>
      $composableBuilder(
        column: $table.intervalUnit,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get lastCompleted =>
      $composableBuilder(
        column: $table.lastCompleted,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get nextDue =>
      $composableBuilder(column: $table.nextDue, builder: (column) => column);

  GeneratedColumn<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerPhone => $composableBuilder(
    column: $table.providerPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get starterKey => $composableBuilder(
    column: $table.starterKey,
    builder: (column) => column,
  );
}

class $$MaintenanceItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaintenanceItemsTable,
          MaintenanceItemRecord,
          $$MaintenanceItemsTableFilterComposer,
          $$MaintenanceItemsTableOrderingComposer,
          $$MaintenanceItemsTableAnnotationComposer,
          $$MaintenanceItemsTableCreateCompanionBuilder,
          $$MaintenanceItemsTableUpdateCompanionBuilder,
          (
            MaintenanceItemRecord,
            BaseReferences<
              _$AppDatabase,
              $MaintenanceItemsTable,
              MaintenanceItemRecord
            >,
          ),
          MaintenanceItemRecord,
          PrefetchHooks Function()
        > {
  $$MaintenanceItemsTableTableManager(
    _$AppDatabase db,
    $MaintenanceItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> intervalCount = const Value.absent(),
                Value<IntervalUnit> intervalUnit = const Value.absent(),
                Value<LocalDate?> lastCompleted = const Value.absent(),
                Value<LocalDate?> nextDue = const Value.absent(),
                Value<String?> providerName = const Value.absent(),
                Value<String?> providerPhone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> starterKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceItemsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                intervalCount: intervalCount,
                intervalUnit: intervalUnit,
                lastCompleted: lastCompleted,
                nextDue: nextDue,
                providerName: providerName,
                providerPhone: providerPhone,
                notes: notes,
                starterKey: starterKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String name,
                Value<int> intervalCount = const Value.absent(),
                Value<IntervalUnit> intervalUnit = const Value.absent(),
                Value<LocalDate?> lastCompleted = const Value.absent(),
                Value<LocalDate?> nextDue = const Value.absent(),
                Value<String?> providerName = const Value.absent(),
                Value<String?> providerPhone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> starterKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceItemsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                name: name,
                intervalCount: intervalCount,
                intervalUnit: intervalUnit,
                lastCompleted: lastCompleted,
                nextDue: nextDue,
                providerName: providerName,
                providerPhone: providerPhone,
                notes: notes,
                starterKey: starterKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaintenanceItemsTable, MaintenanceItemRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $MaintenanceItemsTable,
                    MaintenanceItemRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MaintenanceItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaintenanceItemsTable,
      MaintenanceItemRecord,
      $$MaintenanceItemsTableFilterComposer,
      $$MaintenanceItemsTableOrderingComposer,
      $$MaintenanceItemsTableAnnotationComposer,
      $$MaintenanceItemsTableCreateCompanionBuilder,
      $$MaintenanceItemsTableUpdateCompanionBuilder,
      (
        MaintenanceItemRecord,
        BaseReferences<
          _$AppDatabase,
          $MaintenanceItemsTable,
          MaintenanceItemRecord
        >,
      ),
      MaintenanceItemRecord,
      PrefetchHooks Function()
    >;
typedef $$MaintenanceLogsTableCreateCompanionBuilder =
    MaintenanceLogsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String itemId,
      required LocalDate date,
      Value<int?> costCents,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$MaintenanceLogsTableUpdateCompanionBuilder =
    MaintenanceLogsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> itemId,
      Value<LocalDate> date,
      Value<int?> costCents,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$MaintenanceLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceLogsTable> {
  $$MaintenanceLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MaintenanceLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceLogsTable> {
  $$MaintenanceLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MaintenanceLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceLogsTable> {
  $$MaintenanceLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get costCents =>
      $composableBuilder(column: $table.costCents, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$MaintenanceLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaintenanceLogsTable,
          MaintenanceLogRecord,
          $$MaintenanceLogsTableFilterComposer,
          $$MaintenanceLogsTableOrderingComposer,
          $$MaintenanceLogsTableAnnotationComposer,
          $$MaintenanceLogsTableCreateCompanionBuilder,
          $$MaintenanceLogsTableUpdateCompanionBuilder,
          (
            MaintenanceLogRecord,
            BaseReferences<
              _$AppDatabase,
              $MaintenanceLogsTable,
              MaintenanceLogRecord
            >,
          ),
          MaintenanceLogRecord,
          PrefetchHooks Function()
        > {
  $$MaintenanceLogsTableTableManager(
    _$AppDatabase db,
    $MaintenanceLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceLogsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                itemId: itemId,
                date: date,
                costCents: costCents,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String itemId,
                required LocalDate date,
                Value<int?> costCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceLogsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                itemId: itemId,
                date: date,
                costCents: costCents,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaintenanceLogsTable, MaintenanceLogRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $MaintenanceLogsTable,
                    MaintenanceLogRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MaintenanceLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaintenanceLogsTable,
      MaintenanceLogRecord,
      $$MaintenanceLogsTableFilterComposer,
      $$MaintenanceLogsTableOrderingComposer,
      $$MaintenanceLogsTableAnnotationComposer,
      $$MaintenanceLogsTableCreateCompanionBuilder,
      $$MaintenanceLogsTableUpdateCompanionBuilder,
      (
        MaintenanceLogRecord,
        BaseReferences<
          _$AppDatabase,
          $MaintenanceLogsTable,
          MaintenanceLogRecord
        >,
      ),
      MaintenanceLogRecord,
      PrefetchHooks Function()
    >;
typedef $$MaintenanceReceiptsTableCreateCompanionBuilder =
    MaintenanceReceiptsCompanion Function({
      required String id,
      required String owner,
      Value<bool> deleted,
      required DateTime clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      required String itemId,
      Value<String?> logId,
      required String name,
      Value<String?> mimeType,
      Value<int?> size,
      Value<String> file,
      Value<int> rowid,
    });
typedef $$MaintenanceReceiptsTableUpdateCompanionBuilder =
    MaintenanceReceiptsCompanion Function({
      Value<String> id,
      Value<String> owner,
      Value<bool> deleted,
      Value<DateTime> clientUpdated,
      Value<DateTime?> serverUpdated,
      Value<SyncState> syncState,
      Value<String> itemId,
      Value<String?> logId,
      Value<String> name,
      Value<String?> mimeType,
      Value<int?> size,
      Value<String> file,
      Value<int> rowid,
    });

class $$MaintenanceReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceReceiptsTable> {
  $$MaintenanceReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState =>
      $composableBuilder(
        column: $table.syncState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logId => $composableBuilder(
    column: $table.logId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MaintenanceReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceReceiptsTable> {
  $$MaintenanceReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logId => $composableBuilder(
    column: $table.logId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MaintenanceReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceReceiptsTable> {
  $$MaintenanceReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdated => $composableBuilder(
    column: $table.clientUpdated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdated => $composableBuilder(
    column: $table.serverUpdated,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get logId =>
      $composableBuilder(column: $table.logId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);
}

class $$MaintenanceReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaintenanceReceiptsTable,
          MaintenanceReceiptRecord,
          $$MaintenanceReceiptsTableFilterComposer,
          $$MaintenanceReceiptsTableOrderingComposer,
          $$MaintenanceReceiptsTableAnnotationComposer,
          $$MaintenanceReceiptsTableCreateCompanionBuilder,
          $$MaintenanceReceiptsTableUpdateCompanionBuilder,
          (
            MaintenanceReceiptRecord,
            BaseReferences<
              _$AppDatabase,
              $MaintenanceReceiptsTable,
              MaintenanceReceiptRecord
            >,
          ),
          MaintenanceReceiptRecord,
          PrefetchHooks Function()
        > {
  $$MaintenanceReceiptsTableTableManager(
    _$AppDatabase db,
    $MaintenanceReceiptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceReceiptsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MaintenanceReceiptsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> clientUpdated = const Value.absent(),
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String?> logId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceReceiptsCompanion(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                itemId: itemId,
                logId: logId,
                name: name,
                mimeType: mimeType,
                size: size,
                file: file,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String owner,
                Value<bool> deleted = const Value.absent(),
                required DateTime clientUpdated,
                Value<DateTime?> serverUpdated = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String itemId,
                Value<String?> logId = const Value.absent(),
                required String name,
                Value<String?> mimeType = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceReceiptsCompanion.insert(
                id: id,
                owner: owner,
                deleted: deleted,
                clientUpdated: clientUpdated,
                serverUpdated: serverUpdated,
                syncState: syncState,
                itemId: itemId,
                logId: logId,
                name: name,
                mimeType: mimeType,
                size: size,
                file: file,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MaintenanceReceiptsTable,
                    MaintenanceReceiptRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MaintenanceReceiptsTable,
                    MaintenanceReceiptRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MaintenanceReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaintenanceReceiptsTable,
      MaintenanceReceiptRecord,
      $$MaintenanceReceiptsTableFilterComposer,
      $$MaintenanceReceiptsTableOrderingComposer,
      $$MaintenanceReceiptsTableAnnotationComposer,
      $$MaintenanceReceiptsTableCreateCompanionBuilder,
      $$MaintenanceReceiptsTableUpdateCompanionBuilder,
      (
        MaintenanceReceiptRecord,
        BaseReferences<
          _$AppDatabase,
          $MaintenanceReceiptsTable,
          MaintenanceReceiptRecord
        >,
      ),
      MaintenanceReceiptRecord,
      PrefetchHooks Function()
    >;
typedef $$FileCacheTableCreateCompanionBuilder = FileCacheCompanion Function({
  required String collection,
  required String recordId,
  required String field,
  required Uint8List bytes,
  Value<int> rowid,
});
typedef $$FileCacheTableUpdateCompanionBuilder = FileCacheCompanion Function({
  Value<String> collection,
  Value<String> recordId,
  Value<String> field,
  Value<Uint8List> bytes,
  Value<int> rowid,
});

class $$FileCacheTableFilterComposer
    extends Composer<_$AppDatabase, $FileCacheTable> {
  $$FileCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FileCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $FileCacheTable> {
  $$FileCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FileCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $FileCacheTable> {
  $$FileCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);
}

class $$FileCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FileCacheTable,
          CachedFile,
          $$FileCacheTableFilterComposer,
          $$FileCacheTableOrderingComposer,
          $$FileCacheTableAnnotationComposer,
          $$FileCacheTableCreateCompanionBuilder,
          $$FileCacheTableUpdateCompanionBuilder,
          (
            CachedFile,
            BaseReferences<_$AppDatabase, $FileCacheTable, CachedFile>,
          ),
          CachedFile,
          PrefetchHooks Function()
        > {
  $$FileCacheTableTableManager(_$AppDatabase db, $FileCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FileCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FileCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FileCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> collection = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> field = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FileCacheCompanion(
                collection: collection,
                recordId: recordId,
                field: field,
                bytes: bytes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String recordId,
                required String field,
                required Uint8List bytes,
                Value<int> rowid = const Value.absent(),
              }) => FileCacheCompanion.insert(
                collection: collection,
                recordId: recordId,
                field: field,
                bytes: bytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FileCacheTable, CachedFile>(table),
                  BaseReferences<_$AppDatabase, $FileCacheTable, CachedFile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FileCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FileCacheTable,
      CachedFile,
      $$FileCacheTableFilterComposer,
      $$FileCacheTableOrderingComposer,
      $$FileCacheTableAnnotationComposer,
      $$FileCacheTableCreateCompanionBuilder,
      $$FileCacheTableUpdateCompanionBuilder,
      (CachedFile, BaseReferences<_$AppDatabase, $FileCacheTable, CachedFile>),
      CachedFile,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String collection,
  required String recordId,
  required DateTime queuedAt,
  Value<int> attempts,
  Value<String?> lastError,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> collection,
  Value<String> recordId,
  Value<DateTime> queuedAt,
  Value<int> attempts,
  Value<String?> lastError,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxEntry,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> collection = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => OutboxCompanion(
                seq: seq,
                collection: collection,
                recordId: recordId,
                queuedAt: queuedAt,
                attempts: attempts,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String collection,
                required String recordId,
                required DateTime queuedAt,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => OutboxCompanion.insert(
                seq: seq,
                collection: collection,
                recordId: recordId,
                queuedAt: queuedAt,
                attempts: attempts,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxEntry>(table),
                  BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxEntry,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxEntry, BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$SyncCursorsTableCreateCompanionBuilder =
    SyncCursorsCompanion Function({
      required String collection,
      required String updated,
      required String lastId,
      Value<int> rowid,
    });
typedef $$SyncCursorsTableUpdateCompanionBuilder =
    SyncCursorsCompanion Function({
      Value<String> collection,
      Value<String> updated,
      Value<String> lastId,
      Value<int> rowid,
    });

class $$SyncCursorsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastId => $composableBuilder(
    column: $table.lastId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCursorsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastId => $composableBuilder(
    column: $table.lastId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCursorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updated =>
      $composableBuilder(column: $table.updated, builder: (column) => column);

  GeneratedColumn<String> get lastId =>
      $composableBuilder(column: $table.lastId, builder: (column) => column);
}

class $$SyncCursorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCursorsTable,
          SyncCursorRow,
          $$SyncCursorsTableFilterComposer,
          $$SyncCursorsTableOrderingComposer,
          $$SyncCursorsTableAnnotationComposer,
          $$SyncCursorsTableCreateCompanionBuilder,
          $$SyncCursorsTableUpdateCompanionBuilder,
          (
            SyncCursorRow,
            BaseReferences<_$AppDatabase, $SyncCursorsTable, SyncCursorRow>,
          ),
          SyncCursorRow,
          PrefetchHooks Function()
        > {
  $$SyncCursorsTableTableManager(_$AppDatabase db, $SyncCursorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCursorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> collection = const Value.absent(),
                Value<String> updated = const Value.absent(),
                Value<String> lastId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion(
                collection: collection,
                updated: updated,
                lastId: lastId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String updated,
                required String lastId,
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion.insert(
                collection: collection,
                updated: updated,
                lastId: lastId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncCursorsTable, SyncCursorRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncCursorsTable,
                    SyncCursorRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCursorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCursorsTable,
      SyncCursorRow,
      $$SyncCursorsTableFilterComposer,
      $$SyncCursorsTableOrderingComposer,
      $$SyncCursorsTableAnnotationComposer,
      $$SyncCursorsTableCreateCompanionBuilder,
      $$SyncCursorsTableUpdateCompanionBuilder,
      (
        SyncCursorRow,
        BaseReferences<_$AppDatabase, $SyncCursorsTable, SyncCursorRow>,
      ),
      SyncCursorRow,
      PrefetchHooks Function()
    >;
typedef $$PendingFilesTableCreateCompanionBuilder =
    PendingFilesCompanion Function({
      Value<int> seq,
      required String collection,
      required String recordId,
      required String field,
      required String fileName,
      required Uint8List bytes,
      Value<int> attempts,
      Value<String?> lastError,
    });
typedef $$PendingFilesTableUpdateCompanionBuilder =
    PendingFilesCompanion Function({
      Value<int> seq,
      Value<String> collection,
      Value<String> recordId,
      Value<String> field,
      Value<String> fileName,
      Value<Uint8List> bytes,
      Value<int> attempts,
      Value<String?> lastError,
    });

class $$PendingFilesTableFilterComposer
    extends Composer<_$AppDatabase, $PendingFilesTable> {
  $$PendingFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingFilesTable> {
  $$PendingFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingFilesTable> {
  $$PendingFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$PendingFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingFilesTable,
          PendingFile,
          $$PendingFilesTableFilterComposer,
          $$PendingFilesTableOrderingComposer,
          $$PendingFilesTableAnnotationComposer,
          $$PendingFilesTableCreateCompanionBuilder,
          $$PendingFilesTableUpdateCompanionBuilder,
          (
            PendingFile,
            BaseReferences<_$AppDatabase, $PendingFilesTable, PendingFile>,
          ),
          PendingFile,
          PrefetchHooks Function()
        > {
  $$PendingFilesTableTableManager(_$AppDatabase db, $PendingFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> collection = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> field = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => PendingFilesCompanion(
                seq: seq,
                collection: collection,
                recordId: recordId,
                field: field,
                fileName: fileName,
                bytes: bytes,
                attempts: attempts,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String collection,
                required String recordId,
                required String field,
                required String fileName,
                required Uint8List bytes,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => PendingFilesCompanion.insert(
                seq: seq,
                collection: collection,
                recordId: recordId,
                field: field,
                fileName: fileName,
                bytes: bytes,
                attempts: attempts,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingFilesTable, PendingFile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingFilesTable,
                    PendingFile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingFilesTable,
      PendingFile,
      $$PendingFilesTableFilterComposer,
      $$PendingFilesTableOrderingComposer,
      $$PendingFilesTableAnnotationComposer,
      $$PendingFilesTableCreateCompanionBuilder,
      $$PendingFilesTableUpdateCompanionBuilder,
      (
        PendingFile,
        BaseReferences<_$AppDatabase, $PendingFilesTable, PendingFile>,
      ),
      PendingFile,
      PrefetchHooks Function()
    >;
typedef $$SyncMetaTableCreateCompanionBuilder = SyncMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncMetaTableUpdateCompanionBuilder = SyncMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncMetaTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetaTable,
          SyncMetaEntry,
          $$SyncMetaTableFilterComposer,
          $$SyncMetaTableOrderingComposer,
          $$SyncMetaTableAnnotationComposer,
          $$SyncMetaTableCreateCompanionBuilder,
          $$SyncMetaTableUpdateCompanionBuilder,
          (
            SyncMetaEntry,
            BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaEntry>,
          ),
          SyncMetaEntry,
          PrefetchHooks Function()
        > {
  $$SyncMetaTableTableManager(_$AppDatabase db, $SyncMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SyncMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetaTable, SyncMetaEntry>(table),
                  BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetaTable,
      SyncMetaEntry,
      $$SyncMetaTableFilterComposer,
      $$SyncMetaTableOrderingComposer,
      $$SyncMetaTableAnnotationComposer,
      $$SyncMetaTableCreateCompanionBuilder,
      $$SyncMetaTableUpdateCompanionBuilder,
      (
        SyncMetaEntry,
        BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaEntry>,
      ),
      SyncMetaEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SyncProbeTableTableManager get syncProbe =>
      $$SyncProbeTableTableManager(_db, _db.syncProbe);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TaskTagsTableTableManager get taskTags =>
      $$TaskTagsTableTableManager(_db, _db.taskTags);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$CalendarEventsTableTableManager get calendarEvents =>
      $$CalendarEventsTableTableManager(_db, _db.calendarEvents);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$PlannerListsTableTableManager get plannerLists =>
      $$PlannerListsTableTableManager(_db, _db.plannerLists);
  $$ListItemsTableTableManager get listItems =>
      $$ListItemsTableTableManager(_db, _db.listItems);
  $$WeeklyPlansTableTableManager get weeklyPlans =>
      $$WeeklyPlansTableTableManager(_db, _db.weeklyPlans);
  $$DailyNotesTableTableManager get dailyNotes =>
      $$DailyNotesTableTableManager(_db, _db.dailyNotes);
  $$NoteAttachmentsTableTableManager get noteAttachments =>
      $$NoteAttachmentsTableTableManager(_db, _db.noteAttachments);
  $$FamilyMembersTableTableManager get familyMembers =>
      $$FamilyMembersTableTableManager(_db, _db.familyMembers);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$HomeProjectsTableTableManager get homeProjects =>
      $$HomeProjectsTableTableManager(_db, _db.homeProjects);
  $$ProjectPhotosTableTableManager get projectPhotos =>
      $$ProjectPhotosTableTableManager(_db, _db.projectPhotos);
  $$MaintenanceItemsTableTableManager get maintenanceItems =>
      $$MaintenanceItemsTableTableManager(_db, _db.maintenanceItems);
  $$MaintenanceLogsTableTableManager get maintenanceLogs =>
      $$MaintenanceLogsTableTableManager(_db, _db.maintenanceLogs);
  $$MaintenanceReceiptsTableTableManager get maintenanceReceipts =>
      $$MaintenanceReceiptsTableTableManager(_db, _db.maintenanceReceipts);
  $$FileCacheTableTableManager get fileCache =>
      $$FileCacheTableTableManager(_db, _db.fileCache);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncCursorsTableTableManager get syncCursors =>
      $$SyncCursorsTableTableManager(_db, _db.syncCursors);
  $$PendingFilesTableTableManager get pendingFiles =>
      $$PendingFilesTableTableManager(_db, _db.pendingFiles);
  $$SyncMetaTableTableManager get syncMeta =>
      $$SyncMetaTableTableManager(_db, _db.syncMeta);
}
