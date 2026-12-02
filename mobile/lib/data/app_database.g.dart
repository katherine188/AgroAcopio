// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CacheProductosTable extends CacheProductos
    with TableInfo<$CacheProductosTable, ProductoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheProductosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _precioMeta = const VerificationMeta('precio');
  @override
  late final GeneratedColumn<double> precio = GeneratedColumn<double>(
      'precio', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _vidaUtilMeta =
      const VerificationMeta('vidaUtil');
  @override
  late final GeneratedColumn<int> vidaUtil = GeneratedColumn<int>(
      'vida_util', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, nombre, precio, vidaUtil];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_productos';
  @override
  VerificationContext validateIntegrity(Insertable<ProductoRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('precio')) {
      context.handle(_precioMeta,
          precio.isAcceptableOrUnknown(data['precio']!, _precioMeta));
    } else if (isInserting) {
      context.missing(_precioMeta);
    }
    if (data.containsKey('vida_util')) {
      context.handle(_vidaUtilMeta,
          vidaUtil.isAcceptableOrUnknown(data['vida_util']!, _vidaUtilMeta));
    } else if (isInserting) {
      context.missing(_vidaUtilMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductoRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      precio: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}precio'])!,
      vidaUtil: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}vida_util'])!,
    );
  }

  @override
  $CacheProductosTable createAlias(String alias) {
    return $CacheProductosTable(attachedDatabase, alias);
  }
}

