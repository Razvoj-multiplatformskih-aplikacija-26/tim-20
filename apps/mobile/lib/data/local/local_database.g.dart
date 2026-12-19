// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $SignedInUsersTable extends SignedInUsers with TableInfo<$SignedInUsersTable, SignedInUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignedInUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract, expiresAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signed_in_users';
  @override
  VerificationContext validateIntegrity(Insertable<SignedInUser> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta, expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignedInUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignedInUser(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
      expiresAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at'])!,
    );
  }

  @override
  $SignedInUsersTable createAlias(String alias) {
    return $SignedInUsersTable(attachedDatabase, alias);
  }
}

class SignedInUser extends DataClass implements Insertable<SignedInUser> {
  final String id;
  final String contract;
  final DateTime expiresAt;
  const SignedInUser({required this.id, required this.contract, required this.expiresAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    return map;
  }

  SignedInUsersCompanion toCompanion(bool nullToAbsent) {
    return SignedInUsersCompanion(id: Value(id), contract: Value(contract), expiresAt: Value(expiresAt));
  }

  factory SignedInUser.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignedInUser(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
    };
  }

  SignedInUser copyWith({String? id, String? contract, DateTime? expiresAt}) =>
      SignedInUser(id: id ?? this.id, contract: contract ?? this.contract, expiresAt: expiresAt ?? this.expiresAt);
  SignedInUser copyWithCompanion(SignedInUsersCompanion data) {
    return SignedInUser(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUser(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignedInUser &&
          other.id == this.id &&
          other.contract == this.contract &&
          other.expiresAt == this.expiresAt);
}

class SignedInUsersCompanion extends UpdateCompanion<SignedInUser> {
  final Value<String> id;
  final Value<String> contract;
  final Value<DateTime> expiresAt;
  final Value<int> rowid;
  const SignedInUsersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignedInUsersCompanion.insert({
    required String id,
    required String contract,
    required DateTime expiresAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract),
       expiresAt = Value(expiresAt);
  static Insertable<SignedInUser> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<DateTime>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignedInUsersCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<DateTime>? expiresAt,
    Value<int>? rowid,
  }) {
    return SignedInUsersCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUsersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredEventsTable extends StoredEvents with TableInfo<$StoredEventsTable, StoredEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_events';
  @override
  VerificationContext validateIntegrity(Insertable<StoredEvent> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredEvent(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $StoredEventsTable createAlias(String alias) {
    return $StoredEventsTable(attachedDatabase, alias);
  }
}

class StoredEvent extends DataClass implements Insertable<StoredEvent> {
  final String id;
  final String contract;
  const StoredEvent({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredEventsCompanion toCompanion(bool nullToAbsent) {
    return StoredEventsCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredEvent.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredEvent(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id), 'contract': serializer.toJson<String>(contract)};
  }

  StoredEvent copyWith({String? id, String? contract}) =>
      StoredEvent(id: id ?? this.id, contract: contract ?? this.contract);
  StoredEvent copyWithCompanion(StoredEventsCompanion data) {
    return StoredEvent(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredEvent(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is StoredEvent && other.id == this.id && other.contract == this.contract);
}

class StoredEventsCompanion extends UpdateCompanion<StoredEvent> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredEventsCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredEventsCompanion.insert({required String id, required String contract, this.rowid = const Value.absent()})
    : id = Value(id),
      contract = Value(contract);
  static Insertable<StoredEvent> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredEventsCompanion copyWith({Value<String>? id, Value<String>? contract, Value<int>? rowid}) {
    return StoredEventsCompanion(id: id ?? this.id, contract: contract ?? this.contract, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredEventsCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RefreshesTable extends Refreshes with TableInfo<$RefreshesTable, Refreshe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefreshesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta('refreshedAt');
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [scope, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refreshes';
  @override
  VerificationContext validateIntegrity(Insertable<Refreshe> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope')) {
      context.handle(_scopeMeta, scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta));
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(_refreshedAtMeta, refreshedAt.isAcceptableOrUnknown(data['refreshed_at']!, _refreshedAtMeta));
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scope};
  @override
  Refreshe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Refreshe(
      scope: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}scope'])!,
      refreshedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}refreshed_at'])!,
    );
  }

  @override
  $RefreshesTable createAlias(String alias) {
    return $RefreshesTable(attachedDatabase, alias);
  }
}

class Refreshe extends DataClass implements Insertable<Refreshe> {
  final String scope;
  final DateTime refreshedAt;
  const Refreshe({required this.scope, required this.refreshedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope'] = Variable<String>(scope);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  RefreshesCompanion toCompanion(bool nullToAbsent) {
    return RefreshesCompanion(scope: Value(scope), refreshedAt: Value(refreshedAt));
  }

  factory Refreshe.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Refreshe(
      scope: serializer.fromJson<String>(json['scope']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scope': serializer.toJson<String>(scope),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  Refreshe copyWith({String? scope, DateTime? refreshedAt}) =>
      Refreshe(scope: scope ?? this.scope, refreshedAt: refreshedAt ?? this.refreshedAt);
  Refreshe copyWithCompanion(RefreshesCompanion data) {
    return Refreshe(
      scope: data.scope.present ? data.scope.value : this.scope,
      refreshedAt: data.refreshedAt.present ? data.refreshedAt.value : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Refreshe(')
          ..write('scope: $scope, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scope, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Refreshe && other.scope == this.scope && other.refreshedAt == this.refreshedAt);
}

class RefreshesCompanion extends UpdateCompanion<Refreshe> {
  final Value<String> scope;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const RefreshesCompanion({
    this.scope = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RefreshesCompanion.insert({required String scope, required DateTime refreshedAt, this.rowid = const Value.absent()})
    : scope = Value(scope),
      refreshedAt = Value(refreshedAt);
  static Insertable<Refreshe> custom({
    Expression<String>? scope,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scope != null) 'scope': scope,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RefreshesCompanion copyWith({Value<String>? scope, Value<DateTime>? refreshedAt, Value<int>? rowid}) {
    return RefreshesCompanion(
      scope: scope ?? this.scope,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefreshesCompanion(')
          ..write('scope: $scope, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredRostersTable extends StoredRosters with TableInfo<$StoredRostersTable, StoredRoster> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredRostersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta('eventId');
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventMeta = const VerificationMeta('event');
  @override
  late final GeneratedColumn<String> event = GeneratedColumn<String>(
    'event',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta('refreshedAt');
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, event, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_rosters';
  @override
  VerificationContext validateIntegrity(Insertable<StoredRoster> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta, eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('event')) {
      context.handle(_eventMeta, event.isAcceptableOrUnknown(data['event']!, _eventMeta));
    } else if (isInserting) {
      context.missing(_eventMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(_refreshedAtMeta, refreshedAt.isAcceptableOrUnknown(data['refreshed_at']!, _refreshedAtMeta));
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  StoredRoster map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredRoster(
      eventId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      event: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}event'])!,
      refreshedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}refreshed_at'])!,
    );
  }

  @override
  $StoredRostersTable createAlias(String alias) {
    return $StoredRostersTable(attachedDatabase, alias);
  }
}

class StoredRoster extends DataClass implements Insertable<StoredRoster> {
  final String eventId;
  final String event;
  final DateTime refreshedAt;
  const StoredRoster({required this.eventId, required this.event, required this.refreshedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['event'] = Variable<String>(event);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  StoredRostersCompanion toCompanion(bool nullToAbsent) {
    return StoredRostersCompanion(eventId: Value(eventId), event: Value(event), refreshedAt: Value(refreshedAt));
  }

  factory StoredRoster.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredRoster(
      eventId: serializer.fromJson<String>(json['eventId']),
      event: serializer.fromJson<String>(json['event']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'event': serializer.toJson<String>(event),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  StoredRoster copyWith({String? eventId, String? event, DateTime? refreshedAt}) => StoredRoster(
    eventId: eventId ?? this.eventId,
    event: event ?? this.event,
    refreshedAt: refreshedAt ?? this.refreshedAt,
  );
  StoredRoster copyWithCompanion(StoredRostersCompanion data) {
    return StoredRoster(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      event: data.event.present ? data.event.value : this.event,
      refreshedAt: data.refreshedAt.present ? data.refreshedAt.value : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredRoster(')
          ..write('eventId: $eventId, ')
          ..write('event: $event, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, event, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredRoster &&
          other.eventId == this.eventId &&
          other.event == this.event &&
          other.refreshedAt == this.refreshedAt);
}

class StoredRostersCompanion extends UpdateCompanion<StoredRoster> {
  final Value<String> eventId;
  final Value<String> event;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const StoredRostersCompanion({
    this.eventId = const Value.absent(),
    this.event = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredRostersCompanion.insert({
    required String eventId,
    required String event,
    required DateTime refreshedAt,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       event = Value(event),
       refreshedAt = Value(refreshedAt);
  static Insertable<StoredRoster> custom({
    Expression<String>? eventId,
    Expression<String>? event,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (event != null) 'event': event,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredRostersCompanion copyWith({
    Value<String>? eventId,
    Value<String>? event,
    Value<DateTime>? refreshedAt,
    Value<int>? rowid,
  }) {
    return StoredRostersCompanion(
      eventId: eventId ?? this.eventId,
      event: event ?? this.event,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(event.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredRostersCompanion(')
          ..write('eventId: $eventId, ')
          ..write('event: $event, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredTicketsTable extends StoredTickets with TableInfo<$StoredTicketsTable, StoredTicket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredTicketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta('eventId');
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, eventId, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_tickets';
  @override
  VerificationContext validateIntegrity(Insertable<StoredTicket> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta, eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredTicket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredTicket(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      eventId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $StoredTicketsTable createAlias(String alias) {
    return $StoredTicketsTable(attachedDatabase, alias);
  }
}

class StoredTicket extends DataClass implements Insertable<StoredTicket> {
  final String id;
  final String eventId;
  final String contract;
  const StoredTicket({required this.id, required this.eventId, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredTicketsCompanion toCompanion(bool nullToAbsent) {
    return StoredTicketsCompanion(id: Value(id), eventId: Value(eventId), contract: Value(contract));
  }

  factory StoredTicket.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredTicket(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredTicket copyWith({String? id, String? eventId, String? contract}) =>
      StoredTicket(id: id ?? this.id, eventId: eventId ?? this.eventId, contract: contract ?? this.contract);
  StoredTicket copyWithCompanion(StoredTicketsCompanion data) {
    return StoredTicket(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredTicket(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, eventId, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredTicket &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.contract == this.contract);
}

class StoredTicketsCompanion extends UpdateCompanion<StoredTicket> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredTicketsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredTicketsCompanion.insert({
    required String id,
    required String eventId,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventId = Value(eventId),
       contract = Value(contract);
  static Insertable<StoredTicket> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredTicketsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventId,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredTicketsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredTicketsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _scanIdMeta = const VerificationMeta('scanId');
  @override
  late final GeneratedColumn<String> scanId = GeneratedColumn<String>(
    'scan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta('eventId');
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ticketIdMeta = const VerificationMeta('ticketId');
  @override
  late final GeneratedColumn<String> ticketId = GeneratedColumn<String>(
    'ticket_id',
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
  static const VerificationMeta _scannedAtMeta = const VerificationMeta('scannedAt');
  @override
  late final GeneratedColumn<String> scannedAt = GeneratedColumn<String>(
    'scanned_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemMeta = const VerificationMeta('problem');
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    scanId,
    ownerId,
    eventId,
    ticketId,
    code,
    scannedAt,
    problem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(data['idempotency_key']!, _idempotencyKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('scan_id')) {
      context.handle(_scanIdMeta, scanId.isAcceptableOrUnknown(data['scan_id']!, _scanIdMeta));
    } else if (isInserting) {
      context.missing(_scanIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta, eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('ticket_id')) {
      context.handle(_ticketIdMeta, ticketId.isAcceptableOrUnknown(data['ticket_id']!, _ticketIdMeta));
    } else if (isInserting) {
      context.missing(_ticketIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(_codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('scanned_at')) {
      context.handle(_scannedAtMeta, scannedAt.isAcceptableOrUnknown(data['scanned_at']!, _scannedAtMeta));
    } else if (isInserting) {
      context.missing(_scannedAtMeta);
    }
    if (data.containsKey('problem')) {
      context.handle(_problemMeta, problem.isAcceptableOrUnknown(data['problem']!, _problemMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      scanId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}scan_id'])!,
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      eventId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      ticketId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}ticket_id'])!,
      code: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      scannedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}scanned_at'])!,
      problem: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}problem']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String idempotencyKey;
  final String scanId;
  final String ownerId;
  final String eventId;
  final String ticketId;
  final String code;

  /// Kept as sent, to the millisecond, so a retry carries exactly the same body.
  final String scannedAt;
  final String? problem;
  const OutboxData({
    required this.id,
    required this.idempotencyKey,
    required this.scanId,
    required this.ownerId,
    required this.eventId,
    required this.ticketId,
    required this.code,
    required this.scannedAt,
    this.problem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['scan_id'] = Variable<String>(scanId);
    map['owner_id'] = Variable<String>(ownerId);
    map['event_id'] = Variable<String>(eventId);
    map['ticket_id'] = Variable<String>(ticketId);
    map['code'] = Variable<String>(code);
    map['scanned_at'] = Variable<String>(scannedAt);
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      scanId: Value(scanId),
      ownerId: Value(ownerId),
      eventId: Value(eventId),
      ticketId: Value(ticketId),
      code: Value(code),
      scannedAt: Value(scannedAt),
      problem: problem == null && nullToAbsent ? const Value.absent() : Value(problem),
    );
  }

  factory OutboxData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      scanId: serializer.fromJson<String>(json['scanId']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      eventId: serializer.fromJson<String>(json['eventId']),
      ticketId: serializer.fromJson<String>(json['ticketId']),
      code: serializer.fromJson<String>(json['code']),
      scannedAt: serializer.fromJson<String>(json['scannedAt']),
      problem: serializer.fromJson<String?>(json['problem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'scanId': serializer.toJson<String>(scanId),
      'ownerId': serializer.toJson<String>(ownerId),
      'eventId': serializer.toJson<String>(eventId),
      'ticketId': serializer.toJson<String>(ticketId),
      'code': serializer.toJson<String>(code),
      'scannedAt': serializer.toJson<String>(scannedAt),
      'problem': serializer.toJson<String?>(problem),
    };
  }

  OutboxData copyWith({
    int? id,
    String? idempotencyKey,
    String? scanId,
    String? ownerId,
    String? eventId,
    String? ticketId,
    String? code,
    String? scannedAt,
    Value<String?> problem = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    scanId: scanId ?? this.scanId,
    ownerId: ownerId ?? this.ownerId,
    eventId: eventId ?? this.eventId,
    ticketId: ticketId ?? this.ticketId,
    code: code ?? this.code,
    scannedAt: scannedAt ?? this.scannedAt,
    problem: problem.present ? problem.value : this.problem,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present ? data.idempotencyKey.value : this.idempotencyKey,
      scanId: data.scanId.present ? data.scanId.value : this.scanId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      ticketId: data.ticketId.present ? data.ticketId.value : this.ticketId,
      code: data.code.present ? data.code.value : this.code,
      scannedAt: data.scannedAt.present ? data.scannedAt.value : this.scannedAt,
      problem: data.problem.present ? data.problem.value : this.problem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('scanId: $scanId, ')
          ..write('ownerId: $ownerId, ')
          ..write('eventId: $eventId, ')
          ..write('ticketId: $ticketId, ')
          ..write('code: $code, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idempotencyKey, scanId, ownerId, eventId, ticketId, code, scannedAt, problem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.scanId == this.scanId &&
          other.ownerId == this.ownerId &&
          other.eventId == this.eventId &&
          other.ticketId == this.ticketId &&
          other.code == this.code &&
          other.scannedAt == this.scannedAt &&
          other.problem == this.problem);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> scanId;
  final Value<String> ownerId;
  final Value<String> eventId;
  final Value<String> ticketId;
  final Value<String> code;
  final Value<String> scannedAt;
  final Value<String?> problem;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.scanId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.ticketId = const Value.absent(),
    this.code = const Value.absent(),
    this.scannedAt = const Value.absent(),
    this.problem = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String scanId,
    required String ownerId,
    required String eventId,
    required String ticketId,
    required String code,
    required String scannedAt,
    this.problem = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       scanId = Value(scanId),
       ownerId = Value(ownerId),
       eventId = Value(eventId),
       ticketId = Value(ticketId),
       code = Value(code),
       scannedAt = Value(scannedAt);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? scanId,
    Expression<String>? ownerId,
    Expression<String>? eventId,
    Expression<String>? ticketId,
    Expression<String>? code,
    Expression<String>? scannedAt,
    Expression<String>? problem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (scanId != null) 'scan_id': scanId,
      if (ownerId != null) 'owner_id': ownerId,
      if (eventId != null) 'event_id': eventId,
      if (ticketId != null) 'ticket_id': ticketId,
      if (code != null) 'code': code,
      if (scannedAt != null) 'scanned_at': scannedAt,
      if (problem != null) 'problem': problem,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? scanId,
    Value<String>? ownerId,
    Value<String>? eventId,
    Value<String>? ticketId,
    Value<String>? code,
    Value<String>? scannedAt,
    Value<String?>? problem,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      scanId: scanId ?? this.scanId,
      ownerId: ownerId ?? this.ownerId,
      eventId: eventId ?? this.eventId,
      ticketId: ticketId ?? this.ticketId,
      code: code ?? this.code,
      scannedAt: scannedAt ?? this.scannedAt,
      problem: problem ?? this.problem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (scanId.present) {
      map['scan_id'] = Variable<String>(scanId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (ticketId.present) {
      map['ticket_id'] = Variable<String>(ticketId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (scannedAt.present) {
      map['scanned_at'] = Variable<String>(scannedAt.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('scanId: $scanId, ')
          ..write('ownerId: $ownerId, ')
          ..write('eventId: $eventId, ')
          ..write('ticketId: $ticketId, ')
          ..write('code: $code, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  late final $StoredEventsTable storedEvents = $StoredEventsTable(this);
  late final $RefreshesTable refreshes = $RefreshesTable(this);
  late final $StoredRostersTable storedRosters = $StoredRostersTable(this);
  late final $StoredTicketsTable storedTickets = $StoredTicketsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    signedInUsers,
    storedEvents,
    refreshes,
    storedRosters,
    storedTickets,
    outbox,
  ];
}

typedef $$SignedInUsersTableCreateCompanionBuilder = SignedInUsersCompanion Function({
  required String id,
  required String contract,
  required DateTime expiresAt,
  Value<int> rowid,
});
typedef $$SignedInUsersTableUpdateCompanionBuilder = SignedInUsersCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<DateTime> expiresAt,
  Value<int> rowid,
});

class $$SignedInUsersTableFilterComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnFilters(column));
}

class $$SignedInUsersTableOrderingComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnOrderings(column));
}

class $$SignedInUsersTableAnnotationComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt => $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$SignedInUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SignedInUsersTable,
          SignedInUser,
          $$SignedInUsersTableFilterComposer,
          $$SignedInUsersTableOrderingComposer,
          $$SignedInUsersTableAnnotationComposer,
          $$SignedInUsersTableCreateCompanionBuilder,
          $$SignedInUsersTableUpdateCompanionBuilder,
          (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
          SignedInUser,
          PrefetchHooks Function()
        > {
  $$SignedInUsersTableTableManager(_$LocalDatabase db, $SignedInUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SignedInUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SignedInUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SignedInUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<DateTime> expiresAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion(id: id, contract: contract, expiresAt: expiresAt, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            required DateTime expiresAt,
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion.insert(id: id, contract: contract, expiresAt: expiresAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignedInUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SignedInUsersTable,
      SignedInUser,
      $$SignedInUsersTableFilterComposer,
      $$SignedInUsersTableOrderingComposer,
      $$SignedInUsersTableAnnotationComposer,
      $$SignedInUsersTableCreateCompanionBuilder,
      $$SignedInUsersTableUpdateCompanionBuilder,
      (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
      SignedInUser,
      PrefetchHooks Function()
    >;
typedef $$StoredEventsTableCreateCompanionBuilder = StoredEventsCompanion Function({
  required String id,
  required String contract,
  Value<int> rowid,
});
typedef $$StoredEventsTableUpdateCompanionBuilder = StoredEventsCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<int> rowid,
});

class $$StoredEventsTableFilterComposer extends Composer<_$LocalDatabase, $StoredEventsTable> {
  $$StoredEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$StoredEventsTableOrderingComposer extends Composer<_$LocalDatabase, $StoredEventsTable> {
  $$StoredEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$StoredEventsTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredEventsTable> {
  $$StoredEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredEventsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredEventsTable,
          StoredEvent,
          $$StoredEventsTableFilterComposer,
          $$StoredEventsTableOrderingComposer,
          $$StoredEventsTableAnnotationComposer,
          $$StoredEventsTableCreateCompanionBuilder,
          $$StoredEventsTableUpdateCompanionBuilder,
          (StoredEvent, BaseReferences<_$LocalDatabase, $StoredEventsTable, StoredEvent>),
          StoredEvent,
          PrefetchHooks Function()
        > {
  $$StoredEventsTableTableManager(_$LocalDatabase db, $StoredEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredEventsCompanion(id: id, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => StoredEventsCompanion.insert(id: id, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredEventsTable,
      StoredEvent,
      $$StoredEventsTableFilterComposer,
      $$StoredEventsTableOrderingComposer,
      $$StoredEventsTableAnnotationComposer,
      $$StoredEventsTableCreateCompanionBuilder,
      $$StoredEventsTableUpdateCompanionBuilder,
      (StoredEvent, BaseReferences<_$LocalDatabase, $StoredEventsTable, StoredEvent>),
      StoredEvent,
      PrefetchHooks Function()
    >;
typedef $$RefreshesTableCreateCompanionBuilder = RefreshesCompanion Function({
  required String scope,
  required DateTime refreshedAt,
  Value<int> rowid,
});
typedef $$RefreshesTableUpdateCompanionBuilder = RefreshesCompanion Function({
  Value<String> scope,
  Value<DateTime> refreshedAt,
  Value<int> rowid,
});

class $$RefreshesTableFilterComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnFilters(column));
}

class $$RefreshesTableOrderingComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnOrderings(column));
}

class $$RefreshesTableAnnotationComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scope => $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => column);
}

class $$RefreshesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RefreshesTable,
          Refreshe,
          $$RefreshesTableFilterComposer,
          $$RefreshesTableOrderingComposer,
          $$RefreshesTableAnnotationComposer,
          $$RefreshesTableCreateCompanionBuilder,
          $$RefreshesTableUpdateCompanionBuilder,
          (Refreshe, BaseReferences<_$LocalDatabase, $RefreshesTable, Refreshe>),
          Refreshe,
          PrefetchHooks Function()
        > {
  $$RefreshesTableTableManager(_$LocalDatabase db, $RefreshesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RefreshesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RefreshesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RefreshesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> scope = const Value.absent(),
            Value<DateTime> refreshedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion(scope: scope, refreshedAt: refreshedAt, rowid: rowid),
          createCompanionCallback: ({
            required String scope,
            required DateTime refreshedAt,
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion.insert(scope: scope, refreshedAt: refreshedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RefreshesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RefreshesTable,
      Refreshe,
      $$RefreshesTableFilterComposer,
      $$RefreshesTableOrderingComposer,
      $$RefreshesTableAnnotationComposer,
      $$RefreshesTableCreateCompanionBuilder,
      $$RefreshesTableUpdateCompanionBuilder,
      (Refreshe, BaseReferences<_$LocalDatabase, $RefreshesTable, Refreshe>),
      Refreshe,
      PrefetchHooks Function()
    >;
typedef $$StoredRostersTableCreateCompanionBuilder = StoredRostersCompanion Function({
  required String eventId,
  required String event,
  required DateTime refreshedAt,
  Value<int> rowid,
});
typedef $$StoredRostersTableUpdateCompanionBuilder = StoredRostersCompanion Function({
  Value<String> eventId,
  Value<String> event,
  Value<DateTime> refreshedAt,
  Value<int> rowid,
});

class $$StoredRostersTableFilterComposer extends Composer<_$LocalDatabase, $StoredRostersTable> {
  $$StoredRostersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnFilters(column));
}

class $$StoredRostersTableOrderingComposer extends Composer<_$LocalDatabase, $StoredRostersTable> {
  $$StoredRostersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnOrderings(column));
}

class $$StoredRostersTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredRostersTable> {
  $$StoredRostersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId => $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get event => $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => column);
}

class $$StoredRostersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredRostersTable,
          StoredRoster,
          $$StoredRostersTableFilterComposer,
          $$StoredRostersTableOrderingComposer,
          $$StoredRostersTableAnnotationComposer,
          $$StoredRostersTableCreateCompanionBuilder,
          $$StoredRostersTableUpdateCompanionBuilder,
          (StoredRoster, BaseReferences<_$LocalDatabase, $StoredRostersTable, StoredRoster>),
          StoredRoster,
          PrefetchHooks Function()
        > {
  $$StoredRostersTableTableManager(_$LocalDatabase db, $StoredRostersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredRostersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredRostersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredRostersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> eventId = const Value.absent(),
            Value<String> event = const Value.absent(),
            Value<DateTime> refreshedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredRostersCompanion(eventId: eventId, event: event, refreshedAt: refreshedAt, rowid: rowid),
          createCompanionCallback: ({
            required String eventId,
            required String event,
            required DateTime refreshedAt,
            Value<int> rowid = const Value.absent(),
          }) => StoredRostersCompanion.insert(eventId: eventId, event: event, refreshedAt: refreshedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredRostersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredRostersTable,
      StoredRoster,
      $$StoredRostersTableFilterComposer,
      $$StoredRostersTableOrderingComposer,
      $$StoredRostersTableAnnotationComposer,
      $$StoredRostersTableCreateCompanionBuilder,
      $$StoredRostersTableUpdateCompanionBuilder,
      (StoredRoster, BaseReferences<_$LocalDatabase, $StoredRostersTable, StoredRoster>),
      StoredRoster,
      PrefetchHooks Function()
    >;
typedef $$StoredTicketsTableCreateCompanionBuilder = StoredTicketsCompanion Function({
  required String id,
  required String eventId,
  required String contract,
  Value<int> rowid,
});
typedef $$StoredTicketsTableUpdateCompanionBuilder = StoredTicketsCompanion Function({
  Value<String> id,
  Value<String> eventId,
  Value<String> contract,
  Value<int> rowid,
});

class $$StoredTicketsTableFilterComposer extends Composer<_$LocalDatabase, $StoredTicketsTable> {
  $$StoredTicketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$StoredTicketsTableOrderingComposer extends Composer<_$LocalDatabase, $StoredTicketsTable> {
  $$StoredTicketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$StoredTicketsTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredTicketsTable> {
  $$StoredTicketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId => $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredTicketsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredTicketsTable,
          StoredTicket,
          $$StoredTicketsTableFilterComposer,
          $$StoredTicketsTableOrderingComposer,
          $$StoredTicketsTableAnnotationComposer,
          $$StoredTicketsTableCreateCompanionBuilder,
          $$StoredTicketsTableUpdateCompanionBuilder,
          (StoredTicket, BaseReferences<_$LocalDatabase, $StoredTicketsTable, StoredTicket>),
          StoredTicket,
          PrefetchHooks Function()
        > {
  $$StoredTicketsTableTableManager(_$LocalDatabase db, $StoredTicketsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredTicketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredTicketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredTicketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> eventId = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredTicketsCompanion(id: id, eventId: eventId, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String eventId,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => StoredTicketsCompanion.insert(id: id, eventId: eventId, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredTicketsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredTicketsTable,
      StoredTicket,
      $$StoredTicketsTableFilterComposer,
      $$StoredTicketsTableOrderingComposer,
      $$StoredTicketsTableAnnotationComposer,
      $$StoredTicketsTableCreateCompanionBuilder,
      $$StoredTicketsTableUpdateCompanionBuilder,
      (StoredTicket, BaseReferences<_$LocalDatabase, $StoredTicketsTable, StoredTicket>),
      StoredTicket,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String idempotencyKey,
  required String scanId,
  required String ownerId,
  required String eventId,
  required String ticketId,
  required String code,
  required String scannedAt,
  Value<String?> problem,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> idempotencyKey,
  Value<String> scanId,
  Value<String> ownerId,
  Value<String> eventId,
  Value<String> ticketId,
  Value<String> code,
  Value<String> scannedAt,
  Value<String?> problem,
});

class $$OutboxTableFilterComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scanId =>
      $composableBuilder(column: $table.scanId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ticketId =>
      $composableBuilder(column: $table.ticketId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scanId =>
      $composableBuilder(column: $table.scanId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ticketId =>
      $composableBuilder(column: $table.ticketId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<String> get scanId => $composableBuilder(column: $table.scanId, builder: (column) => column);

  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get eventId => $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get ticketId => $composableBuilder(column: $table.ticketId, builder: (column) => column);

  GeneratedColumn<String> get code => $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get scannedAt => $composableBuilder(column: $table.scannedAt, builder: (column) => column);

  GeneratedColumn<String> get problem => $composableBuilder(column: $table.problem, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> scanId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> ticketId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> scannedAt = const Value.absent(),
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                scanId: scanId,
                ownerId: ownerId,
                eventId: eventId,
                ticketId: ticketId,
                code: code,
                scannedAt: scannedAt,
                problem: problem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String scanId,
                required String ownerId,
                required String eventId,
                required String ticketId,
                required String code,
                required String scannedAt,
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                scanId: scanId,
                ownerId: ownerId,
                eventId: eventId,
                ticketId: ticketId,
                code: code,
                scannedAt: scannedAt,
                problem: problem,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$SignedInUsersTableTableManager get signedInUsers => $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
  $$StoredEventsTableTableManager get storedEvents => $$StoredEventsTableTableManager(_db, _db.storedEvents);
  $$RefreshesTableTableManager get refreshes => $$RefreshesTableTableManager(_db, _db.refreshes);
  $$StoredRostersTableTableManager get storedRosters => $$StoredRostersTableTableManager(_db, _db.storedRosters);
  $$StoredTicketsTableTableManager get storedTickets => $$StoredTicketsTableTableManager(_db, _db.storedTickets);
  $$OutboxTableTableManager get outbox => $$OutboxTableTableManager(_db, _db.outbox);
}
