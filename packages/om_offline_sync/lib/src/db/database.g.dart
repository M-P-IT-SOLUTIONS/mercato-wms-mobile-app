// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('person'),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    kind,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String displayName;
  final String kind;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const CustomerRow({
    required this.id,
    required this.displayName,
    required this.kind,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      kind: Value(kind),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory CustomerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      kind: serializer.fromJson<String>(json['kind']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'kind': serializer.toJson<String>(kind),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  CustomerRow copyWith({
    String? id,
    String? displayName,
    String? kind,
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => CustomerRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    kind: kind ?? this.kind,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  CustomerRow copyWithCompanion(CustomersCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      kind: data.kind.present ? data.kind.value : this.kind,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('kind: $kind, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, displayName, kind, serverVersion, serverUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.kind == this.kind &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class CustomersCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> kind;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.kind = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String displayName,
    this.kind = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? kind,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (kind != null) 'kind': kind,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? kind,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      kind: kind ?? this.kind,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('kind: $kind, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerCommentsTable extends CustomerComments
    with TableInfo<$CustomerCommentsTable, CustomerCommentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerCommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntitySyncStatus, String>
  syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntitySyncStatus>(
        $CustomerCommentsTable.$convertersyncStatus,
      );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'local_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorUserIdMeta = const VerificationMeta(
    'authorUserId',
  );
  @override
  late final GeneratedColumn<String> authorUserId = GeneratedColumn<String>(
    'author_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    customerId,
    body,
    authorUserId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_comments';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerCommentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('local_updated_at')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['local_updated_at']!,
          _localUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('author_user_id')) {
      context.handle(
        _authorUserIdMeta,
        authorUserId.isAcceptableOrUnknown(
          data['author_user_id']!,
          _authorUserIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerCommentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerCommentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: $CustomerCommentsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}local_updated_at'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      authorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_user_id'],
      ),
    );
  }

  @override
  $CustomerCommentsTable createAlias(String alias) {
    return $CustomerCommentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntitySyncStatus, String, String>
  $convertersyncStatus = const EnumNameConverter<EntitySyncStatus>(
    EntitySyncStatus.values,
  );
}

class CustomerCommentRow extends DataClass
    implements Insertable<CustomerCommentRow> {
  /// Client-generated UUID, identical to the id in Open Mercato.
  final String id;

  /// Opaque version token last confirmed by the server (`null` = never synced).
  final String? serverVersion;
  final EntitySyncStatus syncStatus;

  /// Local tombstone: deleted locally, delete not yet confirmed by the server.
  final bool isDeleted;
  final DateTime? serverUpdatedAt;
  final DateTime localUpdatedAt;
  final String customerId;
  final String body;
  final String? authorUserId;
  const CustomerCommentRow({
    required this.id,
    this.serverVersion,
    required this.syncStatus,
    required this.isDeleted,
    this.serverUpdatedAt,
    required this.localUpdatedAt,
    required this.customerId,
    required this.body,
    this.authorUserId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    {
      map['sync_status'] = Variable<String>(
        $CustomerCommentsTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    map['customer_id'] = Variable<String>(customerId);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || authorUserId != null) {
      map['author_user_id'] = Variable<String>(authorUserId);
    }
    return map;
  }

  CustomerCommentsCompanion toCompanion(bool nullToAbsent) {
    return CustomerCommentsCompanion(
      id: Value(id),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: Value(localUpdatedAt),
      customerId: Value(customerId),
      body: Value(body),
      authorUserId: authorUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(authorUserId),
    );
  }

  factory CustomerCommentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerCommentRow(
      id: serializer.fromJson<String>(json['id']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      syncStatus: $CustomerCommentsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
      customerId: serializer.fromJson<String>(json['customerId']),
      body: serializer.fromJson<String>(json['body']),
      authorUserId: serializer.fromJson<String?>(json['authorUserId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'syncStatus': serializer.toJson<String>(
        $CustomerCommentsTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
      'customerId': serializer.toJson<String>(customerId),
      'body': serializer.toJson<String>(body),
      'authorUserId': serializer.toJson<String?>(authorUserId),
    };
  }

  CustomerCommentRow copyWith({
    String? id,
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? syncStatus,
    bool? isDeleted,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    DateTime? localUpdatedAt,
    String? customerId,
    String? body,
    Value<String?> authorUserId = const Value.absent(),
  }) => CustomerCommentRow(
    id: id ?? this.id,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    isDeleted: isDeleted ?? this.isDeleted,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
    customerId: customerId ?? this.customerId,
    body: body ?? this.body,
    authorUserId: authorUserId.present ? authorUserId.value : this.authorUserId,
  );
  CustomerCommentRow copyWithCompanion(CustomerCommentsCompanion data) {
    return CustomerCommentRow(
      id: data.id.present ? data.id.value : this.id,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      body: data.body.present ? data.body.value : this.body,
      authorUserId: data.authorUserId.present
          ? data.authorUserId.value
          : this.authorUserId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerCommentRow(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('customerId: $customerId, ')
          ..write('body: $body, ')
          ..write('authorUserId: $authorUserId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    customerId,
    body,
    authorUserId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerCommentRow &&
          other.id == this.id &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.customerId == this.customerId &&
          other.body == this.body &&
          other.authorUserId == this.authorUserId);
}

class CustomerCommentsCompanion extends UpdateCompanion<CustomerCommentRow> {
  final Value<String> id;
  final Value<String?> serverVersion;
  final Value<EntitySyncStatus> syncStatus;
  final Value<bool> isDeleted;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<String> customerId;
  final Value<String> body;
  final Value<String?> authorUserId;
  final Value<int> rowid;
  const CustomerCommentsCompanion({
    this.id = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.customerId = const Value.absent(),
    this.body = const Value.absent(),
    this.authorUserId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerCommentsCompanion.insert({
    required String id,
    this.serverVersion = const Value.absent(),
    required EntitySyncStatus syncStatus,
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required DateTime localUpdatedAt,
    required String customerId,
    required String body,
    this.authorUserId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       syncStatus = Value(syncStatus),
       localUpdatedAt = Value(localUpdatedAt),
       customerId = Value(customerId),
       body = Value(body);
  static Insertable<CustomerCommentRow> custom({
    Expression<String>? id,
    Expression<String>? serverVersion,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? customerId,
    Expression<String>? body,
    Expression<String>? authorUserId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (customerId != null) 'customer_id': customerId,
      if (body != null) 'body': body,
      if (authorUserId != null) 'author_user_id': authorUserId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerCommentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? serverVersion,
    Value<EntitySyncStatus>? syncStatus,
    Value<bool>? isDeleted,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime>? localUpdatedAt,
    Value<String>? customerId,
    Value<String>? body,
    Value<String?>? authorUserId,
    Value<int>? rowid,
  }) {
    return CustomerCommentsCompanion(
      id: id ?? this.id,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      customerId: customerId ?? this.customerId,
      body: body ?? this.body,
      authorUserId: authorUserId ?? this.authorUserId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $CustomerCommentsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (authorUserId.present) {
      map['author_user_id'] = Variable<String>(authorUserId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerCommentsCompanion(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('customerId: $customerId, ')
          ..write('body: $body, ')
          ..write('authorUserId: $authorUserId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxOperationsTable extends OutboxOperations
    with TableInfo<$OutboxOperationsTable, OutboxOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxOperationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<OpType, String> opType =
      GeneratedColumn<String>(
        'op_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OpType>($OutboxOperationsTable.$converteropType);
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  payload =
      GeneratedColumn<String>(
        'payload',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, dynamic>>(
        $OutboxOperationsTable.$converterpayload,
      );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<String> baseVersion = GeneratedColumn<String>(
    'base_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxStatus>($OutboxOperationsTable.$converterstatus);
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
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMessageMeta = const VerificationMeta(
    'lastErrorMessage',
  );
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
    'last_error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    opId,
    opType,
    entityType,
    entityId,
    payload,
    baseVersion,
    status,
    attempts,
    nextAttemptAt,
    lastErrorCode,
    lastErrorMessage,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxOperation> instance, {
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
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('last_error_message')) {
      context.handle(
        _lastErrorMessageMeta,
        lastErrorMessage.isAcceptableOrUnknown(
          data['last_error_message']!,
          _lastErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxOperation(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      opType: $OutboxOperationsTable.$converteropType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}op_type'],
        )!,
      ),
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      payload: $OutboxOperationsTable.$converterpayload.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}payload'],
        )!,
      ),
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_version'],
      ),
      status: $OutboxOperationsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      lastErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_message'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OutboxOperationsTable createAlias(String alias) {
    return $OutboxOperationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OpType, String, String> $converteropType =
      const EnumNameConverter<OpType>(OpType.values);
  static TypeConverter<Map<String, dynamic>, String> $converterpayload =
      const JsonMapConverter();
  static JsonTypeConverter2<OutboxStatus, String, String> $converterstatus =
      const EnumNameConverter<OutboxStatus>(OutboxStatus.values);
}

class OutboxOperation extends DataClass implements Insertable<OutboxOperation> {
  /// Global send order (FIFO).
  final int seq;

  /// Idempotency key sent to the server.
  final String opId;
  final OpType opType;
  final String entityType;
  final String entityId;

  /// Full record for `create`, changed fields for `update`, empty for `delete`.
  final Map<String, dynamic> payload;

  /// Version the change was based on.
  final String? baseVersion;
  final OutboxStatus status;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastErrorCode;
  final String? lastErrorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  const OutboxOperation({
    required this.seq,
    required this.opId,
    required this.opType,
    required this.entityType,
    required this.entityId,
    required this.payload,
    this.baseVersion,
    required this.status,
    required this.attempts,
    this.nextAttemptAt,
    this.lastErrorCode,
    this.lastErrorMessage,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['op_id'] = Variable<String>(opId);
    {
      map['op_type'] = Variable<String>(
        $OutboxOperationsTable.$converteropType.toSql(opType),
      );
    }
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    {
      map['payload'] = Variable<String>(
        $OutboxOperationsTable.$converterpayload.toSql(payload),
      );
    }
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<String>(baseVersion);
    }
    {
      map['status'] = Variable<String>(
        $OutboxOperationsTable.$converterstatus.toSql(status),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    if (!nullToAbsent || lastErrorMessage != null) {
      map['last_error_message'] = Variable<String>(lastErrorMessage);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OutboxOperationsCompanion toCompanion(bool nullToAbsent) {
    return OutboxOperationsCompanion(
      seq: Value(seq),
      opId: Value(opId),
      opType: Value(opType),
      entityType: Value(entityType),
      entityId: Value(entityId),
      payload: Value(payload),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      status: Value(status),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      lastErrorMessage: lastErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory OutboxOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxOperation(
      seq: serializer.fromJson<int>(json['seq']),
      opId: serializer.fromJson<String>(json['opId']),
      opType: $OutboxOperationsTable.$converteropType.fromJson(
        serializer.fromJson<String>(json['opType']),
      ),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      payload: serializer.fromJson<Map<String, dynamic>>(json['payload']),
      baseVersion: serializer.fromJson<String?>(json['baseVersion']),
      status: $OutboxOperationsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      lastErrorMessage: serializer.fromJson<String?>(json['lastErrorMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'opId': serializer.toJson<String>(opId),
      'opType': serializer.toJson<String>(
        $OutboxOperationsTable.$converteropType.toJson(opType),
      ),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'payload': serializer.toJson<Map<String, dynamic>>(payload),
      'baseVersion': serializer.toJson<String?>(baseVersion),
      'status': serializer.toJson<String>(
        $OutboxOperationsTable.$converterstatus.toJson(status),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'lastErrorMessage': serializer.toJson<String?>(lastErrorMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OutboxOperation copyWith({
    int? seq,
    String? opId,
    OpType? opType,
    String? entityType,
    String? entityId,
    Map<String, dynamic>? payload,
    Value<String?> baseVersion = const Value.absent(),
    OutboxStatus? status,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    Value<String?> lastErrorMessage = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => OutboxOperation(
    seq: seq ?? this.seq,
    opId: opId ?? this.opId,
    opType: opType ?? this.opType,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    payload: payload ?? this.payload,
    baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    lastErrorMessage: lastErrorMessage.present
        ? lastErrorMessage.value
        : this.lastErrorMessage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OutboxOperation copyWithCompanion(OutboxOperationsCompanion data) {
    return OutboxOperation(
      seq: data.seq.present ? data.seq.value : this.seq,
      opId: data.opId.present ? data.opId.value : this.opId,
      opType: data.opType.present ? data.opType.value : this.opType,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payload: data.payload.present ? data.payload.value : this.payload,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      lastErrorMessage: data.lastErrorMessage.present
          ? data.lastErrorMessage.value
          : this.lastErrorMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOperation(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('opType: $opType, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    opId,
    opType,
    entityType,
    entityId,
    payload,
    baseVersion,
    status,
    attempts,
    nextAttemptAt,
    lastErrorCode,
    lastErrorMessage,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxOperation &&
          other.seq == this.seq &&
          other.opId == this.opId &&
          other.opType == this.opType &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.payload == this.payload &&
          other.baseVersion == this.baseVersion &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastErrorCode == this.lastErrorCode &&
          other.lastErrorMessage == this.lastErrorMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OutboxOperationsCompanion extends UpdateCompanion<OutboxOperation> {
  final Value<int> seq;
  final Value<String> opId;
  final Value<OpType> opType;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<Map<String, dynamic>> payload;
  final Value<String?> baseVersion;
  final Value<OutboxStatus> status;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastErrorCode;
  final Value<String?> lastErrorMessage;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const OutboxOperationsCompanion({
    this.seq = const Value.absent(),
    this.opId = const Value.absent(),
    this.opType = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payload = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  OutboxOperationsCompanion.insert({
    this.seq = const Value.absent(),
    required String opId,
    required OpType opType,
    required String entityType,
    required String entityId,
    required Map<String, dynamic> payload,
    this.baseVersion = const Value.absent(),
    required OutboxStatus status,
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : opId = Value(opId),
       opType = Value(opType),
       entityType = Value(entityType),
       entityId = Value(entityId),
       payload = Value(payload),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<OutboxOperation> custom({
    Expression<int>? seq,
    Expression<String>? opId,
    Expression<String>? opType,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? payload,
    Expression<String>? baseVersion,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastErrorCode,
    Expression<String>? lastErrorMessage,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (opId != null) 'op_id': opId,
      if (opType != null) 'op_type': opType,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (payload != null) 'payload': payload,
      if (baseVersion != null) 'base_version': baseVersion,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (lastErrorMessage != null) 'last_error_message': lastErrorMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  OutboxOperationsCompanion copyWith({
    Value<int>? seq,
    Value<String>? opId,
    Value<OpType>? opType,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<Map<String, dynamic>>? payload,
    Value<String?>? baseVersion,
    Value<OutboxStatus>? status,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastErrorCode,
    Value<String?>? lastErrorMessage,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return OutboxOperationsCompanion(
      seq: seq ?? this.seq,
      opId: opId ?? this.opId,
      opType: opType ?? this.opType,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      payload: payload ?? this.payload,
      baseVersion: baseVersion ?? this.baseVersion,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (opType.present) {
      map['op_type'] = Variable<String>(
        $OutboxOperationsTable.$converteropType.toSql(opType.value),
      );
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(
        $OutboxOperationsTable.$converterpayload.toSql(payload.value),
      );
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<String>(baseVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OutboxOperationsTable.$converterstatus.toSql(status.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (lastErrorMessage.present) {
      map['last_error_message'] = Variable<String>(lastErrorMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOperationsCompanion(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('opType: $opType, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncConflictsTable extends SyncConflicts
    with TableInfo<$SyncConflictsTable, SyncConflict> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OpType, String> opType =
      GeneratedColumn<String>(
        'op_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OpType>($SyncConflictsTable.$converteropType);
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  localPayload =
      GeneratedColumn<String>(
        'local_payload',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, dynamic>>(
        $SyncConflictsTable.$converterlocalPayload,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  serverRecord =
      GeneratedColumn<String>(
        'server_record',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<String, dynamic>?>(
        $SyncConflictsTable.$converterserverRecordn,
      );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detectedAt = GeneratedColumn<DateTime>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ConflictResolution?, String>
  resolution =
      GeneratedColumn<String>(
        'resolution',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ConflictResolution?>(
        $SyncConflictsTable.$converterresolutionn,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    opId,
    opType,
    entityType,
    entityId,
    localPayload,
    serverRecord,
    serverVersion,
    detectedAt,
    resolvedAt,
    resolution,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_conflicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncConflict> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncConflict map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncConflict(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      opType: $SyncConflictsTable.$converteropType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}op_type'],
        )!,
      ),
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      localPayload: $SyncConflictsTable.$converterlocalPayload.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}local_payload'],
        )!,
      ),
      serverRecord: $SyncConflictsTable.$converterserverRecordn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_record'],
        ),
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detected_at'],
      )!,
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
      resolution: $SyncConflictsTable.$converterresolutionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}resolution'],
        ),
      ),
    );
  }

  @override
  $SyncConflictsTable createAlias(String alias) {
    return $SyncConflictsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OpType, String, String> $converteropType =
      const EnumNameConverter<OpType>(OpType.values);
  static TypeConverter<Map<String, dynamic>, String> $converterlocalPayload =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>, String> $converterserverRecord =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>?, String?> $converterserverRecordn =
      NullAwareTypeConverter.wrap($converterserverRecord);
  static JsonTypeConverter2<ConflictResolution, String, String>
  $converterresolution = const EnumNameConverter<ConflictResolution>(
    ConflictResolution.values,
  );
  static JsonTypeConverter2<ConflictResolution?, String?, String?>
  $converterresolutionn = JsonTypeConverter2.asNullable($converterresolution);
}

class SyncConflict extends DataClass implements Insertable<SyncConflict> {
  final int id;
  final String opId;
  final OpType opType;
  final String entityType;
  final String entityId;

  /// Local business fields at detection time (`{}` when deleted locally).
  final Map<String, dynamic> localPayload;

  /// Server record (wire format) or `null` when it does not exist on server.
  final Map<String, dynamic>? serverRecord;
  final String? serverVersion;
  final DateTime detectedAt;
  final DateTime? resolvedAt;
  final ConflictResolution? resolution;
  const SyncConflict({
    required this.id,
    required this.opId,
    required this.opType,
    required this.entityType,
    required this.entityId,
    required this.localPayload,
    this.serverRecord,
    this.serverVersion,
    required this.detectedAt,
    this.resolvedAt,
    this.resolution,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['op_id'] = Variable<String>(opId);
    {
      map['op_type'] = Variable<String>(
        $SyncConflictsTable.$converteropType.toSql(opType),
      );
    }
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    {
      map['local_payload'] = Variable<String>(
        $SyncConflictsTable.$converterlocalPayload.toSql(localPayload),
      );
    }
    if (!nullToAbsent || serverRecord != null) {
      map['server_record'] = Variable<String>(
        $SyncConflictsTable.$converterserverRecordn.toSql(serverRecord),
      );
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    map['detected_at'] = Variable<DateTime>(detectedAt);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    if (!nullToAbsent || resolution != null) {
      map['resolution'] = Variable<String>(
        $SyncConflictsTable.$converterresolutionn.toSql(resolution),
      );
    }
    return map;
  }

  SyncConflictsCompanion toCompanion(bool nullToAbsent) {
    return SyncConflictsCompanion(
      id: Value(id),
      opId: Value(opId),
      opType: Value(opType),
      entityType: Value(entityType),
      entityId: Value(entityId),
      localPayload: Value(localPayload),
      serverRecord: serverRecord == null && nullToAbsent
          ? const Value.absent()
          : Value(serverRecord),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      detectedAt: Value(detectedAt),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
      resolution: resolution == null && nullToAbsent
          ? const Value.absent()
          : Value(resolution),
    );
  }

  factory SyncConflict.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncConflict(
      id: serializer.fromJson<int>(json['id']),
      opId: serializer.fromJson<String>(json['opId']),
      opType: $SyncConflictsTable.$converteropType.fromJson(
        serializer.fromJson<String>(json['opType']),
      ),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      localPayload: serializer.fromJson<Map<String, dynamic>>(
        json['localPayload'],
      ),
      serverRecord: serializer.fromJson<Map<String, dynamic>?>(
        json['serverRecord'],
      ),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      detectedAt: serializer.fromJson<DateTime>(json['detectedAt']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
      resolution: $SyncConflictsTable.$converterresolutionn.fromJson(
        serializer.fromJson<String?>(json['resolution']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'opId': serializer.toJson<String>(opId),
      'opType': serializer.toJson<String>(
        $SyncConflictsTable.$converteropType.toJson(opType),
      ),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'localPayload': serializer.toJson<Map<String, dynamic>>(localPayload),
      'serverRecord': serializer.toJson<Map<String, dynamic>?>(serverRecord),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'detectedAt': serializer.toJson<DateTime>(detectedAt),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
      'resolution': serializer.toJson<String?>(
        $SyncConflictsTable.$converterresolutionn.toJson(resolution),
      ),
    };
  }

  SyncConflict copyWith({
    int? id,
    String? opId,
    OpType? opType,
    String? entityType,
    String? entityId,
    Map<String, dynamic>? localPayload,
    Value<Map<String, dynamic>?> serverRecord = const Value.absent(),
    Value<String?> serverVersion = const Value.absent(),
    DateTime? detectedAt,
    Value<DateTime?> resolvedAt = const Value.absent(),
    Value<ConflictResolution?> resolution = const Value.absent(),
  }) => SyncConflict(
    id: id ?? this.id,
    opId: opId ?? this.opId,
    opType: opType ?? this.opType,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    localPayload: localPayload ?? this.localPayload,
    serverRecord: serverRecord.present ? serverRecord.value : this.serverRecord,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    detectedAt: detectedAt ?? this.detectedAt,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
    resolution: resolution.present ? resolution.value : this.resolution,
  );
  SyncConflict copyWithCompanion(SyncConflictsCompanion data) {
    return SyncConflict(
      id: data.id.present ? data.id.value : this.id,
      opId: data.opId.present ? data.opId.value : this.opId,
      opType: data.opType.present ? data.opType.value : this.opType,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      localPayload: data.localPayload.present
          ? data.localPayload.value
          : this.localPayload,
      serverRecord: data.serverRecord.present
          ? data.serverRecord.value
          : this.serverRecord,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
      resolution: data.resolution.present
          ? data.resolution.value
          : this.resolution,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflict(')
          ..write('id: $id, ')
          ..write('opId: $opId, ')
          ..write('opType: $opType, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('localPayload: $localPayload, ')
          ..write('serverRecord: $serverRecord, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('resolution: $resolution')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    opId,
    opType,
    entityType,
    entityId,
    localPayload,
    serverRecord,
    serverVersion,
    detectedAt,
    resolvedAt,
    resolution,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncConflict &&
          other.id == this.id &&
          other.opId == this.opId &&
          other.opType == this.opType &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.localPayload == this.localPayload &&
          other.serverRecord == this.serverRecord &&
          other.serverVersion == this.serverVersion &&
          other.detectedAt == this.detectedAt &&
          other.resolvedAt == this.resolvedAt &&
          other.resolution == this.resolution);
}

class SyncConflictsCompanion extends UpdateCompanion<SyncConflict> {
  final Value<int> id;
  final Value<String> opId;
  final Value<OpType> opType;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<Map<String, dynamic>> localPayload;
  final Value<Map<String, dynamic>?> serverRecord;
  final Value<String?> serverVersion;
  final Value<DateTime> detectedAt;
  final Value<DateTime?> resolvedAt;
  final Value<ConflictResolution?> resolution;
  const SyncConflictsCompanion({
    this.id = const Value.absent(),
    this.opId = const Value.absent(),
    this.opType = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.localPayload = const Value.absent(),
    this.serverRecord = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.resolution = const Value.absent(),
  });
  SyncConflictsCompanion.insert({
    this.id = const Value.absent(),
    required String opId,
    required OpType opType,
    required String entityType,
    required String entityId,
    required Map<String, dynamic> localPayload,
    this.serverRecord = const Value.absent(),
    this.serverVersion = const Value.absent(),
    required DateTime detectedAt,
    this.resolvedAt = const Value.absent(),
    this.resolution = const Value.absent(),
  }) : opId = Value(opId),
       opType = Value(opType),
       entityType = Value(entityType),
       entityId = Value(entityId),
       localPayload = Value(localPayload),
       detectedAt = Value(detectedAt);
  static Insertable<SyncConflict> custom({
    Expression<int>? id,
    Expression<String>? opId,
    Expression<String>? opType,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? localPayload,
    Expression<String>? serverRecord,
    Expression<String>? serverVersion,
    Expression<DateTime>? detectedAt,
    Expression<DateTime>? resolvedAt,
    Expression<String>? resolution,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (opId != null) 'op_id': opId,
      if (opType != null) 'op_type': opType,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (localPayload != null) 'local_payload': localPayload,
      if (serverRecord != null) 'server_record': serverRecord,
      if (serverVersion != null) 'server_version': serverVersion,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (resolution != null) 'resolution': resolution,
    });
  }

  SyncConflictsCompanion copyWith({
    Value<int>? id,
    Value<String>? opId,
    Value<OpType>? opType,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<Map<String, dynamic>>? localPayload,
    Value<Map<String, dynamic>?>? serverRecord,
    Value<String?>? serverVersion,
    Value<DateTime>? detectedAt,
    Value<DateTime?>? resolvedAt,
    Value<ConflictResolution?>? resolution,
  }) {
    return SyncConflictsCompanion(
      id: id ?? this.id,
      opId: opId ?? this.opId,
      opType: opType ?? this.opType,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      localPayload: localPayload ?? this.localPayload,
      serverRecord: serverRecord ?? this.serverRecord,
      serverVersion: serverVersion ?? this.serverVersion,
      detectedAt: detectedAt ?? this.detectedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolution: resolution ?? this.resolution,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (opType.present) {
      map['op_type'] = Variable<String>(
        $SyncConflictsTable.$converteropType.toSql(opType.value),
      );
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (localPayload.present) {
      map['local_payload'] = Variable<String>(
        $SyncConflictsTable.$converterlocalPayload.toSql(localPayload.value),
      );
    }
    if (serverRecord.present) {
      map['server_record'] = Variable<String>(
        $SyncConflictsTable.$converterserverRecordn.toSql(serverRecord.value),
      );
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<DateTime>(detectedAt.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(
        $SyncConflictsTable.$converterresolutionn.toSql(resolution.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictsCompanion(')
          ..write('id: $id, ')
          ..write('opId: $opId, ')
          ..write('opType: $opType, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('localPayload: $localPayload, ')
          ..write('serverRecord: $serverRecord, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('resolution: $resolution')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorsTable extends SyncCursors
    with TableInfo<$SyncCursorsTable, SyncCursor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<String> cursor = GeneratedColumn<String>(
    'cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPullAtMeta = const VerificationMeta(
    'lastPullAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPullAt = GeneratedColumn<DateTime>(
    'last_pull_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [entityType, cursor, lastPullAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCursor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('last_pull_at')) {
      context.handle(
        _lastPullAtMeta,
        lastPullAt.isAcceptableOrUnknown(
          data['last_pull_at']!,
          _lastPullAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityType};
  @override
  SyncCursor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCursor(
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor'],
      ),
      lastPullAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_pull_at'],
      ),
    );
  }

  @override
  $SyncCursorsTable createAlias(String alias) {
    return $SyncCursorsTable(attachedDatabase, alias);
  }
}

class SyncCursor extends DataClass implements Insertable<SyncCursor> {
  final String entityType;
  final String? cursor;
  final DateTime? lastPullAt;
  const SyncCursor({required this.entityType, this.cursor, this.lastPullAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_type'] = Variable<String>(entityType);
    if (!nullToAbsent || cursor != null) {
      map['cursor'] = Variable<String>(cursor);
    }
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt);
    }
    return map;
  }

  SyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorsCompanion(
      entityType: Value(entityType),
      cursor: cursor == null && nullToAbsent
          ? const Value.absent()
          : Value(cursor),
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
    );
  }

  factory SyncCursor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCursor(
      entityType: serializer.fromJson<String>(json['entityType']),
      cursor: serializer.fromJson<String?>(json['cursor']),
      lastPullAt: serializer.fromJson<DateTime?>(json['lastPullAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityType': serializer.toJson<String>(entityType),
      'cursor': serializer.toJson<String?>(cursor),
      'lastPullAt': serializer.toJson<DateTime?>(lastPullAt),
    };
  }

  SyncCursor copyWith({
    String? entityType,
    Value<String?> cursor = const Value.absent(),
    Value<DateTime?> lastPullAt = const Value.absent(),
  }) => SyncCursor(
    entityType: entityType ?? this.entityType,
    cursor: cursor.present ? cursor.value : this.cursor,
    lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
  );
  SyncCursor copyWithCompanion(SyncCursorsCompanion data) {
    return SyncCursor(
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      lastPullAt: data.lastPullAt.present
          ? data.lastPullAt.value
          : this.lastPullAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursor(')
          ..write('entityType: $entityType, ')
          ..write('cursor: $cursor, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entityType, cursor, lastPullAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCursor &&
          other.entityType == this.entityType &&
          other.cursor == this.cursor &&
          other.lastPullAt == this.lastPullAt);
}

class SyncCursorsCompanion extends UpdateCompanion<SyncCursor> {
  final Value<String> entityType;
  final Value<String?> cursor;
  final Value<DateTime?> lastPullAt;
  final Value<int> rowid;
  const SyncCursorsCompanion({
    this.entityType = const Value.absent(),
    this.cursor = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCursorsCompanion.insert({
    required String entityType,
    this.cursor = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entityType = Value(entityType);
  static Insertable<SyncCursor> custom({
    Expression<String>? entityType,
    Expression<String>? cursor,
    Expression<DateTime>? lastPullAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityType != null) 'entity_type': entityType,
      if (cursor != null) 'cursor': cursor,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCursorsCompanion copyWith({
    Value<String>? entityType,
    Value<String?>? cursor,
    Value<DateTime?>? lastPullAt,
    Value<int>? rowid,
  }) {
    return SyncCursorsCompanion(
      entityType: entityType ?? this.entityType,
      cursor: cursor ?? this.cursor,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<String>(cursor.value);
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorsCompanion(')
          ..write('entityType: $entityType, ')
          ..write('cursor: $cursor, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsWarehousesTable extends WmsWarehouses
    with TableInfo<$WmsWarehousesTable, WmsWarehouseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsWarehousesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addressLine1Meta = const VerificationMeta(
    'addressLine1',
  );
  @override
  late final GeneratedColumn<String> addressLine1 = GeneratedColumn<String>(
    'address_line1',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _postalCodeMeta = const VerificationMeta(
    'postalCode',
  );
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
    'postal_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    isActive,
    isPrimary,
    addressLine1,
    city,
    postalCode,
    country,
    timezone,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_warehouses';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsWarehouseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('address_line1')) {
      context.handle(
        _addressLine1Meta,
        addressLine1.isAcceptableOrUnknown(
          data['address_line1']!,
          _addressLine1Meta,
        ),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('postal_code')) {
      context.handle(
        _postalCodeMeta,
        postalCode.isAcceptableOrUnknown(data['postal_code']!, _postalCodeMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsWarehouseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsWarehouseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      addressLine1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_line1'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      postalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}postal_code'],
      ),
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsWarehousesTable createAlias(String alias) {
    return $WmsWarehousesTable(attachedDatabase, alias);
  }
}

class WmsWarehouseRow extends DataClass implements Insertable<WmsWarehouseRow> {
  final String id;
  final String code;
  final String name;
  final bool isActive;
  final bool isPrimary;
  final String? addressLine1;
  final String? city;
  final String? postalCode;
  final String? country;
  final String? timezone;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsWarehouseRow({
    required this.id,
    required this.code,
    required this.name,
    required this.isActive,
    required this.isPrimary,
    this.addressLine1,
    this.city,
    this.postalCode,
    this.country,
    this.timezone,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['is_active'] = Variable<bool>(isActive);
    map['is_primary'] = Variable<bool>(isPrimary);
    if (!nullToAbsent || addressLine1 != null) {
      map['address_line1'] = Variable<String>(addressLine1);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || postalCode != null) {
      map['postal_code'] = Variable<String>(postalCode);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || timezone != null) {
      map['timezone'] = Variable<String>(timezone);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsWarehousesCompanion toCompanion(bool nullToAbsent) {
    return WmsWarehousesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      isActive: Value(isActive),
      isPrimary: Value(isPrimary),
      addressLine1: addressLine1 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine1),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      postalCode: postalCode == null && nullToAbsent
          ? const Value.absent()
          : Value(postalCode),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      timezone: timezone == null && nullToAbsent
          ? const Value.absent()
          : Value(timezone),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsWarehouseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsWarehouseRow(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      addressLine1: serializer.fromJson<String?>(json['addressLine1']),
      city: serializer.fromJson<String?>(json['city']),
      postalCode: serializer.fromJson<String?>(json['postalCode']),
      country: serializer.fromJson<String?>(json['country']),
      timezone: serializer.fromJson<String?>(json['timezone']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'isActive': serializer.toJson<bool>(isActive),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'addressLine1': serializer.toJson<String?>(addressLine1),
      'city': serializer.toJson<String?>(city),
      'postalCode': serializer.toJson<String?>(postalCode),
      'country': serializer.toJson<String?>(country),
      'timezone': serializer.toJson<String?>(timezone),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsWarehouseRow copyWith({
    String? id,
    String? code,
    String? name,
    bool? isActive,
    bool? isPrimary,
    Value<String?> addressLine1 = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> postalCode = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> timezone = const Value.absent(),
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsWarehouseRow(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    isActive: isActive ?? this.isActive,
    isPrimary: isPrimary ?? this.isPrimary,
    addressLine1: addressLine1.present ? addressLine1.value : this.addressLine1,
    city: city.present ? city.value : this.city,
    postalCode: postalCode.present ? postalCode.value : this.postalCode,
    country: country.present ? country.value : this.country,
    timezone: timezone.present ? timezone.value : this.timezone,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsWarehouseRow copyWithCompanion(WmsWarehousesCompanion data) {
    return WmsWarehouseRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      addressLine1: data.addressLine1.present
          ? data.addressLine1.value
          : this.addressLine1,
      city: data.city.present ? data.city.value : this.city,
      postalCode: data.postalCode.present
          ? data.postalCode.value
          : this.postalCode,
      country: data.country.present ? data.country.value : this.country,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsWarehouseRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('city: $city, ')
          ..write('postalCode: $postalCode, ')
          ..write('country: $country, ')
          ..write('timezone: $timezone, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    name,
    isActive,
    isPrimary,
    addressLine1,
    city,
    postalCode,
    country,
    timezone,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsWarehouseRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.isActive == this.isActive &&
          other.isPrimary == this.isPrimary &&
          other.addressLine1 == this.addressLine1 &&
          other.city == this.city &&
          other.postalCode == this.postalCode &&
          other.country == this.country &&
          other.timezone == this.timezone &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsWarehousesCompanion extends UpdateCompanion<WmsWarehouseRow> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<bool> isActive;
  final Value<bool> isPrimary;
  final Value<String?> addressLine1;
  final Value<String?> city;
  final Value<String?> postalCode;
  final Value<String?> country;
  final Value<String?> timezone;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsWarehousesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.city = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.country = const Value.absent(),
    this.timezone = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsWarehousesCompanion.insert({
    required String id,
    required String code,
    required String name,
    this.isActive = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.city = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.country = const Value.absent(),
    this.timezone = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name);
  static Insertable<WmsWarehouseRow> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<bool>? isActive,
    Expression<bool>? isPrimary,
    Expression<String>? addressLine1,
    Expression<String>? city,
    Expression<String>? postalCode,
    Expression<String>? country,
    Expression<String>? timezone,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (addressLine1 != null) 'address_line1': addressLine1,
      if (city != null) 'city': city,
      if (postalCode != null) 'postal_code': postalCode,
      if (country != null) 'country': country,
      if (timezone != null) 'timezone': timezone,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsWarehousesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<bool>? isActive,
    Value<bool>? isPrimary,
    Value<String?>? addressLine1,
    Value<String?>? city,
    Value<String?>? postalCode,
    Value<String?>? country,
    Value<String?>? timezone,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsWarehousesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      isPrimary: isPrimary ?? this.isPrimary,
      addressLine1: addressLine1 ?? this.addressLine1,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      timezone: timezone ?? this.timezone,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (addressLine1.present) {
      map['address_line1'] = Variable<String>(addressLine1.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (postalCode.present) {
      map['postal_code'] = Variable<String>(postalCode.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsWarehousesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('city: $city, ')
          ..write('postalCode: $postalCode, ')
          ..write('country: $country, ')
          ..write('timezone: $timezone, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsZonesTable extends WmsZones
    with TableInfo<$WmsZonesTable, WmsZoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsZonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    warehouseId,
    code,
    name,
    priority,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_zones';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsZoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warehouseIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsZoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsZoneRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsZonesTable createAlias(String alias) {
    return $WmsZonesTable(attachedDatabase, alias);
  }
}

class WmsZoneRow extends DataClass implements Insertable<WmsZoneRow> {
  final String id;
  final String warehouseId;
  final String code;
  final String name;
  final int priority;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsZoneRow({
    required this.id,
    required this.warehouseId,
    required this.code,
    required this.name,
    required this.priority,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['warehouse_id'] = Variable<String>(warehouseId);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['priority'] = Variable<int>(priority);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsZonesCompanion toCompanion(bool nullToAbsent) {
    return WmsZonesCompanion(
      id: Value(id),
      warehouseId: Value(warehouseId),
      code: Value(code),
      name: Value(name),
      priority: Value(priority),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsZoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsZoneRow(
      id: serializer.fromJson<String>(json['id']),
      warehouseId: serializer.fromJson<String>(json['warehouseId']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      priority: serializer.fromJson<int>(json['priority']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'warehouseId': serializer.toJson<String>(warehouseId),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'priority': serializer.toJson<int>(priority),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsZoneRow copyWith({
    String? id,
    String? warehouseId,
    String? code,
    String? name,
    int? priority,
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsZoneRow(
    id: id ?? this.id,
    warehouseId: warehouseId ?? this.warehouseId,
    code: code ?? this.code,
    name: name ?? this.name,
    priority: priority ?? this.priority,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsZoneRow copyWithCompanion(WmsZonesCompanion data) {
    return WmsZoneRow(
      id: data.id.present ? data.id.value : this.id,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      priority: data.priority.present ? data.priority.value : this.priority,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsZoneRow(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('priority: $priority, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    warehouseId,
    code,
    name,
    priority,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsZoneRow &&
          other.id == this.id &&
          other.warehouseId == this.warehouseId &&
          other.code == this.code &&
          other.name == this.name &&
          other.priority == this.priority &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsZonesCompanion extends UpdateCompanion<WmsZoneRow> {
  final Value<String> id;
  final Value<String> warehouseId;
  final Value<String> code;
  final Value<String> name;
  final Value<int> priority;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsZonesCompanion({
    this.id = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.priority = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsZonesCompanion.insert({
    required String id,
    required String warehouseId,
    required String code,
    required String name,
    this.priority = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       warehouseId = Value(warehouseId),
       code = Value(code),
       name = Value(name);
  static Insertable<WmsZoneRow> custom({
    Expression<String>? id,
    Expression<String>? warehouseId,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? priority,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (priority != null) 'priority': priority,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsZonesCompanion copyWith({
    Value<String>? id,
    Value<String>? warehouseId,
    Value<String>? code,
    Value<String>? name,
    Value<int>? priority,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsZonesCompanion(
      id: id ?? this.id,
      warehouseId: warehouseId ?? this.warehouseId,
      code: code ?? this.code,
      name: name ?? this.name,
      priority: priority ?? this.priority,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsZonesCompanion(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('priority: $priority, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsLocationsTable extends WmsLocations
    with TableInfo<$WmsLocationsTable, WmsLocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _capacityUnitsMeta = const VerificationMeta(
    'capacityUnits',
  );
  @override
  late final GeneratedColumn<double> capacityUnits = GeneratedColumn<double>(
    'capacity_units',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capacityWeightMeta = const VerificationMeta(
    'capacityWeight',
  );
  @override
  late final GeneratedColumn<double> capacityWeight = GeneratedColumn<double>(
    'capacity_weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    warehouseId,
    code,
    type,
    parentId,
    isActive,
    capacityUnits,
    capacityWeight,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsLocationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warehouseIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('capacity_units')) {
      context.handle(
        _capacityUnitsMeta,
        capacityUnits.isAcceptableOrUnknown(
          data['capacity_units']!,
          _capacityUnitsMeta,
        ),
      );
    }
    if (data.containsKey('capacity_weight')) {
      context.handle(
        _capacityWeightMeta,
        capacityWeight.isAcceptableOrUnknown(
          data['capacity_weight']!,
          _capacityWeightMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsLocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsLocationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      capacityUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}capacity_units'],
      ),
      capacityWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}capacity_weight'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsLocationsTable createAlias(String alias) {
    return $WmsLocationsTable(attachedDatabase, alias);
  }
}

class WmsLocationRow extends DataClass implements Insertable<WmsLocationRow> {
  final String id;
  final String warehouseId;
  final String code;

  /// `zone` `aisle` `rack` `bin` `slot` `dock` `staging`.
  final String type;
  final String? parentId;
  final bool isActive;
  final double? capacityUnits;
  final double? capacityWeight;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsLocationRow({
    required this.id,
    required this.warehouseId,
    required this.code,
    required this.type,
    this.parentId,
    required this.isActive,
    this.capacityUnits,
    this.capacityWeight,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['warehouse_id'] = Variable<String>(warehouseId);
    map['code'] = Variable<String>(code);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || capacityUnits != null) {
      map['capacity_units'] = Variable<double>(capacityUnits);
    }
    if (!nullToAbsent || capacityWeight != null) {
      map['capacity_weight'] = Variable<double>(capacityWeight);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsLocationsCompanion toCompanion(bool nullToAbsent) {
    return WmsLocationsCompanion(
      id: Value(id),
      warehouseId: Value(warehouseId),
      code: Value(code),
      type: Value(type),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      isActive: Value(isActive),
      capacityUnits: capacityUnits == null && nullToAbsent
          ? const Value.absent()
          : Value(capacityUnits),
      capacityWeight: capacityWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(capacityWeight),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsLocationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsLocationRow(
      id: serializer.fromJson<String>(json['id']),
      warehouseId: serializer.fromJson<String>(json['warehouseId']),
      code: serializer.fromJson<String>(json['code']),
      type: serializer.fromJson<String>(json['type']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      capacityUnits: serializer.fromJson<double?>(json['capacityUnits']),
      capacityWeight: serializer.fromJson<double?>(json['capacityWeight']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'warehouseId': serializer.toJson<String>(warehouseId),
      'code': serializer.toJson<String>(code),
      'type': serializer.toJson<String>(type),
      'parentId': serializer.toJson<String?>(parentId),
      'isActive': serializer.toJson<bool>(isActive),
      'capacityUnits': serializer.toJson<double?>(capacityUnits),
      'capacityWeight': serializer.toJson<double?>(capacityWeight),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsLocationRow copyWith({
    String? id,
    String? warehouseId,
    String? code,
    String? type,
    Value<String?> parentId = const Value.absent(),
    bool? isActive,
    Value<double?> capacityUnits = const Value.absent(),
    Value<double?> capacityWeight = const Value.absent(),
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsLocationRow(
    id: id ?? this.id,
    warehouseId: warehouseId ?? this.warehouseId,
    code: code ?? this.code,
    type: type ?? this.type,
    parentId: parentId.present ? parentId.value : this.parentId,
    isActive: isActive ?? this.isActive,
    capacityUnits: capacityUnits.present
        ? capacityUnits.value
        : this.capacityUnits,
    capacityWeight: capacityWeight.present
        ? capacityWeight.value
        : this.capacityWeight,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsLocationRow copyWithCompanion(WmsLocationsCompanion data) {
    return WmsLocationRow(
      id: data.id.present ? data.id.value : this.id,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      code: data.code.present ? data.code.value : this.code,
      type: data.type.present ? data.type.value : this.type,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      capacityUnits: data.capacityUnits.present
          ? data.capacityUnits.value
          : this.capacityUnits,
      capacityWeight: data.capacityWeight.present
          ? data.capacityWeight.value
          : this.capacityWeight,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsLocationRow(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('code: $code, ')
          ..write('type: $type, ')
          ..write('parentId: $parentId, ')
          ..write('isActive: $isActive, ')
          ..write('capacityUnits: $capacityUnits, ')
          ..write('capacityWeight: $capacityWeight, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    warehouseId,
    code,
    type,
    parentId,
    isActive,
    capacityUnits,
    capacityWeight,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsLocationRow &&
          other.id == this.id &&
          other.warehouseId == this.warehouseId &&
          other.code == this.code &&
          other.type == this.type &&
          other.parentId == this.parentId &&
          other.isActive == this.isActive &&
          other.capacityUnits == this.capacityUnits &&
          other.capacityWeight == this.capacityWeight &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsLocationsCompanion extends UpdateCompanion<WmsLocationRow> {
  final Value<String> id;
  final Value<String> warehouseId;
  final Value<String> code;
  final Value<String> type;
  final Value<String?> parentId;
  final Value<bool> isActive;
  final Value<double?> capacityUnits;
  final Value<double?> capacityWeight;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsLocationsCompanion({
    this.id = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.code = const Value.absent(),
    this.type = const Value.absent(),
    this.parentId = const Value.absent(),
    this.isActive = const Value.absent(),
    this.capacityUnits = const Value.absent(),
    this.capacityWeight = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsLocationsCompanion.insert({
    required String id,
    required String warehouseId,
    required String code,
    required String type,
    this.parentId = const Value.absent(),
    this.isActive = const Value.absent(),
    this.capacityUnits = const Value.absent(),
    this.capacityWeight = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       warehouseId = Value(warehouseId),
       code = Value(code),
       type = Value(type);
  static Insertable<WmsLocationRow> custom({
    Expression<String>? id,
    Expression<String>? warehouseId,
    Expression<String>? code,
    Expression<String>? type,
    Expression<String>? parentId,
    Expression<bool>? isActive,
    Expression<double>? capacityUnits,
    Expression<double>? capacityWeight,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (code != null) 'code': code,
      if (type != null) 'type': type,
      if (parentId != null) 'parent_id': parentId,
      if (isActive != null) 'is_active': isActive,
      if (capacityUnits != null) 'capacity_units': capacityUnits,
      if (capacityWeight != null) 'capacity_weight': capacityWeight,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsLocationsCompanion copyWith({
    Value<String>? id,
    Value<String>? warehouseId,
    Value<String>? code,
    Value<String>? type,
    Value<String?>? parentId,
    Value<bool>? isActive,
    Value<double?>? capacityUnits,
    Value<double?>? capacityWeight,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsLocationsCompanion(
      id: id ?? this.id,
      warehouseId: warehouseId ?? this.warehouseId,
      code: code ?? this.code,
      type: type ?? this.type,
      parentId: parentId ?? this.parentId,
      isActive: isActive ?? this.isActive,
      capacityUnits: capacityUnits ?? this.capacityUnits,
      capacityWeight: capacityWeight ?? this.capacityWeight,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (capacityUnits.present) {
      map['capacity_units'] = Variable<double>(capacityUnits.value);
    }
    if (capacityWeight.present) {
      map['capacity_weight'] = Variable<double>(capacityWeight.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsLocationsCompanion(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('code: $code, ')
          ..write('type: $type, ')
          ..write('parentId: $parentId, ')
          ..write('isActive: $isActive, ')
          ..write('capacityUnits: $capacityUnits, ')
          ..write('capacityWeight: $capacityWeight, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsSkusTable extends WmsSkus with TableInfo<$WmsSkusTable, WmsSkuRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsSkusTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _defaultUomMeta = const VerificationMeta(
    'defaultUom',
  );
  @override
  late final GeneratedColumn<String> defaultUom = GeneratedColumn<String>(
    'default_uom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackLotMeta = const VerificationMeta(
    'trackLot',
  );
  @override
  late final GeneratedColumn<bool> trackLot = GeneratedColumn<bool>(
    'track_lot',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("track_lot" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trackSerialMeta = const VerificationMeta(
    'trackSerial',
  );
  @override
  late final GeneratedColumn<bool> trackSerial = GeneratedColumn<bool>(
    'track_serial',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("track_serial" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trackExpirationMeta = const VerificationMeta(
    'trackExpiration',
  );
  @override
  late final GeneratedColumn<bool> trackExpiration = GeneratedColumn<bool>(
    'track_expiration',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("track_expiration" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _defaultStrategyMeta = const VerificationMeta(
    'defaultStrategy',
  );
  @override
  late final GeneratedColumn<String> defaultStrategy = GeneratedColumn<String>(
    'default_strategy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reorderPointMeta = const VerificationMeta(
    'reorderPoint',
  );
  @override
  late final GeneratedColumn<double> reorderPoint = GeneratedColumn<double>(
    'reorder_point',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _safetyStockMeta = const VerificationMeta(
    'safetyStock',
  );
  @override
  late final GeneratedColumn<double> safetyStock = GeneratedColumn<double>(
    'safety_stock',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    sku,
    name,
    barcode,
    isActive,
    defaultUom,
    trackLot,
    trackSerial,
    trackExpiration,
    defaultStrategy,
    reorderPoint,
    safetyStock,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_skus';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsSkuRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('default_uom')) {
      context.handle(
        _defaultUomMeta,
        defaultUom.isAcceptableOrUnknown(data['default_uom']!, _defaultUomMeta),
      );
    }
    if (data.containsKey('track_lot')) {
      context.handle(
        _trackLotMeta,
        trackLot.isAcceptableOrUnknown(data['track_lot']!, _trackLotMeta),
      );
    }
    if (data.containsKey('track_serial')) {
      context.handle(
        _trackSerialMeta,
        trackSerial.isAcceptableOrUnknown(
          data['track_serial']!,
          _trackSerialMeta,
        ),
      );
    }
    if (data.containsKey('track_expiration')) {
      context.handle(
        _trackExpirationMeta,
        trackExpiration.isAcceptableOrUnknown(
          data['track_expiration']!,
          _trackExpirationMeta,
        ),
      );
    }
    if (data.containsKey('default_strategy')) {
      context.handle(
        _defaultStrategyMeta,
        defaultStrategy.isAcceptableOrUnknown(
          data['default_strategy']!,
          _defaultStrategyMeta,
        ),
      );
    }
    if (data.containsKey('reorder_point')) {
      context.handle(
        _reorderPointMeta,
        reorderPoint.isAcceptableOrUnknown(
          data['reorder_point']!,
          _reorderPointMeta,
        ),
      );
    }
    if (data.containsKey('safety_stock')) {
      context.handle(
        _safetyStockMeta,
        safetyStock.isAcceptableOrUnknown(
          data['safety_stock']!,
          _safetyStockMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsSkuRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsSkuRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      defaultUom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_uom'],
      ),
      trackLot: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}track_lot'],
      )!,
      trackSerial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}track_serial'],
      )!,
      trackExpiration: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}track_expiration'],
      )!,
      defaultStrategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_strategy'],
      ),
      reorderPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reorder_point'],
      )!,
      safetyStock: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}safety_stock'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsSkusTable createAlias(String alias) {
    return $WmsSkusTable(attachedDatabase, alias);
  }
}

class WmsSkuRow extends DataClass implements Insertable<WmsSkuRow> {
  final String id;
  final String? productId;
  final String? sku;
  final String name;
  final String? barcode;
  final bool isActive;
  final String? defaultUom;
  final bool trackLot;
  final bool trackSerial;
  final bool trackExpiration;
  final String? defaultStrategy;
  final double reorderPoint;
  final double safetyStock;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsSkuRow({
    required this.id,
    this.productId,
    this.sku,
    required this.name,
    this.barcode,
    required this.isActive,
    this.defaultUom,
    required this.trackLot,
    required this.trackSerial,
    required this.trackExpiration,
    this.defaultStrategy,
    required this.reorderPoint,
    required this.safetyStock,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || defaultUom != null) {
      map['default_uom'] = Variable<String>(defaultUom);
    }
    map['track_lot'] = Variable<bool>(trackLot);
    map['track_serial'] = Variable<bool>(trackSerial);
    map['track_expiration'] = Variable<bool>(trackExpiration);
    if (!nullToAbsent || defaultStrategy != null) {
      map['default_strategy'] = Variable<String>(defaultStrategy);
    }
    map['reorder_point'] = Variable<double>(reorderPoint);
    map['safety_stock'] = Variable<double>(safetyStock);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsSkusCompanion toCompanion(bool nullToAbsent) {
    return WmsSkusCompanion(
      id: Value(id),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      name: Value(name),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      isActive: Value(isActive),
      defaultUom: defaultUom == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultUom),
      trackLot: Value(trackLot),
      trackSerial: Value(trackSerial),
      trackExpiration: Value(trackExpiration),
      defaultStrategy: defaultStrategy == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultStrategy),
      reorderPoint: Value(reorderPoint),
      safetyStock: Value(safetyStock),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsSkuRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsSkuRow(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String?>(json['productId']),
      sku: serializer.fromJson<String?>(json['sku']),
      name: serializer.fromJson<String>(json['name']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      defaultUom: serializer.fromJson<String?>(json['defaultUom']),
      trackLot: serializer.fromJson<bool>(json['trackLot']),
      trackSerial: serializer.fromJson<bool>(json['trackSerial']),
      trackExpiration: serializer.fromJson<bool>(json['trackExpiration']),
      defaultStrategy: serializer.fromJson<String?>(json['defaultStrategy']),
      reorderPoint: serializer.fromJson<double>(json['reorderPoint']),
      safetyStock: serializer.fromJson<double>(json['safetyStock']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String?>(productId),
      'sku': serializer.toJson<String?>(sku),
      'name': serializer.toJson<String>(name),
      'barcode': serializer.toJson<String?>(barcode),
      'isActive': serializer.toJson<bool>(isActive),
      'defaultUom': serializer.toJson<String?>(defaultUom),
      'trackLot': serializer.toJson<bool>(trackLot),
      'trackSerial': serializer.toJson<bool>(trackSerial),
      'trackExpiration': serializer.toJson<bool>(trackExpiration),
      'defaultStrategy': serializer.toJson<String?>(defaultStrategy),
      'reorderPoint': serializer.toJson<double>(reorderPoint),
      'safetyStock': serializer.toJson<double>(safetyStock),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsSkuRow copyWith({
    String? id,
    Value<String?> productId = const Value.absent(),
    Value<String?> sku = const Value.absent(),
    String? name,
    Value<String?> barcode = const Value.absent(),
    bool? isActive,
    Value<String?> defaultUom = const Value.absent(),
    bool? trackLot,
    bool? trackSerial,
    bool? trackExpiration,
    Value<String?> defaultStrategy = const Value.absent(),
    double? reorderPoint,
    double? safetyStock,
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsSkuRow(
    id: id ?? this.id,
    productId: productId.present ? productId.value : this.productId,
    sku: sku.present ? sku.value : this.sku,
    name: name ?? this.name,
    barcode: barcode.present ? barcode.value : this.barcode,
    isActive: isActive ?? this.isActive,
    defaultUom: defaultUom.present ? defaultUom.value : this.defaultUom,
    trackLot: trackLot ?? this.trackLot,
    trackSerial: trackSerial ?? this.trackSerial,
    trackExpiration: trackExpiration ?? this.trackExpiration,
    defaultStrategy: defaultStrategy.present
        ? defaultStrategy.value
        : this.defaultStrategy,
    reorderPoint: reorderPoint ?? this.reorderPoint,
    safetyStock: safetyStock ?? this.safetyStock,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsSkuRow copyWithCompanion(WmsSkusCompanion data) {
    return WmsSkuRow(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      sku: data.sku.present ? data.sku.value : this.sku,
      name: data.name.present ? data.name.value : this.name,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      defaultUom: data.defaultUom.present
          ? data.defaultUom.value
          : this.defaultUom,
      trackLot: data.trackLot.present ? data.trackLot.value : this.trackLot,
      trackSerial: data.trackSerial.present
          ? data.trackSerial.value
          : this.trackSerial,
      trackExpiration: data.trackExpiration.present
          ? data.trackExpiration.value
          : this.trackExpiration,
      defaultStrategy: data.defaultStrategy.present
          ? data.defaultStrategy.value
          : this.defaultStrategy,
      reorderPoint: data.reorderPoint.present
          ? data.reorderPoint.value
          : this.reorderPoint,
      safetyStock: data.safetyStock.present
          ? data.safetyStock.value
          : this.safetyStock,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsSkuRow(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('sku: $sku, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('isActive: $isActive, ')
          ..write('defaultUom: $defaultUom, ')
          ..write('trackLot: $trackLot, ')
          ..write('trackSerial: $trackSerial, ')
          ..write('trackExpiration: $trackExpiration, ')
          ..write('defaultStrategy: $defaultStrategy, ')
          ..write('reorderPoint: $reorderPoint, ')
          ..write('safetyStock: $safetyStock, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    sku,
    name,
    barcode,
    isActive,
    defaultUom,
    trackLot,
    trackSerial,
    trackExpiration,
    defaultStrategy,
    reorderPoint,
    safetyStock,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsSkuRow &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.sku == this.sku &&
          other.name == this.name &&
          other.barcode == this.barcode &&
          other.isActive == this.isActive &&
          other.defaultUom == this.defaultUom &&
          other.trackLot == this.trackLot &&
          other.trackSerial == this.trackSerial &&
          other.trackExpiration == this.trackExpiration &&
          other.defaultStrategy == this.defaultStrategy &&
          other.reorderPoint == this.reorderPoint &&
          other.safetyStock == this.safetyStock &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsSkusCompanion extends UpdateCompanion<WmsSkuRow> {
  final Value<String> id;
  final Value<String?> productId;
  final Value<String?> sku;
  final Value<String> name;
  final Value<String?> barcode;
  final Value<bool> isActive;
  final Value<String?> defaultUom;
  final Value<bool> trackLot;
  final Value<bool> trackSerial;
  final Value<bool> trackExpiration;
  final Value<String?> defaultStrategy;
  final Value<double> reorderPoint;
  final Value<double> safetyStock;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsSkusCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.sku = const Value.absent(),
    this.name = const Value.absent(),
    this.barcode = const Value.absent(),
    this.isActive = const Value.absent(),
    this.defaultUom = const Value.absent(),
    this.trackLot = const Value.absent(),
    this.trackSerial = const Value.absent(),
    this.trackExpiration = const Value.absent(),
    this.defaultStrategy = const Value.absent(),
    this.reorderPoint = const Value.absent(),
    this.safetyStock = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsSkusCompanion.insert({
    required String id,
    this.productId = const Value.absent(),
    this.sku = const Value.absent(),
    this.name = const Value.absent(),
    this.barcode = const Value.absent(),
    this.isActive = const Value.absent(),
    this.defaultUom = const Value.absent(),
    this.trackLot = const Value.absent(),
    this.trackSerial = const Value.absent(),
    this.trackExpiration = const Value.absent(),
    this.defaultStrategy = const Value.absent(),
    this.reorderPoint = const Value.absent(),
    this.safetyStock = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<WmsSkuRow> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? sku,
    Expression<String>? name,
    Expression<String>? barcode,
    Expression<bool>? isActive,
    Expression<String>? defaultUom,
    Expression<bool>? trackLot,
    Expression<bool>? trackSerial,
    Expression<bool>? trackExpiration,
    Expression<String>? defaultStrategy,
    Expression<double>? reorderPoint,
    Expression<double>? safetyStock,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (sku != null) 'sku': sku,
      if (name != null) 'name': name,
      if (barcode != null) 'barcode': barcode,
      if (isActive != null) 'is_active': isActive,
      if (defaultUom != null) 'default_uom': defaultUom,
      if (trackLot != null) 'track_lot': trackLot,
      if (trackSerial != null) 'track_serial': trackSerial,
      if (trackExpiration != null) 'track_expiration': trackExpiration,
      if (defaultStrategy != null) 'default_strategy': defaultStrategy,
      if (reorderPoint != null) 'reorder_point': reorderPoint,
      if (safetyStock != null) 'safety_stock': safetyStock,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsSkusCompanion copyWith({
    Value<String>? id,
    Value<String?>? productId,
    Value<String?>? sku,
    Value<String>? name,
    Value<String?>? barcode,
    Value<bool>? isActive,
    Value<String?>? defaultUom,
    Value<bool>? trackLot,
    Value<bool>? trackSerial,
    Value<bool>? trackExpiration,
    Value<String?>? defaultStrategy,
    Value<double>? reorderPoint,
    Value<double>? safetyStock,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsSkusCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      isActive: isActive ?? this.isActive,
      defaultUom: defaultUom ?? this.defaultUom,
      trackLot: trackLot ?? this.trackLot,
      trackSerial: trackSerial ?? this.trackSerial,
      trackExpiration: trackExpiration ?? this.trackExpiration,
      defaultStrategy: defaultStrategy ?? this.defaultStrategy,
      reorderPoint: reorderPoint ?? this.reorderPoint,
      safetyStock: safetyStock ?? this.safetyStock,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (defaultUom.present) {
      map['default_uom'] = Variable<String>(defaultUom.value);
    }
    if (trackLot.present) {
      map['track_lot'] = Variable<bool>(trackLot.value);
    }
    if (trackSerial.present) {
      map['track_serial'] = Variable<bool>(trackSerial.value);
    }
    if (trackExpiration.present) {
      map['track_expiration'] = Variable<bool>(trackExpiration.value);
    }
    if (defaultStrategy.present) {
      map['default_strategy'] = Variable<String>(defaultStrategy.value);
    }
    if (reorderPoint.present) {
      map['reorder_point'] = Variable<double>(reorderPoint.value);
    }
    if (safetyStock.present) {
      map['safety_stock'] = Variable<double>(safetyStock.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsSkusCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('sku: $sku, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('isActive: $isActive, ')
          ..write('defaultUom: $defaultUom, ')
          ..write('trackLot: $trackLot, ')
          ..write('trackSerial: $trackSerial, ')
          ..write('trackExpiration: $trackExpiration, ')
          ..write('defaultStrategy: $defaultStrategy, ')
          ..write('reorderPoint: $reorderPoint, ')
          ..write('safetyStock: $safetyStock, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsLotsTable extends WmsLots with TableInfo<$WmsLotsTable, WmsLotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsLotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catalogVariantIdMeta = const VerificationMeta(
    'catalogVariantId',
  );
  @override
  late final GeneratedColumn<String> catalogVariantId = GeneratedColumn<String>(
    'catalog_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lotNumberMeta = const VerificationMeta(
    'lotNumber',
  );
  @override
  late final GeneratedColumn<String> lotNumber = GeneratedColumn<String>(
    'lot_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchNumberMeta = const VerificationMeta(
    'batchNumber',
  );
  @override
  late final GeneratedColumn<String> batchNumber = GeneratedColumn<String>(
    'batch_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manufacturedAtMeta = const VerificationMeta(
    'manufacturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> manufacturedAt =
      GeneratedColumn<DateTime>(
        'manufactured_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _bestBeforeAtMeta = const VerificationMeta(
    'bestBeforeAt',
  );
  @override
  late final GeneratedColumn<DateTime> bestBeforeAt = GeneratedColumn<DateTime>(
    'best_before_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('available'),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    catalogVariantId,
    sku,
    lotNumber,
    batchNumber,
    manufacturedAt,
    bestBeforeAt,
    expiresAt,
    status,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_lots';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsLotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('catalog_variant_id')) {
      context.handle(
        _catalogVariantIdMeta,
        catalogVariantId.isAcceptableOrUnknown(
          data['catalog_variant_id']!,
          _catalogVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogVariantIdMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    }
    if (data.containsKey('lot_number')) {
      context.handle(
        _lotNumberMeta,
        lotNumber.isAcceptableOrUnknown(data['lot_number']!, _lotNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_lotNumberMeta);
    }
    if (data.containsKey('batch_number')) {
      context.handle(
        _batchNumberMeta,
        batchNumber.isAcceptableOrUnknown(
          data['batch_number']!,
          _batchNumberMeta,
        ),
      );
    }
    if (data.containsKey('manufactured_at')) {
      context.handle(
        _manufacturedAtMeta,
        manufacturedAt.isAcceptableOrUnknown(
          data['manufactured_at']!,
          _manufacturedAtMeta,
        ),
      );
    }
    if (data.containsKey('best_before_at')) {
      context.handle(
        _bestBeforeAtMeta,
        bestBeforeAt.isAcceptableOrUnknown(
          data['best_before_at']!,
          _bestBeforeAtMeta,
        ),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsLotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsLotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      catalogVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_variant_id'],
      )!,
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      ),
      lotNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_number'],
      )!,
      batchNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_number'],
      ),
      manufacturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}manufactured_at'],
      ),
      bestBeforeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}best_before_at'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsLotsTable createAlias(String alias) {
    return $WmsLotsTable(attachedDatabase, alias);
  }
}

class WmsLotRow extends DataClass implements Insertable<WmsLotRow> {
  final String id;
  final String catalogVariantId;
  final String? sku;
  final String lotNumber;
  final String? batchNumber;
  final DateTime? manufacturedAt;
  final DateTime? bestBeforeAt;
  final DateTime? expiresAt;

  /// `available` `hold` `quarantine` `expired`.
  final String status;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsLotRow({
    required this.id,
    required this.catalogVariantId,
    this.sku,
    required this.lotNumber,
    this.batchNumber,
    this.manufacturedAt,
    this.bestBeforeAt,
    this.expiresAt,
    required this.status,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['catalog_variant_id'] = Variable<String>(catalogVariantId);
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    map['lot_number'] = Variable<String>(lotNumber);
    if (!nullToAbsent || batchNumber != null) {
      map['batch_number'] = Variable<String>(batchNumber);
    }
    if (!nullToAbsent || manufacturedAt != null) {
      map['manufactured_at'] = Variable<DateTime>(manufacturedAt);
    }
    if (!nullToAbsent || bestBeforeAt != null) {
      map['best_before_at'] = Variable<DateTime>(bestBeforeAt);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsLotsCompanion toCompanion(bool nullToAbsent) {
    return WmsLotsCompanion(
      id: Value(id),
      catalogVariantId: Value(catalogVariantId),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      lotNumber: Value(lotNumber),
      batchNumber: batchNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(batchNumber),
      manufacturedAt: manufacturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(manufacturedAt),
      bestBeforeAt: bestBeforeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(bestBeforeAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      status: Value(status),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsLotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsLotRow(
      id: serializer.fromJson<String>(json['id']),
      catalogVariantId: serializer.fromJson<String>(json['catalogVariantId']),
      sku: serializer.fromJson<String?>(json['sku']),
      lotNumber: serializer.fromJson<String>(json['lotNumber']),
      batchNumber: serializer.fromJson<String?>(json['batchNumber']),
      manufacturedAt: serializer.fromJson<DateTime?>(json['manufacturedAt']),
      bestBeforeAt: serializer.fromJson<DateTime?>(json['bestBeforeAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      status: serializer.fromJson<String>(json['status']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'catalogVariantId': serializer.toJson<String>(catalogVariantId),
      'sku': serializer.toJson<String?>(sku),
      'lotNumber': serializer.toJson<String>(lotNumber),
      'batchNumber': serializer.toJson<String?>(batchNumber),
      'manufacturedAt': serializer.toJson<DateTime?>(manufacturedAt),
      'bestBeforeAt': serializer.toJson<DateTime?>(bestBeforeAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'status': serializer.toJson<String>(status),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsLotRow copyWith({
    String? id,
    String? catalogVariantId,
    Value<String?> sku = const Value.absent(),
    String? lotNumber,
    Value<String?> batchNumber = const Value.absent(),
    Value<DateTime?> manufacturedAt = const Value.absent(),
    Value<DateTime?> bestBeforeAt = const Value.absent(),
    Value<DateTime?> expiresAt = const Value.absent(),
    String? status,
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsLotRow(
    id: id ?? this.id,
    catalogVariantId: catalogVariantId ?? this.catalogVariantId,
    sku: sku.present ? sku.value : this.sku,
    lotNumber: lotNumber ?? this.lotNumber,
    batchNumber: batchNumber.present ? batchNumber.value : this.batchNumber,
    manufacturedAt: manufacturedAt.present
        ? manufacturedAt.value
        : this.manufacturedAt,
    bestBeforeAt: bestBeforeAt.present ? bestBeforeAt.value : this.bestBeforeAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    status: status ?? this.status,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsLotRow copyWithCompanion(WmsLotsCompanion data) {
    return WmsLotRow(
      id: data.id.present ? data.id.value : this.id,
      catalogVariantId: data.catalogVariantId.present
          ? data.catalogVariantId.value
          : this.catalogVariantId,
      sku: data.sku.present ? data.sku.value : this.sku,
      lotNumber: data.lotNumber.present ? data.lotNumber.value : this.lotNumber,
      batchNumber: data.batchNumber.present
          ? data.batchNumber.value
          : this.batchNumber,
      manufacturedAt: data.manufacturedAt.present
          ? data.manufacturedAt.value
          : this.manufacturedAt,
      bestBeforeAt: data.bestBeforeAt.present
          ? data.bestBeforeAt.value
          : this.bestBeforeAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      status: data.status.present ? data.status.value : this.status,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsLotRow(')
          ..write('id: $id, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('sku: $sku, ')
          ..write('lotNumber: $lotNumber, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('manufacturedAt: $manufacturedAt, ')
          ..write('bestBeforeAt: $bestBeforeAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('status: $status, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    catalogVariantId,
    sku,
    lotNumber,
    batchNumber,
    manufacturedAt,
    bestBeforeAt,
    expiresAt,
    status,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsLotRow &&
          other.id == this.id &&
          other.catalogVariantId == this.catalogVariantId &&
          other.sku == this.sku &&
          other.lotNumber == this.lotNumber &&
          other.batchNumber == this.batchNumber &&
          other.manufacturedAt == this.manufacturedAt &&
          other.bestBeforeAt == this.bestBeforeAt &&
          other.expiresAt == this.expiresAt &&
          other.status == this.status &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsLotsCompanion extends UpdateCompanion<WmsLotRow> {
  final Value<String> id;
  final Value<String> catalogVariantId;
  final Value<String?> sku;
  final Value<String> lotNumber;
  final Value<String?> batchNumber;
  final Value<DateTime?> manufacturedAt;
  final Value<DateTime?> bestBeforeAt;
  final Value<DateTime?> expiresAt;
  final Value<String> status;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsLotsCompanion({
    this.id = const Value.absent(),
    this.catalogVariantId = const Value.absent(),
    this.sku = const Value.absent(),
    this.lotNumber = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.manufacturedAt = const Value.absent(),
    this.bestBeforeAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.status = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsLotsCompanion.insert({
    required String id,
    required String catalogVariantId,
    this.sku = const Value.absent(),
    required String lotNumber,
    this.batchNumber = const Value.absent(),
    this.manufacturedAt = const Value.absent(),
    this.bestBeforeAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.status = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       catalogVariantId = Value(catalogVariantId),
       lotNumber = Value(lotNumber);
  static Insertable<WmsLotRow> custom({
    Expression<String>? id,
    Expression<String>? catalogVariantId,
    Expression<String>? sku,
    Expression<String>? lotNumber,
    Expression<String>? batchNumber,
    Expression<DateTime>? manufacturedAt,
    Expression<DateTime>? bestBeforeAt,
    Expression<DateTime>? expiresAt,
    Expression<String>? status,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (catalogVariantId != null) 'catalog_variant_id': catalogVariantId,
      if (sku != null) 'sku': sku,
      if (lotNumber != null) 'lot_number': lotNumber,
      if (batchNumber != null) 'batch_number': batchNumber,
      if (manufacturedAt != null) 'manufactured_at': manufacturedAt,
      if (bestBeforeAt != null) 'best_before_at': bestBeforeAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (status != null) 'status': status,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsLotsCompanion copyWith({
    Value<String>? id,
    Value<String>? catalogVariantId,
    Value<String?>? sku,
    Value<String>? lotNumber,
    Value<String?>? batchNumber,
    Value<DateTime?>? manufacturedAt,
    Value<DateTime?>? bestBeforeAt,
    Value<DateTime?>? expiresAt,
    Value<String>? status,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsLotsCompanion(
      id: id ?? this.id,
      catalogVariantId: catalogVariantId ?? this.catalogVariantId,
      sku: sku ?? this.sku,
      lotNumber: lotNumber ?? this.lotNumber,
      batchNumber: batchNumber ?? this.batchNumber,
      manufacturedAt: manufacturedAt ?? this.manufacturedAt,
      bestBeforeAt: bestBeforeAt ?? this.bestBeforeAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (catalogVariantId.present) {
      map['catalog_variant_id'] = Variable<String>(catalogVariantId.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (lotNumber.present) {
      map['lot_number'] = Variable<String>(lotNumber.value);
    }
    if (batchNumber.present) {
      map['batch_number'] = Variable<String>(batchNumber.value);
    }
    if (manufacturedAt.present) {
      map['manufactured_at'] = Variable<DateTime>(manufacturedAt.value);
    }
    if (bestBeforeAt.present) {
      map['best_before_at'] = Variable<DateTime>(bestBeforeAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsLotsCompanion(')
          ..write('id: $id, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('sku: $sku, ')
          ..write('lotNumber: $lotNumber, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('manufacturedAt: $manufacturedAt, ')
          ..write('bestBeforeAt: $bestBeforeAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('status: $status, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsBalancesTable extends WmsBalances
    with TableInfo<$WmsBalancesTable, WmsBalanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsBalancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catalogVariantIdMeta = const VerificationMeta(
    'catalogVariantId',
  );
  @override
  late final GeneratedColumn<String> catalogVariantId = GeneratedColumn<String>(
    'catalog_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
    'serial_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityOnHandMeta = const VerificationMeta(
    'quantityOnHand',
  );
  @override
  late final GeneratedColumn<double> quantityOnHand = GeneratedColumn<double>(
    'quantity_on_hand',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quantityReservedMeta = const VerificationMeta(
    'quantityReserved',
  );
  @override
  late final GeneratedColumn<double> quantityReserved = GeneratedColumn<double>(
    'quantity_reserved',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quantityAllocatedMeta = const VerificationMeta(
    'quantityAllocated',
  );
  @override
  late final GeneratedColumn<double> quantityAllocated =
      GeneratedColumn<double>(
        'quantity_allocated',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _quantityAvailableMeta = const VerificationMeta(
    'quantityAvailable',
  );
  @override
  late final GeneratedColumn<double> quantityAvailable =
      GeneratedColumn<double>(
        'quantity_available',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    warehouseId,
    locationId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantityOnHand,
    quantityReserved,
    quantityAllocated,
    quantityAvailable,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_balances';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsBalanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warehouseIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('catalog_variant_id')) {
      context.handle(
        _catalogVariantIdMeta,
        catalogVariantId.isAcceptableOrUnknown(
          data['catalog_variant_id']!,
          _catalogVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogVariantIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    }
    if (data.containsKey('quantity_on_hand')) {
      context.handle(
        _quantityOnHandMeta,
        quantityOnHand.isAcceptableOrUnknown(
          data['quantity_on_hand']!,
          _quantityOnHandMeta,
        ),
      );
    }
    if (data.containsKey('quantity_reserved')) {
      context.handle(
        _quantityReservedMeta,
        quantityReserved.isAcceptableOrUnknown(
          data['quantity_reserved']!,
          _quantityReservedMeta,
        ),
      );
    }
    if (data.containsKey('quantity_allocated')) {
      context.handle(
        _quantityAllocatedMeta,
        quantityAllocated.isAcceptableOrUnknown(
          data['quantity_allocated']!,
          _quantityAllocatedMeta,
        ),
      );
    }
    if (data.containsKey('quantity_available')) {
      context.handle(
        _quantityAvailableMeta,
        quantityAvailable.isAcceptableOrUnknown(
          data['quantity_available']!,
          _quantityAvailableMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsBalanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsBalanceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      catalogVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_variant_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      ),
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_number'],
      ),
      quantityOnHand: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_on_hand'],
      )!,
      quantityReserved: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_reserved'],
      )!,
      quantityAllocated: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_allocated'],
      )!,
      quantityAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_available'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsBalancesTable createAlias(String alias) {
    return $WmsBalancesTable(attachedDatabase, alias);
  }
}

class WmsBalanceRow extends DataClass implements Insertable<WmsBalanceRow> {
  final String id;
  final String warehouseId;
  final String locationId;
  final String catalogVariantId;
  final String? lotId;
  final String? serialNumber;
  final double quantityOnHand;
  final double quantityReserved;
  final double quantityAllocated;
  final double quantityAvailable;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsBalanceRow({
    required this.id,
    required this.warehouseId,
    required this.locationId,
    required this.catalogVariantId,
    this.lotId,
    this.serialNumber,
    required this.quantityOnHand,
    required this.quantityReserved,
    required this.quantityAllocated,
    required this.quantityAvailable,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['warehouse_id'] = Variable<String>(warehouseId);
    map['location_id'] = Variable<String>(locationId);
    map['catalog_variant_id'] = Variable<String>(catalogVariantId);
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<String>(lotId);
    }
    if (!nullToAbsent || serialNumber != null) {
      map['serial_number'] = Variable<String>(serialNumber);
    }
    map['quantity_on_hand'] = Variable<double>(quantityOnHand);
    map['quantity_reserved'] = Variable<double>(quantityReserved);
    map['quantity_allocated'] = Variable<double>(quantityAllocated);
    map['quantity_available'] = Variable<double>(quantityAvailable);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsBalancesCompanion toCompanion(bool nullToAbsent) {
    return WmsBalancesCompanion(
      id: Value(id),
      warehouseId: Value(warehouseId),
      locationId: Value(locationId),
      catalogVariantId: Value(catalogVariantId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
      serialNumber: serialNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(serialNumber),
      quantityOnHand: Value(quantityOnHand),
      quantityReserved: Value(quantityReserved),
      quantityAllocated: Value(quantityAllocated),
      quantityAvailable: Value(quantityAvailable),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsBalanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsBalanceRow(
      id: serializer.fromJson<String>(json['id']),
      warehouseId: serializer.fromJson<String>(json['warehouseId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      catalogVariantId: serializer.fromJson<String>(json['catalogVariantId']),
      lotId: serializer.fromJson<String?>(json['lotId']),
      serialNumber: serializer.fromJson<String?>(json['serialNumber']),
      quantityOnHand: serializer.fromJson<double>(json['quantityOnHand']),
      quantityReserved: serializer.fromJson<double>(json['quantityReserved']),
      quantityAllocated: serializer.fromJson<double>(json['quantityAllocated']),
      quantityAvailable: serializer.fromJson<double>(json['quantityAvailable']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'warehouseId': serializer.toJson<String>(warehouseId),
      'locationId': serializer.toJson<String>(locationId),
      'catalogVariantId': serializer.toJson<String>(catalogVariantId),
      'lotId': serializer.toJson<String?>(lotId),
      'serialNumber': serializer.toJson<String?>(serialNumber),
      'quantityOnHand': serializer.toJson<double>(quantityOnHand),
      'quantityReserved': serializer.toJson<double>(quantityReserved),
      'quantityAllocated': serializer.toJson<double>(quantityAllocated),
      'quantityAvailable': serializer.toJson<double>(quantityAvailable),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsBalanceRow copyWith({
    String? id,
    String? warehouseId,
    String? locationId,
    String? catalogVariantId,
    Value<String?> lotId = const Value.absent(),
    Value<String?> serialNumber = const Value.absent(),
    double? quantityOnHand,
    double? quantityReserved,
    double? quantityAllocated,
    double? quantityAvailable,
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsBalanceRow(
    id: id ?? this.id,
    warehouseId: warehouseId ?? this.warehouseId,
    locationId: locationId ?? this.locationId,
    catalogVariantId: catalogVariantId ?? this.catalogVariantId,
    lotId: lotId.present ? lotId.value : this.lotId,
    serialNumber: serialNumber.present ? serialNumber.value : this.serialNumber,
    quantityOnHand: quantityOnHand ?? this.quantityOnHand,
    quantityReserved: quantityReserved ?? this.quantityReserved,
    quantityAllocated: quantityAllocated ?? this.quantityAllocated,
    quantityAvailable: quantityAvailable ?? this.quantityAvailable,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsBalanceRow copyWithCompanion(WmsBalancesCompanion data) {
    return WmsBalanceRow(
      id: data.id.present ? data.id.value : this.id,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      catalogVariantId: data.catalogVariantId.present
          ? data.catalogVariantId.value
          : this.catalogVariantId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      quantityOnHand: data.quantityOnHand.present
          ? data.quantityOnHand.value
          : this.quantityOnHand,
      quantityReserved: data.quantityReserved.present
          ? data.quantityReserved.value
          : this.quantityReserved,
      quantityAllocated: data.quantityAllocated.present
          ? data.quantityAllocated.value
          : this.quantityAllocated,
      quantityAvailable: data.quantityAvailable.present
          ? data.quantityAvailable.value
          : this.quantityAvailable,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsBalanceRow(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('locationId: $locationId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantityOnHand: $quantityOnHand, ')
          ..write('quantityReserved: $quantityReserved, ')
          ..write('quantityAllocated: $quantityAllocated, ')
          ..write('quantityAvailable: $quantityAvailable, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    warehouseId,
    locationId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantityOnHand,
    quantityReserved,
    quantityAllocated,
    quantityAvailable,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsBalanceRow &&
          other.id == this.id &&
          other.warehouseId == this.warehouseId &&
          other.locationId == this.locationId &&
          other.catalogVariantId == this.catalogVariantId &&
          other.lotId == this.lotId &&
          other.serialNumber == this.serialNumber &&
          other.quantityOnHand == this.quantityOnHand &&
          other.quantityReserved == this.quantityReserved &&
          other.quantityAllocated == this.quantityAllocated &&
          other.quantityAvailable == this.quantityAvailable &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsBalancesCompanion extends UpdateCompanion<WmsBalanceRow> {
  final Value<String> id;
  final Value<String> warehouseId;
  final Value<String> locationId;
  final Value<String> catalogVariantId;
  final Value<String?> lotId;
  final Value<String?> serialNumber;
  final Value<double> quantityOnHand;
  final Value<double> quantityReserved;
  final Value<double> quantityAllocated;
  final Value<double> quantityAvailable;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsBalancesCompanion({
    this.id = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.catalogVariantId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.quantityOnHand = const Value.absent(),
    this.quantityReserved = const Value.absent(),
    this.quantityAllocated = const Value.absent(),
    this.quantityAvailable = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsBalancesCompanion.insert({
    required String id,
    required String warehouseId,
    required String locationId,
    required String catalogVariantId,
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.quantityOnHand = const Value.absent(),
    this.quantityReserved = const Value.absent(),
    this.quantityAllocated = const Value.absent(),
    this.quantityAvailable = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       warehouseId = Value(warehouseId),
       locationId = Value(locationId),
       catalogVariantId = Value(catalogVariantId);
  static Insertable<WmsBalanceRow> custom({
    Expression<String>? id,
    Expression<String>? warehouseId,
    Expression<String>? locationId,
    Expression<String>? catalogVariantId,
    Expression<String>? lotId,
    Expression<String>? serialNumber,
    Expression<double>? quantityOnHand,
    Expression<double>? quantityReserved,
    Expression<double>? quantityAllocated,
    Expression<double>? quantityAvailable,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (locationId != null) 'location_id': locationId,
      if (catalogVariantId != null) 'catalog_variant_id': catalogVariantId,
      if (lotId != null) 'lot_id': lotId,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (quantityOnHand != null) 'quantity_on_hand': quantityOnHand,
      if (quantityReserved != null) 'quantity_reserved': quantityReserved,
      if (quantityAllocated != null) 'quantity_allocated': quantityAllocated,
      if (quantityAvailable != null) 'quantity_available': quantityAvailable,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsBalancesCompanion copyWith({
    Value<String>? id,
    Value<String>? warehouseId,
    Value<String>? locationId,
    Value<String>? catalogVariantId,
    Value<String?>? lotId,
    Value<String?>? serialNumber,
    Value<double>? quantityOnHand,
    Value<double>? quantityReserved,
    Value<double>? quantityAllocated,
    Value<double>? quantityAvailable,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsBalancesCompanion(
      id: id ?? this.id,
      warehouseId: warehouseId ?? this.warehouseId,
      locationId: locationId ?? this.locationId,
      catalogVariantId: catalogVariantId ?? this.catalogVariantId,
      lotId: lotId ?? this.lotId,
      serialNumber: serialNumber ?? this.serialNumber,
      quantityOnHand: quantityOnHand ?? this.quantityOnHand,
      quantityReserved: quantityReserved ?? this.quantityReserved,
      quantityAllocated: quantityAllocated ?? this.quantityAllocated,
      quantityAvailable: quantityAvailable ?? this.quantityAvailable,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (catalogVariantId.present) {
      map['catalog_variant_id'] = Variable<String>(catalogVariantId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (quantityOnHand.present) {
      map['quantity_on_hand'] = Variable<double>(quantityOnHand.value);
    }
    if (quantityReserved.present) {
      map['quantity_reserved'] = Variable<double>(quantityReserved.value);
    }
    if (quantityAllocated.present) {
      map['quantity_allocated'] = Variable<double>(quantityAllocated.value);
    }
    if (quantityAvailable.present) {
      map['quantity_available'] = Variable<double>(quantityAvailable.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsBalancesCompanion(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('locationId: $locationId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantityOnHand: $quantityOnHand, ')
          ..write('quantityReserved: $quantityReserved, ')
          ..write('quantityAllocated: $quantityAllocated, ')
          ..write('quantityAvailable: $quantityAvailable, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsReservationsTable extends WmsReservations
    with TableInfo<$WmsReservationsTable, WmsReservationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsReservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catalogVariantIdMeta = const VerificationMeta(
    'catalogVariantId',
  );
  @override
  late final GeneratedColumn<String> catalogVariantId = GeneratedColumn<String>(
    'catalog_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
    'serial_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    warehouseId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantity,
    sourceType,
    sourceId,
    expiresAt,
    status,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_reservations';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsReservationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warehouseIdMeta);
    }
    if (data.containsKey('catalog_variant_id')) {
      context.handle(
        _catalogVariantIdMeta,
        catalogVariantId.isAcceptableOrUnknown(
          data['catalog_variant_id']!,
          _catalogVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogVariantIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsReservationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsReservationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      )!,
      catalogVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_variant_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      ),
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_number'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsReservationsTable createAlias(String alias) {
    return $WmsReservationsTable(attachedDatabase, alias);
  }
}

class WmsReservationRow extends DataClass
    implements Insertable<WmsReservationRow> {
  final String id;
  final String warehouseId;
  final String catalogVariantId;
  final String? lotId;
  final String? serialNumber;
  final double quantity;

  /// `order` `transfer` `manual`.
  final String sourceType;
  final String sourceId;
  final DateTime? expiresAt;

  /// `active` `released` `fulfilled`.
  final String status;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsReservationRow({
    required this.id,
    required this.warehouseId,
    required this.catalogVariantId,
    this.lotId,
    this.serialNumber,
    required this.quantity,
    required this.sourceType,
    required this.sourceId,
    this.expiresAt,
    required this.status,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['warehouse_id'] = Variable<String>(warehouseId);
    map['catalog_variant_id'] = Variable<String>(catalogVariantId);
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<String>(lotId);
    }
    if (!nullToAbsent || serialNumber != null) {
      map['serial_number'] = Variable<String>(serialNumber);
    }
    map['quantity'] = Variable<double>(quantity);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsReservationsCompanion toCompanion(bool nullToAbsent) {
    return WmsReservationsCompanion(
      id: Value(id),
      warehouseId: Value(warehouseId),
      catalogVariantId: Value(catalogVariantId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
      serialNumber: serialNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(serialNumber),
      quantity: Value(quantity),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      status: Value(status),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsReservationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsReservationRow(
      id: serializer.fromJson<String>(json['id']),
      warehouseId: serializer.fromJson<String>(json['warehouseId']),
      catalogVariantId: serializer.fromJson<String>(json['catalogVariantId']),
      lotId: serializer.fromJson<String?>(json['lotId']),
      serialNumber: serializer.fromJson<String?>(json['serialNumber']),
      quantity: serializer.fromJson<double>(json['quantity']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      status: serializer.fromJson<String>(json['status']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'warehouseId': serializer.toJson<String>(warehouseId),
      'catalogVariantId': serializer.toJson<String>(catalogVariantId),
      'lotId': serializer.toJson<String?>(lotId),
      'serialNumber': serializer.toJson<String?>(serialNumber),
      'quantity': serializer.toJson<double>(quantity),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'status': serializer.toJson<String>(status),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsReservationRow copyWith({
    String? id,
    String? warehouseId,
    String? catalogVariantId,
    Value<String?> lotId = const Value.absent(),
    Value<String?> serialNumber = const Value.absent(),
    double? quantity,
    String? sourceType,
    String? sourceId,
    Value<DateTime?> expiresAt = const Value.absent(),
    String? status,
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsReservationRow(
    id: id ?? this.id,
    warehouseId: warehouseId ?? this.warehouseId,
    catalogVariantId: catalogVariantId ?? this.catalogVariantId,
    lotId: lotId.present ? lotId.value : this.lotId,
    serialNumber: serialNumber.present ? serialNumber.value : this.serialNumber,
    quantity: quantity ?? this.quantity,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId ?? this.sourceId,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    status: status ?? this.status,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsReservationRow copyWithCompanion(WmsReservationsCompanion data) {
    return WmsReservationRow(
      id: data.id.present ? data.id.value : this.id,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      catalogVariantId: data.catalogVariantId.present
          ? data.catalogVariantId.value
          : this.catalogVariantId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      status: data.status.present ? data.status.value : this.status,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsReservationRow(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantity: $quantity, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('status: $status, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    warehouseId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantity,
    sourceType,
    sourceId,
    expiresAt,
    status,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsReservationRow &&
          other.id == this.id &&
          other.warehouseId == this.warehouseId &&
          other.catalogVariantId == this.catalogVariantId &&
          other.lotId == this.lotId &&
          other.serialNumber == this.serialNumber &&
          other.quantity == this.quantity &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.expiresAt == this.expiresAt &&
          other.status == this.status &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsReservationsCompanion extends UpdateCompanion<WmsReservationRow> {
  final Value<String> id;
  final Value<String> warehouseId;
  final Value<String> catalogVariantId;
  final Value<String?> lotId;
  final Value<String?> serialNumber;
  final Value<double> quantity;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<DateTime?> expiresAt;
  final Value<String> status;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsReservationsCompanion({
    this.id = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.catalogVariantId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.quantity = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.status = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsReservationsCompanion.insert({
    required String id,
    required String warehouseId,
    required String catalogVariantId,
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    required double quantity,
    required String sourceType,
    required String sourceId,
    this.expiresAt = const Value.absent(),
    this.status = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       warehouseId = Value(warehouseId),
       catalogVariantId = Value(catalogVariantId),
       quantity = Value(quantity),
       sourceType = Value(sourceType),
       sourceId = Value(sourceId);
  static Insertable<WmsReservationRow> custom({
    Expression<String>? id,
    Expression<String>? warehouseId,
    Expression<String>? catalogVariantId,
    Expression<String>? lotId,
    Expression<String>? serialNumber,
    Expression<double>? quantity,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<DateTime>? expiresAt,
    Expression<String>? status,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (catalogVariantId != null) 'catalog_variant_id': catalogVariantId,
      if (lotId != null) 'lot_id': lotId,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (quantity != null) 'quantity': quantity,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (status != null) 'status': status,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsReservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? warehouseId,
    Value<String>? catalogVariantId,
    Value<String?>? lotId,
    Value<String?>? serialNumber,
    Value<double>? quantity,
    Value<String>? sourceType,
    Value<String>? sourceId,
    Value<DateTime?>? expiresAt,
    Value<String>? status,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsReservationsCompanion(
      id: id ?? this.id,
      warehouseId: warehouseId ?? this.warehouseId,
      catalogVariantId: catalogVariantId ?? this.catalogVariantId,
      lotId: lotId ?? this.lotId,
      serialNumber: serialNumber ?? this.serialNumber,
      quantity: quantity ?? this.quantity,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (catalogVariantId.present) {
      map['catalog_variant_id'] = Variable<String>(catalogVariantId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsReservationsCompanion(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantity: $quantity, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('status: $status, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsMovementsTable extends WmsMovements
    with TableInfo<$WmsMovementsTable, WmsMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationFromIdMeta = const VerificationMeta(
    'locationFromId',
  );
  @override
  late final GeneratedColumn<String> locationFromId = GeneratedColumn<String>(
    'location_from_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationToIdMeta = const VerificationMeta(
    'locationToId',
  );
  @override
  late final GeneratedColumn<String> locationToId = GeneratedColumn<String>(
    'location_to_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catalogVariantIdMeta = const VerificationMeta(
    'catalogVariantId',
  );
  @override
  late final GeneratedColumn<String> catalogVariantId = GeneratedColumn<String>(
    'catalog_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
    'serial_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceTypeMeta = const VerificationMeta(
    'referenceType',
  );
  @override
  late final GeneratedColumn<String> referenceType = GeneratedColumn<String>(
    'reference_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _performedByMeta = const VerificationMeta(
    'performedBy',
  );
  @override
  late final GeneratedColumn<String> performedBy = GeneratedColumn<String>(
    'performed_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _performedAtMeta = const VerificationMeta(
    'performedAt',
  );
  @override
  late final GeneratedColumn<DateTime> performedAt = GeneratedColumn<DateTime>(
    'performed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  @override
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    warehouseId,
    locationFromId,
    locationToId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantity,
    type,
    referenceType,
    referenceId,
    performedBy,
    performedAt,
    receivedAt,
    reason,
    reasonCode,
    serverVersion,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsMovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warehouseIdMeta);
    }
    if (data.containsKey('location_from_id')) {
      context.handle(
        _locationFromIdMeta,
        locationFromId.isAcceptableOrUnknown(
          data['location_from_id']!,
          _locationFromIdMeta,
        ),
      );
    }
    if (data.containsKey('location_to_id')) {
      context.handle(
        _locationToIdMeta,
        locationToId.isAcceptableOrUnknown(
          data['location_to_id']!,
          _locationToIdMeta,
        ),
      );
    }
    if (data.containsKey('catalog_variant_id')) {
      context.handle(
        _catalogVariantIdMeta,
        catalogVariantId.isAcceptableOrUnknown(
          data['catalog_variant_id']!,
          _catalogVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogVariantIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('reference_type')) {
      context.handle(
        _referenceTypeMeta,
        referenceType.isAcceptableOrUnknown(
          data['reference_type']!,
          _referenceTypeMeta,
        ),
      );
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    }
    if (data.containsKey('performed_by')) {
      context.handle(
        _performedByMeta,
        performedBy.isAcceptableOrUnknown(
          data['performed_by']!,
          _performedByMeta,
        ),
      );
    }
    if (data.containsKey('performed_at')) {
      context.handle(
        _performedAtMeta,
        performedAt.isAcceptableOrUnknown(
          data['performed_at']!,
          _performedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedAtMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsMovementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      )!,
      locationFromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_from_id'],
      ),
      locationToId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_to_id'],
      ),
      catalogVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_variant_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      ),
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_number'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      referenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_type'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      ),
      performedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_by'],
      ),
      performedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}performed_at'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $WmsMovementsTable createAlias(String alias) {
    return $WmsMovementsTable(attachedDatabase, alias);
  }
}

class WmsMovementRow extends DataClass implements Insertable<WmsMovementRow> {
  final String id;
  final String warehouseId;
  final String? locationFromId;
  final String? locationToId;
  final String catalogVariantId;
  final String? lotId;
  final String? serialNumber;
  final double quantity;

  /// `receipt` `putaway` `pick` `pack` `ship` `adjust` `transfer`
  /// `cycle_count` `return_receive`.
  final String type;
  final String referenceType;
  final String? referenceId;
  final String? performedBy;
  final DateTime performedAt;
  final DateTime? receivedAt;
  final String? reason;
  final String? reasonCode;
  final String? serverVersion;
  final DateTime? serverUpdatedAt;
  const WmsMovementRow({
    required this.id,
    required this.warehouseId,
    this.locationFromId,
    this.locationToId,
    required this.catalogVariantId,
    this.lotId,
    this.serialNumber,
    required this.quantity,
    required this.type,
    required this.referenceType,
    this.referenceId,
    this.performedBy,
    required this.performedAt,
    this.receivedAt,
    this.reason,
    this.reasonCode,
    this.serverVersion,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['warehouse_id'] = Variable<String>(warehouseId);
    if (!nullToAbsent || locationFromId != null) {
      map['location_from_id'] = Variable<String>(locationFromId);
    }
    if (!nullToAbsent || locationToId != null) {
      map['location_to_id'] = Variable<String>(locationToId);
    }
    map['catalog_variant_id'] = Variable<String>(catalogVariantId);
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<String>(lotId);
    }
    if (!nullToAbsent || serialNumber != null) {
      map['serial_number'] = Variable<String>(serialNumber);
    }
    map['quantity'] = Variable<double>(quantity);
    map['type'] = Variable<String>(type);
    map['reference_type'] = Variable<String>(referenceType);
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<String>(referenceId);
    }
    if (!nullToAbsent || performedBy != null) {
      map['performed_by'] = Variable<String>(performedBy);
    }
    map['performed_at'] = Variable<DateTime>(performedAt);
    if (!nullToAbsent || receivedAt != null) {
      map['received_at'] = Variable<DateTime>(receivedAt);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || reasonCode != null) {
      map['reason_code'] = Variable<String>(reasonCode);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  WmsMovementsCompanion toCompanion(bool nullToAbsent) {
    return WmsMovementsCompanion(
      id: Value(id),
      warehouseId: Value(warehouseId),
      locationFromId: locationFromId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationFromId),
      locationToId: locationToId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationToId),
      catalogVariantId: Value(catalogVariantId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
      serialNumber: serialNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(serialNumber),
      quantity: Value(quantity),
      type: Value(type),
      referenceType: Value(referenceType),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      performedBy: performedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(performedBy),
      performedAt: Value(performedAt),
      receivedAt: receivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedAt),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      reasonCode: reasonCode == null && nullToAbsent
          ? const Value.absent()
          : Value(reasonCode),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory WmsMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsMovementRow(
      id: serializer.fromJson<String>(json['id']),
      warehouseId: serializer.fromJson<String>(json['warehouseId']),
      locationFromId: serializer.fromJson<String?>(json['locationFromId']),
      locationToId: serializer.fromJson<String?>(json['locationToId']),
      catalogVariantId: serializer.fromJson<String>(json['catalogVariantId']),
      lotId: serializer.fromJson<String?>(json['lotId']),
      serialNumber: serializer.fromJson<String?>(json['serialNumber']),
      quantity: serializer.fromJson<double>(json['quantity']),
      type: serializer.fromJson<String>(json['type']),
      referenceType: serializer.fromJson<String>(json['referenceType']),
      referenceId: serializer.fromJson<String?>(json['referenceId']),
      performedBy: serializer.fromJson<String?>(json['performedBy']),
      performedAt: serializer.fromJson<DateTime>(json['performedAt']),
      receivedAt: serializer.fromJson<DateTime?>(json['receivedAt']),
      reason: serializer.fromJson<String?>(json['reason']),
      reasonCode: serializer.fromJson<String?>(json['reasonCode']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'warehouseId': serializer.toJson<String>(warehouseId),
      'locationFromId': serializer.toJson<String?>(locationFromId),
      'locationToId': serializer.toJson<String?>(locationToId),
      'catalogVariantId': serializer.toJson<String>(catalogVariantId),
      'lotId': serializer.toJson<String?>(lotId),
      'serialNumber': serializer.toJson<String?>(serialNumber),
      'quantity': serializer.toJson<double>(quantity),
      'type': serializer.toJson<String>(type),
      'referenceType': serializer.toJson<String>(referenceType),
      'referenceId': serializer.toJson<String?>(referenceId),
      'performedBy': serializer.toJson<String?>(performedBy),
      'performedAt': serializer.toJson<DateTime>(performedAt),
      'receivedAt': serializer.toJson<DateTime?>(receivedAt),
      'reason': serializer.toJson<String?>(reason),
      'reasonCode': serializer.toJson<String?>(reasonCode),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  WmsMovementRow copyWith({
    String? id,
    String? warehouseId,
    Value<String?> locationFromId = const Value.absent(),
    Value<String?> locationToId = const Value.absent(),
    String? catalogVariantId,
    Value<String?> lotId = const Value.absent(),
    Value<String?> serialNumber = const Value.absent(),
    double? quantity,
    String? type,
    String? referenceType,
    Value<String?> referenceId = const Value.absent(),
    Value<String?> performedBy = const Value.absent(),
    DateTime? performedAt,
    Value<DateTime?> receivedAt = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> reasonCode = const Value.absent(),
    Value<String?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => WmsMovementRow(
    id: id ?? this.id,
    warehouseId: warehouseId ?? this.warehouseId,
    locationFromId: locationFromId.present
        ? locationFromId.value
        : this.locationFromId,
    locationToId: locationToId.present ? locationToId.value : this.locationToId,
    catalogVariantId: catalogVariantId ?? this.catalogVariantId,
    lotId: lotId.present ? lotId.value : this.lotId,
    serialNumber: serialNumber.present ? serialNumber.value : this.serialNumber,
    quantity: quantity ?? this.quantity,
    type: type ?? this.type,
    referenceType: referenceType ?? this.referenceType,
    referenceId: referenceId.present ? referenceId.value : this.referenceId,
    performedBy: performedBy.present ? performedBy.value : this.performedBy,
    performedAt: performedAt ?? this.performedAt,
    receivedAt: receivedAt.present ? receivedAt.value : this.receivedAt,
    reason: reason.present ? reason.value : this.reason,
    reasonCode: reasonCode.present ? reasonCode.value : this.reasonCode,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  WmsMovementRow copyWithCompanion(WmsMovementsCompanion data) {
    return WmsMovementRow(
      id: data.id.present ? data.id.value : this.id,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      locationFromId: data.locationFromId.present
          ? data.locationFromId.value
          : this.locationFromId,
      locationToId: data.locationToId.present
          ? data.locationToId.value
          : this.locationToId,
      catalogVariantId: data.catalogVariantId.present
          ? data.catalogVariantId.value
          : this.catalogVariantId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      type: data.type.present ? data.type.value : this.type,
      referenceType: data.referenceType.present
          ? data.referenceType.value
          : this.referenceType,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      performedBy: data.performedBy.present
          ? data.performedBy.value
          : this.performedBy,
      performedAt: data.performedAt.present
          ? data.performedAt.value
          : this.performedAt,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      reason: data.reason.present ? data.reason.value : this.reason,
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsMovementRow(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('locationFromId: $locationFromId, ')
          ..write('locationToId: $locationToId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantity: $quantity, ')
          ..write('type: $type, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('performedBy: $performedBy, ')
          ..write('performedAt: $performedAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('reason: $reason, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    warehouseId,
    locationFromId,
    locationToId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantity,
    type,
    referenceType,
    referenceId,
    performedBy,
    performedAt,
    receivedAt,
    reason,
    reasonCode,
    serverVersion,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsMovementRow &&
          other.id == this.id &&
          other.warehouseId == this.warehouseId &&
          other.locationFromId == this.locationFromId &&
          other.locationToId == this.locationToId &&
          other.catalogVariantId == this.catalogVariantId &&
          other.lotId == this.lotId &&
          other.serialNumber == this.serialNumber &&
          other.quantity == this.quantity &&
          other.type == this.type &&
          other.referenceType == this.referenceType &&
          other.referenceId == this.referenceId &&
          other.performedBy == this.performedBy &&
          other.performedAt == this.performedAt &&
          other.receivedAt == this.receivedAt &&
          other.reason == this.reason &&
          other.reasonCode == this.reasonCode &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class WmsMovementsCompanion extends UpdateCompanion<WmsMovementRow> {
  final Value<String> id;
  final Value<String> warehouseId;
  final Value<String?> locationFromId;
  final Value<String?> locationToId;
  final Value<String> catalogVariantId;
  final Value<String?> lotId;
  final Value<String?> serialNumber;
  final Value<double> quantity;
  final Value<String> type;
  final Value<String> referenceType;
  final Value<String?> referenceId;
  final Value<String?> performedBy;
  final Value<DateTime> performedAt;
  final Value<DateTime?> receivedAt;
  final Value<String?> reason;
  final Value<String?> reasonCode;
  final Value<String?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const WmsMovementsCompanion({
    this.id = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.locationFromId = const Value.absent(),
    this.locationToId = const Value.absent(),
    this.catalogVariantId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.quantity = const Value.absent(),
    this.type = const Value.absent(),
    this.referenceType = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.performedBy = const Value.absent(),
    this.performedAt = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsMovementsCompanion.insert({
    required String id,
    required String warehouseId,
    this.locationFromId = const Value.absent(),
    this.locationToId = const Value.absent(),
    required String catalogVariantId,
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    required double quantity,
    required String type,
    this.referenceType = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.performedBy = const Value.absent(),
    required DateTime performedAt,
    this.receivedAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       warehouseId = Value(warehouseId),
       catalogVariantId = Value(catalogVariantId),
       quantity = Value(quantity),
       type = Value(type),
       performedAt = Value(performedAt);
  static Insertable<WmsMovementRow> custom({
    Expression<String>? id,
    Expression<String>? warehouseId,
    Expression<String>? locationFromId,
    Expression<String>? locationToId,
    Expression<String>? catalogVariantId,
    Expression<String>? lotId,
    Expression<String>? serialNumber,
    Expression<double>? quantity,
    Expression<String>? type,
    Expression<String>? referenceType,
    Expression<String>? referenceId,
    Expression<String>? performedBy,
    Expression<DateTime>? performedAt,
    Expression<DateTime>? receivedAt,
    Expression<String>? reason,
    Expression<String>? reasonCode,
    Expression<String>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (locationFromId != null) 'location_from_id': locationFromId,
      if (locationToId != null) 'location_to_id': locationToId,
      if (catalogVariantId != null) 'catalog_variant_id': catalogVariantId,
      if (lotId != null) 'lot_id': lotId,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (quantity != null) 'quantity': quantity,
      if (type != null) 'type': type,
      if (referenceType != null) 'reference_type': referenceType,
      if (referenceId != null) 'reference_id': referenceId,
      if (performedBy != null) 'performed_by': performedBy,
      if (performedAt != null) 'performed_at': performedAt,
      if (receivedAt != null) 'received_at': receivedAt,
      if (reason != null) 'reason': reason,
      if (reasonCode != null) 'reason_code': reasonCode,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? warehouseId,
    Value<String?>? locationFromId,
    Value<String?>? locationToId,
    Value<String>? catalogVariantId,
    Value<String?>? lotId,
    Value<String?>? serialNumber,
    Value<double>? quantity,
    Value<String>? type,
    Value<String>? referenceType,
    Value<String?>? referenceId,
    Value<String?>? performedBy,
    Value<DateTime>? performedAt,
    Value<DateTime?>? receivedAt,
    Value<String?>? reason,
    Value<String?>? reasonCode,
    Value<String?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return WmsMovementsCompanion(
      id: id ?? this.id,
      warehouseId: warehouseId ?? this.warehouseId,
      locationFromId: locationFromId ?? this.locationFromId,
      locationToId: locationToId ?? this.locationToId,
      catalogVariantId: catalogVariantId ?? this.catalogVariantId,
      lotId: lotId ?? this.lotId,
      serialNumber: serialNumber ?? this.serialNumber,
      quantity: quantity ?? this.quantity,
      type: type ?? this.type,
      referenceType: referenceType ?? this.referenceType,
      referenceId: referenceId ?? this.referenceId,
      performedBy: performedBy ?? this.performedBy,
      performedAt: performedAt ?? this.performedAt,
      receivedAt: receivedAt ?? this.receivedAt,
      reason: reason ?? this.reason,
      reasonCode: reasonCode ?? this.reasonCode,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (locationFromId.present) {
      map['location_from_id'] = Variable<String>(locationFromId.value);
    }
    if (locationToId.present) {
      map['location_to_id'] = Variable<String>(locationToId.value);
    }
    if (catalogVariantId.present) {
      map['catalog_variant_id'] = Variable<String>(catalogVariantId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (referenceType.present) {
      map['reference_type'] = Variable<String>(referenceType.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (performedBy.present) {
      map['performed_by'] = Variable<String>(performedBy.value);
    }
    if (performedAt.present) {
      map['performed_at'] = Variable<DateTime>(performedAt.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsMovementsCompanion(')
          ..write('id: $id, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('locationFromId: $locationFromId, ')
          ..write('locationToId: $locationToId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantity: $quantity, ')
          ..write('type: $type, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('performedBy: $performedBy, ')
          ..write('performedAt: $performedAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('reason: $reason, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsAsnsTable extends WmsAsns with TableInfo<$WmsAsnsTable, WmsAsnRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsAsnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntitySyncStatus, String>
  syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EntitySyncStatus>($WmsAsnsTable.$convertersyncStatus);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'local_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vendorIdMeta = const VerificationMeta(
    'vendorId',
  );
  @override
  late final GeneratedColumn<String> vendorId = GeneratedColumn<String>(
    'vendor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedAtMeta = const VerificationMeta(
    'expectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> expectedAt = GeneratedColumn<DateTime>(
    'expected_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceNumberMeta = const VerificationMeta(
    'referenceNumber',
  );
  @override
  late final GeneratedColumn<String> referenceNumber = GeneratedColumn<String>(
    'reference_number',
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
  List<GeneratedColumn> get $columns => [
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    warehouseId,
    vendorId,
    status,
    expectedAt,
    referenceNumber,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_asns';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsAsnRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('local_updated_at')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['local_updated_at']!,
          _localUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warehouseIdMeta);
    }
    if (data.containsKey('vendor_id')) {
      context.handle(
        _vendorIdMeta,
        vendorId.isAcceptableOrUnknown(data['vendor_id']!, _vendorIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('expected_at')) {
      context.handle(
        _expectedAtMeta,
        expectedAt.isAcceptableOrUnknown(data['expected_at']!, _expectedAtMeta),
      );
    }
    if (data.containsKey('reference_number')) {
      context.handle(
        _referenceNumberMeta,
        referenceNumber.isAcceptableOrUnknown(
          data['reference_number']!,
          _referenceNumberMeta,
        ),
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
  WmsAsnRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsAsnRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: $WmsAsnsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}local_updated_at'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      )!,
      vendorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vendor_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      expectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expected_at'],
      ),
      referenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_number'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WmsAsnsTable createAlias(String alias) {
    return $WmsAsnsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntitySyncStatus, String, String>
  $convertersyncStatus = const EnumNameConverter<EntitySyncStatus>(
    EntitySyncStatus.values,
  );
}

class WmsAsnRow extends DataClass implements Insertable<WmsAsnRow> {
  /// Client-generated UUID, identical to the id in Open Mercato.
  final String id;

  /// Opaque version token last confirmed by the server (`null` = never synced).
  final String? serverVersion;
  final EntitySyncStatus syncStatus;

  /// Local tombstone: deleted locally, delete not yet confirmed by the server.
  final bool isDeleted;
  final DateTime? serverUpdatedAt;
  final DateTime localUpdatedAt;
  final String warehouseId;
  final String? vendorId;

  /// `draft` `in_transit` `received` `closed` (server-defined).
  final String status;
  final DateTime? expectedAt;
  final String? referenceNumber;
  final String? notes;
  const WmsAsnRow({
    required this.id,
    this.serverVersion,
    required this.syncStatus,
    required this.isDeleted,
    this.serverUpdatedAt,
    required this.localUpdatedAt,
    required this.warehouseId,
    this.vendorId,
    required this.status,
    this.expectedAt,
    this.referenceNumber,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    {
      map['sync_status'] = Variable<String>(
        $WmsAsnsTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    map['warehouse_id'] = Variable<String>(warehouseId);
    if (!nullToAbsent || vendorId != null) {
      map['vendor_id'] = Variable<String>(vendorId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || expectedAt != null) {
      map['expected_at'] = Variable<DateTime>(expectedAt);
    }
    if (!nullToAbsent || referenceNumber != null) {
      map['reference_number'] = Variable<String>(referenceNumber);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WmsAsnsCompanion toCompanion(bool nullToAbsent) {
    return WmsAsnsCompanion(
      id: Value(id),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: Value(localUpdatedAt),
      warehouseId: Value(warehouseId),
      vendorId: vendorId == null && nullToAbsent
          ? const Value.absent()
          : Value(vendorId),
      status: Value(status),
      expectedAt: expectedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedAt),
      referenceNumber: referenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNumber),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WmsAsnRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsAsnRow(
      id: serializer.fromJson<String>(json['id']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      syncStatus: $WmsAsnsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
      warehouseId: serializer.fromJson<String>(json['warehouseId']),
      vendorId: serializer.fromJson<String?>(json['vendorId']),
      status: serializer.fromJson<String>(json['status']),
      expectedAt: serializer.fromJson<DateTime?>(json['expectedAt']),
      referenceNumber: serializer.fromJson<String?>(json['referenceNumber']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'syncStatus': serializer.toJson<String>(
        $WmsAsnsTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
      'warehouseId': serializer.toJson<String>(warehouseId),
      'vendorId': serializer.toJson<String?>(vendorId),
      'status': serializer.toJson<String>(status),
      'expectedAt': serializer.toJson<DateTime?>(expectedAt),
      'referenceNumber': serializer.toJson<String?>(referenceNumber),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WmsAsnRow copyWith({
    String? id,
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? syncStatus,
    bool? isDeleted,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    DateTime? localUpdatedAt,
    String? warehouseId,
    Value<String?> vendorId = const Value.absent(),
    String? status,
    Value<DateTime?> expectedAt = const Value.absent(),
    Value<String?> referenceNumber = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WmsAsnRow(
    id: id ?? this.id,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    isDeleted: isDeleted ?? this.isDeleted,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
    warehouseId: warehouseId ?? this.warehouseId,
    vendorId: vendorId.present ? vendorId.value : this.vendorId,
    status: status ?? this.status,
    expectedAt: expectedAt.present ? expectedAt.value : this.expectedAt,
    referenceNumber: referenceNumber.present
        ? referenceNumber.value
        : this.referenceNumber,
    notes: notes.present ? notes.value : this.notes,
  );
  WmsAsnRow copyWithCompanion(WmsAsnsCompanion data) {
    return WmsAsnRow(
      id: data.id.present ? data.id.value : this.id,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      vendorId: data.vendorId.present ? data.vendorId.value : this.vendorId,
      status: data.status.present ? data.status.value : this.status,
      expectedAt: data.expectedAt.present
          ? data.expectedAt.value
          : this.expectedAt,
      referenceNumber: data.referenceNumber.present
          ? data.referenceNumber.value
          : this.referenceNumber,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsAsnRow(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('vendorId: $vendorId, ')
          ..write('status: $status, ')
          ..write('expectedAt: $expectedAt, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    warehouseId,
    vendorId,
    status,
    expectedAt,
    referenceNumber,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsAsnRow &&
          other.id == this.id &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.warehouseId == this.warehouseId &&
          other.vendorId == this.vendorId &&
          other.status == this.status &&
          other.expectedAt == this.expectedAt &&
          other.referenceNumber == this.referenceNumber &&
          other.notes == this.notes);
}

class WmsAsnsCompanion extends UpdateCompanion<WmsAsnRow> {
  final Value<String> id;
  final Value<String?> serverVersion;
  final Value<EntitySyncStatus> syncStatus;
  final Value<bool> isDeleted;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<String> warehouseId;
  final Value<String?> vendorId;
  final Value<String> status;
  final Value<DateTime?> expectedAt;
  final Value<String?> referenceNumber;
  final Value<String?> notes;
  final Value<int> rowid;
  const WmsAsnsCompanion({
    this.id = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.vendorId = const Value.absent(),
    this.status = const Value.absent(),
    this.expectedAt = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsAsnsCompanion.insert({
    required String id,
    this.serverVersion = const Value.absent(),
    required EntitySyncStatus syncStatus,
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required DateTime localUpdatedAt,
    required String warehouseId,
    this.vendorId = const Value.absent(),
    required String status,
    this.expectedAt = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       syncStatus = Value(syncStatus),
       localUpdatedAt = Value(localUpdatedAt),
       warehouseId = Value(warehouseId),
       status = Value(status);
  static Insertable<WmsAsnRow> custom({
    Expression<String>? id,
    Expression<String>? serverVersion,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? warehouseId,
    Expression<String>? vendorId,
    Expression<String>? status,
    Expression<DateTime>? expectedAt,
    Expression<String>? referenceNumber,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (vendorId != null) 'vendor_id': vendorId,
      if (status != null) 'status': status,
      if (expectedAt != null) 'expected_at': expectedAt,
      if (referenceNumber != null) 'reference_number': referenceNumber,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsAsnsCompanion copyWith({
    Value<String>? id,
    Value<String?>? serverVersion,
    Value<EntitySyncStatus>? syncStatus,
    Value<bool>? isDeleted,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime>? localUpdatedAt,
    Value<String>? warehouseId,
    Value<String?>? vendorId,
    Value<String>? status,
    Value<DateTime?>? expectedAt,
    Value<String?>? referenceNumber,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WmsAsnsCompanion(
      id: id ?? this.id,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      warehouseId: warehouseId ?? this.warehouseId,
      vendorId: vendorId ?? this.vendorId,
      status: status ?? this.status,
      expectedAt: expectedAt ?? this.expectedAt,
      referenceNumber: referenceNumber ?? this.referenceNumber,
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
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $WmsAsnsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (vendorId.present) {
      map['vendor_id'] = Variable<String>(vendorId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (expectedAt.present) {
      map['expected_at'] = Variable<DateTime>(expectedAt.value);
    }
    if (referenceNumber.present) {
      map['reference_number'] = Variable<String>(referenceNumber.value);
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
    return (StringBuffer('WmsAsnsCompanion(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('vendorId: $vendorId, ')
          ..write('status: $status, ')
          ..write('expectedAt: $expectedAt, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsReceivingLinesTable extends WmsReceivingLines
    with TableInfo<$WmsReceivingLinesTable, WmsReceivingLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsReceivingLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntitySyncStatus, String>
  syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntitySyncStatus>(
        $WmsReceivingLinesTable.$convertersyncStatus,
      );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'local_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _asnIdMeta = const VerificationMeta('asnId');
  @override
  late final GeneratedColumn<String> asnId = GeneratedColumn<String>(
    'asn_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catalogVariantIdMeta = const VerificationMeta(
    'catalogVariantId',
  );
  @override
  late final GeneratedColumn<String> catalogVariantId = GeneratedColumn<String>(
    'catalog_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedQtyMeta = const VerificationMeta(
    'expectedQty',
  );
  @override
  late final GeneratedColumn<double> expectedQty = GeneratedColumn<double>(
    'expected_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedQtyMeta = const VerificationMeta(
    'receivedQty',
  );
  @override
  late final GeneratedColumn<double> receivedQty = GeneratedColumn<double>(
    'received_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lotNumberMeta = const VerificationMeta(
    'lotNumber',
  );
  @override
  late final GeneratedColumn<String> lotNumber = GeneratedColumn<String>(
    'lot_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  serialNumbers =
      GeneratedColumn<String>(
        'serial_numbers',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>(
        $WmsReceivingLinesTable.$converterserialNumbersn,
      );
  static const VerificationMeta _qcStatusMeta = const VerificationMeta(
    'qcStatus',
  );
  @override
  late final GeneratedColumn<String> qcStatus = GeneratedColumn<String>(
    'qc_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _targetStagingLocationIdMeta =
      const VerificationMeta('targetStagingLocationId');
  @override
  late final GeneratedColumn<String> targetStagingLocationId =
      GeneratedColumn<String>(
        'target_staging_location_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _rejectionReasonMeta = const VerificationMeta(
    'rejectionReason',
  );
  @override
  late final GeneratedColumn<String> rejectionReason = GeneratedColumn<String>(
    'rejection_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    asnId,
    catalogVariantId,
    expectedQty,
    receivedQty,
    lotNumber,
    serialNumbers,
    qcStatus,
    targetStagingLocationId,
    rejectionReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_receiving_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsReceivingLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('local_updated_at')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['local_updated_at']!,
          _localUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    if (data.containsKey('asn_id')) {
      context.handle(
        _asnIdMeta,
        asnId.isAcceptableOrUnknown(data['asn_id']!, _asnIdMeta),
      );
    } else if (isInserting) {
      context.missing(_asnIdMeta);
    }
    if (data.containsKey('catalog_variant_id')) {
      context.handle(
        _catalogVariantIdMeta,
        catalogVariantId.isAcceptableOrUnknown(
          data['catalog_variant_id']!,
          _catalogVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogVariantIdMeta);
    }
    if (data.containsKey('expected_qty')) {
      context.handle(
        _expectedQtyMeta,
        expectedQty.isAcceptableOrUnknown(
          data['expected_qty']!,
          _expectedQtyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedQtyMeta);
    }
    if (data.containsKey('received_qty')) {
      context.handle(
        _receivedQtyMeta,
        receivedQty.isAcceptableOrUnknown(
          data['received_qty']!,
          _receivedQtyMeta,
        ),
      );
    }
    if (data.containsKey('lot_number')) {
      context.handle(
        _lotNumberMeta,
        lotNumber.isAcceptableOrUnknown(data['lot_number']!, _lotNumberMeta),
      );
    }
    if (data.containsKey('qc_status')) {
      context.handle(
        _qcStatusMeta,
        qcStatus.isAcceptableOrUnknown(data['qc_status']!, _qcStatusMeta),
      );
    }
    if (data.containsKey('target_staging_location_id')) {
      context.handle(
        _targetStagingLocationIdMeta,
        targetStagingLocationId.isAcceptableOrUnknown(
          data['target_staging_location_id']!,
          _targetStagingLocationIdMeta,
        ),
      );
    }
    if (data.containsKey('rejection_reason')) {
      context.handle(
        _rejectionReasonMeta,
        rejectionReason.isAcceptableOrUnknown(
          data['rejection_reason']!,
          _rejectionReasonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsReceivingLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsReceivingLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: $WmsReceivingLinesTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}local_updated_at'],
      )!,
      asnId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asn_id'],
      )!,
      catalogVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_variant_id'],
      )!,
      expectedQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}expected_qty'],
      )!,
      receivedQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}received_qty'],
      )!,
      lotNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_number'],
      ),
      serialNumbers: $WmsReceivingLinesTable.$converterserialNumbersn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}serial_numbers'],
        ),
      ),
      qcStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qc_status'],
      )!,
      targetStagingLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_staging_location_id'],
      ),
      rejectionReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rejection_reason'],
      ),
    );
  }

  @override
  $WmsReceivingLinesTable createAlias(String alias) {
    return $WmsReceivingLinesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntitySyncStatus, String, String>
  $convertersyncStatus = const EnumNameConverter<EntitySyncStatus>(
    EntitySyncStatus.values,
  );
  static TypeConverter<List<String>, String> $converterserialNumbers =
      const JsonStringListConverter();
  static TypeConverter<List<String>?, String?> $converterserialNumbersn =
      NullAwareTypeConverter.wrap($converterserialNumbers);
}

class WmsReceivingLineRow extends DataClass
    implements Insertable<WmsReceivingLineRow> {
  /// Client-generated UUID, identical to the id in Open Mercato.
  final String id;

  /// Opaque version token last confirmed by the server (`null` = never synced).
  final String? serverVersion;
  final EntitySyncStatus syncStatus;

  /// Local tombstone: deleted locally, delete not yet confirmed by the server.
  final bool isDeleted;
  final DateTime? serverUpdatedAt;
  final DateTime localUpdatedAt;
  final String asnId;
  final String catalogVariantId;
  final double expectedQty;
  final double receivedQty;
  final String? lotNumber;
  final List<String>? serialNumbers;

  /// `pending` `passed` `failed`.
  final String qcStatus;
  final String? targetStagingLocationId;
  final String? rejectionReason;
  const WmsReceivingLineRow({
    required this.id,
    this.serverVersion,
    required this.syncStatus,
    required this.isDeleted,
    this.serverUpdatedAt,
    required this.localUpdatedAt,
    required this.asnId,
    required this.catalogVariantId,
    required this.expectedQty,
    required this.receivedQty,
    this.lotNumber,
    this.serialNumbers,
    required this.qcStatus,
    this.targetStagingLocationId,
    this.rejectionReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    {
      map['sync_status'] = Variable<String>(
        $WmsReceivingLinesTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    map['asn_id'] = Variable<String>(asnId);
    map['catalog_variant_id'] = Variable<String>(catalogVariantId);
    map['expected_qty'] = Variable<double>(expectedQty);
    map['received_qty'] = Variable<double>(receivedQty);
    if (!nullToAbsent || lotNumber != null) {
      map['lot_number'] = Variable<String>(lotNumber);
    }
    if (!nullToAbsent || serialNumbers != null) {
      map['serial_numbers'] = Variable<String>(
        $WmsReceivingLinesTable.$converterserialNumbersn.toSql(serialNumbers),
      );
    }
    map['qc_status'] = Variable<String>(qcStatus);
    if (!nullToAbsent || targetStagingLocationId != null) {
      map['target_staging_location_id'] = Variable<String>(
        targetStagingLocationId,
      );
    }
    if (!nullToAbsent || rejectionReason != null) {
      map['rejection_reason'] = Variable<String>(rejectionReason);
    }
    return map;
  }

  WmsReceivingLinesCompanion toCompanion(bool nullToAbsent) {
    return WmsReceivingLinesCompanion(
      id: Value(id),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: Value(localUpdatedAt),
      asnId: Value(asnId),
      catalogVariantId: Value(catalogVariantId),
      expectedQty: Value(expectedQty),
      receivedQty: Value(receivedQty),
      lotNumber: lotNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(lotNumber),
      serialNumbers: serialNumbers == null && nullToAbsent
          ? const Value.absent()
          : Value(serialNumbers),
      qcStatus: Value(qcStatus),
      targetStagingLocationId: targetStagingLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetStagingLocationId),
      rejectionReason: rejectionReason == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectionReason),
    );
  }

  factory WmsReceivingLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsReceivingLineRow(
      id: serializer.fromJson<String>(json['id']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      syncStatus: $WmsReceivingLinesTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
      asnId: serializer.fromJson<String>(json['asnId']),
      catalogVariantId: serializer.fromJson<String>(json['catalogVariantId']),
      expectedQty: serializer.fromJson<double>(json['expectedQty']),
      receivedQty: serializer.fromJson<double>(json['receivedQty']),
      lotNumber: serializer.fromJson<String?>(json['lotNumber']),
      serialNumbers: serializer.fromJson<List<String>?>(json['serialNumbers']),
      qcStatus: serializer.fromJson<String>(json['qcStatus']),
      targetStagingLocationId: serializer.fromJson<String?>(
        json['targetStagingLocationId'],
      ),
      rejectionReason: serializer.fromJson<String?>(json['rejectionReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'syncStatus': serializer.toJson<String>(
        $WmsReceivingLinesTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
      'asnId': serializer.toJson<String>(asnId),
      'catalogVariantId': serializer.toJson<String>(catalogVariantId),
      'expectedQty': serializer.toJson<double>(expectedQty),
      'receivedQty': serializer.toJson<double>(receivedQty),
      'lotNumber': serializer.toJson<String?>(lotNumber),
      'serialNumbers': serializer.toJson<List<String>?>(serialNumbers),
      'qcStatus': serializer.toJson<String>(qcStatus),
      'targetStagingLocationId': serializer.toJson<String?>(
        targetStagingLocationId,
      ),
      'rejectionReason': serializer.toJson<String?>(rejectionReason),
    };
  }

  WmsReceivingLineRow copyWith({
    String? id,
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? syncStatus,
    bool? isDeleted,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    DateTime? localUpdatedAt,
    String? asnId,
    String? catalogVariantId,
    double? expectedQty,
    double? receivedQty,
    Value<String?> lotNumber = const Value.absent(),
    Value<List<String>?> serialNumbers = const Value.absent(),
    String? qcStatus,
    Value<String?> targetStagingLocationId = const Value.absent(),
    Value<String?> rejectionReason = const Value.absent(),
  }) => WmsReceivingLineRow(
    id: id ?? this.id,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    isDeleted: isDeleted ?? this.isDeleted,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
    asnId: asnId ?? this.asnId,
    catalogVariantId: catalogVariantId ?? this.catalogVariantId,
    expectedQty: expectedQty ?? this.expectedQty,
    receivedQty: receivedQty ?? this.receivedQty,
    lotNumber: lotNumber.present ? lotNumber.value : this.lotNumber,
    serialNumbers: serialNumbers.present
        ? serialNumbers.value
        : this.serialNumbers,
    qcStatus: qcStatus ?? this.qcStatus,
    targetStagingLocationId: targetStagingLocationId.present
        ? targetStagingLocationId.value
        : this.targetStagingLocationId,
    rejectionReason: rejectionReason.present
        ? rejectionReason.value
        : this.rejectionReason,
  );
  WmsReceivingLineRow copyWithCompanion(WmsReceivingLinesCompanion data) {
    return WmsReceivingLineRow(
      id: data.id.present ? data.id.value : this.id,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      asnId: data.asnId.present ? data.asnId.value : this.asnId,
      catalogVariantId: data.catalogVariantId.present
          ? data.catalogVariantId.value
          : this.catalogVariantId,
      expectedQty: data.expectedQty.present
          ? data.expectedQty.value
          : this.expectedQty,
      receivedQty: data.receivedQty.present
          ? data.receivedQty.value
          : this.receivedQty,
      lotNumber: data.lotNumber.present ? data.lotNumber.value : this.lotNumber,
      serialNumbers: data.serialNumbers.present
          ? data.serialNumbers.value
          : this.serialNumbers,
      qcStatus: data.qcStatus.present ? data.qcStatus.value : this.qcStatus,
      targetStagingLocationId: data.targetStagingLocationId.present
          ? data.targetStagingLocationId.value
          : this.targetStagingLocationId,
      rejectionReason: data.rejectionReason.present
          ? data.rejectionReason.value
          : this.rejectionReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsReceivingLineRow(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('asnId: $asnId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('expectedQty: $expectedQty, ')
          ..write('receivedQty: $receivedQty, ')
          ..write('lotNumber: $lotNumber, ')
          ..write('serialNumbers: $serialNumbers, ')
          ..write('qcStatus: $qcStatus, ')
          ..write('targetStagingLocationId: $targetStagingLocationId, ')
          ..write('rejectionReason: $rejectionReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    asnId,
    catalogVariantId,
    expectedQty,
    receivedQty,
    lotNumber,
    serialNumbers,
    qcStatus,
    targetStagingLocationId,
    rejectionReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsReceivingLineRow &&
          other.id == this.id &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.asnId == this.asnId &&
          other.catalogVariantId == this.catalogVariantId &&
          other.expectedQty == this.expectedQty &&
          other.receivedQty == this.receivedQty &&
          other.lotNumber == this.lotNumber &&
          other.serialNumbers == this.serialNumbers &&
          other.qcStatus == this.qcStatus &&
          other.targetStagingLocationId == this.targetStagingLocationId &&
          other.rejectionReason == this.rejectionReason);
}

class WmsReceivingLinesCompanion extends UpdateCompanion<WmsReceivingLineRow> {
  final Value<String> id;
  final Value<String?> serverVersion;
  final Value<EntitySyncStatus> syncStatus;
  final Value<bool> isDeleted;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<String> asnId;
  final Value<String> catalogVariantId;
  final Value<double> expectedQty;
  final Value<double> receivedQty;
  final Value<String?> lotNumber;
  final Value<List<String>?> serialNumbers;
  final Value<String> qcStatus;
  final Value<String?> targetStagingLocationId;
  final Value<String?> rejectionReason;
  final Value<int> rowid;
  const WmsReceivingLinesCompanion({
    this.id = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.asnId = const Value.absent(),
    this.catalogVariantId = const Value.absent(),
    this.expectedQty = const Value.absent(),
    this.receivedQty = const Value.absent(),
    this.lotNumber = const Value.absent(),
    this.serialNumbers = const Value.absent(),
    this.qcStatus = const Value.absent(),
    this.targetStagingLocationId = const Value.absent(),
    this.rejectionReason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsReceivingLinesCompanion.insert({
    required String id,
    this.serverVersion = const Value.absent(),
    required EntitySyncStatus syncStatus,
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required DateTime localUpdatedAt,
    required String asnId,
    required String catalogVariantId,
    required double expectedQty,
    this.receivedQty = const Value.absent(),
    this.lotNumber = const Value.absent(),
    this.serialNumbers = const Value.absent(),
    this.qcStatus = const Value.absent(),
    this.targetStagingLocationId = const Value.absent(),
    this.rejectionReason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       syncStatus = Value(syncStatus),
       localUpdatedAt = Value(localUpdatedAt),
       asnId = Value(asnId),
       catalogVariantId = Value(catalogVariantId),
       expectedQty = Value(expectedQty);
  static Insertable<WmsReceivingLineRow> custom({
    Expression<String>? id,
    Expression<String>? serverVersion,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? asnId,
    Expression<String>? catalogVariantId,
    Expression<double>? expectedQty,
    Expression<double>? receivedQty,
    Expression<String>? lotNumber,
    Expression<String>? serialNumbers,
    Expression<String>? qcStatus,
    Expression<String>? targetStagingLocationId,
    Expression<String>? rejectionReason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (asnId != null) 'asn_id': asnId,
      if (catalogVariantId != null) 'catalog_variant_id': catalogVariantId,
      if (expectedQty != null) 'expected_qty': expectedQty,
      if (receivedQty != null) 'received_qty': receivedQty,
      if (lotNumber != null) 'lot_number': lotNumber,
      if (serialNumbers != null) 'serial_numbers': serialNumbers,
      if (qcStatus != null) 'qc_status': qcStatus,
      if (targetStagingLocationId != null)
        'target_staging_location_id': targetStagingLocationId,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsReceivingLinesCompanion copyWith({
    Value<String>? id,
    Value<String?>? serverVersion,
    Value<EntitySyncStatus>? syncStatus,
    Value<bool>? isDeleted,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime>? localUpdatedAt,
    Value<String>? asnId,
    Value<String>? catalogVariantId,
    Value<double>? expectedQty,
    Value<double>? receivedQty,
    Value<String?>? lotNumber,
    Value<List<String>?>? serialNumbers,
    Value<String>? qcStatus,
    Value<String?>? targetStagingLocationId,
    Value<String?>? rejectionReason,
    Value<int>? rowid,
  }) {
    return WmsReceivingLinesCompanion(
      id: id ?? this.id,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      asnId: asnId ?? this.asnId,
      catalogVariantId: catalogVariantId ?? this.catalogVariantId,
      expectedQty: expectedQty ?? this.expectedQty,
      receivedQty: receivedQty ?? this.receivedQty,
      lotNumber: lotNumber ?? this.lotNumber,
      serialNumbers: serialNumbers ?? this.serialNumbers,
      qcStatus: qcStatus ?? this.qcStatus,
      targetStagingLocationId:
          targetStagingLocationId ?? this.targetStagingLocationId,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $WmsReceivingLinesTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (asnId.present) {
      map['asn_id'] = Variable<String>(asnId.value);
    }
    if (catalogVariantId.present) {
      map['catalog_variant_id'] = Variable<String>(catalogVariantId.value);
    }
    if (expectedQty.present) {
      map['expected_qty'] = Variable<double>(expectedQty.value);
    }
    if (receivedQty.present) {
      map['received_qty'] = Variable<double>(receivedQty.value);
    }
    if (lotNumber.present) {
      map['lot_number'] = Variable<String>(lotNumber.value);
    }
    if (serialNumbers.present) {
      map['serial_numbers'] = Variable<String>(
        $WmsReceivingLinesTable.$converterserialNumbersn.toSql(
          serialNumbers.value,
        ),
      );
    }
    if (qcStatus.present) {
      map['qc_status'] = Variable<String>(qcStatus.value);
    }
    if (targetStagingLocationId.present) {
      map['target_staging_location_id'] = Variable<String>(
        targetStagingLocationId.value,
      );
    }
    if (rejectionReason.present) {
      map['rejection_reason'] = Variable<String>(rejectionReason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsReceivingLinesCompanion(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('asnId: $asnId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('expectedQty: $expectedQty, ')
          ..write('receivedQty: $receivedQty, ')
          ..write('lotNumber: $lotNumber, ')
          ..write('serialNumbers: $serialNumbers, ')
          ..write('qcStatus: $qcStatus, ')
          ..write('targetStagingLocationId: $targetStagingLocationId, ')
          ..write('rejectionReason: $rejectionReason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsPutawayTasksTable extends WmsPutawayTasks
    with TableInfo<$WmsPutawayTasksTable, WmsPutawayTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsPutawayTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntitySyncStatus, String>
  syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EntitySyncStatus>($WmsPutawayTasksTable.$convertersyncStatus);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'local_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceLocationIdMeta = const VerificationMeta(
    'sourceLocationId',
  );
  @override
  late final GeneratedColumn<String> sourceLocationId = GeneratedColumn<String>(
    'source_location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetLocationIdMeta = const VerificationMeta(
    'targetLocationId',
  );
  @override
  late final GeneratedColumn<String> targetLocationId = GeneratedColumn<String>(
    'target_location_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catalogVariantIdMeta = const VerificationMeta(
    'catalogVariantId',
  );
  @override
  late final GeneratedColumn<String> catalogVariantId = GeneratedColumn<String>(
    'catalog_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
    'serial_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _assignedToMeta = const VerificationMeta(
    'assignedTo',
  );
  @override
  late final GeneratedColumn<String> assignedTo = GeneratedColumn<String>(
    'assigned_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultMovementIdMeta = const VerificationMeta(
    'resultMovementId',
  );
  @override
  late final GeneratedColumn<String> resultMovementId = GeneratedColumn<String>(
    'result_movement_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    warehouseId,
    sourceLocationId,
    targetLocationId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantity,
    status,
    assignedTo,
    priority,
    createdAt,
    resultMovementId,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_putaway_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsPutawayTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('local_updated_at')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['local_updated_at']!,
          _localUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warehouseIdMeta);
    }
    if (data.containsKey('source_location_id')) {
      context.handle(
        _sourceLocationIdMeta,
        sourceLocationId.isAcceptableOrUnknown(
          data['source_location_id']!,
          _sourceLocationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceLocationIdMeta);
    }
    if (data.containsKey('target_location_id')) {
      context.handle(
        _targetLocationIdMeta,
        targetLocationId.isAcceptableOrUnknown(
          data['target_location_id']!,
          _targetLocationIdMeta,
        ),
      );
    }
    if (data.containsKey('catalog_variant_id')) {
      context.handle(
        _catalogVariantIdMeta,
        catalogVariantId.isAcceptableOrUnknown(
          data['catalog_variant_id']!,
          _catalogVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogVariantIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('assigned_to')) {
      context.handle(
        _assignedToMeta,
        assignedTo.isAcceptableOrUnknown(data['assigned_to']!, _assignedToMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('result_movement_id')) {
      context.handle(
        _resultMovementIdMeta,
        resultMovementId.isAcceptableOrUnknown(
          data['result_movement_id']!,
          _resultMovementIdMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsPutawayTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsPutawayTaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: $WmsPutawayTasksTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}local_updated_at'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      )!,
      sourceLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_location_id'],
      )!,
      targetLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_location_id'],
      ),
      catalogVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_variant_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      ),
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_number'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      assignedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_to'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      resultMovementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_movement_id'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $WmsPutawayTasksTable createAlias(String alias) {
    return $WmsPutawayTasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntitySyncStatus, String, String>
  $convertersyncStatus = const EnumNameConverter<EntitySyncStatus>(
    EntitySyncStatus.values,
  );
}

class WmsPutawayTaskRow extends DataClass
    implements Insertable<WmsPutawayTaskRow> {
  /// Client-generated UUID, identical to the id in Open Mercato.
  final String id;

  /// Opaque version token last confirmed by the server (`null` = never synced).
  final String? serverVersion;
  final EntitySyncStatus syncStatus;

  /// Local tombstone: deleted locally, delete not yet confirmed by the server.
  final bool isDeleted;
  final DateTime? serverUpdatedAt;
  final DateTime localUpdatedAt;
  final String warehouseId;
  final String sourceLocationId;
  final String? targetLocationId;
  final String catalogVariantId;
  final String? lotId;
  final String? serialNumber;
  final double quantity;

  /// `open` `in_progress` `done` `cancelled`.
  final String status;
  final String? assignedTo;
  final int priority;

  /// Server creation time (tie-breaker of the work list); added in schema v4.
  final DateTime? createdAt;

  /// Movement booked by `complete` (the result of a `done` task), if any.
  final String? resultMovementId;

  /// When the task was completed (movement time on the server).
  final DateTime? completedAt;
  const WmsPutawayTaskRow({
    required this.id,
    this.serverVersion,
    required this.syncStatus,
    required this.isDeleted,
    this.serverUpdatedAt,
    required this.localUpdatedAt,
    required this.warehouseId,
    required this.sourceLocationId,
    this.targetLocationId,
    required this.catalogVariantId,
    this.lotId,
    this.serialNumber,
    required this.quantity,
    required this.status,
    this.assignedTo,
    required this.priority,
    this.createdAt,
    this.resultMovementId,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    {
      map['sync_status'] = Variable<String>(
        $WmsPutawayTasksTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    map['warehouse_id'] = Variable<String>(warehouseId);
    map['source_location_id'] = Variable<String>(sourceLocationId);
    if (!nullToAbsent || targetLocationId != null) {
      map['target_location_id'] = Variable<String>(targetLocationId);
    }
    map['catalog_variant_id'] = Variable<String>(catalogVariantId);
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<String>(lotId);
    }
    if (!nullToAbsent || serialNumber != null) {
      map['serial_number'] = Variable<String>(serialNumber);
    }
    map['quantity'] = Variable<double>(quantity);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || assignedTo != null) {
      map['assigned_to'] = Variable<String>(assignedTo);
    }
    map['priority'] = Variable<int>(priority);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || resultMovementId != null) {
      map['result_movement_id'] = Variable<String>(resultMovementId);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  WmsPutawayTasksCompanion toCompanion(bool nullToAbsent) {
    return WmsPutawayTasksCompanion(
      id: Value(id),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: Value(localUpdatedAt),
      warehouseId: Value(warehouseId),
      sourceLocationId: Value(sourceLocationId),
      targetLocationId: targetLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetLocationId),
      catalogVariantId: Value(catalogVariantId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
      serialNumber: serialNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(serialNumber),
      quantity: Value(quantity),
      status: Value(status),
      assignedTo: assignedTo == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedTo),
      priority: Value(priority),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      resultMovementId: resultMovementId == null && nullToAbsent
          ? const Value.absent()
          : Value(resultMovementId),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory WmsPutawayTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsPutawayTaskRow(
      id: serializer.fromJson<String>(json['id']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      syncStatus: $WmsPutawayTasksTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
      warehouseId: serializer.fromJson<String>(json['warehouseId']),
      sourceLocationId: serializer.fromJson<String>(json['sourceLocationId']),
      targetLocationId: serializer.fromJson<String?>(json['targetLocationId']),
      catalogVariantId: serializer.fromJson<String>(json['catalogVariantId']),
      lotId: serializer.fromJson<String?>(json['lotId']),
      serialNumber: serializer.fromJson<String?>(json['serialNumber']),
      quantity: serializer.fromJson<double>(json['quantity']),
      status: serializer.fromJson<String>(json['status']),
      assignedTo: serializer.fromJson<String?>(json['assignedTo']),
      priority: serializer.fromJson<int>(json['priority']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      resultMovementId: serializer.fromJson<String?>(json['resultMovementId']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'syncStatus': serializer.toJson<String>(
        $WmsPutawayTasksTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
      'warehouseId': serializer.toJson<String>(warehouseId),
      'sourceLocationId': serializer.toJson<String>(sourceLocationId),
      'targetLocationId': serializer.toJson<String?>(targetLocationId),
      'catalogVariantId': serializer.toJson<String>(catalogVariantId),
      'lotId': serializer.toJson<String?>(lotId),
      'serialNumber': serializer.toJson<String?>(serialNumber),
      'quantity': serializer.toJson<double>(quantity),
      'status': serializer.toJson<String>(status),
      'assignedTo': serializer.toJson<String?>(assignedTo),
      'priority': serializer.toJson<int>(priority),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'resultMovementId': serializer.toJson<String?>(resultMovementId),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  WmsPutawayTaskRow copyWith({
    String? id,
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? syncStatus,
    bool? isDeleted,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    DateTime? localUpdatedAt,
    String? warehouseId,
    String? sourceLocationId,
    Value<String?> targetLocationId = const Value.absent(),
    String? catalogVariantId,
    Value<String?> lotId = const Value.absent(),
    Value<String?> serialNumber = const Value.absent(),
    double? quantity,
    String? status,
    Value<String?> assignedTo = const Value.absent(),
    int? priority,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<String?> resultMovementId = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
  }) => WmsPutawayTaskRow(
    id: id ?? this.id,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    isDeleted: isDeleted ?? this.isDeleted,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
    warehouseId: warehouseId ?? this.warehouseId,
    sourceLocationId: sourceLocationId ?? this.sourceLocationId,
    targetLocationId: targetLocationId.present
        ? targetLocationId.value
        : this.targetLocationId,
    catalogVariantId: catalogVariantId ?? this.catalogVariantId,
    lotId: lotId.present ? lotId.value : this.lotId,
    serialNumber: serialNumber.present ? serialNumber.value : this.serialNumber,
    quantity: quantity ?? this.quantity,
    status: status ?? this.status,
    assignedTo: assignedTo.present ? assignedTo.value : this.assignedTo,
    priority: priority ?? this.priority,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    resultMovementId: resultMovementId.present
        ? resultMovementId.value
        : this.resultMovementId,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  WmsPutawayTaskRow copyWithCompanion(WmsPutawayTasksCompanion data) {
    return WmsPutawayTaskRow(
      id: data.id.present ? data.id.value : this.id,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      sourceLocationId: data.sourceLocationId.present
          ? data.sourceLocationId.value
          : this.sourceLocationId,
      targetLocationId: data.targetLocationId.present
          ? data.targetLocationId.value
          : this.targetLocationId,
      catalogVariantId: data.catalogVariantId.present
          ? data.catalogVariantId.value
          : this.catalogVariantId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      status: data.status.present ? data.status.value : this.status,
      assignedTo: data.assignedTo.present
          ? data.assignedTo.value
          : this.assignedTo,
      priority: data.priority.present ? data.priority.value : this.priority,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      resultMovementId: data.resultMovementId.present
          ? data.resultMovementId.value
          : this.resultMovementId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsPutawayTaskRow(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('sourceLocationId: $sourceLocationId, ')
          ..write('targetLocationId: $targetLocationId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantity: $quantity, ')
          ..write('status: $status, ')
          ..write('assignedTo: $assignedTo, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('resultMovementId: $resultMovementId, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    warehouseId,
    sourceLocationId,
    targetLocationId,
    catalogVariantId,
    lotId,
    serialNumber,
    quantity,
    status,
    assignedTo,
    priority,
    createdAt,
    resultMovementId,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsPutawayTaskRow &&
          other.id == this.id &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.warehouseId == this.warehouseId &&
          other.sourceLocationId == this.sourceLocationId &&
          other.targetLocationId == this.targetLocationId &&
          other.catalogVariantId == this.catalogVariantId &&
          other.lotId == this.lotId &&
          other.serialNumber == this.serialNumber &&
          other.quantity == this.quantity &&
          other.status == this.status &&
          other.assignedTo == this.assignedTo &&
          other.priority == this.priority &&
          other.createdAt == this.createdAt &&
          other.resultMovementId == this.resultMovementId &&
          other.completedAt == this.completedAt);
}

class WmsPutawayTasksCompanion extends UpdateCompanion<WmsPutawayTaskRow> {
  final Value<String> id;
  final Value<String?> serverVersion;
  final Value<EntitySyncStatus> syncStatus;
  final Value<bool> isDeleted;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<String> warehouseId;
  final Value<String> sourceLocationId;
  final Value<String?> targetLocationId;
  final Value<String> catalogVariantId;
  final Value<String?> lotId;
  final Value<String?> serialNumber;
  final Value<double> quantity;
  final Value<String> status;
  final Value<String?> assignedTo;
  final Value<int> priority;
  final Value<DateTime?> createdAt;
  final Value<String?> resultMovementId;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const WmsPutawayTasksCompanion({
    this.id = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.sourceLocationId = const Value.absent(),
    this.targetLocationId = const Value.absent(),
    this.catalogVariantId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.quantity = const Value.absent(),
    this.status = const Value.absent(),
    this.assignedTo = const Value.absent(),
    this.priority = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resultMovementId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsPutawayTasksCompanion.insert({
    required String id,
    this.serverVersion = const Value.absent(),
    required EntitySyncStatus syncStatus,
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required DateTime localUpdatedAt,
    required String warehouseId,
    required String sourceLocationId,
    this.targetLocationId = const Value.absent(),
    required String catalogVariantId,
    this.lotId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    required double quantity,
    this.status = const Value.absent(),
    this.assignedTo = const Value.absent(),
    this.priority = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resultMovementId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       syncStatus = Value(syncStatus),
       localUpdatedAt = Value(localUpdatedAt),
       warehouseId = Value(warehouseId),
       sourceLocationId = Value(sourceLocationId),
       catalogVariantId = Value(catalogVariantId),
       quantity = Value(quantity);
  static Insertable<WmsPutawayTaskRow> custom({
    Expression<String>? id,
    Expression<String>? serverVersion,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? warehouseId,
    Expression<String>? sourceLocationId,
    Expression<String>? targetLocationId,
    Expression<String>? catalogVariantId,
    Expression<String>? lotId,
    Expression<String>? serialNumber,
    Expression<double>? quantity,
    Expression<String>? status,
    Expression<String>? assignedTo,
    Expression<int>? priority,
    Expression<DateTime>? createdAt,
    Expression<String>? resultMovementId,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (sourceLocationId != null) 'source_location_id': sourceLocationId,
      if (targetLocationId != null) 'target_location_id': targetLocationId,
      if (catalogVariantId != null) 'catalog_variant_id': catalogVariantId,
      if (lotId != null) 'lot_id': lotId,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (quantity != null) 'quantity': quantity,
      if (status != null) 'status': status,
      if (assignedTo != null) 'assigned_to': assignedTo,
      if (priority != null) 'priority': priority,
      if (createdAt != null) 'created_at': createdAt,
      if (resultMovementId != null) 'result_movement_id': resultMovementId,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsPutawayTasksCompanion copyWith({
    Value<String>? id,
    Value<String?>? serverVersion,
    Value<EntitySyncStatus>? syncStatus,
    Value<bool>? isDeleted,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime>? localUpdatedAt,
    Value<String>? warehouseId,
    Value<String>? sourceLocationId,
    Value<String?>? targetLocationId,
    Value<String>? catalogVariantId,
    Value<String?>? lotId,
    Value<String?>? serialNumber,
    Value<double>? quantity,
    Value<String>? status,
    Value<String?>? assignedTo,
    Value<int>? priority,
    Value<DateTime?>? createdAt,
    Value<String?>? resultMovementId,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return WmsPutawayTasksCompanion(
      id: id ?? this.id,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      warehouseId: warehouseId ?? this.warehouseId,
      sourceLocationId: sourceLocationId ?? this.sourceLocationId,
      targetLocationId: targetLocationId ?? this.targetLocationId,
      catalogVariantId: catalogVariantId ?? this.catalogVariantId,
      lotId: lotId ?? this.lotId,
      serialNumber: serialNumber ?? this.serialNumber,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      resultMovementId: resultMovementId ?? this.resultMovementId,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $WmsPutawayTasksTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (sourceLocationId.present) {
      map['source_location_id'] = Variable<String>(sourceLocationId.value);
    }
    if (targetLocationId.present) {
      map['target_location_id'] = Variable<String>(targetLocationId.value);
    }
    if (catalogVariantId.present) {
      map['catalog_variant_id'] = Variable<String>(catalogVariantId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (assignedTo.present) {
      map['assigned_to'] = Variable<String>(assignedTo.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (resultMovementId.present) {
      map['result_movement_id'] = Variable<String>(resultMovementId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsPutawayTasksCompanion(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('sourceLocationId: $sourceLocationId, ')
          ..write('targetLocationId: $targetLocationId, ')
          ..write('catalogVariantId: $catalogVariantId, ')
          ..write('lotId: $lotId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('quantity: $quantity, ')
          ..write('status: $status, ')
          ..write('assignedTo: $assignedTo, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('resultMovementId: $resultMovementId, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsTasksTable extends WmsTasks
    with TableInfo<$WmsTasksTable, WmsTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntitySyncStatus, String>
  syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EntitySyncStatus>($WmsTasksTable.$convertersyncStatus);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'local_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _taskTypeMeta = const VerificationMeta(
    'taskType',
  );
  @override
  late final GeneratedColumn<String> taskType = GeneratedColumn<String>(
    'task_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _warehouseIdMeta = const VerificationMeta(
    'warehouseId',
  );
  @override
  late final GeneratedColumn<String> warehouseId = GeneratedColumn<String>(
    'warehouse_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assignedToMeta = const VerificationMeta(
    'assignedTo',
  );
  @override
  late final GeneratedColumn<String> assignedTo = GeneratedColumn<String>(
    'assigned_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  @override
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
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
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, dynamic>>($WmsTasksTable.$converterpayload);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  result = GeneratedColumn<String>(
    'result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, dynamic>?>($WmsTasksTable.$converterresultn);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  exception = GeneratedColumn<String>(
    'exception',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, dynamic>?>($WmsTasksTable.$converterexceptionn);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  approval = GeneratedColumn<String>(
    'approval',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, dynamic>?>($WmsTasksTable.$converterapprovaln);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  localDraft = GeneratedColumn<String>(
    'local_draft',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, dynamic>?>($WmsTasksTable.$converterlocalDraftn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    taskType,
    status,
    priority,
    reference,
    warehouseId,
    assignedTo,
    sourceType,
    sourceId,
    sourceRef,
    parentTaskId,
    payload,
    result,
    exception,
    approval,
    createdAt,
    startedAt,
    completedAt,
    localDraft,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_task';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('local_updated_at')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['local_updated_at']!,
          _localUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    if (data.containsKey('task_type')) {
      context.handle(
        _taskTypeMeta,
        taskType.isAcceptableOrUnknown(data['task_type']!, _taskTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_taskTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('warehouse_id')) {
      context.handle(
        _warehouseIdMeta,
        warehouseId.isAcceptableOrUnknown(
          data['warehouse_id']!,
          _warehouseIdMeta,
        ),
      );
    }
    if (data.containsKey('assigned_to')) {
      context.handle(
        _assignedToMeta,
        assignedTo.isAcceptableOrUnknown(data['assigned_to']!, _assignedToMeta),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsTaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: $WmsTasksTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}local_updated_at'],
      )!,
      taskType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      )!,
      warehouseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warehouse_id'],
      ),
      assignedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_to'],
      ),
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      ),
      parentTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_task_id'],
      ),
      payload: $WmsTasksTable.$converterpayload.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}payload'],
        )!,
      ),
      result: $WmsTasksTable.$converterresultn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}result'],
        ),
      ),
      exception: $WmsTasksTable.$converterexceptionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exception'],
        ),
      ),
      approval: $WmsTasksTable.$converterapprovaln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}approval'],
        ),
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      localDraft: $WmsTasksTable.$converterlocalDraftn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}local_draft'],
        ),
      ),
    );
  }

  @override
  $WmsTasksTable createAlias(String alias) {
    return $WmsTasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntitySyncStatus, String, String>
  $convertersyncStatus = const EnumNameConverter<EntitySyncStatus>(
    EntitySyncStatus.values,
  );
  static TypeConverter<Map<String, dynamic>, String> $converterpayload =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>, String> $converterresult =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>?, String?> $converterresultn =
      NullAwareTypeConverter.wrap($converterresult);
  static TypeConverter<Map<String, dynamic>, String> $converterexception =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>?, String?> $converterexceptionn =
      NullAwareTypeConverter.wrap($converterexception);
  static TypeConverter<Map<String, dynamic>, String> $converterapproval =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>?, String?> $converterapprovaln =
      NullAwareTypeConverter.wrap($converterapproval);
  static TypeConverter<Map<String, dynamic>, String> $converterlocalDraft =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>?, String?> $converterlocalDraftn =
      NullAwareTypeConverter.wrap($converterlocalDraft);
}

class WmsTaskRow extends DataClass implements Insertable<WmsTaskRow> {
  /// Client-generated UUID, identical to the id in Open Mercato.
  final String id;

  /// Opaque version token last confirmed by the server (`null` = never synced).
  final String? serverVersion;
  final EntitySyncStatus syncStatus;

  /// Local tombstone: deleted locally, delete not yet confirmed by the server.
  final bool isDeleted;
  final DateTime? serverUpdatedAt;
  final DateTime localUpdatedAt;

  /// `receiving` `quality` `picking` `packing` `dispatch` `transfer`.
  final String taskType;

  /// `open` `in_progress` `blocked` `awaiting_approval` `done` `cancelled`.
  final String status;

  /// Smaller = more urgent.
  final int priority;
  final String reference;
  final String? warehouseId;
  final String? assignedTo;
  final String? sourceType;
  final String? sourceId;
  final String? sourceRef;
  final String? parentTaskId;

  /// The plan (shape depends on `taskType`).
  final Map<String, dynamic> payload;

  /// What the operator sent (+ effects set by the server). The server never
  /// returns signature strokes.
  final Map<String, dynamic>? result;

  /// Last reported problem.
  final Map<String, dynamic>? exception;

  /// Approval requirement / decision of the supervisor.
  final Map<String, dynamic>? approval;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  /// Local only: the operator's unfinished run (scans, entries, signatures),
  /// so leaving the screen or restarting the app loses nothing.
  final Map<String, dynamic>? localDraft;
  const WmsTaskRow({
    required this.id,
    this.serverVersion,
    required this.syncStatus,
    required this.isDeleted,
    this.serverUpdatedAt,
    required this.localUpdatedAt,
    required this.taskType,
    required this.status,
    required this.priority,
    required this.reference,
    this.warehouseId,
    this.assignedTo,
    this.sourceType,
    this.sourceId,
    this.sourceRef,
    this.parentTaskId,
    required this.payload,
    this.result,
    this.exception,
    this.approval,
    this.createdAt,
    this.startedAt,
    this.completedAt,
    this.localDraft,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    {
      map['sync_status'] = Variable<String>(
        $WmsTasksTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    map['task_type'] = Variable<String>(taskType);
    map['status'] = Variable<String>(status);
    map['priority'] = Variable<int>(priority);
    map['reference'] = Variable<String>(reference);
    if (!nullToAbsent || warehouseId != null) {
      map['warehouse_id'] = Variable<String>(warehouseId);
    }
    if (!nullToAbsent || assignedTo != null) {
      map['assigned_to'] = Variable<String>(assignedTo);
    }
    if (!nullToAbsent || sourceType != null) {
      map['source_type'] = Variable<String>(sourceType);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    if (!nullToAbsent || parentTaskId != null) {
      map['parent_task_id'] = Variable<String>(parentTaskId);
    }
    {
      map['payload'] = Variable<String>(
        $WmsTasksTable.$converterpayload.toSql(payload),
      );
    }
    if (!nullToAbsent || result != null) {
      map['result'] = Variable<String>(
        $WmsTasksTable.$converterresultn.toSql(result),
      );
    }
    if (!nullToAbsent || exception != null) {
      map['exception'] = Variable<String>(
        $WmsTasksTable.$converterexceptionn.toSql(exception),
      );
    }
    if (!nullToAbsent || approval != null) {
      map['approval'] = Variable<String>(
        $WmsTasksTable.$converterapprovaln.toSql(approval),
      );
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || localDraft != null) {
      map['local_draft'] = Variable<String>(
        $WmsTasksTable.$converterlocalDraftn.toSql(localDraft),
      );
    }
    return map;
  }

  WmsTasksCompanion toCompanion(bool nullToAbsent) {
    return WmsTasksCompanion(
      id: Value(id),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: Value(localUpdatedAt),
      taskType: Value(taskType),
      status: Value(status),
      priority: Value(priority),
      reference: Value(reference),
      warehouseId: warehouseId == null && nullToAbsent
          ? const Value.absent()
          : Value(warehouseId),
      assignedTo: assignedTo == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedTo),
      sourceType: sourceType == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      sourceRef: sourceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRef),
      parentTaskId: parentTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentTaskId),
      payload: Value(payload),
      result: result == null && nullToAbsent
          ? const Value.absent()
          : Value(result),
      exception: exception == null && nullToAbsent
          ? const Value.absent()
          : Value(exception),
      approval: approval == null && nullToAbsent
          ? const Value.absent()
          : Value(approval),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      localDraft: localDraft == null && nullToAbsent
          ? const Value.absent()
          : Value(localDraft),
    );
  }

  factory WmsTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsTaskRow(
      id: serializer.fromJson<String>(json['id']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      syncStatus: $WmsTasksTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
      taskType: serializer.fromJson<String>(json['taskType']),
      status: serializer.fromJson<String>(json['status']),
      priority: serializer.fromJson<int>(json['priority']),
      reference: serializer.fromJson<String>(json['reference']),
      warehouseId: serializer.fromJson<String?>(json['warehouseId']),
      assignedTo: serializer.fromJson<String?>(json['assignedTo']),
      sourceType: serializer.fromJson<String?>(json['sourceType']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      sourceRef: serializer.fromJson<String?>(json['sourceRef']),
      parentTaskId: serializer.fromJson<String?>(json['parentTaskId']),
      payload: serializer.fromJson<Map<String, dynamic>>(json['payload']),
      result: serializer.fromJson<Map<String, dynamic>?>(json['result']),
      exception: serializer.fromJson<Map<String, dynamic>?>(json['exception']),
      approval: serializer.fromJson<Map<String, dynamic>?>(json['approval']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      localDraft: serializer.fromJson<Map<String, dynamic>?>(
        json['localDraft'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'syncStatus': serializer.toJson<String>(
        $WmsTasksTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
      'taskType': serializer.toJson<String>(taskType),
      'status': serializer.toJson<String>(status),
      'priority': serializer.toJson<int>(priority),
      'reference': serializer.toJson<String>(reference),
      'warehouseId': serializer.toJson<String?>(warehouseId),
      'assignedTo': serializer.toJson<String?>(assignedTo),
      'sourceType': serializer.toJson<String?>(sourceType),
      'sourceId': serializer.toJson<String?>(sourceId),
      'sourceRef': serializer.toJson<String?>(sourceRef),
      'parentTaskId': serializer.toJson<String?>(parentTaskId),
      'payload': serializer.toJson<Map<String, dynamic>>(payload),
      'result': serializer.toJson<Map<String, dynamic>?>(result),
      'exception': serializer.toJson<Map<String, dynamic>?>(exception),
      'approval': serializer.toJson<Map<String, dynamic>?>(approval),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'localDraft': serializer.toJson<Map<String, dynamic>?>(localDraft),
    };
  }

  WmsTaskRow copyWith({
    String? id,
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? syncStatus,
    bool? isDeleted,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    DateTime? localUpdatedAt,
    String? taskType,
    String? status,
    int? priority,
    String? reference,
    Value<String?> warehouseId = const Value.absent(),
    Value<String?> assignedTo = const Value.absent(),
    Value<String?> sourceType = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
    Value<String?> sourceRef = const Value.absent(),
    Value<String?> parentTaskId = const Value.absent(),
    Map<String, dynamic>? payload,
    Value<Map<String, dynamic>?> result = const Value.absent(),
    Value<Map<String, dynamic>?> exception = const Value.absent(),
    Value<Map<String, dynamic>?> approval = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<Map<String, dynamic>?> localDraft = const Value.absent(),
  }) => WmsTaskRow(
    id: id ?? this.id,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    isDeleted: isDeleted ?? this.isDeleted,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
    taskType: taskType ?? this.taskType,
    status: status ?? this.status,
    priority: priority ?? this.priority,
    reference: reference ?? this.reference,
    warehouseId: warehouseId.present ? warehouseId.value : this.warehouseId,
    assignedTo: assignedTo.present ? assignedTo.value : this.assignedTo,
    sourceType: sourceType.present ? sourceType.value : this.sourceType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
    parentTaskId: parentTaskId.present ? parentTaskId.value : this.parentTaskId,
    payload: payload ?? this.payload,
    result: result.present ? result.value : this.result,
    exception: exception.present ? exception.value : this.exception,
    approval: approval.present ? approval.value : this.approval,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    localDraft: localDraft.present ? localDraft.value : this.localDraft,
  );
  WmsTaskRow copyWithCompanion(WmsTasksCompanion data) {
    return WmsTaskRow(
      id: data.id.present ? data.id.value : this.id,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      taskType: data.taskType.present ? data.taskType.value : this.taskType,
      status: data.status.present ? data.status.value : this.status,
      priority: data.priority.present ? data.priority.value : this.priority,
      reference: data.reference.present ? data.reference.value : this.reference,
      warehouseId: data.warehouseId.present
          ? data.warehouseId.value
          : this.warehouseId,
      assignedTo: data.assignedTo.present
          ? data.assignedTo.value
          : this.assignedTo,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      parentTaskId: data.parentTaskId.present
          ? data.parentTaskId.value
          : this.parentTaskId,
      payload: data.payload.present ? data.payload.value : this.payload,
      result: data.result.present ? data.result.value : this.result,
      exception: data.exception.present ? data.exception.value : this.exception,
      approval: data.approval.present ? data.approval.value : this.approval,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      localDraft: data.localDraft.present
          ? data.localDraft.value
          : this.localDraft,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsTaskRow(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('taskType: $taskType, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('reference: $reference, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('assignedTo: $assignedTo, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('payload: $payload, ')
          ..write('result: $result, ')
          ..write('exception: $exception, ')
          ..write('approval: $approval, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('localDraft: $localDraft')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    taskType,
    status,
    priority,
    reference,
    warehouseId,
    assignedTo,
    sourceType,
    sourceId,
    sourceRef,
    parentTaskId,
    payload,
    result,
    exception,
    approval,
    createdAt,
    startedAt,
    completedAt,
    localDraft,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsTaskRow &&
          other.id == this.id &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.taskType == this.taskType &&
          other.status == this.status &&
          other.priority == this.priority &&
          other.reference == this.reference &&
          other.warehouseId == this.warehouseId &&
          other.assignedTo == this.assignedTo &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.sourceRef == this.sourceRef &&
          other.parentTaskId == this.parentTaskId &&
          other.payload == this.payload &&
          other.result == this.result &&
          other.exception == this.exception &&
          other.approval == this.approval &&
          other.createdAt == this.createdAt &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.localDraft == this.localDraft);
}

class WmsTasksCompanion extends UpdateCompanion<WmsTaskRow> {
  final Value<String> id;
  final Value<String?> serverVersion;
  final Value<EntitySyncStatus> syncStatus;
  final Value<bool> isDeleted;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<String> taskType;
  final Value<String> status;
  final Value<int> priority;
  final Value<String> reference;
  final Value<String?> warehouseId;
  final Value<String?> assignedTo;
  final Value<String?> sourceType;
  final Value<String?> sourceId;
  final Value<String?> sourceRef;
  final Value<String?> parentTaskId;
  final Value<Map<String, dynamic>> payload;
  final Value<Map<String, dynamic>?> result;
  final Value<Map<String, dynamic>?> exception;
  final Value<Map<String, dynamic>?> approval;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> completedAt;
  final Value<Map<String, dynamic>?> localDraft;
  final Value<int> rowid;
  const WmsTasksCompanion({
    this.id = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.taskType = const Value.absent(),
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.reference = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.assignedTo = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    this.payload = const Value.absent(),
    this.result = const Value.absent(),
    this.exception = const Value.absent(),
    this.approval = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.localDraft = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsTasksCompanion.insert({
    required String id,
    this.serverVersion = const Value.absent(),
    required EntitySyncStatus syncStatus,
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required DateTime localUpdatedAt,
    required String taskType,
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.reference = const Value.absent(),
    this.warehouseId = const Value.absent(),
    this.assignedTo = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    required Map<String, dynamic> payload,
    this.result = const Value.absent(),
    this.exception = const Value.absent(),
    this.approval = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.localDraft = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       syncStatus = Value(syncStatus),
       localUpdatedAt = Value(localUpdatedAt),
       taskType = Value(taskType),
       payload = Value(payload);
  static Insertable<WmsTaskRow> custom({
    Expression<String>? id,
    Expression<String>? serverVersion,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? taskType,
    Expression<String>? status,
    Expression<int>? priority,
    Expression<String>? reference,
    Expression<String>? warehouseId,
    Expression<String>? assignedTo,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<String>? sourceRef,
    Expression<String>? parentTaskId,
    Expression<String>? payload,
    Expression<String>? result,
    Expression<String>? exception,
    Expression<String>? approval,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? localDraft,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (taskType != null) 'task_type': taskType,
      if (status != null) 'status': status,
      if (priority != null) 'priority': priority,
      if (reference != null) 'reference': reference,
      if (warehouseId != null) 'warehouse_id': warehouseId,
      if (assignedTo != null) 'assigned_to': assignedTo,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (parentTaskId != null) 'parent_task_id': parentTaskId,
      if (payload != null) 'payload': payload,
      if (result != null) 'result': result,
      if (exception != null) 'exception': exception,
      if (approval != null) 'approval': approval,
      if (createdAt != null) 'created_at': createdAt,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (localDraft != null) 'local_draft': localDraft,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsTasksCompanion copyWith({
    Value<String>? id,
    Value<String?>? serverVersion,
    Value<EntitySyncStatus>? syncStatus,
    Value<bool>? isDeleted,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime>? localUpdatedAt,
    Value<String>? taskType,
    Value<String>? status,
    Value<int>? priority,
    Value<String>? reference,
    Value<String?>? warehouseId,
    Value<String?>? assignedTo,
    Value<String?>? sourceType,
    Value<String?>? sourceId,
    Value<String?>? sourceRef,
    Value<String?>? parentTaskId,
    Value<Map<String, dynamic>>? payload,
    Value<Map<String, dynamic>?>? result,
    Value<Map<String, dynamic>?>? exception,
    Value<Map<String, dynamic>?>? approval,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? completedAt,
    Value<Map<String, dynamic>?>? localDraft,
    Value<int>? rowid,
  }) {
    return WmsTasksCompanion(
      id: id ?? this.id,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      taskType: taskType ?? this.taskType,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      reference: reference ?? this.reference,
      warehouseId: warehouseId ?? this.warehouseId,
      assignedTo: assignedTo ?? this.assignedTo,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      sourceRef: sourceRef ?? this.sourceRef,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      payload: payload ?? this.payload,
      result: result ?? this.result,
      exception: exception ?? this.exception,
      approval: approval ?? this.approval,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      localDraft: localDraft ?? this.localDraft,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $WmsTasksTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (taskType.present) {
      map['task_type'] = Variable<String>(taskType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (warehouseId.present) {
      map['warehouse_id'] = Variable<String>(warehouseId.value);
    }
    if (assignedTo.present) {
      map['assigned_to'] = Variable<String>(assignedTo.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (parentTaskId.present) {
      map['parent_task_id'] = Variable<String>(parentTaskId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(
        $WmsTasksTable.$converterpayload.toSql(payload.value),
      );
    }
    if (result.present) {
      map['result'] = Variable<String>(
        $WmsTasksTable.$converterresultn.toSql(result.value),
      );
    }
    if (exception.present) {
      map['exception'] = Variable<String>(
        $WmsTasksTable.$converterexceptionn.toSql(exception.value),
      );
    }
    if (approval.present) {
      map['approval'] = Variable<String>(
        $WmsTasksTable.$converterapprovaln.toSql(approval.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (localDraft.present) {
      map['local_draft'] = Variable<String>(
        $WmsTasksTable.$converterlocalDraftn.toSql(localDraft.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsTasksCompanion(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('taskType: $taskType, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('reference: $reference, ')
          ..write('warehouseId: $warehouseId, ')
          ..write('assignedTo: $assignedTo, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('payload: $payload, ')
          ..write('result: $result, ')
          ..write('exception: $exception, ')
          ..write('approval: $approval, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('localDraft: $localDraft, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WmsStockOpsTable extends WmsStockOps
    with TableInfo<$WmsStockOpsTable, WmsStockOpRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WmsStockOpsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntitySyncStatus, String>
  syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EntitySyncStatus>($WmsStockOpsTable.$convertersyncStatus);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'local_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, dynamic>>($WmsStockOpsTable.$converterpayload);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  result = GeneratedColumn<String>(
    'result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, dynamic>?>($WmsStockOpsTable.$converterresultn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    kind,
    payload,
    result,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wms_stock_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<WmsStockOpRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('local_updated_at')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['local_updated_at']!,
          _localUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WmsStockOpRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WmsStockOpRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: $WmsStockOpsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}local_updated_at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payload: $WmsStockOpsTable.$converterpayload.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}payload'],
        )!,
      ),
      result: $WmsStockOpsTable.$converterresultn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}result'],
        ),
      ),
    );
  }

  @override
  $WmsStockOpsTable createAlias(String alias) {
    return $WmsStockOpsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntitySyncStatus, String, String>
  $convertersyncStatus = const EnumNameConverter<EntitySyncStatus>(
    EntitySyncStatus.values,
  );
  static TypeConverter<Map<String, dynamic>, String> $converterpayload =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>, String> $converterresult =
      const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>?, String?> $converterresultn =
      NullAwareTypeConverter.wrap($converterresult);
}

class WmsStockOpRow extends DataClass implements Insertable<WmsStockOpRow> {
  /// Client-generated UUID, identical to the id in Open Mercato.
  final String id;

  /// Opaque version token last confirmed by the server (`null` = never synced).
  final String? serverVersion;
  final EntitySyncStatus syncStatus;

  /// Local tombstone: deleted locally, delete not yet confirmed by the server.
  final bool isDeleted;
  final DateTime? serverUpdatedAt;
  final DateTime localUpdatedAt;

  /// `move` `adjust` `cycle_count` `receive`.
  final String kind;

  /// Wire payload of the operation (the same map that goes to the outbox).
  final Map<String, dynamic> payload;

  /// Server result (`movementIds`, `varianceQty`) once confirmed.
  final Map<String, dynamic>? result;
  const WmsStockOpRow({
    required this.id,
    this.serverVersion,
    required this.syncStatus,
    required this.isDeleted,
    this.serverUpdatedAt,
    required this.localUpdatedAt,
    required this.kind,
    required this.payload,
    this.result,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<String>(serverVersion);
    }
    {
      map['sync_status'] = Variable<String>(
        $WmsStockOpsTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    map['kind'] = Variable<String>(kind);
    {
      map['payload'] = Variable<String>(
        $WmsStockOpsTable.$converterpayload.toSql(payload),
      );
    }
    if (!nullToAbsent || result != null) {
      map['result'] = Variable<String>(
        $WmsStockOpsTable.$converterresultn.toSql(result),
      );
    }
    return map;
  }

  WmsStockOpsCompanion toCompanion(bool nullToAbsent) {
    return WmsStockOpsCompanion(
      id: Value(id),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: Value(localUpdatedAt),
      kind: Value(kind),
      payload: Value(payload),
      result: result == null && nullToAbsent
          ? const Value.absent()
          : Value(result),
    );
  }

  factory WmsStockOpRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WmsStockOpRow(
      id: serializer.fromJson<String>(json['id']),
      serverVersion: serializer.fromJson<String?>(json['serverVersion']),
      syncStatus: $WmsStockOpsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<Map<String, dynamic>>(json['payload']),
      result: serializer.fromJson<Map<String, dynamic>?>(json['result']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverVersion': serializer.toJson<String?>(serverVersion),
      'syncStatus': serializer.toJson<String>(
        $WmsStockOpsTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<Map<String, dynamic>>(payload),
      'result': serializer.toJson<Map<String, dynamic>?>(result),
    };
  }

  WmsStockOpRow copyWith({
    String? id,
    Value<String?> serverVersion = const Value.absent(),
    EntitySyncStatus? syncStatus,
    bool? isDeleted,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    DateTime? localUpdatedAt,
    String? kind,
    Map<String, dynamic>? payload,
    Value<Map<String, dynamic>?> result = const Value.absent(),
  }) => WmsStockOpRow(
    id: id ?? this.id,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    isDeleted: isDeleted ?? this.isDeleted,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    result: result.present ? result.value : this.result,
  );
  WmsStockOpRow copyWithCompanion(WmsStockOpsCompanion data) {
    return WmsStockOpRow(
      id: data.id.present ? data.id.value : this.id,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      result: data.result.present ? data.result.value : this.result,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WmsStockOpRow(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('result: $result')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverVersion,
    syncStatus,
    isDeleted,
    serverUpdatedAt,
    localUpdatedAt,
    kind,
    payload,
    result,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WmsStockOpRow &&
          other.id == this.id &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.result == this.result);
}

class WmsStockOpsCompanion extends UpdateCompanion<WmsStockOpRow> {
  final Value<String> id;
  final Value<String?> serverVersion;
  final Value<EntitySyncStatus> syncStatus;
  final Value<bool> isDeleted;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<String> kind;
  final Value<Map<String, dynamic>> payload;
  final Value<Map<String, dynamic>?> result;
  final Value<int> rowid;
  const WmsStockOpsCompanion({
    this.id = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.result = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WmsStockOpsCompanion.insert({
    required String id,
    this.serverVersion = const Value.absent(),
    required EntitySyncStatus syncStatus,
    this.isDeleted = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required DateTime localUpdatedAt,
    required String kind,
    required Map<String, dynamic> payload,
    this.result = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       syncStatus = Value(syncStatus),
       localUpdatedAt = Value(localUpdatedAt),
       kind = Value(kind),
       payload = Value(payload);
  static Insertable<WmsStockOpRow> custom({
    Expression<String>? id,
    Expression<String>? serverVersion,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<String>? result,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (result != null) 'result': result,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WmsStockOpsCompanion copyWith({
    Value<String>? id,
    Value<String?>? serverVersion,
    Value<EntitySyncStatus>? syncStatus,
    Value<bool>? isDeleted,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime>? localUpdatedAt,
    Value<String>? kind,
    Value<Map<String, dynamic>>? payload,
    Value<Map<String, dynamic>?>? result,
    Value<int>? rowid,
  }) {
    return WmsStockOpsCompanion(
      id: id ?? this.id,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      result: result ?? this.result,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $WmsStockOpsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(
        $WmsStockOpsTable.$converterpayload.toSql(payload.value),
      );
    }
    if (result.present) {
      map['result'] = Variable<String>(
        $WmsStockOpsTable.$converterresultn.toSql(result.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WmsStockOpsCompanion(')
          ..write('id: $id, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('result: $result, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$OfflineDatabase extends GeneratedDatabase {
  _$OfflineDatabase(QueryExecutor e) : super(e);
  $OfflineDatabaseManager get managers => $OfflineDatabaseManager(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $CustomerCommentsTable customerComments = $CustomerCommentsTable(
    this,
  );
  late final $OutboxOperationsTable outboxOperations = $OutboxOperationsTable(
    this,
  );
  late final $SyncConflictsTable syncConflicts = $SyncConflictsTable(this);
  late final $SyncCursorsTable syncCursors = $SyncCursorsTable(this);
  late final $WmsWarehousesTable wmsWarehouses = $WmsWarehousesTable(this);
  late final $WmsZonesTable wmsZones = $WmsZonesTable(this);
  late final $WmsLocationsTable wmsLocations = $WmsLocationsTable(this);
  late final $WmsSkusTable wmsSkus = $WmsSkusTable(this);
  late final $WmsLotsTable wmsLots = $WmsLotsTable(this);
  late final $WmsBalancesTable wmsBalances = $WmsBalancesTable(this);
  late final $WmsReservationsTable wmsReservations = $WmsReservationsTable(
    this,
  );
  late final $WmsMovementsTable wmsMovements = $WmsMovementsTable(this);
  late final $WmsAsnsTable wmsAsns = $WmsAsnsTable(this);
  late final $WmsReceivingLinesTable wmsReceivingLines =
      $WmsReceivingLinesTable(this);
  late final $WmsPutawayTasksTable wmsPutawayTasks = $WmsPutawayTasksTable(
    this,
  );
  late final $WmsTasksTable wmsTasks = $WmsTasksTable(this);
  late final $WmsStockOpsTable wmsStockOps = $WmsStockOpsTable(this);
  late final Index idxCustomerCommentsCustomer = Index(
    'idx_customer_comments_customer',
    'CREATE INDEX idx_customer_comments_customer ON customer_comments (customer_id)',
  );
  late final Index idxOutboxEntity = Index(
    'idx_outbox_entity',
    'CREATE INDEX idx_outbox_entity ON outbox_operations (entity_type, entity_id)',
  );
  late final Index idxOutboxStatus = Index(
    'idx_outbox_status',
    'CREATE INDEX idx_outbox_status ON outbox_operations (status)',
  );
  late final Index idxConflictsEntity = Index(
    'idx_conflicts_entity',
    'CREATE INDEX idx_conflicts_entity ON sync_conflicts (entity_type, entity_id)',
  );
  late final Index idxWmsZonesWarehouse = Index(
    'idx_wms_zones_warehouse',
    'CREATE INDEX idx_wms_zones_warehouse ON wms_zones (warehouse_id)',
  );
  late final Index idxWmsLocationsWarehouse = Index(
    'idx_wms_locations_warehouse',
    'CREATE INDEX idx_wms_locations_warehouse ON wms_locations (warehouse_id)',
  );
  late final Index idxWmsLocationsCode = Index(
    'idx_wms_locations_code',
    'CREATE INDEX idx_wms_locations_code ON wms_locations (code)',
  );
  late final Index idxWmsSkusSku = Index(
    'idx_wms_skus_sku',
    'CREATE INDEX idx_wms_skus_sku ON wms_skus (sku)',
  );
  late final Index idxWmsSkusBarcode = Index(
    'idx_wms_skus_barcode',
    'CREATE INDEX idx_wms_skus_barcode ON wms_skus (barcode)',
  );
  late final Index idxWmsLotsVariant = Index(
    'idx_wms_lots_variant',
    'CREATE INDEX idx_wms_lots_variant ON wms_lots (catalog_variant_id)',
  );
  late final Index idxWmsLotsNumber = Index(
    'idx_wms_lots_number',
    'CREATE INDEX idx_wms_lots_number ON wms_lots (lot_number)',
  );
  late final Index idxWmsBalancesLocation = Index(
    'idx_wms_balances_location',
    'CREATE INDEX idx_wms_balances_location ON wms_balances (location_id)',
  );
  late final Index idxWmsBalancesVariant = Index(
    'idx_wms_balances_variant',
    'CREATE INDEX idx_wms_balances_variant ON wms_balances (catalog_variant_id)',
  );
  late final Index idxWmsReservationsVariant = Index(
    'idx_wms_reservations_variant',
    'CREATE INDEX idx_wms_reservations_variant ON wms_reservations (catalog_variant_id)',
  );
  late final Index idxWmsMovementsPerformed = Index(
    'idx_wms_movements_performed',
    'CREATE INDEX idx_wms_movements_performed ON wms_movements (performed_at)',
  );
  late final Index idxWmsMovementsVariant = Index(
    'idx_wms_movements_variant',
    'CREATE INDEX idx_wms_movements_variant ON wms_movements (catalog_variant_id)',
  );
  late final Index idxWmsAsnsStatus = Index(
    'idx_wms_asns_status',
    'CREATE INDEX idx_wms_asns_status ON wms_asns (status)',
  );
  late final Index idxWmsReceivingLinesAsn = Index(
    'idx_wms_receiving_lines_asn',
    'CREATE INDEX idx_wms_receiving_lines_asn ON wms_receiving_lines (asn_id)',
  );
  late final Index idxWmsPutawayStatus = Index(
    'idx_wms_putaway_status',
    'CREATE INDEX idx_wms_putaway_status ON wms_putaway_tasks (status)',
  );
  late final Index idxWmsTaskStatus = Index(
    'idx_wms_task_status',
    'CREATE INDEX idx_wms_task_status ON wms_task (status)',
  );
  late final Index idxWmsTaskAssigned = Index(
    'idx_wms_task_assigned',
    'CREATE INDEX idx_wms_task_assigned ON wms_task (assigned_to)',
  );
  late final Index idxWmsStockOpsStatus = Index(
    'idx_wms_stock_ops_status',
    'CREATE INDEX idx_wms_stock_ops_status ON wms_stock_ops (sync_status)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    customers,
    customerComments,
    outboxOperations,
    syncConflicts,
    syncCursors,
    wmsWarehouses,
    wmsZones,
    wmsLocations,
    wmsSkus,
    wmsLots,
    wmsBalances,
    wmsReservations,
    wmsMovements,
    wmsAsns,
    wmsReceivingLines,
    wmsPutawayTasks,
    wmsTasks,
    wmsStockOps,
    idxCustomerCommentsCustomer,
    idxOutboxEntity,
    idxOutboxStatus,
    idxConflictsEntity,
    idxWmsZonesWarehouse,
    idxWmsLocationsWarehouse,
    idxWmsLocationsCode,
    idxWmsSkusSku,
    idxWmsSkusBarcode,
    idxWmsLotsVariant,
    idxWmsLotsNumber,
    idxWmsBalancesLocation,
    idxWmsBalancesVariant,
    idxWmsReservationsVariant,
    idxWmsMovementsPerformed,
    idxWmsMovementsVariant,
    idxWmsAsnsStatus,
    idxWmsReceivingLinesAsn,
    idxWmsPutawayStatus,
    idxWmsTaskStatus,
    idxWmsTaskAssigned,
    idxWmsStockOpsStatus,
  ];
}

typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      required String id,
      required String displayName,
      Value<String> kind,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String> kind,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$CustomersTableFilterComposer
    extends Composer<_$OfflineDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomersTableOrderingComposer
    extends Composer<_$OfflineDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $CustomersTable,
          CustomerRow,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (
            CustomerRow,
            BaseReferences<_$OfflineDatabase, $CustomersTable, CustomerRow>,
          ),
          CustomerRow,
          PrefetchHooks Function()
        > {
  $$CustomersTableTableManager(_$OfflineDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                displayName: displayName,
                kind: kind,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String> kind = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                displayName: displayName,
                kind: kind,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomersTable, CustomerRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $CustomersTable,
                    CustomerRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $CustomersTable,
      CustomerRow,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (
        CustomerRow,
        BaseReferences<_$OfflineDatabase, $CustomersTable, CustomerRow>,
      ),
      CustomerRow,
      PrefetchHooks Function()
    >;
typedef $$CustomerCommentsTableCreateCompanionBuilder =
    CustomerCommentsCompanion Function({
      required String id,
      Value<String?> serverVersion,
      required EntitySyncStatus syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      required DateTime localUpdatedAt,
      required String customerId,
      required String body,
      Value<String?> authorUserId,
      Value<int> rowid,
    });
typedef $$CustomerCommentsTableUpdateCompanionBuilder =
    CustomerCommentsCompanion Function({
      Value<String> id,
      Value<String?> serverVersion,
      Value<EntitySyncStatus> syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime> localUpdatedAt,
      Value<String> customerId,
      Value<String> body,
      Value<String?> authorUserId,
      Value<int> rowid,
    });

class $$CustomerCommentsTableFilterComposer
    extends Composer<_$OfflineDatabase, $CustomerCommentsTable> {
  $$CustomerCommentsTableFilterComposer({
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

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntitySyncStatus, EntitySyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorUserId => $composableBuilder(
    column: $table.authorUserId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomerCommentsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $CustomerCommentsTable> {
  $$CustomerCommentsTableOrderingComposer({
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

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorUserId => $composableBuilder(
    column: $table.authorUserId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomerCommentsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $CustomerCommentsTable> {
  $$CustomerCommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EntitySyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get authorUserId => $composableBuilder(
    column: $table.authorUserId,
    builder: (column) => column,
  );
}

class $$CustomerCommentsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $CustomerCommentsTable,
          CustomerCommentRow,
          $$CustomerCommentsTableFilterComposer,
          $$CustomerCommentsTableOrderingComposer,
          $$CustomerCommentsTableAnnotationComposer,
          $$CustomerCommentsTableCreateCompanionBuilder,
          $$CustomerCommentsTableUpdateCompanionBuilder,
          (
            CustomerCommentRow,
            BaseReferences<
              _$OfflineDatabase,
              $CustomerCommentsTable,
              CustomerCommentRow
            >,
          ),
          CustomerCommentRow,
          PrefetchHooks Function()
        > {
  $$CustomerCommentsTableTableManager(
    _$OfflineDatabase db,
    $CustomerCommentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomerCommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomerCommentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomerCommentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<EntitySyncStatus> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime> localUpdatedAt = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> authorUserId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerCommentsCompanion(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                customerId: customerId,
                body: body,
                authorUserId: authorUserId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> serverVersion = const Value.absent(),
                required EntitySyncStatus syncStatus,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                required DateTime localUpdatedAt,
                required String customerId,
                required String body,
                Value<String?> authorUserId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerCommentsCompanion.insert(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                customerId: customerId,
                body: body,
                authorUserId: authorUserId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerCommentsTable, CustomerCommentRow>(
                    table,
                  ),
                  BaseReferences<
                    _$OfflineDatabase,
                    $CustomerCommentsTable,
                    CustomerCommentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomerCommentsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $CustomerCommentsTable,
      CustomerCommentRow,
      $$CustomerCommentsTableFilterComposer,
      $$CustomerCommentsTableOrderingComposer,
      $$CustomerCommentsTableAnnotationComposer,
      $$CustomerCommentsTableCreateCompanionBuilder,
      $$CustomerCommentsTableUpdateCompanionBuilder,
      (
        CustomerCommentRow,
        BaseReferences<
          _$OfflineDatabase,
          $CustomerCommentsTable,
          CustomerCommentRow
        >,
      ),
      CustomerCommentRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxOperationsTableCreateCompanionBuilder =
    OutboxOperationsCompanion Function({
      Value<int> seq,
      required String opId,
      required OpType opType,
      required String entityType,
      required String entityId,
      required Map<String, dynamic> payload,
      Value<String?> baseVersion,
      required OutboxStatus status,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastErrorCode,
      Value<String?> lastErrorMessage,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$OutboxOperationsTableUpdateCompanionBuilder =
    OutboxOperationsCompanion Function({
      Value<int> seq,
      Value<String> opId,
      Value<OpType> opType,
      Value<String> entityType,
      Value<String> entityId,
      Value<Map<String, dynamic>> payload,
      Value<String?> baseVersion,
      Value<OutboxStatus> status,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastErrorCode,
      Value<String?> lastErrorMessage,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$OutboxOperationsTableFilterComposer
    extends Composer<_$OfflineDatabase, $OutboxOperationsTable> {
  $$OutboxOperationsTableFilterComposer({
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

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OpType, OpType, String> get opType =>
      $composableBuilder(
        column: $table.opType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxStatus, OutboxStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxOperationsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $OutboxOperationsTable> {
  $$OutboxOperationsTableOrderingComposer({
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

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxOperationsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $OutboxOperationsTable> {
  $$OutboxOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OpType, String> get opType =>
      $composableBuilder(column: $table.opType, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OutboxStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OutboxOperationsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $OutboxOperationsTable,
          OutboxOperation,
          $$OutboxOperationsTableFilterComposer,
          $$OutboxOperationsTableOrderingComposer,
          $$OutboxOperationsTableAnnotationComposer,
          $$OutboxOperationsTableCreateCompanionBuilder,
          $$OutboxOperationsTableUpdateCompanionBuilder,
          (
            OutboxOperation,
            BaseReferences<
              _$OfflineDatabase,
              $OutboxOperationsTable,
              OutboxOperation
            >,
          ),
          OutboxOperation,
          PrefetchHooks Function()
        > {
  $$OutboxOperationsTableTableManager(
    _$OfflineDatabase db,
    $OutboxOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<OpType> opType = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<Map<String, dynamic>> payload = const Value.absent(),
                Value<String?> baseVersion = const Value.absent(),
                Value<OutboxStatus> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => OutboxOperationsCompanion(
                seq: seq,
                opId: opId,
                opType: opType,
                entityType: entityType,
                entityId: entityId,
                payload: payload,
                baseVersion: baseVersion,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String opId,
                required OpType opType,
                required String entityType,
                required String entityId,
                required Map<String, dynamic> payload,
                Value<String?> baseVersion = const Value.absent(),
                required OutboxStatus status,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => OutboxOperationsCompanion.insert(
                seq: seq,
                opId: opId,
                opType: opType,
                entityType: entityType,
                entityId: entityId,
                payload: payload,
                baseVersion: baseVersion,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxOperationsTable, OutboxOperation>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $OutboxOperationsTable,
                    OutboxOperation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $OutboxOperationsTable,
      OutboxOperation,
      $$OutboxOperationsTableFilterComposer,
      $$OutboxOperationsTableOrderingComposer,
      $$OutboxOperationsTableAnnotationComposer,
      $$OutboxOperationsTableCreateCompanionBuilder,
      $$OutboxOperationsTableUpdateCompanionBuilder,
      (
        OutboxOperation,
        BaseReferences<
          _$OfflineDatabase,
          $OutboxOperationsTable,
          OutboxOperation
        >,
      ),
      OutboxOperation,
      PrefetchHooks Function()
    >;
typedef $$SyncConflictsTableCreateCompanionBuilder =
    SyncConflictsCompanion Function({
      Value<int> id,
      required String opId,
      required OpType opType,
      required String entityType,
      required String entityId,
      required Map<String, dynamic> localPayload,
      Value<Map<String, dynamic>?> serverRecord,
      Value<String?> serverVersion,
      required DateTime detectedAt,
      Value<DateTime?> resolvedAt,
      Value<ConflictResolution?> resolution,
    });
typedef $$SyncConflictsTableUpdateCompanionBuilder =
    SyncConflictsCompanion Function({
      Value<int> id,
      Value<String> opId,
      Value<OpType> opType,
      Value<String> entityType,
      Value<String> entityId,
      Value<Map<String, dynamic>> localPayload,
      Value<Map<String, dynamic>?> serverRecord,
      Value<String?> serverVersion,
      Value<DateTime> detectedAt,
      Value<DateTime?> resolvedAt,
      Value<ConflictResolution?> resolution,
    });

class $$SyncConflictsTableFilterComposer
    extends Composer<_$OfflineDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OpType, OpType, String> get opType =>
      $composableBuilder(
        column: $table.opType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get localPayload => $composableBuilder(
    column: $table.localPayload,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>?,
    Map<String, dynamic>,
    String
  >
  get serverRecord => $composableBuilder(
    column: $table.serverRecord,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    ConflictResolution?,
    ConflictResolution,
    String
  >
  get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$SyncConflictsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPayload => $composableBuilder(
    column: $table.localPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverRecord => $composableBuilder(
    column: $table.serverRecord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncConflictsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OpType, String> get opType =>
      $composableBuilder(column: $table.opType, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  get localPayload => $composableBuilder(
    column: $table.localPayload,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  get serverRecord => $composableBuilder(
    column: $table.serverRecord,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ConflictResolution?, String>
  get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => column,
  );
}

class $$SyncConflictsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $SyncConflictsTable,
          SyncConflict,
          $$SyncConflictsTableFilterComposer,
          $$SyncConflictsTableOrderingComposer,
          $$SyncConflictsTableAnnotationComposer,
          $$SyncConflictsTableCreateCompanionBuilder,
          $$SyncConflictsTableUpdateCompanionBuilder,
          (
            SyncConflict,
            BaseReferences<
              _$OfflineDatabase,
              $SyncConflictsTable,
              SyncConflict
            >,
          ),
          SyncConflict,
          PrefetchHooks Function()
        > {
  $$SyncConflictsTableTableManager(
    _$OfflineDatabase db,
    $SyncConflictsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<OpType> opType = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<Map<String, dynamic>> localPayload = const Value.absent(),
                Value<Map<String, dynamic>?> serverRecord =
                    const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime> detectedAt = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<ConflictResolution?> resolution = const Value.absent(),
              }) => SyncConflictsCompanion(
                id: id,
                opId: opId,
                opType: opType,
                entityType: entityType,
                entityId: entityId,
                localPayload: localPayload,
                serverRecord: serverRecord,
                serverVersion: serverVersion,
                detectedAt: detectedAt,
                resolvedAt: resolvedAt,
                resolution: resolution,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String opId,
                required OpType opType,
                required String entityType,
                required String entityId,
                required Map<String, dynamic> localPayload,
                Value<Map<String, dynamic>?> serverRecord =
                    const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                required DateTime detectedAt,
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<ConflictResolution?> resolution = const Value.absent(),
              }) => SyncConflictsCompanion.insert(
                id: id,
                opId: opId,
                opType: opType,
                entityType: entityType,
                entityId: entityId,
                localPayload: localPayload,
                serverRecord: serverRecord,
                serverVersion: serverVersion,
                detectedAt: detectedAt,
                resolvedAt: resolvedAt,
                resolution: resolution,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncConflictsTable, SyncConflict>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $SyncConflictsTable,
                    SyncConflict
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncConflictsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $SyncConflictsTable,
      SyncConflict,
      $$SyncConflictsTableFilterComposer,
      $$SyncConflictsTableOrderingComposer,
      $$SyncConflictsTableAnnotationComposer,
      $$SyncConflictsTableCreateCompanionBuilder,
      $$SyncConflictsTableUpdateCompanionBuilder,
      (
        SyncConflict,
        BaseReferences<_$OfflineDatabase, $SyncConflictsTable, SyncConflict>,
      ),
      SyncConflict,
      PrefetchHooks Function()
    >;
typedef $$SyncCursorsTableCreateCompanionBuilder =
    SyncCursorsCompanion Function({
      required String entityType,
      Value<String?> cursor,
      Value<DateTime?> lastPullAt,
      Value<int> rowid,
    });
typedef $$SyncCursorsTableUpdateCompanionBuilder =
    SyncCursorsCompanion Function({
      Value<String> entityType,
      Value<String?> cursor,
      Value<DateTime?> lastPullAt,
      Value<int> rowid,
    });

class $$SyncCursorsTableFilterComposer
    extends Composer<_$OfflineDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCursorsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCursorsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => column,
  );
}

class $$SyncCursorsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $SyncCursorsTable,
          SyncCursor,
          $$SyncCursorsTableFilterComposer,
          $$SyncCursorsTableOrderingComposer,
          $$SyncCursorsTableAnnotationComposer,
          $$SyncCursorsTableCreateCompanionBuilder,
          $$SyncCursorsTableUpdateCompanionBuilder,
          (
            SyncCursor,
            BaseReferences<_$OfflineDatabase, $SyncCursorsTable, SyncCursor>,
          ),
          SyncCursor,
          PrefetchHooks Function()
        > {
  $$SyncCursorsTableTableManager(_$OfflineDatabase db, $SyncCursorsTable table)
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
                Value<String> entityType = const Value.absent(),
                Value<String?> cursor = const Value.absent(),
                Value<DateTime?> lastPullAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion(
                entityType: entityType,
                cursor: cursor,
                lastPullAt: lastPullAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entityType,
                Value<String?> cursor = const Value.absent(),
                Value<DateTime?> lastPullAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion.insert(
                entityType: entityType,
                cursor: cursor,
                lastPullAt: lastPullAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncCursorsTable, SyncCursor>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $SyncCursorsTable,
                    SyncCursor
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
      _$OfflineDatabase,
      $SyncCursorsTable,
      SyncCursor,
      $$SyncCursorsTableFilterComposer,
      $$SyncCursorsTableOrderingComposer,
      $$SyncCursorsTableAnnotationComposer,
      $$SyncCursorsTableCreateCompanionBuilder,
      $$SyncCursorsTableUpdateCompanionBuilder,
      (
        SyncCursor,
        BaseReferences<_$OfflineDatabase, $SyncCursorsTable, SyncCursor>,
      ),
      SyncCursor,
      PrefetchHooks Function()
    >;
typedef $$WmsWarehousesTableCreateCompanionBuilder =
    WmsWarehousesCompanion Function({
      required String id,
      required String code,
      required String name,
      Value<bool> isActive,
      Value<bool> isPrimary,
      Value<String?> addressLine1,
      Value<String?> city,
      Value<String?> postalCode,
      Value<String?> country,
      Value<String?> timezone,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsWarehousesTableUpdateCompanionBuilder =
    WmsWarehousesCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> name,
      Value<bool> isActive,
      Value<bool> isPrimary,
      Value<String?> addressLine1,
      Value<String?> city,
      Value<String?> postalCode,
      Value<String?> country,
      Value<String?> timezone,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsWarehousesTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsWarehousesTable> {
  $$WmsWarehousesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsWarehousesTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsWarehousesTable> {
  $$WmsWarehousesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsWarehousesTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsWarehousesTable> {
  $$WmsWarehousesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsWarehousesTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsWarehousesTable,
          WmsWarehouseRow,
          $$WmsWarehousesTableFilterComposer,
          $$WmsWarehousesTableOrderingComposer,
          $$WmsWarehousesTableAnnotationComposer,
          $$WmsWarehousesTableCreateCompanionBuilder,
          $$WmsWarehousesTableUpdateCompanionBuilder,
          (
            WmsWarehouseRow,
            BaseReferences<
              _$OfflineDatabase,
              $WmsWarehousesTable,
              WmsWarehouseRow
            >,
          ),
          WmsWarehouseRow,
          PrefetchHooks Function()
        > {
  $$WmsWarehousesTableTableManager(
    _$OfflineDatabase db,
    $WmsWarehousesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsWarehousesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsWarehousesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsWarehousesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String?> addressLine1 = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> timezone = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsWarehousesCompanion(
                id: id,
                code: code,
                name: name,
                isActive: isActive,
                isPrimary: isPrimary,
                addressLine1: addressLine1,
                city: city,
                postalCode: postalCode,
                country: country,
                timezone: timezone,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                Value<bool> isActive = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String?> addressLine1 = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> timezone = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsWarehousesCompanion.insert(
                id: id,
                code: code,
                name: name,
                isActive: isActive,
                isPrimary: isPrimary,
                addressLine1: addressLine1,
                city: city,
                postalCode: postalCode,
                country: country,
                timezone: timezone,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsWarehousesTable, WmsWarehouseRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsWarehousesTable,
                    WmsWarehouseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsWarehousesTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsWarehousesTable,
      WmsWarehouseRow,
      $$WmsWarehousesTableFilterComposer,
      $$WmsWarehousesTableOrderingComposer,
      $$WmsWarehousesTableAnnotationComposer,
      $$WmsWarehousesTableCreateCompanionBuilder,
      $$WmsWarehousesTableUpdateCompanionBuilder,
      (
        WmsWarehouseRow,
        BaseReferences<_$OfflineDatabase, $WmsWarehousesTable, WmsWarehouseRow>,
      ),
      WmsWarehouseRow,
      PrefetchHooks Function()
    >;
typedef $$WmsZonesTableCreateCompanionBuilder =
    WmsZonesCompanion Function({
      required String id,
      required String warehouseId,
      required String code,
      required String name,
      Value<int> priority,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsZonesTableUpdateCompanionBuilder =
    WmsZonesCompanion Function({
      Value<String> id,
      Value<String> warehouseId,
      Value<String> code,
      Value<String> name,
      Value<int> priority,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsZonesTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsZonesTable> {
  $$WmsZonesTableFilterComposer({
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

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsZonesTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsZonesTable> {
  $$WmsZonesTableOrderingComposer({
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

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsZonesTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsZonesTable> {
  $$WmsZonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsZonesTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsZonesTable,
          WmsZoneRow,
          $$WmsZonesTableFilterComposer,
          $$WmsZonesTableOrderingComposer,
          $$WmsZonesTableAnnotationComposer,
          $$WmsZonesTableCreateCompanionBuilder,
          $$WmsZonesTableUpdateCompanionBuilder,
          (
            WmsZoneRow,
            BaseReferences<_$OfflineDatabase, $WmsZonesTable, WmsZoneRow>,
          ),
          WmsZoneRow,
          PrefetchHooks Function()
        > {
  $$WmsZonesTableTableManager(_$OfflineDatabase db, $WmsZonesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsZonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsZonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsZonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> warehouseId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsZonesCompanion(
                id: id,
                warehouseId: warehouseId,
                code: code,
                name: name,
                priority: priority,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String warehouseId,
                required String code,
                required String name,
                Value<int> priority = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsZonesCompanion.insert(
                id: id,
                warehouseId: warehouseId,
                code: code,
                name: name,
                priority: priority,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsZonesTable, WmsZoneRow>(table),
                  BaseReferences<_$OfflineDatabase, $WmsZonesTable, WmsZoneRow>(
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

typedef $$WmsZonesTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsZonesTable,
      WmsZoneRow,
      $$WmsZonesTableFilterComposer,
      $$WmsZonesTableOrderingComposer,
      $$WmsZonesTableAnnotationComposer,
      $$WmsZonesTableCreateCompanionBuilder,
      $$WmsZonesTableUpdateCompanionBuilder,
      (
        WmsZoneRow,
        BaseReferences<_$OfflineDatabase, $WmsZonesTable, WmsZoneRow>,
      ),
      WmsZoneRow,
      PrefetchHooks Function()
    >;
typedef $$WmsLocationsTableCreateCompanionBuilder =
    WmsLocationsCompanion Function({
      required String id,
      required String warehouseId,
      required String code,
      required String type,
      Value<String?> parentId,
      Value<bool> isActive,
      Value<double?> capacityUnits,
      Value<double?> capacityWeight,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsLocationsTableUpdateCompanionBuilder =
    WmsLocationsCompanion Function({
      Value<String> id,
      Value<String> warehouseId,
      Value<String> code,
      Value<String> type,
      Value<String?> parentId,
      Value<bool> isActive,
      Value<double?> capacityUnits,
      Value<double?> capacityWeight,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsLocationsTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsLocationsTable> {
  $$WmsLocationsTableFilterComposer({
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

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get capacityUnits => $composableBuilder(
    column: $table.capacityUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get capacityWeight => $composableBuilder(
    column: $table.capacityWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsLocationsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsLocationsTable> {
  $$WmsLocationsTableOrderingComposer({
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

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get capacityUnits => $composableBuilder(
    column: $table.capacityUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get capacityWeight => $composableBuilder(
    column: $table.capacityWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsLocationsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsLocationsTable> {
  $$WmsLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<double> get capacityUnits => $composableBuilder(
    column: $table.capacityUnits,
    builder: (column) => column,
  );

  GeneratedColumn<double> get capacityWeight => $composableBuilder(
    column: $table.capacityWeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsLocationsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsLocationsTable,
          WmsLocationRow,
          $$WmsLocationsTableFilterComposer,
          $$WmsLocationsTableOrderingComposer,
          $$WmsLocationsTableAnnotationComposer,
          $$WmsLocationsTableCreateCompanionBuilder,
          $$WmsLocationsTableUpdateCompanionBuilder,
          (
            WmsLocationRow,
            BaseReferences<
              _$OfflineDatabase,
              $WmsLocationsTable,
              WmsLocationRow
            >,
          ),
          WmsLocationRow,
          PrefetchHooks Function()
        > {
  $$WmsLocationsTableTableManager(
    _$OfflineDatabase db,
    $WmsLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> warehouseId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<double?> capacityUnits = const Value.absent(),
                Value<double?> capacityWeight = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsLocationsCompanion(
                id: id,
                warehouseId: warehouseId,
                code: code,
                type: type,
                parentId: parentId,
                isActive: isActive,
                capacityUnits: capacityUnits,
                capacityWeight: capacityWeight,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String warehouseId,
                required String code,
                required String type,
                Value<String?> parentId = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<double?> capacityUnits = const Value.absent(),
                Value<double?> capacityWeight = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsLocationsCompanion.insert(
                id: id,
                warehouseId: warehouseId,
                code: code,
                type: type,
                parentId: parentId,
                isActive: isActive,
                capacityUnits: capacityUnits,
                capacityWeight: capacityWeight,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsLocationsTable, WmsLocationRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsLocationsTable,
                    WmsLocationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsLocationsTable,
      WmsLocationRow,
      $$WmsLocationsTableFilterComposer,
      $$WmsLocationsTableOrderingComposer,
      $$WmsLocationsTableAnnotationComposer,
      $$WmsLocationsTableCreateCompanionBuilder,
      $$WmsLocationsTableUpdateCompanionBuilder,
      (
        WmsLocationRow,
        BaseReferences<_$OfflineDatabase, $WmsLocationsTable, WmsLocationRow>,
      ),
      WmsLocationRow,
      PrefetchHooks Function()
    >;
typedef $$WmsSkusTableCreateCompanionBuilder =
    WmsSkusCompanion Function({
      required String id,
      Value<String?> productId,
      Value<String?> sku,
      Value<String> name,
      Value<String?> barcode,
      Value<bool> isActive,
      Value<String?> defaultUom,
      Value<bool> trackLot,
      Value<bool> trackSerial,
      Value<bool> trackExpiration,
      Value<String?> defaultStrategy,
      Value<double> reorderPoint,
      Value<double> safetyStock,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsSkusTableUpdateCompanionBuilder =
    WmsSkusCompanion Function({
      Value<String> id,
      Value<String?> productId,
      Value<String?> sku,
      Value<String> name,
      Value<String?> barcode,
      Value<bool> isActive,
      Value<String?> defaultUom,
      Value<bool> trackLot,
      Value<bool> trackSerial,
      Value<bool> trackExpiration,
      Value<String?> defaultStrategy,
      Value<double> reorderPoint,
      Value<double> safetyStock,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsSkusTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsSkusTable> {
  $$WmsSkusTableFilterComposer({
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

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultUom => $composableBuilder(
    column: $table.defaultUom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trackLot => $composableBuilder(
    column: $table.trackLot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trackSerial => $composableBuilder(
    column: $table.trackSerial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trackExpiration => $composableBuilder(
    column: $table.trackExpiration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultStrategy => $composableBuilder(
    column: $table.defaultStrategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get reorderPoint => $composableBuilder(
    column: $table.reorderPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get safetyStock => $composableBuilder(
    column: $table.safetyStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsSkusTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsSkusTable> {
  $$WmsSkusTableOrderingComposer({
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

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultUom => $composableBuilder(
    column: $table.defaultUom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trackLot => $composableBuilder(
    column: $table.trackLot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trackSerial => $composableBuilder(
    column: $table.trackSerial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trackExpiration => $composableBuilder(
    column: $table.trackExpiration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultStrategy => $composableBuilder(
    column: $table.defaultStrategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get reorderPoint => $composableBuilder(
    column: $table.reorderPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get safetyStock => $composableBuilder(
    column: $table.safetyStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsSkusTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsSkusTable> {
  $$WmsSkusTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get defaultUom => $composableBuilder(
    column: $table.defaultUom,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get trackLot =>
      $composableBuilder(column: $table.trackLot, builder: (column) => column);

  GeneratedColumn<bool> get trackSerial => $composableBuilder(
    column: $table.trackSerial,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get trackExpiration => $composableBuilder(
    column: $table.trackExpiration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultStrategy => $composableBuilder(
    column: $table.defaultStrategy,
    builder: (column) => column,
  );

  GeneratedColumn<double> get reorderPoint => $composableBuilder(
    column: $table.reorderPoint,
    builder: (column) => column,
  );

  GeneratedColumn<double> get safetyStock => $composableBuilder(
    column: $table.safetyStock,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsSkusTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsSkusTable,
          WmsSkuRow,
          $$WmsSkusTableFilterComposer,
          $$WmsSkusTableOrderingComposer,
          $$WmsSkusTableAnnotationComposer,
          $$WmsSkusTableCreateCompanionBuilder,
          $$WmsSkusTableUpdateCompanionBuilder,
          (
            WmsSkuRow,
            BaseReferences<_$OfflineDatabase, $WmsSkusTable, WmsSkuRow>,
          ),
          WmsSkuRow,
          PrefetchHooks Function()
        > {
  $$WmsSkusTableTableManager(_$OfflineDatabase db, $WmsSkusTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsSkusTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsSkusTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsSkusTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> defaultUom = const Value.absent(),
                Value<bool> trackLot = const Value.absent(),
                Value<bool> trackSerial = const Value.absent(),
                Value<bool> trackExpiration = const Value.absent(),
                Value<String?> defaultStrategy = const Value.absent(),
                Value<double> reorderPoint = const Value.absent(),
                Value<double> safetyStock = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsSkusCompanion(
                id: id,
                productId: productId,
                sku: sku,
                name: name,
                barcode: barcode,
                isActive: isActive,
                defaultUom: defaultUom,
                trackLot: trackLot,
                trackSerial: trackSerial,
                trackExpiration: trackExpiration,
                defaultStrategy: defaultStrategy,
                reorderPoint: reorderPoint,
                safetyStock: safetyStock,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> productId = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> defaultUom = const Value.absent(),
                Value<bool> trackLot = const Value.absent(),
                Value<bool> trackSerial = const Value.absent(),
                Value<bool> trackExpiration = const Value.absent(),
                Value<String?> defaultStrategy = const Value.absent(),
                Value<double> reorderPoint = const Value.absent(),
                Value<double> safetyStock = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsSkusCompanion.insert(
                id: id,
                productId: productId,
                sku: sku,
                name: name,
                barcode: barcode,
                isActive: isActive,
                defaultUom: defaultUom,
                trackLot: trackLot,
                trackSerial: trackSerial,
                trackExpiration: trackExpiration,
                defaultStrategy: defaultStrategy,
                reorderPoint: reorderPoint,
                safetyStock: safetyStock,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsSkusTable, WmsSkuRow>(table),
                  BaseReferences<_$OfflineDatabase, $WmsSkusTable, WmsSkuRow>(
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

typedef $$WmsSkusTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsSkusTable,
      WmsSkuRow,
      $$WmsSkusTableFilterComposer,
      $$WmsSkusTableOrderingComposer,
      $$WmsSkusTableAnnotationComposer,
      $$WmsSkusTableCreateCompanionBuilder,
      $$WmsSkusTableUpdateCompanionBuilder,
      (WmsSkuRow, BaseReferences<_$OfflineDatabase, $WmsSkusTable, WmsSkuRow>),
      WmsSkuRow,
      PrefetchHooks Function()
    >;
typedef $$WmsLotsTableCreateCompanionBuilder =
    WmsLotsCompanion Function({
      required String id,
      required String catalogVariantId,
      Value<String?> sku,
      required String lotNumber,
      Value<String?> batchNumber,
      Value<DateTime?> manufacturedAt,
      Value<DateTime?> bestBeforeAt,
      Value<DateTime?> expiresAt,
      Value<String> status,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsLotsTableUpdateCompanionBuilder =
    WmsLotsCompanion Function({
      Value<String> id,
      Value<String> catalogVariantId,
      Value<String?> sku,
      Value<String> lotNumber,
      Value<String?> batchNumber,
      Value<DateTime?> manufacturedAt,
      Value<DateTime?> bestBeforeAt,
      Value<DateTime?> expiresAt,
      Value<String> status,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsLotsTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsLotsTable> {
  $$WmsLotsTableFilterComposer({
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

  ColumnFilters<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotNumber => $composableBuilder(
    column: $table.lotNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get manufacturedAt => $composableBuilder(
    column: $table.manufacturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bestBeforeAt => $composableBuilder(
    column: $table.bestBeforeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsLotsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsLotsTable> {
  $$WmsLotsTableOrderingComposer({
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

  ColumnOrderings<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotNumber => $composableBuilder(
    column: $table.lotNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get manufacturedAt => $composableBuilder(
    column: $table.manufacturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bestBeforeAt => $composableBuilder(
    column: $table.bestBeforeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsLotsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsLotsTable> {
  $$WmsLotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get lotNumber =>
      $composableBuilder(column: $table.lotNumber, builder: (column) => column);

  GeneratedColumn<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get manufacturedAt => $composableBuilder(
    column: $table.manufacturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get bestBeforeAt => $composableBuilder(
    column: $table.bestBeforeAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsLotsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsLotsTable,
          WmsLotRow,
          $$WmsLotsTableFilterComposer,
          $$WmsLotsTableOrderingComposer,
          $$WmsLotsTableAnnotationComposer,
          $$WmsLotsTableCreateCompanionBuilder,
          $$WmsLotsTableUpdateCompanionBuilder,
          (
            WmsLotRow,
            BaseReferences<_$OfflineDatabase, $WmsLotsTable, WmsLotRow>,
          ),
          WmsLotRow,
          PrefetchHooks Function()
        > {
  $$WmsLotsTableTableManager(_$OfflineDatabase db, $WmsLotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsLotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsLotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsLotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> catalogVariantId = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                Value<String> lotNumber = const Value.absent(),
                Value<String?> batchNumber = const Value.absent(),
                Value<DateTime?> manufacturedAt = const Value.absent(),
                Value<DateTime?> bestBeforeAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsLotsCompanion(
                id: id,
                catalogVariantId: catalogVariantId,
                sku: sku,
                lotNumber: lotNumber,
                batchNumber: batchNumber,
                manufacturedAt: manufacturedAt,
                bestBeforeAt: bestBeforeAt,
                expiresAt: expiresAt,
                status: status,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String catalogVariantId,
                Value<String?> sku = const Value.absent(),
                required String lotNumber,
                Value<String?> batchNumber = const Value.absent(),
                Value<DateTime?> manufacturedAt = const Value.absent(),
                Value<DateTime?> bestBeforeAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsLotsCompanion.insert(
                id: id,
                catalogVariantId: catalogVariantId,
                sku: sku,
                lotNumber: lotNumber,
                batchNumber: batchNumber,
                manufacturedAt: manufacturedAt,
                bestBeforeAt: bestBeforeAt,
                expiresAt: expiresAt,
                status: status,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsLotsTable, WmsLotRow>(table),
                  BaseReferences<_$OfflineDatabase, $WmsLotsTable, WmsLotRow>(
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

typedef $$WmsLotsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsLotsTable,
      WmsLotRow,
      $$WmsLotsTableFilterComposer,
      $$WmsLotsTableOrderingComposer,
      $$WmsLotsTableAnnotationComposer,
      $$WmsLotsTableCreateCompanionBuilder,
      $$WmsLotsTableUpdateCompanionBuilder,
      (WmsLotRow, BaseReferences<_$OfflineDatabase, $WmsLotsTable, WmsLotRow>),
      WmsLotRow,
      PrefetchHooks Function()
    >;
typedef $$WmsBalancesTableCreateCompanionBuilder =
    WmsBalancesCompanion Function({
      required String id,
      required String warehouseId,
      required String locationId,
      required String catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      Value<double> quantityOnHand,
      Value<double> quantityReserved,
      Value<double> quantityAllocated,
      Value<double> quantityAvailable,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsBalancesTableUpdateCompanionBuilder =
    WmsBalancesCompanion Function({
      Value<String> id,
      Value<String> warehouseId,
      Value<String> locationId,
      Value<String> catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      Value<double> quantityOnHand,
      Value<double> quantityReserved,
      Value<double> quantityAllocated,
      Value<double> quantityAvailable,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsBalancesTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsBalancesTable> {
  $$WmsBalancesTableFilterComposer({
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

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityOnHand => $composableBuilder(
    column: $table.quantityOnHand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityReserved => $composableBuilder(
    column: $table.quantityReserved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityAllocated => $composableBuilder(
    column: $table.quantityAllocated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityAvailable => $composableBuilder(
    column: $table.quantityAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsBalancesTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsBalancesTable> {
  $$WmsBalancesTableOrderingComposer({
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

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityOnHand => $composableBuilder(
    column: $table.quantityOnHand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityReserved => $composableBuilder(
    column: $table.quantityReserved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityAllocated => $composableBuilder(
    column: $table.quantityAllocated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityAvailable => $composableBuilder(
    column: $table.quantityAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsBalancesTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsBalancesTable> {
  $$WmsBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lotId =>
      $composableBuilder(column: $table.lotId, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityOnHand => $composableBuilder(
    column: $table.quantityOnHand,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityReserved => $composableBuilder(
    column: $table.quantityReserved,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityAllocated => $composableBuilder(
    column: $table.quantityAllocated,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityAvailable => $composableBuilder(
    column: $table.quantityAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsBalancesTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsBalancesTable,
          WmsBalanceRow,
          $$WmsBalancesTableFilterComposer,
          $$WmsBalancesTableOrderingComposer,
          $$WmsBalancesTableAnnotationComposer,
          $$WmsBalancesTableCreateCompanionBuilder,
          $$WmsBalancesTableUpdateCompanionBuilder,
          (
            WmsBalanceRow,
            BaseReferences<_$OfflineDatabase, $WmsBalancesTable, WmsBalanceRow>,
          ),
          WmsBalanceRow,
          PrefetchHooks Function()
        > {
  $$WmsBalancesTableTableManager(_$OfflineDatabase db, $WmsBalancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsBalancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsBalancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsBalancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> warehouseId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> catalogVariantId = const Value.absent(),
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                Value<double> quantityOnHand = const Value.absent(),
                Value<double> quantityReserved = const Value.absent(),
                Value<double> quantityAllocated = const Value.absent(),
                Value<double> quantityAvailable = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsBalancesCompanion(
                id: id,
                warehouseId: warehouseId,
                locationId: locationId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantityOnHand: quantityOnHand,
                quantityReserved: quantityReserved,
                quantityAllocated: quantityAllocated,
                quantityAvailable: quantityAvailable,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String warehouseId,
                required String locationId,
                required String catalogVariantId,
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                Value<double> quantityOnHand = const Value.absent(),
                Value<double> quantityReserved = const Value.absent(),
                Value<double> quantityAllocated = const Value.absent(),
                Value<double> quantityAvailable = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsBalancesCompanion.insert(
                id: id,
                warehouseId: warehouseId,
                locationId: locationId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantityOnHand: quantityOnHand,
                quantityReserved: quantityReserved,
                quantityAllocated: quantityAllocated,
                quantityAvailable: quantityAvailable,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsBalancesTable, WmsBalanceRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsBalancesTable,
                    WmsBalanceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsBalancesTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsBalancesTable,
      WmsBalanceRow,
      $$WmsBalancesTableFilterComposer,
      $$WmsBalancesTableOrderingComposer,
      $$WmsBalancesTableAnnotationComposer,
      $$WmsBalancesTableCreateCompanionBuilder,
      $$WmsBalancesTableUpdateCompanionBuilder,
      (
        WmsBalanceRow,
        BaseReferences<_$OfflineDatabase, $WmsBalancesTable, WmsBalanceRow>,
      ),
      WmsBalanceRow,
      PrefetchHooks Function()
    >;
typedef $$WmsReservationsTableCreateCompanionBuilder =
    WmsReservationsCompanion Function({
      required String id,
      required String warehouseId,
      required String catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      required double quantity,
      required String sourceType,
      required String sourceId,
      Value<DateTime?> expiresAt,
      Value<String> status,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsReservationsTableUpdateCompanionBuilder =
    WmsReservationsCompanion Function({
      Value<String> id,
      Value<String> warehouseId,
      Value<String> catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      Value<double> quantity,
      Value<String> sourceType,
      Value<String> sourceId,
      Value<DateTime?> expiresAt,
      Value<String> status,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsReservationsTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsReservationsTable> {
  $$WmsReservationsTableFilterComposer({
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

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsReservationsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsReservationsTable> {
  $$WmsReservationsTableOrderingComposer({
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

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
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

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsReservationsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsReservationsTable> {
  $$WmsReservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lotId =>
      $composableBuilder(column: $table.lotId, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsReservationsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsReservationsTable,
          WmsReservationRow,
          $$WmsReservationsTableFilterComposer,
          $$WmsReservationsTableOrderingComposer,
          $$WmsReservationsTableAnnotationComposer,
          $$WmsReservationsTableCreateCompanionBuilder,
          $$WmsReservationsTableUpdateCompanionBuilder,
          (
            WmsReservationRow,
            BaseReferences<
              _$OfflineDatabase,
              $WmsReservationsTable,
              WmsReservationRow
            >,
          ),
          WmsReservationRow,
          PrefetchHooks Function()
        > {
  $$WmsReservationsTableTableManager(
    _$OfflineDatabase db,
    $WmsReservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsReservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsReservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsReservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> warehouseId = const Value.absent(),
                Value<String> catalogVariantId = const Value.absent(),
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsReservationsCompanion(
                id: id,
                warehouseId: warehouseId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantity: quantity,
                sourceType: sourceType,
                sourceId: sourceId,
                expiresAt: expiresAt,
                status: status,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String warehouseId,
                required String catalogVariantId,
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                required double quantity,
                required String sourceType,
                required String sourceId,
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsReservationsCompanion.insert(
                id: id,
                warehouseId: warehouseId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantity: quantity,
                sourceType: sourceType,
                sourceId: sourceId,
                expiresAt: expiresAt,
                status: status,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsReservationsTable, WmsReservationRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsReservationsTable,
                    WmsReservationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsReservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsReservationsTable,
      WmsReservationRow,
      $$WmsReservationsTableFilterComposer,
      $$WmsReservationsTableOrderingComposer,
      $$WmsReservationsTableAnnotationComposer,
      $$WmsReservationsTableCreateCompanionBuilder,
      $$WmsReservationsTableUpdateCompanionBuilder,
      (
        WmsReservationRow,
        BaseReferences<
          _$OfflineDatabase,
          $WmsReservationsTable,
          WmsReservationRow
        >,
      ),
      WmsReservationRow,
      PrefetchHooks Function()
    >;
typedef $$WmsMovementsTableCreateCompanionBuilder =
    WmsMovementsCompanion Function({
      required String id,
      required String warehouseId,
      Value<String?> locationFromId,
      Value<String?> locationToId,
      required String catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      required double quantity,
      required String type,
      Value<String> referenceType,
      Value<String?> referenceId,
      Value<String?> performedBy,
      required DateTime performedAt,
      Value<DateTime?> receivedAt,
      Value<String?> reason,
      Value<String?> reasonCode,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$WmsMovementsTableUpdateCompanionBuilder =
    WmsMovementsCompanion Function({
      Value<String> id,
      Value<String> warehouseId,
      Value<String?> locationFromId,
      Value<String?> locationToId,
      Value<String> catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      Value<double> quantity,
      Value<String> type,
      Value<String> referenceType,
      Value<String?> referenceId,
      Value<String?> performedBy,
      Value<DateTime> performedAt,
      Value<DateTime?> receivedAt,
      Value<String?> reason,
      Value<String?> reasonCode,
      Value<String?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$WmsMovementsTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsMovementsTable> {
  $$WmsMovementsTableFilterComposer({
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

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationFromId => $composableBuilder(
    column: $table.locationFromId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationToId => $composableBuilder(
    column: $table.locationToId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get performedBy => $composableBuilder(
    column: $table.performedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsMovementsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsMovementsTable> {
  $$WmsMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationFromId => $composableBuilder(
    column: $table.locationFromId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationToId => $composableBuilder(
    column: $table.locationToId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get performedBy => $composableBuilder(
    column: $table.performedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsMovementsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsMovementsTable> {
  $$WmsMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationFromId => $composableBuilder(
    column: $table.locationFromId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationToId => $composableBuilder(
    column: $table.locationToId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lotId =>
      $composableBuilder(column: $table.lotId, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get performedBy => $composableBuilder(
    column: $table.performedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$WmsMovementsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsMovementsTable,
          WmsMovementRow,
          $$WmsMovementsTableFilterComposer,
          $$WmsMovementsTableOrderingComposer,
          $$WmsMovementsTableAnnotationComposer,
          $$WmsMovementsTableCreateCompanionBuilder,
          $$WmsMovementsTableUpdateCompanionBuilder,
          (
            WmsMovementRow,
            BaseReferences<
              _$OfflineDatabase,
              $WmsMovementsTable,
              WmsMovementRow
            >,
          ),
          WmsMovementRow,
          PrefetchHooks Function()
        > {
  $$WmsMovementsTableTableManager(
    _$OfflineDatabase db,
    $WmsMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> warehouseId = const Value.absent(),
                Value<String?> locationFromId = const Value.absent(),
                Value<String?> locationToId = const Value.absent(),
                Value<String> catalogVariantId = const Value.absent(),
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> referenceType = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                Value<String?> performedBy = const Value.absent(),
                Value<DateTime> performedAt = const Value.absent(),
                Value<DateTime?> receivedAt = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> reasonCode = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsMovementsCompanion(
                id: id,
                warehouseId: warehouseId,
                locationFromId: locationFromId,
                locationToId: locationToId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantity: quantity,
                type: type,
                referenceType: referenceType,
                referenceId: referenceId,
                performedBy: performedBy,
                performedAt: performedAt,
                receivedAt: receivedAt,
                reason: reason,
                reasonCode: reasonCode,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String warehouseId,
                Value<String?> locationFromId = const Value.absent(),
                Value<String?> locationToId = const Value.absent(),
                required String catalogVariantId,
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                required double quantity,
                required String type,
                Value<String> referenceType = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                Value<String?> performedBy = const Value.absent(),
                required DateTime performedAt,
                Value<DateTime?> receivedAt = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> reasonCode = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsMovementsCompanion.insert(
                id: id,
                warehouseId: warehouseId,
                locationFromId: locationFromId,
                locationToId: locationToId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantity: quantity,
                type: type,
                referenceType: referenceType,
                referenceId: referenceId,
                performedBy: performedBy,
                performedAt: performedAt,
                receivedAt: receivedAt,
                reason: reason,
                reasonCode: reasonCode,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsMovementsTable, WmsMovementRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsMovementsTable,
                    WmsMovementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsMovementsTable,
      WmsMovementRow,
      $$WmsMovementsTableFilterComposer,
      $$WmsMovementsTableOrderingComposer,
      $$WmsMovementsTableAnnotationComposer,
      $$WmsMovementsTableCreateCompanionBuilder,
      $$WmsMovementsTableUpdateCompanionBuilder,
      (
        WmsMovementRow,
        BaseReferences<_$OfflineDatabase, $WmsMovementsTable, WmsMovementRow>,
      ),
      WmsMovementRow,
      PrefetchHooks Function()
    >;
typedef $$WmsAsnsTableCreateCompanionBuilder =
    WmsAsnsCompanion Function({
      required String id,
      Value<String?> serverVersion,
      required EntitySyncStatus syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      required DateTime localUpdatedAt,
      required String warehouseId,
      Value<String?> vendorId,
      required String status,
      Value<DateTime?> expectedAt,
      Value<String?> referenceNumber,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$WmsAsnsTableUpdateCompanionBuilder =
    WmsAsnsCompanion Function({
      Value<String> id,
      Value<String?> serverVersion,
      Value<EntitySyncStatus> syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime> localUpdatedAt,
      Value<String> warehouseId,
      Value<String?> vendorId,
      Value<String> status,
      Value<DateTime?> expectedAt,
      Value<String?> referenceNumber,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$WmsAsnsTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsAsnsTable> {
  $$WmsAsnsTableFilterComposer({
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

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntitySyncStatus, EntitySyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vendorId => $composableBuilder(
    column: $table.vendorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expectedAt => $composableBuilder(
    column: $table.expectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsAsnsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsAsnsTable> {
  $$WmsAsnsTableOrderingComposer({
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

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vendorId => $composableBuilder(
    column: $table.vendorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expectedAt => $composableBuilder(
    column: $table.expectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsAsnsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsAsnsTable> {
  $$WmsAsnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EntitySyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vendorId =>
      $composableBuilder(column: $table.vendorId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get expectedAt => $composableBuilder(
    column: $table.expectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$WmsAsnsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsAsnsTable,
          WmsAsnRow,
          $$WmsAsnsTableFilterComposer,
          $$WmsAsnsTableOrderingComposer,
          $$WmsAsnsTableAnnotationComposer,
          $$WmsAsnsTableCreateCompanionBuilder,
          $$WmsAsnsTableUpdateCompanionBuilder,
          (
            WmsAsnRow,
            BaseReferences<_$OfflineDatabase, $WmsAsnsTable, WmsAsnRow>,
          ),
          WmsAsnRow,
          PrefetchHooks Function()
        > {
  $$WmsAsnsTableTableManager(_$OfflineDatabase db, $WmsAsnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsAsnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsAsnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsAsnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<EntitySyncStatus> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime> localUpdatedAt = const Value.absent(),
                Value<String> warehouseId = const Value.absent(),
                Value<String?> vendorId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> expectedAt = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsAsnsCompanion(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                warehouseId: warehouseId,
                vendorId: vendorId,
                status: status,
                expectedAt: expectedAt,
                referenceNumber: referenceNumber,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> serverVersion = const Value.absent(),
                required EntitySyncStatus syncStatus,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                required DateTime localUpdatedAt,
                required String warehouseId,
                Value<String?> vendorId = const Value.absent(),
                required String status,
                Value<DateTime?> expectedAt = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsAsnsCompanion.insert(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                warehouseId: warehouseId,
                vendorId: vendorId,
                status: status,
                expectedAt: expectedAt,
                referenceNumber: referenceNumber,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsAsnsTable, WmsAsnRow>(table),
                  BaseReferences<_$OfflineDatabase, $WmsAsnsTable, WmsAsnRow>(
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

typedef $$WmsAsnsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsAsnsTable,
      WmsAsnRow,
      $$WmsAsnsTableFilterComposer,
      $$WmsAsnsTableOrderingComposer,
      $$WmsAsnsTableAnnotationComposer,
      $$WmsAsnsTableCreateCompanionBuilder,
      $$WmsAsnsTableUpdateCompanionBuilder,
      (WmsAsnRow, BaseReferences<_$OfflineDatabase, $WmsAsnsTable, WmsAsnRow>),
      WmsAsnRow,
      PrefetchHooks Function()
    >;
typedef $$WmsReceivingLinesTableCreateCompanionBuilder =
    WmsReceivingLinesCompanion Function({
      required String id,
      Value<String?> serverVersion,
      required EntitySyncStatus syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      required DateTime localUpdatedAt,
      required String asnId,
      required String catalogVariantId,
      required double expectedQty,
      Value<double> receivedQty,
      Value<String?> lotNumber,
      Value<List<String>?> serialNumbers,
      Value<String> qcStatus,
      Value<String?> targetStagingLocationId,
      Value<String?> rejectionReason,
      Value<int> rowid,
    });
typedef $$WmsReceivingLinesTableUpdateCompanionBuilder =
    WmsReceivingLinesCompanion Function({
      Value<String> id,
      Value<String?> serverVersion,
      Value<EntitySyncStatus> syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime> localUpdatedAt,
      Value<String> asnId,
      Value<String> catalogVariantId,
      Value<double> expectedQty,
      Value<double> receivedQty,
      Value<String?> lotNumber,
      Value<List<String>?> serialNumbers,
      Value<String> qcStatus,
      Value<String?> targetStagingLocationId,
      Value<String?> rejectionReason,
      Value<int> rowid,
    });

class $$WmsReceivingLinesTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsReceivingLinesTable> {
  $$WmsReceivingLinesTableFilterComposer({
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

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntitySyncStatus, EntitySyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get asnId => $composableBuilder(
    column: $table.asnId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get expectedQty => $composableBuilder(
    column: $table.expectedQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receivedQty => $composableBuilder(
    column: $table.receivedQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotNumber => $composableBuilder(
    column: $table.lotNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
  get serialNumbers => $composableBuilder(
    column: $table.serialNumbers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get qcStatus => $composableBuilder(
    column: $table.qcStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetStagingLocationId => $composableBuilder(
    column: $table.targetStagingLocationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rejectionReason => $composableBuilder(
    column: $table.rejectionReason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsReceivingLinesTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsReceivingLinesTable> {
  $$WmsReceivingLinesTableOrderingComposer({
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

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get asnId => $composableBuilder(
    column: $table.asnId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get expectedQty => $composableBuilder(
    column: $table.expectedQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receivedQty => $composableBuilder(
    column: $table.receivedQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotNumber => $composableBuilder(
    column: $table.lotNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNumbers => $composableBuilder(
    column: $table.serialNumbers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qcStatus => $composableBuilder(
    column: $table.qcStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetStagingLocationId => $composableBuilder(
    column: $table.targetStagingLocationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejectionReason => $composableBuilder(
    column: $table.rejectionReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsReceivingLinesTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsReceivingLinesTable> {
  $$WmsReceivingLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EntitySyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get asnId =>
      $composableBuilder(column: $table.asnId, builder: (column) => column);

  GeneratedColumn<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get expectedQty => $composableBuilder(
    column: $table.expectedQty,
    builder: (column) => column,
  );

  GeneratedColumn<double> get receivedQty => $composableBuilder(
    column: $table.receivedQty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lotNumber =>
      $composableBuilder(column: $table.lotNumber, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String> get serialNumbers =>
      $composableBuilder(
        column: $table.serialNumbers,
        builder: (column) => column,
      );

  GeneratedColumn<String> get qcStatus =>
      $composableBuilder(column: $table.qcStatus, builder: (column) => column);

  GeneratedColumn<String> get targetStagingLocationId => $composableBuilder(
    column: $table.targetStagingLocationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rejectionReason => $composableBuilder(
    column: $table.rejectionReason,
    builder: (column) => column,
  );
}

class $$WmsReceivingLinesTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsReceivingLinesTable,
          WmsReceivingLineRow,
          $$WmsReceivingLinesTableFilterComposer,
          $$WmsReceivingLinesTableOrderingComposer,
          $$WmsReceivingLinesTableAnnotationComposer,
          $$WmsReceivingLinesTableCreateCompanionBuilder,
          $$WmsReceivingLinesTableUpdateCompanionBuilder,
          (
            WmsReceivingLineRow,
            BaseReferences<
              _$OfflineDatabase,
              $WmsReceivingLinesTable,
              WmsReceivingLineRow
            >,
          ),
          WmsReceivingLineRow,
          PrefetchHooks Function()
        > {
  $$WmsReceivingLinesTableTableManager(
    _$OfflineDatabase db,
    $WmsReceivingLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsReceivingLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsReceivingLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsReceivingLinesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<EntitySyncStatus> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime> localUpdatedAt = const Value.absent(),
                Value<String> asnId = const Value.absent(),
                Value<String> catalogVariantId = const Value.absent(),
                Value<double> expectedQty = const Value.absent(),
                Value<double> receivedQty = const Value.absent(),
                Value<String?> lotNumber = const Value.absent(),
                Value<List<String>?> serialNumbers = const Value.absent(),
                Value<String> qcStatus = const Value.absent(),
                Value<String?> targetStagingLocationId = const Value.absent(),
                Value<String?> rejectionReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsReceivingLinesCompanion(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                asnId: asnId,
                catalogVariantId: catalogVariantId,
                expectedQty: expectedQty,
                receivedQty: receivedQty,
                lotNumber: lotNumber,
                serialNumbers: serialNumbers,
                qcStatus: qcStatus,
                targetStagingLocationId: targetStagingLocationId,
                rejectionReason: rejectionReason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> serverVersion = const Value.absent(),
                required EntitySyncStatus syncStatus,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                required DateTime localUpdatedAt,
                required String asnId,
                required String catalogVariantId,
                required double expectedQty,
                Value<double> receivedQty = const Value.absent(),
                Value<String?> lotNumber = const Value.absent(),
                Value<List<String>?> serialNumbers = const Value.absent(),
                Value<String> qcStatus = const Value.absent(),
                Value<String?> targetStagingLocationId = const Value.absent(),
                Value<String?> rejectionReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsReceivingLinesCompanion.insert(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                asnId: asnId,
                catalogVariantId: catalogVariantId,
                expectedQty: expectedQty,
                receivedQty: receivedQty,
                lotNumber: lotNumber,
                serialNumbers: serialNumbers,
                qcStatus: qcStatus,
                targetStagingLocationId: targetStagingLocationId,
                rejectionReason: rejectionReason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsReceivingLinesTable, WmsReceivingLineRow>(
                    table,
                  ),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsReceivingLinesTable,
                    WmsReceivingLineRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsReceivingLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsReceivingLinesTable,
      WmsReceivingLineRow,
      $$WmsReceivingLinesTableFilterComposer,
      $$WmsReceivingLinesTableOrderingComposer,
      $$WmsReceivingLinesTableAnnotationComposer,
      $$WmsReceivingLinesTableCreateCompanionBuilder,
      $$WmsReceivingLinesTableUpdateCompanionBuilder,
      (
        WmsReceivingLineRow,
        BaseReferences<
          _$OfflineDatabase,
          $WmsReceivingLinesTable,
          WmsReceivingLineRow
        >,
      ),
      WmsReceivingLineRow,
      PrefetchHooks Function()
    >;
typedef $$WmsPutawayTasksTableCreateCompanionBuilder =
    WmsPutawayTasksCompanion Function({
      required String id,
      Value<String?> serverVersion,
      required EntitySyncStatus syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      required DateTime localUpdatedAt,
      required String warehouseId,
      required String sourceLocationId,
      Value<String?> targetLocationId,
      required String catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      required double quantity,
      Value<String> status,
      Value<String?> assignedTo,
      Value<int> priority,
      Value<DateTime?> createdAt,
      Value<String?> resultMovementId,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$WmsPutawayTasksTableUpdateCompanionBuilder =
    WmsPutawayTasksCompanion Function({
      Value<String> id,
      Value<String?> serverVersion,
      Value<EntitySyncStatus> syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime> localUpdatedAt,
      Value<String> warehouseId,
      Value<String> sourceLocationId,
      Value<String?> targetLocationId,
      Value<String> catalogVariantId,
      Value<String?> lotId,
      Value<String?> serialNumber,
      Value<double> quantity,
      Value<String> status,
      Value<String?> assignedTo,
      Value<int> priority,
      Value<DateTime?> createdAt,
      Value<String?> resultMovementId,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$WmsPutawayTasksTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsPutawayTasksTable> {
  $$WmsPutawayTasksTableFilterComposer({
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

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntitySyncStatus, EntitySyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLocationId => $composableBuilder(
    column: $table.sourceLocationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLocationId => $composableBuilder(
    column: $table.targetLocationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultMovementId => $composableBuilder(
    column: $table.resultMovementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WmsPutawayTasksTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsPutawayTasksTable> {
  $$WmsPutawayTasksTableOrderingComposer({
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

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLocationId => $composableBuilder(
    column: $table.sourceLocationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLocationId => $composableBuilder(
    column: $table.targetLocationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultMovementId => $composableBuilder(
    column: $table.resultMovementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsPutawayTasksTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsPutawayTasksTable> {
  $$WmsPutawayTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EntitySyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceLocationId => $composableBuilder(
    column: $table.sourceLocationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetLocationId => $composableBuilder(
    column: $table.targetLocationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catalogVariantId => $composableBuilder(
    column: $table.catalogVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lotId =>
      $composableBuilder(column: $table.lotId, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get resultMovementId => $composableBuilder(
    column: $table.resultMovementId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$WmsPutawayTasksTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsPutawayTasksTable,
          WmsPutawayTaskRow,
          $$WmsPutawayTasksTableFilterComposer,
          $$WmsPutawayTasksTableOrderingComposer,
          $$WmsPutawayTasksTableAnnotationComposer,
          $$WmsPutawayTasksTableCreateCompanionBuilder,
          $$WmsPutawayTasksTableUpdateCompanionBuilder,
          (
            WmsPutawayTaskRow,
            BaseReferences<
              _$OfflineDatabase,
              $WmsPutawayTasksTable,
              WmsPutawayTaskRow
            >,
          ),
          WmsPutawayTaskRow,
          PrefetchHooks Function()
        > {
  $$WmsPutawayTasksTableTableManager(
    _$OfflineDatabase db,
    $WmsPutawayTasksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsPutawayTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsPutawayTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsPutawayTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<EntitySyncStatus> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime> localUpdatedAt = const Value.absent(),
                Value<String> warehouseId = const Value.absent(),
                Value<String> sourceLocationId = const Value.absent(),
                Value<String?> targetLocationId = const Value.absent(),
                Value<String> catalogVariantId = const Value.absent(),
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> assignedTo = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<String?> resultMovementId = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsPutawayTasksCompanion(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                warehouseId: warehouseId,
                sourceLocationId: sourceLocationId,
                targetLocationId: targetLocationId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantity: quantity,
                status: status,
                assignedTo: assignedTo,
                priority: priority,
                createdAt: createdAt,
                resultMovementId: resultMovementId,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> serverVersion = const Value.absent(),
                required EntitySyncStatus syncStatus,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                required DateTime localUpdatedAt,
                required String warehouseId,
                required String sourceLocationId,
                Value<String?> targetLocationId = const Value.absent(),
                required String catalogVariantId,
                Value<String?> lotId = const Value.absent(),
                Value<String?> serialNumber = const Value.absent(),
                required double quantity,
                Value<String> status = const Value.absent(),
                Value<String?> assignedTo = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<String?> resultMovementId = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsPutawayTasksCompanion.insert(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                warehouseId: warehouseId,
                sourceLocationId: sourceLocationId,
                targetLocationId: targetLocationId,
                catalogVariantId: catalogVariantId,
                lotId: lotId,
                serialNumber: serialNumber,
                quantity: quantity,
                status: status,
                assignedTo: assignedTo,
                priority: priority,
                createdAt: createdAt,
                resultMovementId: resultMovementId,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsPutawayTasksTable, WmsPutawayTaskRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsPutawayTasksTable,
                    WmsPutawayTaskRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsPutawayTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsPutawayTasksTable,
      WmsPutawayTaskRow,
      $$WmsPutawayTasksTableFilterComposer,
      $$WmsPutawayTasksTableOrderingComposer,
      $$WmsPutawayTasksTableAnnotationComposer,
      $$WmsPutawayTasksTableCreateCompanionBuilder,
      $$WmsPutawayTasksTableUpdateCompanionBuilder,
      (
        WmsPutawayTaskRow,
        BaseReferences<
          _$OfflineDatabase,
          $WmsPutawayTasksTable,
          WmsPutawayTaskRow
        >,
      ),
      WmsPutawayTaskRow,
      PrefetchHooks Function()
    >;
typedef $$WmsTasksTableCreateCompanionBuilder =
    WmsTasksCompanion Function({
      required String id,
      Value<String?> serverVersion,
      required EntitySyncStatus syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      required DateTime localUpdatedAt,
      required String taskType,
      Value<String> status,
      Value<int> priority,
      Value<String> reference,
      Value<String?> warehouseId,
      Value<String?> assignedTo,
      Value<String?> sourceType,
      Value<String?> sourceId,
      Value<String?> sourceRef,
      Value<String?> parentTaskId,
      required Map<String, dynamic> payload,
      Value<Map<String, dynamic>?> result,
      Value<Map<String, dynamic>?> exception,
      Value<Map<String, dynamic>?> approval,
      Value<DateTime?> createdAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<Map<String, dynamic>?> localDraft,
      Value<int> rowid,
    });
typedef $$WmsTasksTableUpdateCompanionBuilder =
    WmsTasksCompanion Function({
      Value<String> id,
      Value<String?> serverVersion,
      Value<EntitySyncStatus> syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime> localUpdatedAt,
      Value<String> taskType,
      Value<String> status,
      Value<int> priority,
      Value<String> reference,
      Value<String?> warehouseId,
      Value<String?> assignedTo,
      Value<String?> sourceType,
      Value<String?> sourceId,
      Value<String?> sourceRef,
      Value<String?> parentTaskId,
      Value<Map<String, dynamic>> payload,
      Value<Map<String, dynamic>?> result,
      Value<Map<String, dynamic>?> exception,
      Value<Map<String, dynamic>?> approval,
      Value<DateTime?> createdAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<Map<String, dynamic>?> localDraft,
      Value<int> rowid,
    });

class $$WmsTasksTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsTasksTable> {
  $$WmsTasksTableFilterComposer({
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

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntitySyncStatus, EntitySyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskType => $composableBuilder(
    column: $table.taskType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentTaskId => $composableBuilder(
    column: $table.parentTaskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>?,
    Map<String, dynamic>,
    String
  >
  get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>?,
    Map<String, dynamic>,
    String
  >
  get exception => $composableBuilder(
    column: $table.exception,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>?,
    Map<String, dynamic>,
    String
  >
  get approval => $composableBuilder(
    column: $table.approval,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>?,
    Map<String, dynamic>,
    String
  >
  get localDraft => $composableBuilder(
    column: $table.localDraft,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$WmsTasksTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsTasksTable> {
  $$WmsTasksTableOrderingComposer({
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

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskType => $composableBuilder(
    column: $table.taskType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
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

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentTaskId => $composableBuilder(
    column: $table.parentTaskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exception => $composableBuilder(
    column: $table.exception,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approval => $composableBuilder(
    column: $table.approval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDraft => $composableBuilder(
    column: $table.localDraft,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsTasksTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsTasksTable> {
  $$WmsTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EntitySyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskType =>
      $composableBuilder(column: $table.taskType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get warehouseId => $composableBuilder(
    column: $table.warehouseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<String> get parentTaskId => $composableBuilder(
    column: $table.parentTaskId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  get exception =>
      $composableBuilder(column: $table.exception, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  get approval =>
      $composableBuilder(column: $table.approval, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  get localDraft => $composableBuilder(
    column: $table.localDraft,
    builder: (column) => column,
  );
}

class $$WmsTasksTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsTasksTable,
          WmsTaskRow,
          $$WmsTasksTableFilterComposer,
          $$WmsTasksTableOrderingComposer,
          $$WmsTasksTableAnnotationComposer,
          $$WmsTasksTableCreateCompanionBuilder,
          $$WmsTasksTableUpdateCompanionBuilder,
          (
            WmsTaskRow,
            BaseReferences<_$OfflineDatabase, $WmsTasksTable, WmsTaskRow>,
          ),
          WmsTaskRow,
          PrefetchHooks Function()
        > {
  $$WmsTasksTableTableManager(_$OfflineDatabase db, $WmsTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<EntitySyncStatus> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime> localUpdatedAt = const Value.absent(),
                Value<String> taskType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<String?> warehouseId = const Value.absent(),
                Value<String?> assignedTo = const Value.absent(),
                Value<String?> sourceType = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<String?> parentTaskId = const Value.absent(),
                Value<Map<String, dynamic>> payload = const Value.absent(),
                Value<Map<String, dynamic>?> result = const Value.absent(),
                Value<Map<String, dynamic>?> exception = const Value.absent(),
                Value<Map<String, dynamic>?> approval = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<Map<String, dynamic>?> localDraft = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsTasksCompanion(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                taskType: taskType,
                status: status,
                priority: priority,
                reference: reference,
                warehouseId: warehouseId,
                assignedTo: assignedTo,
                sourceType: sourceType,
                sourceId: sourceId,
                sourceRef: sourceRef,
                parentTaskId: parentTaskId,
                payload: payload,
                result: result,
                exception: exception,
                approval: approval,
                createdAt: createdAt,
                startedAt: startedAt,
                completedAt: completedAt,
                localDraft: localDraft,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> serverVersion = const Value.absent(),
                required EntitySyncStatus syncStatus,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                required DateTime localUpdatedAt,
                required String taskType,
                Value<String> status = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<String?> warehouseId = const Value.absent(),
                Value<String?> assignedTo = const Value.absent(),
                Value<String?> sourceType = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<String?> parentTaskId = const Value.absent(),
                required Map<String, dynamic> payload,
                Value<Map<String, dynamic>?> result = const Value.absent(),
                Value<Map<String, dynamic>?> exception = const Value.absent(),
                Value<Map<String, dynamic>?> approval = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<Map<String, dynamic>?> localDraft = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsTasksCompanion.insert(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                taskType: taskType,
                status: status,
                priority: priority,
                reference: reference,
                warehouseId: warehouseId,
                assignedTo: assignedTo,
                sourceType: sourceType,
                sourceId: sourceId,
                sourceRef: sourceRef,
                parentTaskId: parentTaskId,
                payload: payload,
                result: result,
                exception: exception,
                approval: approval,
                createdAt: createdAt,
                startedAt: startedAt,
                completedAt: completedAt,
                localDraft: localDraft,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsTasksTable, WmsTaskRow>(table),
                  BaseReferences<_$OfflineDatabase, $WmsTasksTable, WmsTaskRow>(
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

typedef $$WmsTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsTasksTable,
      WmsTaskRow,
      $$WmsTasksTableFilterComposer,
      $$WmsTasksTableOrderingComposer,
      $$WmsTasksTableAnnotationComposer,
      $$WmsTasksTableCreateCompanionBuilder,
      $$WmsTasksTableUpdateCompanionBuilder,
      (
        WmsTaskRow,
        BaseReferences<_$OfflineDatabase, $WmsTasksTable, WmsTaskRow>,
      ),
      WmsTaskRow,
      PrefetchHooks Function()
    >;
typedef $$WmsStockOpsTableCreateCompanionBuilder =
    WmsStockOpsCompanion Function({
      required String id,
      Value<String?> serverVersion,
      required EntitySyncStatus syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      required DateTime localUpdatedAt,
      required String kind,
      required Map<String, dynamic> payload,
      Value<Map<String, dynamic>?> result,
      Value<int> rowid,
    });
typedef $$WmsStockOpsTableUpdateCompanionBuilder =
    WmsStockOpsCompanion Function({
      Value<String> id,
      Value<String?> serverVersion,
      Value<EntitySyncStatus> syncStatus,
      Value<bool> isDeleted,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime> localUpdatedAt,
      Value<String> kind,
      Value<Map<String, dynamic>> payload,
      Value<Map<String, dynamic>?> result,
      Value<int> rowid,
    });

class $$WmsStockOpsTableFilterComposer
    extends Composer<_$OfflineDatabase, $WmsStockOpsTable> {
  $$WmsStockOpsTableFilterComposer({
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

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntitySyncStatus, EntitySyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>?,
    Map<String, dynamic>,
    String
  >
  get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$WmsStockOpsTableOrderingComposer
    extends Composer<_$OfflineDatabase, $WmsStockOpsTable> {
  $$WmsStockOpsTableOrderingComposer({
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

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WmsStockOpsTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $WmsStockOpsTable> {
  $$WmsStockOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EntitySyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);
}

class $$WmsStockOpsTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $WmsStockOpsTable,
          WmsStockOpRow,
          $$WmsStockOpsTableFilterComposer,
          $$WmsStockOpsTableOrderingComposer,
          $$WmsStockOpsTableAnnotationComposer,
          $$WmsStockOpsTableCreateCompanionBuilder,
          $$WmsStockOpsTableUpdateCompanionBuilder,
          (
            WmsStockOpRow,
            BaseReferences<_$OfflineDatabase, $WmsStockOpsTable, WmsStockOpRow>,
          ),
          WmsStockOpRow,
          PrefetchHooks Function()
        > {
  $$WmsStockOpsTableTableManager(_$OfflineDatabase db, $WmsStockOpsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WmsStockOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WmsStockOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WmsStockOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> serverVersion = const Value.absent(),
                Value<EntitySyncStatus> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime> localUpdatedAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<Map<String, dynamic>> payload = const Value.absent(),
                Value<Map<String, dynamic>?> result = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsStockOpsCompanion(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                kind: kind,
                payload: payload,
                result: result,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> serverVersion = const Value.absent(),
                required EntitySyncStatus syncStatus,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                required DateTime localUpdatedAt,
                required String kind,
                required Map<String, dynamic> payload,
                Value<Map<String, dynamic>?> result = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WmsStockOpsCompanion.insert(
                id: id,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                kind: kind,
                payload: payload,
                result: result,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WmsStockOpsTable, WmsStockOpRow>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $WmsStockOpsTable,
                    WmsStockOpRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WmsStockOpsTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $WmsStockOpsTable,
      WmsStockOpRow,
      $$WmsStockOpsTableFilterComposer,
      $$WmsStockOpsTableOrderingComposer,
      $$WmsStockOpsTableAnnotationComposer,
      $$WmsStockOpsTableCreateCompanionBuilder,
      $$WmsStockOpsTableUpdateCompanionBuilder,
      (
        WmsStockOpRow,
        BaseReferences<_$OfflineDatabase, $WmsStockOpsTable, WmsStockOpRow>,
      ),
      WmsStockOpRow,
      PrefetchHooks Function()
    >;

class $OfflineDatabaseManager {
  final _$OfflineDatabase _db;
  $OfflineDatabaseManager(this._db);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$CustomerCommentsTableTableManager get customerComments =>
      $$CustomerCommentsTableTableManager(_db, _db.customerComments);
  $$OutboxOperationsTableTableManager get outboxOperations =>
      $$OutboxOperationsTableTableManager(_db, _db.outboxOperations);
  $$SyncConflictsTableTableManager get syncConflicts =>
      $$SyncConflictsTableTableManager(_db, _db.syncConflicts);
  $$SyncCursorsTableTableManager get syncCursors =>
      $$SyncCursorsTableTableManager(_db, _db.syncCursors);
  $$WmsWarehousesTableTableManager get wmsWarehouses =>
      $$WmsWarehousesTableTableManager(_db, _db.wmsWarehouses);
  $$WmsZonesTableTableManager get wmsZones =>
      $$WmsZonesTableTableManager(_db, _db.wmsZones);
  $$WmsLocationsTableTableManager get wmsLocations =>
      $$WmsLocationsTableTableManager(_db, _db.wmsLocations);
  $$WmsSkusTableTableManager get wmsSkus =>
      $$WmsSkusTableTableManager(_db, _db.wmsSkus);
  $$WmsLotsTableTableManager get wmsLots =>
      $$WmsLotsTableTableManager(_db, _db.wmsLots);
  $$WmsBalancesTableTableManager get wmsBalances =>
      $$WmsBalancesTableTableManager(_db, _db.wmsBalances);
  $$WmsReservationsTableTableManager get wmsReservations =>
      $$WmsReservationsTableTableManager(_db, _db.wmsReservations);
  $$WmsMovementsTableTableManager get wmsMovements =>
      $$WmsMovementsTableTableManager(_db, _db.wmsMovements);
  $$WmsAsnsTableTableManager get wmsAsns =>
      $$WmsAsnsTableTableManager(_db, _db.wmsAsns);
  $$WmsReceivingLinesTableTableManager get wmsReceivingLines =>
      $$WmsReceivingLinesTableTableManager(_db, _db.wmsReceivingLines);
  $$WmsPutawayTasksTableTableManager get wmsPutawayTasks =>
      $$WmsPutawayTasksTableTableManager(_db, _db.wmsPutawayTasks);
  $$WmsTasksTableTableManager get wmsTasks =>
      $$WmsTasksTableTableManager(_db, _db.wmsTasks);
  $$WmsStockOpsTableTableManager get wmsStockOps =>
      $$WmsStockOpsTableTableManager(_db, _db.wmsStockOps);
}