class ProductoRow extends DataClass implements Insertable<ProductoRow> {
  final String id;
  final String nombre;
  final double precio;
  final int vidaUtil;
  const ProductoRow(
      {required this.id,
      required this.nombre,
      required this.precio,
      required this.vidaUtil});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['precio'] = Variable<double>(precio);
    map['vida_util'] = Variable<int>(vidaUtil);
    return map;
  }

  CacheProductosCompanion toCompanion(bool nullToAbsent) {
    return CacheProductosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      precio: Value(precio),
      vidaUtil: Value(vidaUtil),
    );
  }

  factory ProductoRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductoRow(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      precio: serializer.fromJson<double>(json['precio']),
      vidaUtil: serializer.fromJson<int>(json['vidaUtil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'precio': serializer.toJson<double>(precio),
      'vidaUtil': serializer.toJson<int>(vidaUtil),
    };
  }

  ProductoRow copyWith(
          {String? id, String? nombre, double? precio, int? vidaUtil}) =>
      ProductoRow(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        precio: precio ?? this.precio,
        vidaUtil: vidaUtil ?? this.vidaUtil,
      );
  ProductoRow copyWithCompanion(CacheProductosCompanion data) {
    return ProductoRow(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      precio: data.precio.present ? data.precio.value : this.precio,
      vidaUtil: data.vidaUtil.present ? data.vidaUtil.value : this.vidaUtil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductoRow(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('precio: $precio, ')
          ..write('vidaUtil: $vidaUtil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, precio, vidaUtil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductoRow &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.precio == this.precio &&
          other.vidaUtil == this.vidaUtil);
}

class CacheProductosCompanion extends UpdateCompanion<ProductoRow> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<double> precio;
  final Value<int> vidaUtil;
  final Value<int> rowid;
  const CacheProductosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.precio = const Value.absent(),
    this.vidaUtil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheProductosCompanion.insert({
    required String id,
    required String nombre,
    required double precio,
    required int vidaUtil,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nombre = Value(nombre),
        precio = Value(precio),
        vidaUtil = Value(vidaUtil);
  static Insertable<ProductoRow> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<double>? precio,
    Expression<int>? vidaUtil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (precio != null) 'precio': precio,
      if (vidaUtil != null) 'vida_util': vidaUtil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheProductosCompanion copyWith(
      {Value<String>? id,
      Value<String>? nombre,
      Value<double>? precio,
      Value<int>? vidaUtil,
      Value<int>? rowid}) {
    return CacheProductosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      precio: precio ?? this.precio,
      vidaUtil: vidaUtil ?? this.vidaUtil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (precio.present) {
      map['precio'] = Variable<double>(precio.value);
    }
    if (vidaUtil.present) {
      map['vida_util'] = Variable<int>(vidaUtil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheProductosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('precio: $precio, ')
          ..write('vidaUtil: $vidaUtil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CacheLotesTable extends CacheLotes
    with TableInfo<$CacheLotesTable, LoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheLotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
      'codigo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
      'estado', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _productoIdMeta =
      const VerificationMeta('productoId');
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
      'producto_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cantidadEstimadaMeta =
      const VerificationMeta('cantidadEstimada');
  @override
  late final GeneratedColumn<double> cantidadEstimada = GeneratedColumn<double>(
      'cantidad_estimada', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fechaPrevistaMeta =
      const VerificationMeta('fechaPrevista');
  @override
  late final GeneratedColumn<String> fechaPrevista = GeneratedColumn<String>(
      'fecha_prevista', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pesoBrutoMeta =
      const VerificationMeta('pesoBruto');
  @override
  late final GeneratedColumn<double> pesoBruto = GeneratedColumn<double>(
      'peso_bruto', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _pesoRecipienteMeta =
      const VerificationMeta('pesoRecipiente');
  @override
  late final GeneratedColumn<double> pesoRecipiente = GeneratedColumn<double>(
      'peso_recipiente', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _calidadMeta =
      const VerificationMeta('calidad');
  @override
  late final GeneratedColumn<String> calidad = GeneratedColumn<String>(
      'calidad', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _precioKgMeta =
      const VerificationMeta('precioKg');
  @override
  late final GeneratedColumn<double> precioKg = GeneratedColumn<double>(
      'precio_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _motivoMeta = const VerificationMeta('motivo');
  @override
  late final GeneratedColumn<String> motivo = GeneratedColumn<String>(
      'motivo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        codigo,
        estado,
        productoId,
        cantidadEstimada,
        fechaPrevista,
        pesoBruto,
        pesoRecipiente,
        calidad,
        precioKg,
        motivo
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_lotes';
  @override
  VerificationContext validateIntegrity(Insertable<LoteRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('codigo')) {
      context.handle(_codigoMeta,
          codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta));
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(_estadoMeta,
          estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta));
    } else if (isInserting) {
      context.missing(_estadoMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
          _productoIdMeta,
          productoId.isAcceptableOrUnknown(
              data['producto_id']!, _productoIdMeta));
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('cantidad_estimada')) {
      context.handle(
          _cantidadEstimadaMeta,
          cantidadEstimada.isAcceptableOrUnknown(
              data['cantidad_estimada']!, _cantidadEstimadaMeta));
    } else if (isInserting) {
      context.missing(_cantidadEstimadaMeta);
    }
    if (data.containsKey('fecha_prevista')) {
      context.handle(
          _fechaPrevistaMeta,
          fechaPrevista.isAcceptableOrUnknown(
              data['fecha_prevista']!, _fechaPrevistaMeta));
    } else if (isInserting) {
      context.missing(_fechaPrevistaMeta);
    }
    if (data.containsKey('peso_bruto')) {
      context.handle(_pesoBrutoMeta,
          pesoBruto.isAcceptableOrUnknown(data['peso_bruto']!, _pesoBrutoMeta));
    } else if (isInserting) {
      context.missing(_pesoBrutoMeta);
    }
    if (data.containsKey('peso_recipiente')) {
      context.handle(
          _pesoRecipienteMeta,
          pesoRecipiente.isAcceptableOrUnknown(
              data['peso_recipiente']!, _pesoRecipienteMeta));
    } else if (isInserting) {
      context.missing(_pesoRecipienteMeta);
    }
    if (data.containsKey('calidad')) {
      context.handle(_calidadMeta,
          calidad.isAcceptableOrUnknown(data['calidad']!, _calidadMeta));
    } else if (isInserting) {
      context.missing(_calidadMeta);
    }
    if (data.containsKey('precio_kg')) {
      context.handle(_precioKgMeta,
          precioKg.isAcceptableOrUnknown(data['precio_kg']!, _precioKgMeta));
    } else if (isInserting) {
      context.missing(_precioKgMeta);
    }
    if (data.containsKey('motivo')) {
      context.handle(_motivoMeta,
          motivo.isAcceptableOrUnknown(data['motivo']!, _motivoMeta));
    } else if (isInserting) {
      context.missing(_motivoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoteRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      codigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}codigo'])!,
      estado: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado'])!,
      productoId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}producto_id'])!,
      cantidadEstimada: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}cantidad_estimada'])!,
      fechaPrevista: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fecha_prevista'])!,
      pesoBruto: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}peso_bruto'])!,
      pesoRecipiente: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}peso_recipiente'])!,
      calidad: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}calidad'])!,
      precioKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}precio_kg'])!,
      motivo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}motivo'])!,
    );
  }

  @override
  $CacheLotesTable createAlias(String alias) {
    return $CacheLotesTable(attachedDatabase, alias);
  }
}

class LoteRow extends DataClass implements Insertable<LoteRow> {
  final String id;
  final String codigo;
  final String estado;
  final String productoId;
  final double cantidadEstimada;
  final String fechaPrevista;
  final double pesoBruto;
  final double pesoRecipiente;
  final String calidad;
  final double precioKg;
  final String motivo;
  const LoteRow(
      {required this.id,
      required this.codigo,
      required this.estado,
      required this.productoId,
      required this.cantidadEstimada,
      required this.fechaPrevista,
      required this.pesoBruto,
      required this.pesoRecipiente,
      required this.calidad,
      required this.precioKg,
      required this.motivo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['codigo'] = Variable<String>(codigo);
    map['estado'] = Variable<String>(estado);
    map['producto_id'] = Variable<String>(productoId);
    map['cantidad_estimada'] = Variable<double>(cantidadEstimada);
    map['fecha_prevista'] = Variable<String>(fechaPrevista);
    map['peso_bruto'] = Variable<double>(pesoBruto);
    map['peso_recipiente'] = Variable<double>(pesoRecipiente);
    map['calidad'] = Variable<String>(calidad);
    map['precio_kg'] = Variable<double>(precioKg);
    map['motivo'] = Variable<String>(motivo);
    return map;
  }

  CacheLotesCompanion toCompanion(bool nullToAbsent) {
    return CacheLotesCompanion(
      id: Value(id),
      codigo: Value(codigo),
      estado: Value(estado),
      productoId: Value(productoId),
      cantidadEstimada: Value(cantidadEstimada),
      fechaPrevista: Value(fechaPrevista),
      pesoBruto: Value(pesoBruto),
      pesoRecipiente: Value(pesoRecipiente),
      calidad: Value(calidad),
      precioKg: Value(precioKg),
      motivo: Value(motivo),
    );
  }

  factory LoteRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoteRow(
      id: serializer.fromJson<String>(json['id']),
      codigo: serializer.fromJson<String>(json['codigo']),
      estado: serializer.fromJson<String>(json['estado']),
      productoId: serializer.fromJson<String>(json['productoId']),
      cantidadEstimada: serializer.fromJson<double>(json['cantidadEstimada']),
      fechaPrevista: serializer.fromJson<String>(json['fechaPrevista']),
      pesoBruto: serializer.fromJson<double>(json['pesoBruto']),
      pesoRecipiente: serializer.fromJson<double>(json['pesoRecipiente']),
      calidad: serializer.fromJson<String>(json['calidad']),
      precioKg: serializer.fromJson<double>(json['precioKg']),
      motivo: serializer.fromJson<String>(json['motivo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'codigo': serializer.toJson<String>(codigo),
      'estado': serializer.toJson<String>(estado),
      'productoId': serializer.toJson<String>(productoId),
      'cantidadEstimada': serializer.toJson<double>(cantidadEstimada),
      'fechaPrevista': serializer.toJson<String>(fechaPrevista),
      'pesoBruto': serializer.toJson<double>(pesoBruto),
      'pesoRecipiente': serializer.toJson<double>(pesoRecipiente),
      'calidad': serializer.toJson<String>(calidad),
      'precioKg': serializer.toJson<double>(precioKg),
      'motivo': serializer.toJson<String>(motivo),
    };
  }

  LoteRow copyWith(
          {String? id,
          String? codigo,
          String? estado,
          String? productoId,
          double? cantidadEstimada,
          String? fechaPrevista,
          double? pesoBruto,
          double? pesoRecipiente,
          String? calidad,
          double? precioKg,
          String? motivo}) =>
      LoteRow(
        id: id ?? this.id,
        codigo: codigo ?? this.codigo,
        estado: estado ?? this.estado,
        productoId: productoId ?? this.productoId,
        cantidadEstimada: cantidadEstimada ?? this.cantidadEstimada,
        fechaPrevista: fechaPrevista ?? this.fechaPrevista,
        pesoBruto: pesoBruto ?? this.pesoBruto,
        pesoRecipiente: pesoRecipiente ?? this.pesoRecipiente,
        calidad: calidad ?? this.calidad,
        precioKg: precioKg ?? this.precioKg,
        motivo: motivo ?? this.motivo,
      );
  LoteRow copyWithCompanion(CacheLotesCompanion data) {
    return LoteRow(
      id: data.id.present ? data.id.value : this.id,
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      estado: data.estado.present ? data.estado.value : this.estado,
      productoId:
          data.productoId.present ? data.productoId.value : this.productoId,
      cantidadEstimada: data.cantidadEstimada.present
          ? data.cantidadEstimada.value
          : this.cantidadEstimada,
      fechaPrevista: data.fechaPrevista.present
          ? data.fechaPrevista.value
          : this.fechaPrevista,
      pesoBruto: data.pesoBruto.present ? data.pesoBruto.value : this.pesoBruto,
      pesoRecipiente: data.pesoRecipiente.present
          ? data.pesoRecipiente.value
          : this.pesoRecipiente,
      calidad: data.calidad.present ? data.calidad.value : this.calidad,
      precioKg: data.precioKg.present ? data.precioKg.value : this.precioKg,
      motivo: data.motivo.present ? data.motivo.value : this.motivo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoteRow(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('estado: $estado, ')
          ..write('productoId: $productoId, ')
          ..write('cantidadEstimada: $cantidadEstimada, ')
          ..write('fechaPrevista: $fechaPrevista, ')
          ..write('pesoBruto: $pesoBruto, ')
          ..write('pesoRecipiente: $pesoRecipiente, ')
          ..write('calidad: $calidad, ')
          ..write('precioKg: $precioKg, ')
          ..write('motivo: $motivo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      codigo,
      estado,
      productoId,
      cantidadEstimada,
      fechaPrevista,
      pesoBruto,
      pesoRecipiente,
      calidad,
      precioKg,
      motivo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoteRow &&
          other.id == this.id &&
          other.codigo == this.codigo &&
          other.estado == this.estado &&
          other.productoId == this.productoId &&
          other.cantidadEstimada == this.cantidadEstimada &&
          other.fechaPrevista == this.fechaPrevista &&
          other.pesoBruto == this.pesoBruto &&
          other.pesoRecipiente == this.pesoRecipiente &&
          other.calidad == this.calidad &&
          other.precioKg == this.precioKg &&
          other.motivo == this.motivo);
}

class CacheLotesCompanion extends UpdateCompanion<LoteRow> {
  final Value<String> id;
  final Value<String> codigo;
  final Value<String> estado;
  final Value<String> productoId;
  final Value<double> cantidadEstimada;
  final Value<String> fechaPrevista;
  final Value<double> pesoBruto;
  final Value<double> pesoRecipiente;
  final Value<String> calidad;
  final Value<double> precioKg;
  final Value<String> motivo;
  final Value<int> rowid;
  const CacheLotesCompanion({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.estado = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cantidadEstimada = const Value.absent(),
    this.fechaPrevista = const Value.absent(),
    this.pesoBruto = const Value.absent(),
    this.pesoRecipiente = const Value.absent(),
    this.calidad = const Value.absent(),
    this.precioKg = const Value.absent(),
    this.motivo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheLotesCompanion.insert({
    required String id,
    required String codigo,
    required String estado,
    required String productoId,
    required double cantidadEstimada,
    required String fechaPrevista,
    required double pesoBruto,
    required double pesoRecipiente,
    required String calidad,
    required double precioKg,
    required String motivo,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        codigo = Value(codigo),
        estado = Value(estado),
        productoId = Value(productoId),
        cantidadEstimada = Value(cantidadEstimada),
        fechaPrevista = Value(fechaPrevista),
        pesoBruto = Value(pesoBruto),
        pesoRecipiente = Value(pesoRecipiente),
        calidad = Value(calidad),
        precioKg = Value(precioKg),
        motivo = Value(motivo);
  static Insertable<LoteRow> custom({
    Expression<String>? id,
    Expression<String>? codigo,
    Expression<String>? estado,
    Expression<String>? productoId,
    Expression<double>? cantidadEstimada,
    Expression<String>? fechaPrevista,
    Expression<double>? pesoBruto,
    Expression<double>? pesoRecipiente,
    Expression<String>? calidad,
    Expression<double>? precioKg,
    Expression<String>? motivo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (codigo != null) 'codigo': codigo,
      if (estado != null) 'estado': estado,
      if (productoId != null) 'producto_id': productoId,
      if (cantidadEstimada != null) 'cantidad_estimada': cantidadEstimada,
      if (fechaPrevista != null) 'fecha_prevista': fechaPrevista,
      if (pesoBruto != null) 'peso_bruto': pesoBruto,
      if (pesoRecipiente != null) 'peso_recipiente': pesoRecipiente,
      if (calidad != null) 'calidad': calidad,
      if (precioKg != null) 'precio_kg': precioKg,
      if (motivo != null) 'motivo': motivo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheLotesCompanion copyWith(
      {Value<String>? id,
      Value<String>? codigo,
      Value<String>? estado,
      Value<String>? productoId,
      Value<double>? cantidadEstimada,
      Value<String>? fechaPrevista,
      Value<double>? pesoBruto,
      Value<double>? pesoRecipiente,
      Value<String>? calidad,
      Value<double>? precioKg,
      Value<String>? motivo,
      Value<int>? rowid}) {
    return CacheLotesCompanion(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      estado: estado ?? this.estado,
      productoId: productoId ?? this.productoId,
      cantidadEstimada: cantidadEstimada ?? this.cantidadEstimada,
      fechaPrevista: fechaPrevista ?? this.fechaPrevista,
      pesoBruto: pesoBruto ?? this.pesoBruto,
      pesoRecipiente: pesoRecipiente ?? this.pesoRecipiente,
      calidad: calidad ?? this.calidad,
      precioKg: precioKg ?? this.precioKg,
      motivo: motivo ?? this.motivo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (cantidadEstimada.present) {
      map['cantidad_estimada'] = Variable<double>(cantidadEstimada.value);
    }
    if (fechaPrevista.present) {
      map['fecha_prevista'] = Variable<String>(fechaPrevista.value);
    }
    if (pesoBruto.present) {
      map['peso_bruto'] = Variable<double>(pesoBruto.value);
    }
    if (pesoRecipiente.present) {
      map['peso_recipiente'] = Variable<double>(pesoRecipiente.value);
    }
    if (calidad.present) {
      map['calidad'] = Variable<String>(calidad.value);
    }
    if (precioKg.present) {
      map['precio_kg'] = Variable<double>(precioKg.value);
    }
    if (motivo.present) {
      map['motivo'] = Variable<String>(motivo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheLotesCompanion(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('estado: $estado, ')
          ..write('productoId: $productoId, ')
          ..write('cantidadEstimada: $cantidadEstimada, ')
          ..write('fechaPrevista: $fechaPrevista, ')
          ..write('pesoBruto: $pesoBruto, ')
          ..write('pesoRecipiente: $pesoRecipiente, ')
          ..write('calidad: $calidad, ')
          ..write('precioKg: $precioKg, ')
          ..write('motivo: $motivo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CacheEventosTable extends CacheEventos
    with TableInfo<$CacheEventosTable, EventoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheEventosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _loteIdMeta = const VerificationMeta('loteId');
  @override
  late final GeneratedColumn<String> loteId = GeneratedColumn<String>(
      'lote_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _anteriorMeta =
      const VerificationMeta('anterior');
  @override
  late final GeneratedColumn<String> anterior = GeneratedColumn<String>(
      'anterior', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nuevoMeta = const VerificationMeta('nuevo');
  @override
  late final GeneratedColumn<String> nuevo = GeneratedColumn<String>(
      'nuevo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
      'fecha', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, loteId, anterior, nuevo, fecha];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_eventos';
  @override
  VerificationContext validateIntegrity(Insertable<EventoRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lote_id')) {
      context.handle(_loteIdMeta,
          loteId.isAcceptableOrUnknown(data['lote_id']!, _loteIdMeta));
    } else if (isInserting) {
      context.missing(_loteIdMeta);
    }
    if (data.containsKey('anterior')) {
      context.handle(_anteriorMeta,
          anterior.isAcceptableOrUnknown(data['anterior']!, _anteriorMeta));
    } else if (isInserting) {
      context.missing(_anteriorMeta);
    }
    if (data.containsKey('nuevo')) {
      context.handle(
          _nuevoMeta, nuevo.isAcceptableOrUnknown(data['nuevo']!, _nuevoMeta));
    } else if (isInserting) {
      context.missing(_nuevoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
          _fechaMeta, fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta));
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventoRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      loteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lote_id'])!,
      anterior: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}anterior'])!,
      nuevo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nuevo'])!,
      fecha: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fecha'])!,
    );
  }

  @override
  $CacheEventosTable createAlias(String alias) {
    return $CacheEventosTable(attachedDatabase, alias);
  }
}

class EventoRow extends DataClass implements Insertable<EventoRow> {
  final String id;
  final String loteId;
  final String anterior;
  final String nuevo;
  final String fecha;
  const EventoRow(
      {required this.id,
      required this.loteId,
      required this.anterior,
      required this.nuevo,
      required this.fecha});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lote_id'] = Variable<String>(loteId);
    map['anterior'] = Variable<String>(anterior);
    map['nuevo'] = Variable<String>(nuevo);
    map['fecha'] = Variable<String>(fecha);
    return map;
  }

  CacheEventosCompanion toCompanion(bool nullToAbsent) {
    return CacheEventosCompanion(
      id: Value(id),
      loteId: Value(loteId),
      anterior: Value(anterior),
      nuevo: Value(nuevo),
      fecha: Value(fecha),
    );
  }

  factory EventoRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventoRow(
      id: serializer.fromJson<String>(json['id']),
      loteId: serializer.fromJson<String>(json['loteId']),
      anterior: serializer.fromJson<String>(json['anterior']),
      nuevo: serializer.fromJson<String>(json['nuevo']),
      fecha: serializer.fromJson<String>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'loteId': serializer.toJson<String>(loteId),
      'anterior': serializer.toJson<String>(anterior),
      'nuevo': serializer.toJson<String>(nuevo),
      'fecha': serializer.toJson<String>(fecha),
    };
  }

  EventoRow copyWith(
          {String? id,
          String? loteId,
          String? anterior,
          String? nuevo,
          String? fecha}) =>
      EventoRow(
        id: id ?? this.id,
        loteId: loteId ?? this.loteId,
        anterior: anterior ?? this.anterior,
        nuevo: nuevo ?? this.nuevo,
        fecha: fecha ?? this.fecha,
      );
  EventoRow copyWithCompanion(CacheEventosCompanion data) {
    return EventoRow(
      id: data.id.present ? data.id.value : this.id,
      loteId: data.loteId.present ? data.loteId.value : this.loteId,
      anterior: data.anterior.present ? data.anterior.value : this.anterior,
      nuevo: data.nuevo.present ? data.nuevo.value : this.nuevo,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventoRow(')
          ..write('id: $id, ')
          ..write('loteId: $loteId, ')
          ..write('anterior: $anterior, ')
          ..write('nuevo: $nuevo, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, loteId, anterior, nuevo, fecha);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventoRow &&
          other.id == this.id &&
          other.loteId == this.loteId &&
          other.anterior == this.anterior &&
          other.nuevo == this.nuevo &&
          other.fecha == this.fecha);
}

class CacheEventosCompanion extends UpdateCompanion<EventoRow> {
  final Value<String> id;
  final Value<String> loteId;
  final Value<String> anterior;
  final Value<String> nuevo;
  final Value<String> fecha;
  final Value<int> rowid;
  const CacheEventosCompanion({
    this.id = const Value.absent(),
    this.loteId = const Value.absent(),
    this.anterior = const Value.absent(),
    this.nuevo = const Value.absent(),
    this.fecha = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheEventosCompanion.insert({
    required String id,
    required String loteId,
    required String anterior,
    required String nuevo,
    required String fecha,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        loteId = Value(loteId),
        anterior = Value(anterior),
        nuevo = Value(nuevo),
        fecha = Value(fecha);
  static Insertable<EventoRow> custom({
    Expression<String>? id,
    Expression<String>? loteId,
    Expression<String>? anterior,
    Expression<String>? nuevo,
    Expression<String>? fecha,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loteId != null) 'lote_id': loteId,
      if (anterior != null) 'anterior': anterior,
      if (nuevo != null) 'nuevo': nuevo,
      if (fecha != null) 'fecha': fecha,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheEventosCompanion copyWith(
      {Value<String>? id,
      Value<String>? loteId,
      Value<String>? anterior,
      Value<String>? nuevo,
      Value<String>? fecha,
      Value<int>? rowid}) {
    return CacheEventosCompanion(
      id: id ?? this.id,
      loteId: loteId ?? this.loteId,
      anterior: anterior ?? this.anterior,
      nuevo: nuevo ?? this.nuevo,
      fecha: fecha ?? this.fecha,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (loteId.present) {
      map['lote_id'] = Variable<String>(loteId.value);
    }
    if (anterior.present) {
      map['anterior'] = Variable<String>(anterior.value);
    }
    if (nuevo.present) {
      map['nuevo'] = Variable<String>(nuevo.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheEventosCompanion(')
          ..write('id: $id, ')
          ..write('loteId: $loteId, ')
          ..write('anterior: $anterior, ')
          ..write('nuevo: $nuevo, ')
          ..write('fecha: $fecha, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachePagosTable extends CachePagos
    with TableInfo<$CachePagosTable, PagoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachePagosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<double> monto = GeneratedColumn<double>(
      'monto', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
      'fecha', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
      'nota', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, monto, fecha, nota];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_pagos';
  @override
  VerificationContext validateIntegrity(Insertable<PagoRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('monto')) {
      context.handle(
          _montoMeta, monto.isAcceptableOrUnknown(data['monto']!, _montoMeta));
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
          _fechaMeta, fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta));
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
          _notaMeta, nota.isAcceptableOrUnknown(data['nota']!, _notaMeta));
    } else if (isInserting) {
      context.missing(_notaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PagoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PagoRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      monto: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}monto'])!,
      fecha: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fecha'])!,
      nota: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nota'])!,
    );
  }

  @override
  $CachePagosTable createAlias(String alias) {
    return $CachePagosTable(attachedDatabase, alias);
  }
}

class PagoRow extends DataClass implements Insertable<PagoRow> {
  final String id;
  final double monto;
  final String fecha;
  final String nota;
  const PagoRow(
      {required this.id,
      required this.monto,
      required this.fecha,
      required this.nota});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['monto'] = Variable<double>(monto);
    map['fecha'] = Variable<String>(fecha);
    map['nota'] = Variable<String>(nota);
    return map;
  }

  CachePagosCompanion toCompanion(bool nullToAbsent) {
    return CachePagosCompanion(
      id: Value(id),
      monto: Value(monto),
      fecha: Value(fecha),
      nota: Value(nota),
    );
  }

  factory PagoRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PagoRow(
      id: serializer.fromJson<String>(json['id']),
      monto: serializer.fromJson<double>(json['monto']),
      fecha: serializer.fromJson<String>(json['fecha']),
      nota: serializer.fromJson<String>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'monto': serializer.toJson<double>(monto),
      'fecha': serializer.toJson<String>(fecha),
      'nota': serializer.toJson<String>(nota),
    };
  }

  PagoRow copyWith({String? id, double? monto, String? fecha, String? nota}) =>
      PagoRow(
        id: id ?? this.id,
        monto: monto ?? this.monto,
        fecha: fecha ?? this.fecha,
        nota: nota ?? this.nota,
      );
  PagoRow copyWithCompanion(CachePagosCompanion data) {
    return PagoRow(
      id: data.id.present ? data.id.value : this.id,
      monto: data.monto.present ? data.monto.value : this.monto,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PagoRow(')
          ..write('id: $id, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monto, fecha, nota);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagoRow &&
          other.id == this.id &&
          other.monto == this.monto &&
          other.fecha == this.fecha &&
          other.nota == this.nota);
}

class CachePagosCompanion extends UpdateCompanion<PagoRow> {
  final Value<String> id;
  final Value<double> monto;
  final Value<String> fecha;
  final Value<String> nota;
  final Value<int> rowid;
  const CachePagosCompanion({
    this.id = const Value.absent(),
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.nota = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachePagosCompanion.insert({
    required String id,
    required double monto,
    required String fecha,
    required String nota,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        monto = Value(monto),
        fecha = Value(fecha),
        nota = Value(nota);
  static Insertable<PagoRow> custom({
    Expression<String>? id,
    Expression<double>? monto,
    Expression<String>? fecha,
    Expression<String>? nota,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monto != null) 'monto': monto,
      if (fecha != null) 'fecha': fecha,
      if (nota != null) 'nota': nota,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachePagosCompanion copyWith(
      {Value<String>? id,
      Value<double>? monto,
      Value<String>? fecha,
      Value<String>? nota,
      Value<int>? rowid}) {
    return CachePagosCompanion(
      id: id ?? this.id,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      nota: nota ?? this.nota,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (monto.present) {
      map['monto'] = Variable<double>(monto.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachePagosCompanion(')
          ..write('id: $id, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CacheProductosTable cacheProductos = $CacheProductosTable(this);
  late final $CacheLotesTable cacheLotes = $CacheLotesTable(this);
  late final $CacheEventosTable cacheEventos = $CacheEventosTable(this);
  late final $CachePagosTable cachePagos = $CachePagosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [cacheProductos, cacheLotes, cacheEventos, cachePagos];
}

typedef $$CacheProductosTableCreateCompanionBuilder = CacheProductosCompanion
    Function({
  required String id,
  required String nombre,
  required double precio,
  required int vidaUtil,
  Value<int> rowid,
});
typedef $$CacheProductosTableUpdateCompanionBuilder = CacheProductosCompanion
    Function({
  Value<String> id,
  Value<String> nombre,
  Value<double> precio,
  Value<int> vidaUtil,
  Value<int> rowid,
});

class $$CacheProductosTableFilterComposer
    extends Composer<_$AppDatabase, $CacheProductosTable> {
  $$CacheProductosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get precio => $composableBuilder(
      column: $table.precio, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get vidaUtil => $composableBuilder(
      column: $table.vidaUtil, builder: (column) => ColumnFilters(column));
}

class $$CacheProductosTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheProductosTable> {
  $$CacheProductosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get precio => $composableBuilder(
      column: $table.precio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get vidaUtil => $composableBuilder(
      column: $table.vidaUtil, builder: (column) => ColumnOrderings(column));
}

class $$CacheProductosTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheProductosTable> {
  $$CacheProductosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<double> get precio =>
      $composableBuilder(column: $table.precio, builder: (column) => column);

  GeneratedColumn<int> get vidaUtil =>
      $composableBuilder(column: $table.vidaUtil, builder: (column) => column);
}

class $$CacheProductosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CacheProductosTable,
    ProductoRow,
    $$CacheProductosTableFilterComposer,
    $$CacheProductosTableOrderingComposer,
    $$CacheProductosTableAnnotationComposer,
    $$CacheProductosTableCreateCompanionBuilder,
    $$CacheProductosTableUpdateCompanionBuilder,
    (
      ProductoRow,
      BaseReferences<_$AppDatabase, $CacheProductosTable, ProductoRow>
    ),
    ProductoRow,
    PrefetchHooks Function()> {
  $$CacheProductosTableTableManager(
      _$AppDatabase db, $CacheProductosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheProductosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheProductosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheProductosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<double> precio = const Value.absent(),
            Value<int> vidaUtil = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheProductosCompanion(
            id: id,
            nombre: nombre,
            precio: precio,
            vidaUtil: vidaUtil,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nombre,
            required double precio,
            required int vidaUtil,
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheProductosCompanion.insert(
            id: id,
            nombre: nombre,
            precio: precio,
            vidaUtil: vidaUtil,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CacheProductosTable, ProductoRow>(table),
                    BaseReferences<_$AppDatabase, $CacheProductosTable,
                        ProductoRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CacheProductosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CacheProductosTable,
    ProductoRow,
    $$CacheProductosTableFilterComposer,
    $$CacheProductosTableOrderingComposer,
    $$CacheProductosTableAnnotationComposer,
    $$CacheProductosTableCreateCompanionBuilder,
    $$CacheProductosTableUpdateCompanionBuilder,
    (
      ProductoRow,
      BaseReferences<_$AppDatabase, $CacheProductosTable, ProductoRow>
    ),
    ProductoRow,
    PrefetchHooks Function()>;
typedef $$CacheLotesTableCreateCompanionBuilder = CacheLotesCompanion Function({
  required String id,
  required String codigo,
  required String estado,
  required String productoId,
  required double cantidadEstimada,
  required String fechaPrevista,
  required double pesoBruto,
  required double pesoRecipiente,
  required String calidad,
  required double precioKg,
  required String motivo,
  Value<int> rowid,
});
typedef $$CacheLotesTableUpdateCompanionBuilder = CacheLotesCompanion Function({
  Value<String> id,
  Value<String> codigo,
  Value<String> estado,
  Value<String> productoId,
  Value<double> cantidadEstimada,
  Value<String> fechaPrevista,
  Value<double> pesoBruto,
  Value<double> pesoRecipiente,
  Value<String> calidad,
  Value<double> precioKg,
  Value<String> motivo,
  Value<int> rowid,
});

class $$CacheLotesTableFilterComposer
    extends Composer<_$AppDatabase, $CacheLotesTable> {
  $$CacheLotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estado => $composableBuilder(
      column: $table.estado, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productoId => $composableBuilder(
      column: $table.productoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get cantidadEstimada => $composableBuilder(
      column: $table.cantidadEstimada,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fechaPrevista => $composableBuilder(
      column: $table.fechaPrevista, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get pesoBruto => $composableBuilder(
      column: $table.pesoBruto, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get pesoRecipiente => $composableBuilder(
      column: $table.pesoRecipiente,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get calidad => $composableBuilder(
      column: $table.calidad, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get precioKg => $composableBuilder(
      column: $table.precioKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get motivo => $composableBuilder(
      column: $table.motivo, builder: (column) => ColumnFilters(column));
}

class $$CacheLotesTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheLotesTable> {
  $$CacheLotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estado => $composableBuilder(
      column: $table.estado, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productoId => $composableBuilder(
      column: $table.productoId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get cantidadEstimada => $composableBuilder(
      column: $table.cantidadEstimada,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fechaPrevista => $composableBuilder(
      column: $table.fechaPrevista,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get pesoBruto => $composableBuilder(
      column: $table.pesoBruto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get pesoRecipiente => $composableBuilder(
      column: $table.pesoRecipiente,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get calidad => $composableBuilder(
      column: $table.calidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get precioKg => $composableBuilder(
      column: $table.precioKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get motivo => $composableBuilder(
      column: $table.motivo, builder: (column) => ColumnOrderings(column));
}

class $$CacheLotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheLotesTable> {
  $$CacheLotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get productoId => $composableBuilder(
      column: $table.productoId, builder: (column) => column);

  GeneratedColumn<double> get cantidadEstimada => $composableBuilder(
      column: $table.cantidadEstimada, builder: (column) => column);

  GeneratedColumn<String> get fechaPrevista => $composableBuilder(
      column: $table.fechaPrevista, builder: (column) => column);

  GeneratedColumn<double> get pesoBruto =>
      $composableBuilder(column: $table.pesoBruto, builder: (column) => column);

  GeneratedColumn<double> get pesoRecipiente => $composableBuilder(
      column: $table.pesoRecipiente, builder: (column) => column);

  GeneratedColumn<String> get calidad =>
      $composableBuilder(column: $table.calidad, builder: (column) => column);

  GeneratedColumn<double> get precioKg =>
      $composableBuilder(column: $table.precioKg, builder: (column) => column);

  GeneratedColumn<String> get motivo =>
      $composableBuilder(column: $table.motivo, builder: (column) => column);
}

class $$CacheLotesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CacheLotesTable,
    LoteRow,
    $$CacheLotesTableFilterComposer,
    $$CacheLotesTableOrderingComposer,
    $$CacheLotesTableAnnotationComposer,
    $$CacheLotesTableCreateCompanionBuilder,
    $$CacheLotesTableUpdateCompanionBuilder,
    (LoteRow, BaseReferences<_$AppDatabase, $CacheLotesTable, LoteRow>),
    LoteRow,
    PrefetchHooks Function()> {
  $$CacheLotesTableTableManager(_$AppDatabase db, $CacheLotesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheLotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheLotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheLotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> codigo = const Value.absent(),
            Value<String> estado = const Value.absent(),
            Value<String> productoId = const Value.absent(),
            Value<double> cantidadEstimada = const Value.absent(),
            Value<String> fechaPrevista = const Value.absent(),
            Value<double> pesoBruto = const Value.absent(),
            Value<double> pesoRecipiente = const Value.absent(),
            Value<String> calidad = const Value.absent(),
            Value<double> precioKg = const Value.absent(),
            Value<String> motivo = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheLotesCompanion(
            id: id,
            codigo: codigo,
            estado: estado,
            productoId: productoId,
            cantidadEstimada: cantidadEstimada,
            fechaPrevista: fechaPrevista,
            pesoBruto: pesoBruto,
            pesoRecipiente: pesoRecipiente,
            calidad: calidad,
            precioKg: precioKg,
            motivo: motivo,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String codigo,
            required String estado,
            required String productoId,
            required double cantidadEstimada,
            required String fechaPrevista,
            required double pesoBruto,
            required double pesoRecipiente,
            required String calidad,
            required double precioKg,
            required String motivo,
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheLotesCompanion.insert(
            id: id,
            codigo: codigo,
            estado: estado,
            productoId: productoId,
            cantidadEstimada: cantidadEstimada,
            fechaPrevista: fechaPrevista,
            pesoBruto: pesoBruto,
            pesoRecipiente: pesoRecipiente,
            calidad: calidad,
            precioKg: precioKg,
            motivo: motivo,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CacheLotesTable, LoteRow>(table),
                    BaseReferences<_$AppDatabase, $CacheLotesTable, LoteRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CacheLotesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CacheLotesTable,
    LoteRow,
    $$CacheLotesTableFilterComposer,
    $$CacheLotesTableOrderingComposer,
    $$CacheLotesTableAnnotationComposer,
    $$CacheLotesTableCreateCompanionBuilder,
    $$CacheLotesTableUpdateCompanionBuilder,
    (LoteRow, BaseReferences<_$AppDatabase, $CacheLotesTable, LoteRow>),
    LoteRow,
    PrefetchHooks Function()>;
typedef $$CacheEventosTableCreateCompanionBuilder = CacheEventosCompanion
    Function({
  required String id,
  required String loteId,
  required String anterior,
  required String nuevo,
  required String fecha,
  Value<int> rowid,
});
typedef $$CacheEventosTableUpdateCompanionBuilder = CacheEventosCompanion
    Function({
  Value<String> id,
  Value<String> loteId,
  Value<String> anterior,
  Value<String> nuevo,
  Value<String> fecha,
  Value<int> rowid,
});

class $$CacheEventosTableFilterComposer
    extends Composer<_$AppDatabase, $CacheEventosTable> {
  $$CacheEventosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get loteId => $composableBuilder(
      column: $table.loteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get anterior => $composableBuilder(
      column: $table.anterior, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nuevo => $composableBuilder(
      column: $table.nuevo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fecha => $composableBuilder(
      column: $table.fecha, builder: (column) => ColumnFilters(column));
}

class $$CacheEventosTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheEventosTable> {
  $$CacheEventosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get loteId => $composableBuilder(
      column: $table.loteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get anterior => $composableBuilder(
      column: $table.anterior, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nuevo => $composableBuilder(
      column: $table.nuevo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fecha => $composableBuilder(
      column: $table.fecha, builder: (column) => ColumnOrderings(column));
}

class $$CacheEventosTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheEventosTable> {
  $$CacheEventosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get loteId =>
      $composableBuilder(column: $table.loteId, builder: (column) => column);

  GeneratedColumn<String> get anterior =>
      $composableBuilder(column: $table.anterior, builder: (column) => column);

  GeneratedColumn<String> get nuevo =>
      $composableBuilder(column: $table.nuevo, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);
}

class $$CacheEventosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CacheEventosTable,
    EventoRow,
    $$CacheEventosTableFilterComposer,
    $$CacheEventosTableOrderingComposer,
    $$CacheEventosTableAnnotationComposer,
    $$CacheEventosTableCreateCompanionBuilder,
    $$CacheEventosTableUpdateCompanionBuilder,
    (EventoRow, BaseReferences<_$AppDatabase, $CacheEventosTable, EventoRow>),
    EventoRow,
    PrefetchHooks Function()> {
  $$CacheEventosTableTableManager(_$AppDatabase db, $CacheEventosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheEventosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheEventosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheEventosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> loteId = const Value.absent(),
            Value<String> anterior = const Value.absent(),
            Value<String> nuevo = const Value.absent(),
            Value<String> fecha = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheEventosCompanion(
            id: id,
            loteId: loteId,
            anterior: anterior,
            nuevo: nuevo,
            fecha: fecha,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String loteId,
            required String anterior,
            required String nuevo,
            required String fecha,
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheEventosCompanion.insert(
            id: id,
            loteId: loteId,
            anterior: anterior,
            nuevo: nuevo,
            fecha: fecha,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CacheEventosTable, EventoRow>(table),
                    BaseReferences<_$AppDatabase, $CacheEventosTable,
                        EventoRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CacheEventosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CacheEventosTable,
    EventoRow,
    $$CacheEventosTableFilterComposer,
    $$CacheEventosTableOrderingComposer,
    $$CacheEventosTableAnnotationComposer,
    $$CacheEventosTableCreateCompanionBuilder,
    $$CacheEventosTableUpdateCompanionBuilder,
    (EventoRow, BaseReferences<_$AppDatabase, $CacheEventosTable, EventoRow>),
    EventoRow,
    PrefetchHooks Function()>;
typedef $$CachePagosTableCreateCompanionBuilder = CachePagosCompanion Function({
  required String id,
  required double monto,
  required String fecha,
  required String nota,
  Value<int> rowid,
});
typedef $$CachePagosTableUpdateCompanionBuilder = CachePagosCompanion Function({
  Value<String> id,
  Value<double> monto,
  Value<String> fecha,
  Value<String> nota,
  Value<int> rowid,
});

class $$CachePagosTableFilterComposer
    extends Composer<_$AppDatabase, $CachePagosTable> {
  $$CachePagosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get monto => $composableBuilder(
      column: $table.monto, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fecha => $composableBuilder(
      column: $table.fecha, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nota => $composableBuilder(
      column: $table.nota, builder: (column) => ColumnFilters(column));
}

class $$CachePagosTableOrderingComposer
    extends Composer<_$AppDatabase, $CachePagosTable> {
  $$CachePagosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get monto => $composableBuilder(
      column: $table.monto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fecha => $composableBuilder(
      column: $table.fecha, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nota => $composableBuilder(
      column: $table.nota, builder: (column) => ColumnOrderings(column));
}

class $$CachePagosTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachePagosTable> {
  $$CachePagosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);
}

class $$CachePagosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachePagosTable,
    PagoRow,
    $$CachePagosTableFilterComposer,
    $$CachePagosTableOrderingComposer,
    $$CachePagosTableAnnotationComposer,
    $$CachePagosTableCreateCompanionBuilder,
    $$CachePagosTableUpdateCompanionBuilder,
    (PagoRow, BaseReferences<_$AppDatabase, $CachePagosTable, PagoRow>),
    PagoRow,
    PrefetchHooks Function()> {
  $$CachePagosTableTableManager(_$AppDatabase db, $CachePagosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachePagosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachePagosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachePagosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<double> monto = const Value.absent(),
            Value<String> fecha = const Value.absent(),
            Value<String> nota = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachePagosCompanion(
            id: id,
            monto: monto,
            fecha: fecha,
            nota: nota,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required double monto,
            required String fecha,
            required String nota,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachePagosCompanion.insert(
            id: id,
            monto: monto,
            fecha: fecha,
            nota: nota,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachePagosTable, PagoRow>(table),
                    BaseReferences<_$AppDatabase, $CachePagosTable, PagoRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachePagosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachePagosTable,
    PagoRow,
    $$CachePagosTableFilterComposer,
    $$CachePagosTableOrderingComposer,
    $$CachePagosTableAnnotationComposer,
    $$CachePagosTableCreateCompanionBuilder,
    $$CachePagosTableUpdateCompanionBuilder,
    (PagoRow, BaseReferences<_$AppDatabase, $CachePagosTable, PagoRow>),
    PagoRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CacheProductosTableTableManager get cacheProductos =>
      $$CacheProductosTableTableManager(_db, _db.cacheProductos);
  $$CacheLotesTableTableManager get cacheLotes =>
      $$CacheLotesTableTableManager(_db, _db.cacheLotes);
  $$CacheEventosTableTableManager get cacheEventos =>
      $$CacheEventosTableTableManager(_db, _db.cacheEventos);
  $$CachePagosTableTableManager get cachePagos =>
      $$CachePagosTableTableManager(_db, _db.cachePagos);
}
