/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class DiscoveryTask
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  DiscoveryTask._({
    this.id,
    required this.taskKey,
    required this.accessHash,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.goal,
    required this.mode,
    required this.status,
    required this.planJson,
    required this.eventsJson,
    required this.resultsJson,
    required this.modelJson,
    required this.simulateFailure,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DiscoveryTask({
    int? id,
    required String taskKey,
    required String accessHash,
    required String area,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required String goal,
    required String mode,
    required String status,
    required String planJson,
    required String eventsJson,
    required String resultsJson,
    required String modelJson,
    required bool simulateFailure,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _DiscoveryTaskImpl;

  factory DiscoveryTask.fromJson(Map<String, dynamic> jsonSerialization) {
    return DiscoveryTask(
      id: jsonSerialization['id'] as int?,
      taskKey: jsonSerialization['taskKey'] as String,
      accessHash: jsonSerialization['accessHash'] as String,
      area: jsonSerialization['area'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      radiusMeters: jsonSerialization['radiusMeters'] as int,
      goal: jsonSerialization['goal'] as String,
      mode: jsonSerialization['mode'] as String,
      status: jsonSerialization['status'] as String,
      planJson: jsonSerialization['planJson'] as String,
      eventsJson: jsonSerialization['eventsJson'] as String,
      resultsJson: jsonSerialization['resultsJson'] as String,
      modelJson: jsonSerialization['modelJson'] as String,
      simulateFailure: _is.BoolJsonExtension.fromJson(
        jsonSerialization['simulateFailure'],
      ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = DiscoveryTaskTable();

  static const db = DiscoveryTaskRepository._();

  @override
  int? id;

  String taskKey;

  String accessHash;

  String area;

  double latitude;

  double longitude;

  int radiusMeters;

  String goal;

  String mode;

  String status;

  String planJson;

  String eventsJson;

  String resultsJson;

  String modelJson;

  bool simulateFailure;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [DiscoveryTask]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DiscoveryTask copyWith({
    int? id,
    String? taskKey,
    String? accessHash,
    String? area,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    String? goal,
    String? mode,
    String? status,
    String? planJson,
    String? eventsJson,
    String? resultsJson,
    String? modelJson,
    bool? simulateFailure,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DiscoveryTask',
      if (id != null) 'id': id,
      'taskKey': taskKey,
      'accessHash': accessHash,
      'area': area,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'goal': goal,
      'mode': mode,
      'status': status,
      'planJson': planJson,
      'eventsJson': eventsJson,
      'resultsJson': resultsJson,
      'modelJson': modelJson,
      'simulateFailure': simulateFailure,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static DiscoveryTaskInclude include() {
    return DiscoveryTaskInclude._();
  }

  static DiscoveryTaskIncludeList includeList({
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryTaskTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryTaskTable>? orderByList,
    DiscoveryTaskInclude? include,
  }) {
    return DiscoveryTaskIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DiscoveryTask.t),
      orderByList: orderByList?.call(DiscoveryTask.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DiscoveryTaskImpl extends DiscoveryTask {
  _DiscoveryTaskImpl({
    int? id,
    required String taskKey,
    required String accessHash,
    required String area,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required String goal,
    required String mode,
    required String status,
    required String planJson,
    required String eventsJson,
    required String resultsJson,
    required String modelJson,
    required bool simulateFailure,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         taskKey: taskKey,
         accessHash: accessHash,
         area: area,
         latitude: latitude,
         longitude: longitude,
         radiusMeters: radiusMeters,
         goal: goal,
         mode: mode,
         status: status,
         planJson: planJson,
         eventsJson: eventsJson,
         resultsJson: resultsJson,
         modelJson: modelJson,
         simulateFailure: simulateFailure,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [DiscoveryTask]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DiscoveryTask copyWith({
    Object? id = _Undefined,
    String? taskKey,
    String? accessHash,
    String? area,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    String? goal,
    String? mode,
    String? status,
    String? planJson,
    String? eventsJson,
    String? resultsJson,
    String? modelJson,
    bool? simulateFailure,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DiscoveryTask(
      id: id is int? ? id : this.id,
      taskKey: taskKey ?? this.taskKey,
      accessHash: accessHash ?? this.accessHash,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      goal: goal ?? this.goal,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      planJson: planJson ?? this.planJson,
      eventsJson: eventsJson ?? this.eventsJson,
      resultsJson: resultsJson ?? this.resultsJson,
      modelJson: modelJson ?? this.modelJson,
      simulateFailure: simulateFailure ?? this.simulateFailure,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DiscoveryTaskUpdateTable extends _is.UpdateTable<DiscoveryTaskTable> {
  DiscoveryTaskUpdateTable(super.table);

  _is.ColumnValue<String, String> taskKey(String value) => _is.ColumnValue(
    table.taskKey,
    value,
  );

  _is.ColumnValue<String, String> accessHash(String value) => _is.ColumnValue(
    table.accessHash,
    value,
  );

  _is.ColumnValue<String, String> area(String value) => _is.ColumnValue(
    table.area,
    value,
  );

  _is.ColumnValue<double, double> latitude(double value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<int, int> radiusMeters(int value) => _is.ColumnValue(
    table.radiusMeters,
    value,
  );

  _is.ColumnValue<String, String> goal(String value) => _is.ColumnValue(
    table.goal,
    value,
  );

  _is.ColumnValue<String, String> mode(String value) => _is.ColumnValue(
    table.mode,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> planJson(String value) => _is.ColumnValue(
    table.planJson,
    value,
  );

  _is.ColumnValue<String, String> eventsJson(String value) => _is.ColumnValue(
    table.eventsJson,
    value,
  );

  _is.ColumnValue<String, String> resultsJson(String value) => _is.ColumnValue(
    table.resultsJson,
    value,
  );

  _is.ColumnValue<String, String> modelJson(String value) => _is.ColumnValue(
    table.modelJson,
    value,
  );

  _is.ColumnValue<bool, bool> simulateFailure(bool value) => _is.ColumnValue(
    table.simulateFailure,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class DiscoveryTaskTable extends _is.Table<int?> {
  DiscoveryTaskTable({super.tableRelation})
    : super(tableName: 'discovery_task') {
    updateTable = DiscoveryTaskUpdateTable(this);
    taskKey = _is.ColumnString(
      'taskKey',
      this,
    );
    accessHash = _is.ColumnString(
      'accessHash',
      this,
    );
    area = _is.ColumnString(
      'area',
      this,
    );
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    radiusMeters = _is.ColumnInt(
      'radiusMeters',
      this,
    );
    goal = _is.ColumnString(
      'goal',
      this,
    );
    mode = _is.ColumnString(
      'mode',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    planJson = _is.ColumnString(
      'planJson',
      this,
    );
    eventsJson = _is.ColumnString(
      'eventsJson',
      this,
    );
    resultsJson = _is.ColumnString(
      'resultsJson',
      this,
    );
    modelJson = _is.ColumnString(
      'modelJson',
      this,
    );
    simulateFailure = _is.ColumnBool(
      'simulateFailure',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final DiscoveryTaskUpdateTable updateTable;

  late final _is.ColumnString taskKey;

  late final _is.ColumnString accessHash;

  late final _is.ColumnString area;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnInt radiusMeters;

  late final _is.ColumnString goal;

  late final _is.ColumnString mode;

  late final _is.ColumnString status;

  late final _is.ColumnString planJson;

  late final _is.ColumnString eventsJson;

  late final _is.ColumnString resultsJson;

  late final _is.ColumnString modelJson;

  late final _is.ColumnBool simulateFailure;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    taskKey,
    accessHash,
    area,
    latitude,
    longitude,
    radiusMeters,
    goal,
    mode,
    status,
    planJson,
    eventsJson,
    resultsJson,
    modelJson,
    simulateFailure,
    createdAt,
    updatedAt,
  ];
}

class DiscoveryTaskInclude extends _is.IncludeObject {
  DiscoveryTaskInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => DiscoveryTask.t;
}

class DiscoveryTaskIncludeList extends _is.IncludeList {
  DiscoveryTaskIncludeList._({
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DiscoveryTask.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => DiscoveryTask.t;
}

class DiscoveryTaskRepository {
  const DiscoveryTaskRepository._();

  /// Returns a list of [DiscoveryTask]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<DiscoveryTask>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryTaskTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryTaskTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DiscoveryTask>(
      where: where?.call(DiscoveryTask.t),
      orderBy: orderBy?.call(DiscoveryTask.t),
      orderByList: orderByList?.call(DiscoveryTask.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DiscoveryTask]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `DiscoveryTask.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<DiscoveryTask>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryTaskTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryTaskTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DiscoveryTask>(
      where: where?.call(DiscoveryTask.t),
      orderBy: orderBy?.call(DiscoveryTask.t),
      orderByList: orderByList?.call(DiscoveryTask.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DiscoveryTask] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<DiscoveryTask?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? where,
    int? offset,
    _is.OrderByBuilder<DiscoveryTaskTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryTaskTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DiscoveryTask>(
      where: where?.call(DiscoveryTask.t),
      orderBy: orderBy?.call(DiscoveryTask.t),
      orderByList: orderByList?.call(DiscoveryTask.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DiscoveryTask] by its [id] or null if no such row exists.
  Future<DiscoveryTask?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DiscoveryTask>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DiscoveryTask]s in the list and returns the inserted rows.
  ///
  /// The returned [DiscoveryTask]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryTask>> insert(
    _is.DatabaseSession session,
    List<DiscoveryTask> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DiscoveryTask>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DiscoveryTask] and returns the inserted row.
  ///
  /// The returned [DiscoveryTask] will have its `id` field set.
  Future<DiscoveryTask> insertRow(
    _is.DatabaseSession session,
    DiscoveryTask row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DiscoveryTask>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DiscoveryTask]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [DiscoveryTask]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryTask>> upsert(
    _is.DatabaseSession session,
    List<DiscoveryTask> rows, {
    required _is.ColumnSelections<DiscoveryTaskTable> conflictColumns,
    _is.ColumnSelections<DiscoveryTaskTable>? updateColumns,
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DiscoveryTask>(
      rows,
      conflictColumns: conflictColumns(DiscoveryTask.t),
      updateColumns: updateColumns?.call(DiscoveryTask.t),
      updateWhere: updateWhere?.call(DiscoveryTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DiscoveryTask] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [DiscoveryTask] will have its `id` field set.
  Future<DiscoveryTask?> upsertRow(
    _is.DatabaseSession session,
    DiscoveryTask row, {
    required _is.ColumnSelections<DiscoveryTaskTable> conflictColumns,
    _is.ColumnSelections<DiscoveryTaskTable>? updateColumns,
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DiscoveryTask>(
      row,
      conflictColumns: conflictColumns(DiscoveryTask.t),
      updateColumns: updateColumns?.call(DiscoveryTask.t),
      updateWhere: updateWhere?.call(DiscoveryTask.t),
      transaction: transaction,
    );
  }

  /// Updates all [DiscoveryTask]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryTask>> update(
    _is.DatabaseSession session,
    List<DiscoveryTask> rows, {
    _is.ColumnSelections<DiscoveryTaskTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DiscoveryTask>(
      rows,
      columns: columns?.call(DiscoveryTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DiscoveryTask]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DiscoveryTask> updateRow(
    _is.DatabaseSession session,
    DiscoveryTask row, {
    _is.ColumnSelections<DiscoveryTaskTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DiscoveryTask>(
      row,
      columns: columns?.call(DiscoveryTask.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DiscoveryTask] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DiscoveryTask?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<DiscoveryTaskUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DiscoveryTask>(
      id,
      columnValues: columnValues(DiscoveryTask.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DiscoveryTask]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryTask>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DiscoveryTaskUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<DiscoveryTaskTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryTaskTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryTaskTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DiscoveryTask>(
      columnValues: columnValues(DiscoveryTask.t.updateTable),
      where: where(DiscoveryTask.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DiscoveryTask.t),
      orderByList: orderByList?.call(DiscoveryTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DiscoveryTask]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryTask>> delete(
    _is.DatabaseSession session,
    List<DiscoveryTask> rows, {
    _is.OrderByBuilder<DiscoveryTaskTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryTaskTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DiscoveryTask>(
      rows,
      orderBy: orderBy?.call(DiscoveryTask.t),
      orderByList: orderByList?.call(DiscoveryTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DiscoveryTask].
  Future<DiscoveryTask> deleteRow(
    _is.DatabaseSession session,
    DiscoveryTask row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DiscoveryTask>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryTask>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DiscoveryTaskTable> where,
    _is.OrderByBuilder<DiscoveryTaskTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryTaskTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DiscoveryTask>(
      where: where(DiscoveryTask.t),
      orderBy: orderBy?.call(DiscoveryTask.t),
      orderByList: orderByList?.call(DiscoveryTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryTaskTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DiscoveryTask>(
      where: where?.call(DiscoveryTask.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DiscoveryTask] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DiscoveryTaskTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DiscoveryTask>(
      where: where(DiscoveryTask.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
