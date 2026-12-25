// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ScanHistoryEntriesTable extends ScanHistoryEntries
    with TableInfo<$ScanHistoryEntriesTable, ScanHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScanHistoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _top1IndexMeta = const VerificationMeta(
    'top1Index',
  );
  @override
  late final GeneratedColumn<int> top1Index = GeneratedColumn<int>(
    'top1_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _top1IdMeta = const VerificationMeta('top1Id');
  @override
  late final GeneratedColumn<String> top1Id = GeneratedColumn<String>(
    'top1_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _top1NameIdMeta = const VerificationMeta(
    'top1NameId',
  );
  @override
  late final GeneratedColumn<String> top1NameId = GeneratedColumn<String>(
    'top1_name_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _top1NameEnMeta = const VerificationMeta(
    'top1NameEn',
  );
  @override
  late final GeneratedColumn<String> top1NameEn = GeneratedColumn<String>(
    'top1_name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<double> energy = GeneratedColumn<double>(
    'energy',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _top3JsonMeta = const VerificationMeta(
    'top3Json',
  );
  @override
  late final GeneratedColumn<String> top3Json = GeneratedColumn<String>(
    'top3_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelVersionMeta = const VerificationMeta(
    'modelVersion',
  );
  @override
  late final GeneratedColumn<String> modelVersion = GeneratedColumn<String>(
    'model_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backendMeta = const VerificationMeta(
    'backend',
  );
  @override
  late final GeneratedColumn<String> backend = GeneratedColumn<String>(
    'backend',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inferenceMsMeta = const VerificationMeta(
    'inferenceMs',
  );
  @override
  late final GeneratedColumn<double> inferenceMs = GeneratedColumn<double>(
    'inference_ms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preprocessMsMeta = const VerificationMeta(
    'preprocessMs',
  );
  @override
  late final GeneratedColumn<double> preprocessMs = GeneratedColumn<double>(
    'preprocess_ms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMsMeta = const VerificationMeta(
    'totalMs',
  );
  @override
  late final GeneratedColumn<double> totalMs = GeneratedColumn<double>(
    'total_ms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceWidthMeta = const VerificationMeta(
    'sourceWidth',
  );
  @override
  late final GeneratedColumn<int> sourceWidth = GeneratedColumn<int>(
    'source_width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceHeightMeta = const VerificationMeta(
    'sourceHeight',
  );
  @override
  late final GeneratedColumn<int> sourceHeight = GeneratedColumn<int>(
    'source_height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending_sync'),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    imagePath,
    source,
    top1Index,
    top1Id,
    top1NameId,
    top1NameEn,
    confidence,
    energy,
    status,
    top3Json,
    modelVersion,
    backend,
    inferenceMs,
    preprocessMs,
    totalMs,
    sourceWidth,
    sourceHeight,
    syncStatus,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scan_history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScanHistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('top1_index')) {
      context.handle(
        _top1IndexMeta,
        top1Index.isAcceptableOrUnknown(data['top1_index']!, _top1IndexMeta),
      );
    } else if (isInserting) {
      context.missing(_top1IndexMeta);
    }
    if (data.containsKey('top1_id')) {
      context.handle(
        _top1IdMeta,
        top1Id.isAcceptableOrUnknown(data['top1_id']!, _top1IdMeta),
      );
    } else if (isInserting) {
      context.missing(_top1IdMeta);
    }
    if (data.containsKey('top1_name_id')) {
      context.handle(
        _top1NameIdMeta,
        top1NameId.isAcceptableOrUnknown(
          data['top1_name_id']!,
          _top1NameIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_top1NameIdMeta);
    }
    if (data.containsKey('top1_name_en')) {
      context.handle(
        _top1NameEnMeta,
        top1NameEn.isAcceptableOrUnknown(
          data['top1_name_en']!,
          _top1NameEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_top1NameEnMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    } else if (isInserting) {
      context.missing(_energyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('top3_json')) {
      context.handle(
        _top3JsonMeta,
        top3Json.isAcceptableOrUnknown(data['top3_json']!, _top3JsonMeta),
      );
    } else if (isInserting) {
      context.missing(_top3JsonMeta);
    }
    if (data.containsKey('model_version')) {
      context.handle(
        _modelVersionMeta,
        modelVersion.isAcceptableOrUnknown(
          data['model_version']!,
          _modelVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modelVersionMeta);
    }
    if (data.containsKey('backend')) {
      context.handle(
        _backendMeta,
        backend.isAcceptableOrUnknown(data['backend']!, _backendMeta),
      );
    } else if (isInserting) {
      context.missing(_backendMeta);
    }
    if (data.containsKey('inference_ms')) {
      context.handle(
        _inferenceMsMeta,
        inferenceMs.isAcceptableOrUnknown(
          data['inference_ms']!,
          _inferenceMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inferenceMsMeta);
    }
    if (data.containsKey('preprocess_ms')) {
      context.handle(
        _preprocessMsMeta,
        preprocessMs.isAcceptableOrUnknown(
          data['preprocess_ms']!,
          _preprocessMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preprocessMsMeta);
    }
    if (data.containsKey('total_ms')) {
      context.handle(
        _totalMsMeta,
        totalMs.isAcceptableOrUnknown(data['total_ms']!, _totalMsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMsMeta);
    }
    if (data.containsKey('source_width')) {
      context.handle(
        _sourceWidthMeta,
        sourceWidth.isAcceptableOrUnknown(
          data['source_width']!,
          _sourceWidthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceWidthMeta);
    }
    if (data.containsKey('source_height')) {
      context.handle(
        _sourceHeightMeta,
        sourceHeight.isAcceptableOrUnknown(
          data['source_height']!,
          _sourceHeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceHeightMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScanHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScanHistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      top1Index: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}top1_index'],
      )!,
      top1Id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top1_id'],
      )!,
      top1NameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top1_name_id'],
      )!,
      top1NameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top1_name_en'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}energy'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      top3Json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top3_json'],
      )!,
      modelVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_version'],
      )!,
      backend: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backend'],
      )!,
      inferenceMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}inference_ms'],
      )!,
      preprocessMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}preprocess_ms'],
      )!,
      totalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_ms'],
      )!,
      sourceWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_width'],
      )!,
      sourceHeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_height'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ScanHistoryEntriesTable createAlias(String alias) {
    return $ScanHistoryEntriesTable(attachedDatabase, alias);
  }
}

class ScanHistoryEntry extends DataClass
    implements Insertable<ScanHistoryEntry> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String imagePath;
  final String source;
  final int top1Index;
  final String top1Id;
  final String top1NameId;
  final String top1NameEn;
  final double confidence;
  final double energy;
  final String status;
  final String top3Json;
  final String modelVersion;
  final String backend;
  final double inferenceMs;
  final double preprocessMs;
  final double totalMs;
  final int sourceWidth;
  final int sourceHeight;
  final String syncStatus;
  final DateTime? deletedAt;
  const ScanHistoryEntry({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.imagePath,
    required this.source,
    required this.top1Index,
    required this.top1Id,
    required this.top1NameId,
    required this.top1NameEn,
    required this.confidence,
    required this.energy,
    required this.status,
    required this.top3Json,
    required this.modelVersion,
    required this.backend,
    required this.inferenceMs,
    required this.preprocessMs,
    required this.totalMs,
    required this.sourceWidth,
    required this.sourceHeight,
    required this.syncStatus,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['image_path'] = Variable<String>(imagePath);
    map['source'] = Variable<String>(source);
    map['top1_index'] = Variable<int>(top1Index);
    map['top1_id'] = Variable<String>(top1Id);
    map['top1_name_id'] = Variable<String>(top1NameId);
    map['top1_name_en'] = Variable<String>(top1NameEn);
    map['confidence'] = Variable<double>(confidence);
    map['energy'] = Variable<double>(energy);
    map['status'] = Variable<String>(status);
    map['top3_json'] = Variable<String>(top3Json);
    map['model_version'] = Variable<String>(modelVersion);
    map['backend'] = Variable<String>(backend);
    map['inference_ms'] = Variable<double>(inferenceMs);
    map['preprocess_ms'] = Variable<double>(preprocessMs);
    map['total_ms'] = Variable<double>(totalMs);
    map['source_width'] = Variable<int>(sourceWidth);
    map['source_height'] = Variable<int>(sourceHeight);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ScanHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return ScanHistoryEntriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      imagePath: Value(imagePath),
      source: Value(source),
      top1Index: Value(top1Index),
      top1Id: Value(top1Id),
      top1NameId: Value(top1NameId),
      top1NameEn: Value(top1NameEn),
      confidence: Value(confidence),
      energy: Value(energy),
      status: Value(status),
      top3Json: Value(top3Json),
      modelVersion: Value(modelVersion),
      backend: Value(backend),
      inferenceMs: Value(inferenceMs),
      preprocessMs: Value(preprocessMs),
      totalMs: Value(totalMs),
      sourceWidth: Value(sourceWidth),
      sourceHeight: Value(sourceHeight),
      syncStatus: Value(syncStatus),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ScanHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScanHistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      source: serializer.fromJson<String>(json['source']),
      top1Index: serializer.fromJson<int>(json['top1Index']),
      top1Id: serializer.fromJson<String>(json['top1Id']),
      top1NameId: serializer.fromJson<String>(json['top1NameId']),
      top1NameEn: serializer.fromJson<String>(json['top1NameEn']),
      confidence: serializer.fromJson<double>(json['confidence']),
      energy: serializer.fromJson<double>(json['energy']),
      status: serializer.fromJson<String>(json['status']),
      top3Json: serializer.fromJson<String>(json['top3Json']),
      modelVersion: serializer.fromJson<String>(json['modelVersion']),
      backend: serializer.fromJson<String>(json['backend']),
      inferenceMs: serializer.fromJson<double>(json['inferenceMs']),
      preprocessMs: serializer.fromJson<double>(json['preprocessMs']),
      totalMs: serializer.fromJson<double>(json['totalMs']),
      sourceWidth: serializer.fromJson<int>(json['sourceWidth']),
      sourceHeight: serializer.fromJson<int>(json['sourceHeight']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'imagePath': serializer.toJson<String>(imagePath),
      'source': serializer.toJson<String>(source),
      'top1Index': serializer.toJson<int>(top1Index),
      'top1Id': serializer.toJson<String>(top1Id),
      'top1NameId': serializer.toJson<String>(top1NameId),
      'top1NameEn': serializer.toJson<String>(top1NameEn),
      'confidence': serializer.toJson<double>(confidence),
      'energy': serializer.toJson<double>(energy),
      'status': serializer.toJson<String>(status),
      'top3Json': serializer.toJson<String>(top3Json),
      'modelVersion': serializer.toJson<String>(modelVersion),
      'backend': serializer.toJson<String>(backend),
      'inferenceMs': serializer.toJson<double>(inferenceMs),
      'preprocessMs': serializer.toJson<double>(preprocessMs),
      'totalMs': serializer.toJson<double>(totalMs),
      'sourceWidth': serializer.toJson<int>(sourceWidth),
      'sourceHeight': serializer.toJson<int>(sourceHeight),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ScanHistoryEntry copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imagePath,
    String? source,
    int? top1Index,
    String? top1Id,
    String? top1NameId,
    String? top1NameEn,
    double? confidence,
    double? energy,
    String? status,
    String? top3Json,
    String? modelVersion,
    String? backend,
    double? inferenceMs,
    double? preprocessMs,
    double? totalMs,
    int? sourceWidth,
    int? sourceHeight,
    String? syncStatus,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ScanHistoryEntry(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    imagePath: imagePath ?? this.imagePath,
    source: source ?? this.source,
    top1Index: top1Index ?? this.top1Index,
    top1Id: top1Id ?? this.top1Id,
    top1NameId: top1NameId ?? this.top1NameId,
    top1NameEn: top1NameEn ?? this.top1NameEn,
    confidence: confidence ?? this.confidence,
    energy: energy ?? this.energy,
    status: status ?? this.status,
    top3Json: top3Json ?? this.top3Json,
    modelVersion: modelVersion ?? this.modelVersion,
    backend: backend ?? this.backend,
    inferenceMs: inferenceMs ?? this.inferenceMs,
    preprocessMs: preprocessMs ?? this.preprocessMs,
    totalMs: totalMs ?? this.totalMs,
    sourceWidth: sourceWidth ?? this.sourceWidth,
    sourceHeight: sourceHeight ?? this.sourceHeight,
    syncStatus: syncStatus ?? this.syncStatus,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ScanHistoryEntry copyWithCompanion(ScanHistoryEntriesCompanion data) {
    return ScanHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      source: data.source.present ? data.source.value : this.source,
      top1Index: data.top1Index.present ? data.top1Index.value : this.top1Index,
      top1Id: data.top1Id.present ? data.top1Id.value : this.top1Id,
      top1NameId: data.top1NameId.present
          ? data.top1NameId.value
          : this.top1NameId,
      top1NameEn: data.top1NameEn.present
          ? data.top1NameEn.value
          : this.top1NameEn,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      energy: data.energy.present ? data.energy.value : this.energy,
      status: data.status.present ? data.status.value : this.status,
      top3Json: data.top3Json.present ? data.top3Json.value : this.top3Json,
      modelVersion: data.modelVersion.present
          ? data.modelVersion.value
          : this.modelVersion,
      backend: data.backend.present ? data.backend.value : this.backend,
      inferenceMs: data.inferenceMs.present
          ? data.inferenceMs.value
          : this.inferenceMs,
      preprocessMs: data.preprocessMs.present
          ? data.preprocessMs.value
          : this.preprocessMs,
      totalMs: data.totalMs.present ? data.totalMs.value : this.totalMs,
      sourceWidth: data.sourceWidth.present
          ? data.sourceWidth.value
          : this.sourceWidth,
      sourceHeight: data.sourceHeight.present
          ? data.sourceHeight.value
          : this.sourceHeight,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryEntry(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('source: $source, ')
          ..write('top1Index: $top1Index, ')
          ..write('top1Id: $top1Id, ')
          ..write('top1NameId: $top1NameId, ')
          ..write('top1NameEn: $top1NameEn, ')
          ..write('confidence: $confidence, ')
          ..write('energy: $energy, ')
          ..write('status: $status, ')
          ..write('top3Json: $top3Json, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('backend: $backend, ')
          ..write('inferenceMs: $inferenceMs, ')
          ..write('preprocessMs: $preprocessMs, ')
          ..write('totalMs: $totalMs, ')
          ..write('sourceWidth: $sourceWidth, ')
          ..write('sourceHeight: $sourceHeight, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    imagePath,
    source,
    top1Index,
    top1Id,
    top1NameId,
    top1NameEn,
    confidence,
    energy,
    status,
    top3Json,
    modelVersion,
    backend,
    inferenceMs,
    preprocessMs,
    totalMs,
    sourceWidth,
    sourceHeight,
    syncStatus,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScanHistoryEntry &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.imagePath == this.imagePath &&
          other.source == this.source &&
          other.top1Index == this.top1Index &&
          other.top1Id == this.top1Id &&
          other.top1NameId == this.top1NameId &&
          other.top1NameEn == this.top1NameEn &&
          other.confidence == this.confidence &&
          other.energy == this.energy &&
          other.status == this.status &&
          other.top3Json == this.top3Json &&
          other.modelVersion == this.modelVersion &&
          other.backend == this.backend &&
          other.inferenceMs == this.inferenceMs &&
          other.preprocessMs == this.preprocessMs &&
          other.totalMs == this.totalMs &&
          other.sourceWidth == this.sourceWidth &&
          other.sourceHeight == this.sourceHeight &&
          other.syncStatus == this.syncStatus &&
          other.deletedAt == this.deletedAt);
}

class ScanHistoryEntriesCompanion extends UpdateCompanion<ScanHistoryEntry> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> imagePath;
  final Value<String> source;
  final Value<int> top1Index;
  final Value<String> top1Id;
  final Value<String> top1NameId;
  final Value<String> top1NameEn;
  final Value<double> confidence;
  final Value<double> energy;
  final Value<String> status;
  final Value<String> top3Json;
  final Value<String> modelVersion;
  final Value<String> backend;
  final Value<double> inferenceMs;
  final Value<double> preprocessMs;
  final Value<double> totalMs;
  final Value<int> sourceWidth;
  final Value<int> sourceHeight;
  final Value<String> syncStatus;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ScanHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.source = const Value.absent(),
    this.top1Index = const Value.absent(),
    this.top1Id = const Value.absent(),
    this.top1NameId = const Value.absent(),
    this.top1NameEn = const Value.absent(),
    this.confidence = const Value.absent(),
    this.energy = const Value.absent(),
    this.status = const Value.absent(),
    this.top3Json = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.backend = const Value.absent(),
    this.inferenceMs = const Value.absent(),
    this.preprocessMs = const Value.absent(),
    this.totalMs = const Value.absent(),
    this.sourceWidth = const Value.absent(),
    this.sourceHeight = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScanHistoryEntriesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String imagePath,
    required String source,
    required int top1Index,
    required String top1Id,
    required String top1NameId,
    required String top1NameEn,
    required double confidence,
    required double energy,
    required String status,
    required String top3Json,
    required String modelVersion,
    required String backend,
    required double inferenceMs,
    required double preprocessMs,
    required double totalMs,
    required int sourceWidth,
    required int sourceHeight,
    this.syncStatus = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       imagePath = Value(imagePath),
       source = Value(source),
       top1Index = Value(top1Index),
       top1Id = Value(top1Id),
       top1NameId = Value(top1NameId),
       top1NameEn = Value(top1NameEn),
       confidence = Value(confidence),
       energy = Value(energy),
       status = Value(status),
       top3Json = Value(top3Json),
       modelVersion = Value(modelVersion),
       backend = Value(backend),
       inferenceMs = Value(inferenceMs),
       preprocessMs = Value(preprocessMs),
       totalMs = Value(totalMs),
       sourceWidth = Value(sourceWidth),
       sourceHeight = Value(sourceHeight);
  static Insertable<ScanHistoryEntry> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? imagePath,
    Expression<String>? source,
    Expression<int>? top1Index,
    Expression<String>? top1Id,
    Expression<String>? top1NameId,
    Expression<String>? top1NameEn,
    Expression<double>? confidence,
    Expression<double>? energy,
    Expression<String>? status,
    Expression<String>? top3Json,
    Expression<String>? modelVersion,
    Expression<String>? backend,
    Expression<double>? inferenceMs,
    Expression<double>? preprocessMs,
    Expression<double>? totalMs,
    Expression<int>? sourceWidth,
    Expression<int>? sourceHeight,
    Expression<String>? syncStatus,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (imagePath != null) 'image_path': imagePath,
      if (source != null) 'source': source,
      if (top1Index != null) 'top1_index': top1Index,
      if (top1Id != null) 'top1_id': top1Id,
      if (top1NameId != null) 'top1_name_id': top1NameId,
      if (top1NameEn != null) 'top1_name_en': top1NameEn,
      if (confidence != null) 'confidence': confidence,
      if (energy != null) 'energy': energy,
      if (status != null) 'status': status,
      if (top3Json != null) 'top3_json': top3Json,
      if (modelVersion != null) 'model_version': modelVersion,
      if (backend != null) 'backend': backend,
      if (inferenceMs != null) 'inference_ms': inferenceMs,
      if (preprocessMs != null) 'preprocess_ms': preprocessMs,
      if (totalMs != null) 'total_ms': totalMs,
      if (sourceWidth != null) 'source_width': sourceWidth,
      if (sourceHeight != null) 'source_height': sourceHeight,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScanHistoryEntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? imagePath,
    Value<String>? source,
    Value<int>? top1Index,
    Value<String>? top1Id,
    Value<String>? top1NameId,
    Value<String>? top1NameEn,
    Value<double>? confidence,
    Value<double>? energy,
    Value<String>? status,
    Value<String>? top3Json,
    Value<String>? modelVersion,
    Value<String>? backend,
    Value<double>? inferenceMs,
    Value<double>? preprocessMs,
    Value<double>? totalMs,
    Value<int>? sourceWidth,
    Value<int>? sourceHeight,
    Value<String>? syncStatus,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ScanHistoryEntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imagePath: imagePath ?? this.imagePath,
      source: source ?? this.source,
      top1Index: top1Index ?? this.top1Index,
      top1Id: top1Id ?? this.top1Id,
      top1NameId: top1NameId ?? this.top1NameId,
      top1NameEn: top1NameEn ?? this.top1NameEn,
      confidence: confidence ?? this.confidence,
      energy: energy ?? this.energy,
      status: status ?? this.status,
      top3Json: top3Json ?? this.top3Json,
      modelVersion: modelVersion ?? this.modelVersion,
      backend: backend ?? this.backend,
      inferenceMs: inferenceMs ?? this.inferenceMs,
      preprocessMs: preprocessMs ?? this.preprocessMs,
      totalMs: totalMs ?? this.totalMs,
      sourceWidth: sourceWidth ?? this.sourceWidth,
      sourceHeight: sourceHeight ?? this.sourceHeight,
      syncStatus: syncStatus ?? this.syncStatus,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (top1Index.present) {
      map['top1_index'] = Variable<int>(top1Index.value);
    }
    if (top1Id.present) {
      map['top1_id'] = Variable<String>(top1Id.value);
    }
    if (top1NameId.present) {
      map['top1_name_id'] = Variable<String>(top1NameId.value);
    }
    if (top1NameEn.present) {
      map['top1_name_en'] = Variable<String>(top1NameEn.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (energy.present) {
      map['energy'] = Variable<double>(energy.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (top3Json.present) {
      map['top3_json'] = Variable<String>(top3Json.value);
    }
    if (modelVersion.present) {
      map['model_version'] = Variable<String>(modelVersion.value);
    }
    if (backend.present) {
      map['backend'] = Variable<String>(backend.value);
    }
    if (inferenceMs.present) {
      map['inference_ms'] = Variable<double>(inferenceMs.value);
    }
    if (preprocessMs.present) {
      map['preprocess_ms'] = Variable<double>(preprocessMs.value);
    }
    if (totalMs.present) {
      map['total_ms'] = Variable<double>(totalMs.value);
    }
    if (sourceWidth.present) {
      map['source_width'] = Variable<int>(sourceWidth.value);
    }
    if (sourceHeight.present) {
      map['source_height'] = Variable<int>(sourceHeight.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('source: $source, ')
          ..write('top1Index: $top1Index, ')
          ..write('top1Id: $top1Id, ')
          ..write('top1NameId: $top1NameId, ')
          ..write('top1NameEn: $top1NameEn, ')
          ..write('confidence: $confidence, ')
          ..write('energy: $energy, ')
          ..write('status: $status, ')
          ..write('top3Json: $top3Json, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('backend: $backend, ')
          ..write('inferenceMs: $inferenceMs, ')
          ..write('preprocessMs: $preprocessMs, ')
          ..write('totalMs: $totalMs, ')
          ..write('sourceWidth: $sourceWidth, ')
          ..write('sourceHeight: $sourceHeight, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ScanHistoryEntriesTable scanHistoryEntries =
      $ScanHistoryEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [scanHistoryEntries];
}

typedef $$ScanHistoryEntriesTableCreateCompanionBuilder =
    ScanHistoryEntriesCompanion Function({
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required String imagePath,
      required String source,
      required int top1Index,
      required String top1Id,
      required String top1NameId,
      required String top1NameEn,
      required double confidence,
      required double energy,
      required String status,
      required String top3Json,
      required String modelVersion,
      required String backend,
      required double inferenceMs,
      required double preprocessMs,
      required double totalMs,
      required int sourceWidth,
      required int sourceHeight,
      Value<String> syncStatus,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ScanHistoryEntriesTableUpdateCompanionBuilder =
    ScanHistoryEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> imagePath,
      Value<String> source,
      Value<int> top1Index,
      Value<String> top1Id,
      Value<String> top1NameId,
      Value<String> top1NameEn,
      Value<double> confidence,
      Value<double> energy,
      Value<String> status,
      Value<String> top3Json,
      Value<String> modelVersion,
      Value<String> backend,
      Value<double> inferenceMs,
      Value<double> preprocessMs,
      Value<double> totalMs,
      Value<int> sourceWidth,
      Value<int> sourceHeight,
      Value<String> syncStatus,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$ScanHistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ScanHistoryEntriesTable> {
  $$ScanHistoryEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get top1Index => $composableBuilder(
    column: $table.top1Index,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get top1Id => $composableBuilder(
    column: $table.top1Id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get top1NameId => $composableBuilder(
    column: $table.top1NameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get top1NameEn => $composableBuilder(
    column: $table.top1NameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get top3Json => $composableBuilder(
    column: $table.top3Json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backend => $composableBuilder(
    column: $table.backend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get inferenceMs => $composableBuilder(
    column: $table.inferenceMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get preprocessMs => $composableBuilder(
    column: $table.preprocessMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceWidth => $composableBuilder(
    column: $table.sourceWidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceHeight => $composableBuilder(
    column: $table.sourceHeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScanHistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScanHistoryEntriesTable> {
  $$ScanHistoryEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get top1Index => $composableBuilder(
    column: $table.top1Index,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get top1Id => $composableBuilder(
    column: $table.top1Id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get top1NameId => $composableBuilder(
    column: $table.top1NameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get top1NameEn => $composableBuilder(
    column: $table.top1NameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get top3Json => $composableBuilder(
    column: $table.top3Json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backend => $composableBuilder(
    column: $table.backend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get inferenceMs => $composableBuilder(
    column: $table.inferenceMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get preprocessMs => $composableBuilder(
    column: $table.preprocessMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceWidth => $composableBuilder(
    column: $table.sourceWidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceHeight => $composableBuilder(
    column: $table.sourceHeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScanHistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScanHistoryEntriesTable> {
  $$ScanHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get top1Index =>
      $composableBuilder(column: $table.top1Index, builder: (column) => column);

  GeneratedColumn<String> get top1Id =>
      $composableBuilder(column: $table.top1Id, builder: (column) => column);

  GeneratedColumn<String> get top1NameId => $composableBuilder(
    column: $table.top1NameId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get top1NameEn => $composableBuilder(
    column: $table.top1NameEn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<double> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get top3Json =>
      $composableBuilder(column: $table.top3Json, builder: (column) => column);

  GeneratedColumn<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backend =>
      $composableBuilder(column: $table.backend, builder: (column) => column);

  GeneratedColumn<double> get inferenceMs => $composableBuilder(
    column: $table.inferenceMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get preprocessMs => $composableBuilder(
    column: $table.preprocessMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalMs =>
      $composableBuilder(column: $table.totalMs, builder: (column) => column);

  GeneratedColumn<int> get sourceWidth => $composableBuilder(
    column: $table.sourceWidth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceHeight => $composableBuilder(
    column: $table.sourceHeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ScanHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScanHistoryEntriesTable,
          ScanHistoryEntry,
          $$ScanHistoryEntriesTableFilterComposer,
          $$ScanHistoryEntriesTableOrderingComposer,
          $$ScanHistoryEntriesTableAnnotationComposer,
          $$ScanHistoryEntriesTableCreateCompanionBuilder,
          $$ScanHistoryEntriesTableUpdateCompanionBuilder,
          (
            ScanHistoryEntry,
            BaseReferences<
              _$AppDatabase,
              $ScanHistoryEntriesTable,
              ScanHistoryEntry
            >,
          ),
          ScanHistoryEntry,
          PrefetchHooks Function()
        > {
  $$ScanHistoryEntriesTableTableManager(
    _$AppDatabase db,
    $ScanHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScanHistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScanHistoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScanHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> top1Index = const Value.absent(),
                Value<String> top1Id = const Value.absent(),
                Value<String> top1NameId = const Value.absent(),
                Value<String> top1NameEn = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<double> energy = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> top3Json = const Value.absent(),
                Value<String> modelVersion = const Value.absent(),
                Value<String> backend = const Value.absent(),
                Value<double> inferenceMs = const Value.absent(),
                Value<double> preprocessMs = const Value.absent(),
                Value<double> totalMs = const Value.absent(),
                Value<int> sourceWidth = const Value.absent(),
                Value<int> sourceHeight = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScanHistoryEntriesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                imagePath: imagePath,
                source: source,
                top1Index: top1Index,
                top1Id: top1Id,
                top1NameId: top1NameId,
                top1NameEn: top1NameEn,
                confidence: confidence,
                energy: energy,
                status: status,
                top3Json: top3Json,
                modelVersion: modelVersion,
                backend: backend,
                inferenceMs: inferenceMs,
                preprocessMs: preprocessMs,
                totalMs: totalMs,
                sourceWidth: sourceWidth,
                sourceHeight: sourceHeight,
                syncStatus: syncStatus,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String imagePath,
                required String source,
                required int top1Index,
                required String top1Id,
                required String top1NameId,
                required String top1NameEn,
                required double confidence,
                required double energy,
                required String status,
                required String top3Json,
                required String modelVersion,
                required String backend,
                required double inferenceMs,
                required double preprocessMs,
                required double totalMs,
                required int sourceWidth,
                required int sourceHeight,
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScanHistoryEntriesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                imagePath: imagePath,
                source: source,
                top1Index: top1Index,
                top1Id: top1Id,
                top1NameId: top1NameId,
                top1NameEn: top1NameEn,
                confidence: confidence,
                energy: energy,
                status: status,
                top3Json: top3Json,
                modelVersion: modelVersion,
                backend: backend,
                inferenceMs: inferenceMs,
                preprocessMs: preprocessMs,
                totalMs: totalMs,
                sourceWidth: sourceWidth,
                sourceHeight: sourceHeight,
                syncStatus: syncStatus,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScanHistoryEntriesTable, ScanHistoryEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ScanHistoryEntriesTable,
                    ScanHistoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScanHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScanHistoryEntriesTable,
      ScanHistoryEntry,
      $$ScanHistoryEntriesTableFilterComposer,
      $$ScanHistoryEntriesTableOrderingComposer,
      $$ScanHistoryEntriesTableAnnotationComposer,
      $$ScanHistoryEntriesTableCreateCompanionBuilder,
      $$ScanHistoryEntriesTableUpdateCompanionBuilder,
      (
        ScanHistoryEntry,
        BaseReferences<
          _$AppDatabase,
          $ScanHistoryEntriesTable,
          ScanHistoryEntry
        >,
      ),
      ScanHistoryEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ScanHistoryEntriesTableTableManager get scanHistoryEntries =>
      $$ScanHistoryEntriesTableTableManager(_db, _db.scanHistoryEntries);
}
