// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $PessoasTable extends Pessoas with TableInfo<$PessoasTable, Pessoa> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PessoasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefoneMeta = const VerificationMeta(
    'telefone',
  );
  @override
  late final GeneratedColumn<String> telefone = GeneratedColumn<String>(
    'telefone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chavePixMeta = const VerificationMeta(
    'chavePix',
  );
  @override
  late final GeneratedColumn<String> chavePix = GeneratedColumn<String>(
    'chave_pix',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ehEuMeta = const VerificationMeta('ehEu');
  @override
  late final GeneratedColumn<bool> ehEu = GeneratedColumn<bool>(
    'eh_eu',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("eh_eu" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    telefone,
    chavePix,
    email,
    ativo,
    ehEu,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pessoas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pessoa> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('telefone')) {
      context.handle(
        _telefoneMeta,
        telefone.isAcceptableOrUnknown(data['telefone']!, _telefoneMeta),
      );
    }
    if (data.containsKey('chave_pix')) {
      context.handle(
        _chavePixMeta,
        chavePix.isAcceptableOrUnknown(data['chave_pix']!, _chavePixMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('eh_eu')) {
      context.handle(
        _ehEuMeta,
        ehEu.isAcceptableOrUnknown(data['eh_eu']!, _ehEuMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pessoa map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pessoa(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      telefone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefone'],
      ),
      chavePix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave_pix'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      ativo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativo'],
      )!,
      ehEu: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}eh_eu'],
      )!,
    );
  }

  @override
  $PessoasTable createAlias(String alias) {
    return $PessoasTable(attachedDatabase, alias);
  }
}

class Pessoa extends DataClass implements Insertable<Pessoa> {
  final int id;
  final String nome;
  final String? telefone;
  final String? chavePix;
  final String? email;
  final bool ativo;
  final bool ehEu;
  const Pessoa({
    required this.id,
    required this.nome,
    this.telefone,
    this.chavePix,
    this.email,
    required this.ativo,
    required this.ehEu,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || telefone != null) {
      map['telefone'] = Variable<String>(telefone);
    }
    if (!nullToAbsent || chavePix != null) {
      map['chave_pix'] = Variable<String>(chavePix);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['ativo'] = Variable<bool>(ativo);
    map['eh_eu'] = Variable<bool>(ehEu);
    return map;
  }

  PessoasCompanion toCompanion(bool nullToAbsent) {
    return PessoasCompanion(
      id: Value(id),
      nome: Value(nome),
      telefone: telefone == null && nullToAbsent
          ? const Value.absent()
          : Value(telefone),
      chavePix: chavePix == null && nullToAbsent
          ? const Value.absent()
          : Value(chavePix),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      ativo: Value(ativo),
      ehEu: Value(ehEu),
    );
  }

  factory Pessoa.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pessoa(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      telefone: serializer.fromJson<String?>(json['telefone']),
      chavePix: serializer.fromJson<String?>(json['chavePix']),
      email: serializer.fromJson<String?>(json['email']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      ehEu: serializer.fromJson<bool>(json['ehEu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'telefone': serializer.toJson<String?>(telefone),
      'chavePix': serializer.toJson<String?>(chavePix),
      'email': serializer.toJson<String?>(email),
      'ativo': serializer.toJson<bool>(ativo),
      'ehEu': serializer.toJson<bool>(ehEu),
    };
  }

  Pessoa copyWith({
    int? id,
    String? nome,
    Value<String?> telefone = const Value.absent(),
    Value<String?> chavePix = const Value.absent(),
    Value<String?> email = const Value.absent(),
    bool? ativo,
    bool? ehEu,
  }) => Pessoa(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    telefone: telefone.present ? telefone.value : this.telefone,
    chavePix: chavePix.present ? chavePix.value : this.chavePix,
    email: email.present ? email.value : this.email,
    ativo: ativo ?? this.ativo,
    ehEu: ehEu ?? this.ehEu,
  );
  Pessoa copyWithCompanion(PessoasCompanion data) {
    return Pessoa(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      telefone: data.telefone.present ? data.telefone.value : this.telefone,
      chavePix: data.chavePix.present ? data.chavePix.value : this.chavePix,
      email: data.email.present ? data.email.value : this.email,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      ehEu: data.ehEu.present ? data.ehEu.value : this.ehEu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pessoa(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('chavePix: $chavePix, ')
          ..write('email: $email, ')
          ..write('ativo: $ativo, ')
          ..write('ehEu: $ehEu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nome, telefone, chavePix, email, ativo, ehEu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pessoa &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.telefone == this.telefone &&
          other.chavePix == this.chavePix &&
          other.email == this.email &&
          other.ativo == this.ativo &&
          other.ehEu == this.ehEu);
}

class PessoasCompanion extends UpdateCompanion<Pessoa> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> telefone;
  final Value<String?> chavePix;
  final Value<String?> email;
  final Value<bool> ativo;
  final Value<bool> ehEu;
  const PessoasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.telefone = const Value.absent(),
    this.chavePix = const Value.absent(),
    this.email = const Value.absent(),
    this.ativo = const Value.absent(),
    this.ehEu = const Value.absent(),
  });
  PessoasCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.telefone = const Value.absent(),
    this.chavePix = const Value.absent(),
    this.email = const Value.absent(),
    this.ativo = const Value.absent(),
    this.ehEu = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Pessoa> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? telefone,
    Expression<String>? chavePix,
    Expression<String>? email,
    Expression<bool>? ativo,
    Expression<bool>? ehEu,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (telefone != null) 'telefone': telefone,
      if (chavePix != null) 'chave_pix': chavePix,
      if (email != null) 'email': email,
      if (ativo != null) 'ativo': ativo,
      if (ehEu != null) 'eh_eu': ehEu,
    });
  }

  PessoasCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String?>? telefone,
    Value<String?>? chavePix,
    Value<String?>? email,
    Value<bool>? ativo,
    Value<bool>? ehEu,
  }) {
    return PessoasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      telefone: telefone ?? this.telefone,
      chavePix: chavePix ?? this.chavePix,
      email: email ?? this.email,
      ativo: ativo ?? this.ativo,
      ehEu: ehEu ?? this.ehEu,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (telefone.present) {
      map['telefone'] = Variable<String>(telefone.value);
    }
    if (chavePix.present) {
      map['chave_pix'] = Variable<String>(chavePix.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (ehEu.present) {
      map['eh_eu'] = Variable<bool>(ehEu.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PessoasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('chavePix: $chavePix, ')
          ..write('email: $email, ')
          ..write('ativo: $ativo, ')
          ..write('ehEu: $ehEu')
          ..write(')'))
        .toString();
  }
}

class $RecorrenciasTable extends Recorrencias
    with TableInfo<$RecorrenciasTable, Recorrencia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecorrenciasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaVencimentoMeta = const VerificationMeta(
    'diaVencimento',
  );
  @override
  late final GeneratedColumn<int> diaVencimento = GeneratedColumn<int>(
    'dia_vencimento',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorEstimadoMeta = const VerificationMeta(
    'valorEstimado',
  );
  @override
  late final GeneratedColumn<int> valorEstimado = GeneratedColumn<int>(
    'valor_estimado',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _responsavelIdMeta = const VerificationMeta(
    'responsavelId',
  );
  @override
  late final GeneratedColumn<int> responsavelId = GeneratedColumn<int>(
    'responsavel_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuemArca, String> quemArca =
      GeneratedColumn<String>(
        'quem_arca',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<QuemArca>($RecorrenciasTable.$converterquemArca);
  static const VerificationMeta _ativaMeta = const VerificationMeta('ativa');
  @override
  late final GeneratedColumn<bool> ativa = GeneratedColumn<bool>(
    'ativa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativa" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ultimaCompetenciaMeta = const VerificationMeta(
    'ultimaCompetencia',
  );
  @override
  late final GeneratedColumn<String> ultimaCompetencia =
      GeneratedColumn<String>(
        'ultima_competencia',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Frequencia, String> frequencia =
      GeneratedColumn<String>(
        'frequencia',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('mensal'),
      ).withConverter<Frequencia>($RecorrenciasTable.$converterfrequencia);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    diaVencimento,
    valorEstimado,
    responsavelId,
    quemArca,
    ativa,
    ultimaCompetencia,
    frequencia,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recorrencias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recorrencia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('dia_vencimento')) {
      context.handle(
        _diaVencimentoMeta,
        diaVencimento.isAcceptableOrUnknown(
          data['dia_vencimento']!,
          _diaVencimentoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diaVencimentoMeta);
    }
    if (data.containsKey('valor_estimado')) {
      context.handle(
        _valorEstimadoMeta,
        valorEstimado.isAcceptableOrUnknown(
          data['valor_estimado']!,
          _valorEstimadoMeta,
        ),
      );
    }
    if (data.containsKey('responsavel_id')) {
      context.handle(
        _responsavelIdMeta,
        responsavelId.isAcceptableOrUnknown(
          data['responsavel_id']!,
          _responsavelIdMeta,
        ),
      );
    }
    if (data.containsKey('ativa')) {
      context.handle(
        _ativaMeta,
        ativa.isAcceptableOrUnknown(data['ativa']!, _ativaMeta),
      );
    }
    if (data.containsKey('ultima_competencia')) {
      context.handle(
        _ultimaCompetenciaMeta,
        ultimaCompetencia.isAcceptableOrUnknown(
          data['ultima_competencia']!,
          _ultimaCompetenciaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ultimaCompetenciaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recorrencia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recorrencia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      diaVencimento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_vencimento'],
      )!,
      valorEstimado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_estimado'],
      ),
      responsavelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}responsavel_id'],
      ),
      quemArca: $RecorrenciasTable.$converterquemArca.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}quem_arca'],
        )!,
      ),
      ativa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativa'],
      )!,
      ultimaCompetencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultima_competencia'],
      )!,
      frequencia: $RecorrenciasTable.$converterfrequencia.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}frequencia'],
        )!,
      ),
    );
  }

  @override
  $RecorrenciasTable createAlias(String alias) {
    return $RecorrenciasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<QuemArca, String, String> $converterquemArca =
      const EnumNameConverter<QuemArca>(QuemArca.values);
  static JsonTypeConverter2<Frequencia, String, String> $converterfrequencia =
      const EnumNameConverter<Frequencia>(Frequencia.values);
}

class Recorrencia extends DataClass implements Insertable<Recorrencia> {
  final int id;
  final String nome;
  final int diaVencimento;
  final int? valorEstimado;
  final int? responsavelId;
  final QuemArca quemArca;
  final bool ativa;
  final String ultimaCompetencia;
  final Frequencia frequencia;
  const Recorrencia({
    required this.id,
    required this.nome,
    required this.diaVencimento,
    this.valorEstimado,
    this.responsavelId,
    required this.quemArca,
    required this.ativa,
    required this.ultimaCompetencia,
    required this.frequencia,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['dia_vencimento'] = Variable<int>(diaVencimento);
    if (!nullToAbsent || valorEstimado != null) {
      map['valor_estimado'] = Variable<int>(valorEstimado);
    }
    if (!nullToAbsent || responsavelId != null) {
      map['responsavel_id'] = Variable<int>(responsavelId);
    }
    {
      map['quem_arca'] = Variable<String>(
        $RecorrenciasTable.$converterquemArca.toSql(quemArca),
      );
    }
    map['ativa'] = Variable<bool>(ativa);
    map['ultima_competencia'] = Variable<String>(ultimaCompetencia);
    {
      map['frequencia'] = Variable<String>(
        $RecorrenciasTable.$converterfrequencia.toSql(frequencia),
      );
    }
    return map;
  }

  RecorrenciasCompanion toCompanion(bool nullToAbsent) {
    return RecorrenciasCompanion(
      id: Value(id),
      nome: Value(nome),
      diaVencimento: Value(diaVencimento),
      valorEstimado: valorEstimado == null && nullToAbsent
          ? const Value.absent()
          : Value(valorEstimado),
      responsavelId: responsavelId == null && nullToAbsent
          ? const Value.absent()
          : Value(responsavelId),
      quemArca: Value(quemArca),
      ativa: Value(ativa),
      ultimaCompetencia: Value(ultimaCompetencia),
      frequencia: Value(frequencia),
    );
  }

  factory Recorrencia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recorrencia(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      diaVencimento: serializer.fromJson<int>(json['diaVencimento']),
      valorEstimado: serializer.fromJson<int?>(json['valorEstimado']),
      responsavelId: serializer.fromJson<int?>(json['responsavelId']),
      quemArca: $RecorrenciasTable.$converterquemArca.fromJson(
        serializer.fromJson<String>(json['quemArca']),
      ),
      ativa: serializer.fromJson<bool>(json['ativa']),
      ultimaCompetencia: serializer.fromJson<String>(json['ultimaCompetencia']),
      frequencia: $RecorrenciasTable.$converterfrequencia.fromJson(
        serializer.fromJson<String>(json['frequencia']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'diaVencimento': serializer.toJson<int>(diaVencimento),
      'valorEstimado': serializer.toJson<int?>(valorEstimado),
      'responsavelId': serializer.toJson<int?>(responsavelId),
      'quemArca': serializer.toJson<String>(
        $RecorrenciasTable.$converterquemArca.toJson(quemArca),
      ),
      'ativa': serializer.toJson<bool>(ativa),
      'ultimaCompetencia': serializer.toJson<String>(ultimaCompetencia),
      'frequencia': serializer.toJson<String>(
        $RecorrenciasTable.$converterfrequencia.toJson(frequencia),
      ),
    };
  }

  Recorrencia copyWith({
    int? id,
    String? nome,
    int? diaVencimento,
    Value<int?> valorEstimado = const Value.absent(),
    Value<int?> responsavelId = const Value.absent(),
    QuemArca? quemArca,
    bool? ativa,
    String? ultimaCompetencia,
    Frequencia? frequencia,
  }) => Recorrencia(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    diaVencimento: diaVencimento ?? this.diaVencimento,
    valorEstimado: valorEstimado.present
        ? valorEstimado.value
        : this.valorEstimado,
    responsavelId: responsavelId.present
        ? responsavelId.value
        : this.responsavelId,
    quemArca: quemArca ?? this.quemArca,
    ativa: ativa ?? this.ativa,
    ultimaCompetencia: ultimaCompetencia ?? this.ultimaCompetencia,
    frequencia: frequencia ?? this.frequencia,
  );
  Recorrencia copyWithCompanion(RecorrenciasCompanion data) {
    return Recorrencia(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      diaVencimento: data.diaVencimento.present
          ? data.diaVencimento.value
          : this.diaVencimento,
      valorEstimado: data.valorEstimado.present
          ? data.valorEstimado.value
          : this.valorEstimado,
      responsavelId: data.responsavelId.present
          ? data.responsavelId.value
          : this.responsavelId,
      quemArca: data.quemArca.present ? data.quemArca.value : this.quemArca,
      ativa: data.ativa.present ? data.ativa.value : this.ativa,
      ultimaCompetencia: data.ultimaCompetencia.present
          ? data.ultimaCompetencia.value
          : this.ultimaCompetencia,
      frequencia: data.frequencia.present
          ? data.frequencia.value
          : this.frequencia,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recorrencia(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('diaVencimento: $diaVencimento, ')
          ..write('valorEstimado: $valorEstimado, ')
          ..write('responsavelId: $responsavelId, ')
          ..write('quemArca: $quemArca, ')
          ..write('ativa: $ativa, ')
          ..write('ultimaCompetencia: $ultimaCompetencia, ')
          ..write('frequencia: $frequencia')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    diaVencimento,
    valorEstimado,
    responsavelId,
    quemArca,
    ativa,
    ultimaCompetencia,
    frequencia,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recorrencia &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.diaVencimento == this.diaVencimento &&
          other.valorEstimado == this.valorEstimado &&
          other.responsavelId == this.responsavelId &&
          other.quemArca == this.quemArca &&
          other.ativa == this.ativa &&
          other.ultimaCompetencia == this.ultimaCompetencia &&
          other.frequencia == this.frequencia);
}

class RecorrenciasCompanion extends UpdateCompanion<Recorrencia> {
  final Value<int> id;
  final Value<String> nome;
  final Value<int> diaVencimento;
  final Value<int?> valorEstimado;
  final Value<int?> responsavelId;
  final Value<QuemArca> quemArca;
  final Value<bool> ativa;
  final Value<String> ultimaCompetencia;
  final Value<Frequencia> frequencia;
  const RecorrenciasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.diaVencimento = const Value.absent(),
    this.valorEstimado = const Value.absent(),
    this.responsavelId = const Value.absent(),
    this.quemArca = const Value.absent(),
    this.ativa = const Value.absent(),
    this.ultimaCompetencia = const Value.absent(),
    this.frequencia = const Value.absent(),
  });
  RecorrenciasCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required int diaVencimento,
    this.valorEstimado = const Value.absent(),
    this.responsavelId = const Value.absent(),
    required QuemArca quemArca,
    this.ativa = const Value.absent(),
    required String ultimaCompetencia,
    this.frequencia = const Value.absent(),
  }) : nome = Value(nome),
       diaVencimento = Value(diaVencimento),
       quemArca = Value(quemArca),
       ultimaCompetencia = Value(ultimaCompetencia);
  static Insertable<Recorrencia> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<int>? diaVencimento,
    Expression<int>? valorEstimado,
    Expression<int>? responsavelId,
    Expression<String>? quemArca,
    Expression<bool>? ativa,
    Expression<String>? ultimaCompetencia,
    Expression<String>? frequencia,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (diaVencimento != null) 'dia_vencimento': diaVencimento,
      if (valorEstimado != null) 'valor_estimado': valorEstimado,
      if (responsavelId != null) 'responsavel_id': responsavelId,
      if (quemArca != null) 'quem_arca': quemArca,
      if (ativa != null) 'ativa': ativa,
      if (ultimaCompetencia != null) 'ultima_competencia': ultimaCompetencia,
      if (frequencia != null) 'frequencia': frequencia,
    });
  }

  RecorrenciasCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<int>? diaVencimento,
    Value<int?>? valorEstimado,
    Value<int?>? responsavelId,
    Value<QuemArca>? quemArca,
    Value<bool>? ativa,
    Value<String>? ultimaCompetencia,
    Value<Frequencia>? frequencia,
  }) {
    return RecorrenciasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      diaVencimento: diaVencimento ?? this.diaVencimento,
      valorEstimado: valorEstimado ?? this.valorEstimado,
      responsavelId: responsavelId ?? this.responsavelId,
      quemArca: quemArca ?? this.quemArca,
      ativa: ativa ?? this.ativa,
      ultimaCompetencia: ultimaCompetencia ?? this.ultimaCompetencia,
      frequencia: frequencia ?? this.frequencia,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (diaVencimento.present) {
      map['dia_vencimento'] = Variable<int>(diaVencimento.value);
    }
    if (valorEstimado.present) {
      map['valor_estimado'] = Variable<int>(valorEstimado.value);
    }
    if (responsavelId.present) {
      map['responsavel_id'] = Variable<int>(responsavelId.value);
    }
    if (quemArca.present) {
      map['quem_arca'] = Variable<String>(
        $RecorrenciasTable.$converterquemArca.toSql(quemArca.value),
      );
    }
    if (ativa.present) {
      map['ativa'] = Variable<bool>(ativa.value);
    }
    if (ultimaCompetencia.present) {
      map['ultima_competencia'] = Variable<String>(ultimaCompetencia.value);
    }
    if (frequencia.present) {
      map['frequencia'] = Variable<String>(
        $RecorrenciasTable.$converterfrequencia.toSql(frequencia.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecorrenciasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('diaVencimento: $diaVencimento, ')
          ..write('valorEstimado: $valorEstimado, ')
          ..write('responsavelId: $responsavelId, ')
          ..write('quemArca: $quemArca, ')
          ..write('ativa: $ativa, ')
          ..write('ultimaCompetencia: $ultimaCompetencia, ')
          ..write('frequencia: $frequencia')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _limiteMensalMeta = const VerificationMeta(
    'limiteMensal',
  );
  @override
  late final GeneratedColumn<int> limiteMensal = GeneratedColumn<int>(
    'limite_mensal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corMeta = const VerificationMeta('cor');
  @override
  late final GeneratedColumn<int> cor = GeneratedColumn<int>(
    'cor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nome, limiteMensal, cor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('limite_mensal')) {
      context.handle(
        _limiteMensalMeta,
        limiteMensal.isAcceptableOrUnknown(
          data['limite_mensal']!,
          _limiteMensalMeta,
        ),
      );
    }
    if (data.containsKey('cor')) {
      context.handle(
        _corMeta,
        cor.isAcceptableOrUnknown(data['cor']!, _corMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      limiteMensal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limite_mensal'],
      ),
      cor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cor'],
      ),
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final int id;
  final String nome;
  final int? limiteMensal;
  final int? cor;
  const Categoria({
    required this.id,
    required this.nome,
    this.limiteMensal,
    this.cor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || limiteMensal != null) {
      map['limite_mensal'] = Variable<int>(limiteMensal);
    }
    if (!nullToAbsent || cor != null) {
      map['cor'] = Variable<int>(cor);
    }
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nome: Value(nome),
      limiteMensal: limiteMensal == null && nullToAbsent
          ? const Value.absent()
          : Value(limiteMensal),
      cor: cor == null && nullToAbsent ? const Value.absent() : Value(cor),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      limiteMensal: serializer.fromJson<int?>(json['limiteMensal']),
      cor: serializer.fromJson<int?>(json['cor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'limiteMensal': serializer.toJson<int?>(limiteMensal),
      'cor': serializer.toJson<int?>(cor),
    };
  }

  Categoria copyWith({
    int? id,
    String? nome,
    Value<int?> limiteMensal = const Value.absent(),
    Value<int?> cor = const Value.absent(),
  }) => Categoria(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    limiteMensal: limiteMensal.present ? limiteMensal.value : this.limiteMensal,
    cor: cor.present ? cor.value : this.cor,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      limiteMensal: data.limiteMensal.present
          ? data.limiteMensal.value
          : this.limiteMensal,
      cor: data.cor.present ? data.cor.value : this.cor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('limiteMensal: $limiteMensal, ')
          ..write('cor: $cor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, limiteMensal, cor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.limiteMensal == this.limiteMensal &&
          other.cor == this.cor);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<int> id;
  final Value<String> nome;
  final Value<int?> limiteMensal;
  final Value<int?> cor;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.limiteMensal = const Value.absent(),
    this.cor = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.limiteMensal = const Value.absent(),
    this.cor = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Categoria> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<int>? limiteMensal,
    Expression<int>? cor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (limiteMensal != null) 'limite_mensal': limiteMensal,
      if (cor != null) 'cor': cor,
    });
  }

  CategoriasCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<int?>? limiteMensal,
    Value<int?>? cor,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      limiteMensal: limiteMensal ?? this.limiteMensal,
      cor: cor ?? this.cor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (limiteMensal.present) {
      map['limite_mensal'] = Variable<int>(limiteMensal.value);
    }
    if (cor.present) {
      map['cor'] = Variable<int>(cor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('limiteMensal: $limiteMensal, ')
          ..write('cor: $cor')
          ..write(')'))
        .toString();
  }
}

class $ContasBancariasTable extends ContasBancarias
    with TableInfo<$ContasBancariasTable, ContaBancaria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContasBancariasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bancoMeta = const VerificationMeta('banco');
  @override
  late final GeneratedColumn<String> banco = GeneratedColumn<String>(
    'banco',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _agenciaMeta = const VerificationMeta(
    'agencia',
  );
  @override
  late final GeneratedColumn<String> agencia = GeneratedColumn<String>(
    'agencia',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corMeta = const VerificationMeta('cor');
  @override
  late final GeneratedColumn<int> cor = GeneratedColumn<int>(
    'cor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('corrente'),
  );
  static const VerificationMeta _empresaMeta = const VerificationMeta(
    'empresa',
  );
  @override
  late final GeneratedColumn<bool> empresa = GeneratedColumn<bool>(
    'empresa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("empresa" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _documentoMeta = const VerificationMeta(
    'documento',
  );
  @override
  late final GeneratedColumn<String> documento = GeneratedColumn<String>(
    'documento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saldoInicialMeta = const VerificationMeta(
    'saldoInicial',
  );
  @override
  late final GeneratedColumn<int> saldoInicial = GeneratedColumn<int>(
    'saldo_inicial',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _principalMeta = const VerificationMeta(
    'principal',
  );
  @override
  late final GeneratedColumn<bool> principal = GeneratedColumn<bool>(
    'principal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("principal" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pessoaIdMeta = const VerificationMeta(
    'pessoaId',
  );
  @override
  late final GeneratedColumn<int> pessoaId = GeneratedColumn<int>(
    'pessoa_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    banco,
    agencia,
    numero,
    cor,
    tipo,
    empresa,
    documento,
    saldoInicial,
    principal,
    pessoaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contas_bancarias';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContaBancaria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('banco')) {
      context.handle(
        _bancoMeta,
        banco.isAcceptableOrUnknown(data['banco']!, _bancoMeta),
      );
    }
    if (data.containsKey('agencia')) {
      context.handle(
        _agenciaMeta,
        agencia.isAcceptableOrUnknown(data['agencia']!, _agenciaMeta),
      );
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    }
    if (data.containsKey('cor')) {
      context.handle(
        _corMeta,
        cor.isAcceptableOrUnknown(data['cor']!, _corMeta),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    }
    if (data.containsKey('empresa')) {
      context.handle(
        _empresaMeta,
        empresa.isAcceptableOrUnknown(data['empresa']!, _empresaMeta),
      );
    }
    if (data.containsKey('documento')) {
      context.handle(
        _documentoMeta,
        documento.isAcceptableOrUnknown(data['documento']!, _documentoMeta),
      );
    }
    if (data.containsKey('saldo_inicial')) {
      context.handle(
        _saldoInicialMeta,
        saldoInicial.isAcceptableOrUnknown(
          data['saldo_inicial']!,
          _saldoInicialMeta,
        ),
      );
    }
    if (data.containsKey('principal')) {
      context.handle(
        _principalMeta,
        principal.isAcceptableOrUnknown(data['principal']!, _principalMeta),
      );
    }
    if (data.containsKey('pessoa_id')) {
      context.handle(
        _pessoaIdMeta,
        pessoaId.isAcceptableOrUnknown(data['pessoa_id']!, _pessoaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContaBancaria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContaBancaria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      banco: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banco'],
      ),
      agencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agencia'],
      ),
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      ),
      cor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cor'],
      ),
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      empresa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}empresa'],
      )!,
      documento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}documento'],
      ),
      saldoInicial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo_inicial'],
      ),
      principal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}principal'],
      )!,
      pessoaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pessoa_id'],
      ),
    );
  }

  @override
  $ContasBancariasTable createAlias(String alias) {
    return $ContasBancariasTable(attachedDatabase, alias);
  }
}

class ContaBancaria extends DataClass implements Insertable<ContaBancaria> {
  final int id;
  final String nome;
  final String? banco;
  final String? agencia;
  final String? numero;
  final int? cor;
  final String tipo;
  final bool empresa;
  final String? documento;
  final int? saldoInicial;

  /// A conta que o app sugere quando não há outro palpite: reembolso, reserva,
  /// conta nova a pagar. Só uma conta minha é principal por vez.
  final bool principal;
  final int? pessoaId;
  const ContaBancaria({
    required this.id,
    required this.nome,
    this.banco,
    this.agencia,
    this.numero,
    this.cor,
    required this.tipo,
    required this.empresa,
    this.documento,
    this.saldoInicial,
    required this.principal,
    this.pessoaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || banco != null) {
      map['banco'] = Variable<String>(banco);
    }
    if (!nullToAbsent || agencia != null) {
      map['agencia'] = Variable<String>(agencia);
    }
    if (!nullToAbsent || numero != null) {
      map['numero'] = Variable<String>(numero);
    }
    if (!nullToAbsent || cor != null) {
      map['cor'] = Variable<int>(cor);
    }
    map['tipo'] = Variable<String>(tipo);
    map['empresa'] = Variable<bool>(empresa);
    if (!nullToAbsent || documento != null) {
      map['documento'] = Variable<String>(documento);
    }
    if (!nullToAbsent || saldoInicial != null) {
      map['saldo_inicial'] = Variable<int>(saldoInicial);
    }
    map['principal'] = Variable<bool>(principal);
    if (!nullToAbsent || pessoaId != null) {
      map['pessoa_id'] = Variable<int>(pessoaId);
    }
    return map;
  }

  ContasBancariasCompanion toCompanion(bool nullToAbsent) {
    return ContasBancariasCompanion(
      id: Value(id),
      nome: Value(nome),
      banco: banco == null && nullToAbsent
          ? const Value.absent()
          : Value(banco),
      agencia: agencia == null && nullToAbsent
          ? const Value.absent()
          : Value(agencia),
      numero: numero == null && nullToAbsent
          ? const Value.absent()
          : Value(numero),
      cor: cor == null && nullToAbsent ? const Value.absent() : Value(cor),
      tipo: Value(tipo),
      empresa: Value(empresa),
      documento: documento == null && nullToAbsent
          ? const Value.absent()
          : Value(documento),
      saldoInicial: saldoInicial == null && nullToAbsent
          ? const Value.absent()
          : Value(saldoInicial),
      principal: Value(principal),
      pessoaId: pessoaId == null && nullToAbsent
          ? const Value.absent()
          : Value(pessoaId),
    );
  }

  factory ContaBancaria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContaBancaria(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      banco: serializer.fromJson<String?>(json['banco']),
      agencia: serializer.fromJson<String?>(json['agencia']),
      numero: serializer.fromJson<String?>(json['numero']),
      cor: serializer.fromJson<int?>(json['cor']),
      tipo: serializer.fromJson<String>(json['tipo']),
      empresa: serializer.fromJson<bool>(json['empresa']),
      documento: serializer.fromJson<String?>(json['documento']),
      saldoInicial: serializer.fromJson<int?>(json['saldoInicial']),
      principal: serializer.fromJson<bool>(json['principal']),
      pessoaId: serializer.fromJson<int?>(json['pessoaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'banco': serializer.toJson<String?>(banco),
      'agencia': serializer.toJson<String?>(agencia),
      'numero': serializer.toJson<String?>(numero),
      'cor': serializer.toJson<int?>(cor),
      'tipo': serializer.toJson<String>(tipo),
      'empresa': serializer.toJson<bool>(empresa),
      'documento': serializer.toJson<String?>(documento),
      'saldoInicial': serializer.toJson<int?>(saldoInicial),
      'principal': serializer.toJson<bool>(principal),
      'pessoaId': serializer.toJson<int?>(pessoaId),
    };
  }

  ContaBancaria copyWith({
    int? id,
    String? nome,
    Value<String?> banco = const Value.absent(),
    Value<String?> agencia = const Value.absent(),
    Value<String?> numero = const Value.absent(),
    Value<int?> cor = const Value.absent(),
    String? tipo,
    bool? empresa,
    Value<String?> documento = const Value.absent(),
    Value<int?> saldoInicial = const Value.absent(),
    bool? principal,
    Value<int?> pessoaId = const Value.absent(),
  }) => ContaBancaria(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    banco: banco.present ? banco.value : this.banco,
    agencia: agencia.present ? agencia.value : this.agencia,
    numero: numero.present ? numero.value : this.numero,
    cor: cor.present ? cor.value : this.cor,
    tipo: tipo ?? this.tipo,
    empresa: empresa ?? this.empresa,
    documento: documento.present ? documento.value : this.documento,
    saldoInicial: saldoInicial.present ? saldoInicial.value : this.saldoInicial,
    principal: principal ?? this.principal,
    pessoaId: pessoaId.present ? pessoaId.value : this.pessoaId,
  );
  ContaBancaria copyWithCompanion(ContasBancariasCompanion data) {
    return ContaBancaria(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      banco: data.banco.present ? data.banco.value : this.banco,
      agencia: data.agencia.present ? data.agencia.value : this.agencia,
      numero: data.numero.present ? data.numero.value : this.numero,
      cor: data.cor.present ? data.cor.value : this.cor,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      empresa: data.empresa.present ? data.empresa.value : this.empresa,
      documento: data.documento.present ? data.documento.value : this.documento,
      saldoInicial: data.saldoInicial.present
          ? data.saldoInicial.value
          : this.saldoInicial,
      principal: data.principal.present ? data.principal.value : this.principal,
      pessoaId: data.pessoaId.present ? data.pessoaId.value : this.pessoaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContaBancaria(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('banco: $banco, ')
          ..write('agencia: $agencia, ')
          ..write('numero: $numero, ')
          ..write('cor: $cor, ')
          ..write('tipo: $tipo, ')
          ..write('empresa: $empresa, ')
          ..write('documento: $documento, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('principal: $principal, ')
          ..write('pessoaId: $pessoaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    banco,
    agencia,
    numero,
    cor,
    tipo,
    empresa,
    documento,
    saldoInicial,
    principal,
    pessoaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContaBancaria &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.banco == this.banco &&
          other.agencia == this.agencia &&
          other.numero == this.numero &&
          other.cor == this.cor &&
          other.tipo == this.tipo &&
          other.empresa == this.empresa &&
          other.documento == this.documento &&
          other.saldoInicial == this.saldoInicial &&
          other.principal == this.principal &&
          other.pessoaId == this.pessoaId);
}

class ContasBancariasCompanion extends UpdateCompanion<ContaBancaria> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> banco;
  final Value<String?> agencia;
  final Value<String?> numero;
  final Value<int?> cor;
  final Value<String> tipo;
  final Value<bool> empresa;
  final Value<String?> documento;
  final Value<int?> saldoInicial;
  final Value<bool> principal;
  final Value<int?> pessoaId;
  const ContasBancariasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.banco = const Value.absent(),
    this.agencia = const Value.absent(),
    this.numero = const Value.absent(),
    this.cor = const Value.absent(),
    this.tipo = const Value.absent(),
    this.empresa = const Value.absent(),
    this.documento = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.principal = const Value.absent(),
    this.pessoaId = const Value.absent(),
  });
  ContasBancariasCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.banco = const Value.absent(),
    this.agencia = const Value.absent(),
    this.numero = const Value.absent(),
    this.cor = const Value.absent(),
    this.tipo = const Value.absent(),
    this.empresa = const Value.absent(),
    this.documento = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.principal = const Value.absent(),
    this.pessoaId = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<ContaBancaria> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? banco,
    Expression<String>? agencia,
    Expression<String>? numero,
    Expression<int>? cor,
    Expression<String>? tipo,
    Expression<bool>? empresa,
    Expression<String>? documento,
    Expression<int>? saldoInicial,
    Expression<bool>? principal,
    Expression<int>? pessoaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (banco != null) 'banco': banco,
      if (agencia != null) 'agencia': agencia,
      if (numero != null) 'numero': numero,
      if (cor != null) 'cor': cor,
      if (tipo != null) 'tipo': tipo,
      if (empresa != null) 'empresa': empresa,
      if (documento != null) 'documento': documento,
      if (saldoInicial != null) 'saldo_inicial': saldoInicial,
      if (principal != null) 'principal': principal,
      if (pessoaId != null) 'pessoa_id': pessoaId,
    });
  }

  ContasBancariasCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String?>? banco,
    Value<String?>? agencia,
    Value<String?>? numero,
    Value<int?>? cor,
    Value<String>? tipo,
    Value<bool>? empresa,
    Value<String?>? documento,
    Value<int?>? saldoInicial,
    Value<bool>? principal,
    Value<int?>? pessoaId,
  }) {
    return ContasBancariasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      banco: banco ?? this.banco,
      agencia: agencia ?? this.agencia,
      numero: numero ?? this.numero,
      cor: cor ?? this.cor,
      tipo: tipo ?? this.tipo,
      empresa: empresa ?? this.empresa,
      documento: documento ?? this.documento,
      saldoInicial: saldoInicial ?? this.saldoInicial,
      principal: principal ?? this.principal,
      pessoaId: pessoaId ?? this.pessoaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (banco.present) {
      map['banco'] = Variable<String>(banco.value);
    }
    if (agencia.present) {
      map['agencia'] = Variable<String>(agencia.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (cor.present) {
      map['cor'] = Variable<int>(cor.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (empresa.present) {
      map['empresa'] = Variable<bool>(empresa.value);
    }
    if (documento.present) {
      map['documento'] = Variable<String>(documento.value);
    }
    if (saldoInicial.present) {
      map['saldo_inicial'] = Variable<int>(saldoInicial.value);
    }
    if (principal.present) {
      map['principal'] = Variable<bool>(principal.value);
    }
    if (pessoaId.present) {
      map['pessoa_id'] = Variable<int>(pessoaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContasBancariasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('banco: $banco, ')
          ..write('agencia: $agencia, ')
          ..write('numero: $numero, ')
          ..write('cor: $cor, ')
          ..write('tipo: $tipo, ')
          ..write('empresa: $empresa, ')
          ..write('documento: $documento, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('principal: $principal, ')
          ..write('pessoaId: $pessoaId')
          ..write(')'))
        .toString();
  }
}

class $CartoesDeCreditoTable extends CartoesDeCredito
    with TableInfo<$CartoesDeCreditoTable, CartaoDeCredito> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartoesDeCreditoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechamentoMeta = const VerificationMeta(
    'fechamento',
  );
  @override
  late final GeneratedColumn<int> fechamento = GeneratedColumn<int>(
    'fechamento',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vencimentoMeta = const VerificationMeta(
    'vencimento',
  );
  @override
  late final GeneratedColumn<int> vencimento = GeneratedColumn<int>(
    'vencimento',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _corMeta = const VerificationMeta('cor');
  @override
  late final GeneratedColumn<int> cor = GeneratedColumn<int>(
    'cor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _limiteMeta = const VerificationMeta('limite');
  @override
  late final GeneratedColumn<int> limite = GeneratedColumn<int>(
    'limite',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _pessoaIdMeta = const VerificationMeta(
    'pessoaId',
  );
  @override
  late final GeneratedColumn<int> pessoaId = GeneratedColumn<int>(
    'pessoa_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    fechamento,
    vencimento,
    cor,
    limite,
    contaId,
    pessoaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cartoes_de_credito';
  @override
  VerificationContext validateIntegrity(
    Insertable<CartaoDeCredito> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('fechamento')) {
      context.handle(
        _fechamentoMeta,
        fechamento.isAcceptableOrUnknown(data['fechamento']!, _fechamentoMeta),
      );
    } else if (isInserting) {
      context.missing(_fechamentoMeta);
    }
    if (data.containsKey('vencimento')) {
      context.handle(
        _vencimentoMeta,
        vencimento.isAcceptableOrUnknown(data['vencimento']!, _vencimentoMeta),
      );
    } else if (isInserting) {
      context.missing(_vencimentoMeta);
    }
    if (data.containsKey('cor')) {
      context.handle(
        _corMeta,
        cor.isAcceptableOrUnknown(data['cor']!, _corMeta),
      );
    }
    if (data.containsKey('limite')) {
      context.handle(
        _limiteMeta,
        limite.isAcceptableOrUnknown(data['limite']!, _limiteMeta),
      );
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    if (data.containsKey('pessoa_id')) {
      context.handle(
        _pessoaIdMeta,
        pessoaId.isAcceptableOrUnknown(data['pessoa_id']!, _pessoaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CartaoDeCredito map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartaoDeCredito(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      fechamento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fechamento'],
      )!,
      vencimento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vencimento'],
      )!,
      cor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cor'],
      ),
      limite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limite'],
      ),
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      ),
      pessoaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pessoa_id'],
      ),
    );
  }

  @override
  $CartoesDeCreditoTable createAlias(String alias) {
    return $CartoesDeCreditoTable(attachedDatabase, alias);
  }
}

class CartaoDeCredito extends DataClass implements Insertable<CartaoDeCredito> {
  final int id;
  final String nome;
  final int fechamento;
  final int vencimento;
  final int? cor;

  /// Limite total do cartão, para saber quanto ainda dá para gastar.
  final int? limite;

  /// Conta de onde a fatura é debitada.
  final int? contaId;
  final int? pessoaId;
  const CartaoDeCredito({
    required this.id,
    required this.nome,
    required this.fechamento,
    required this.vencimento,
    this.cor,
    this.limite,
    this.contaId,
    this.pessoaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['fechamento'] = Variable<int>(fechamento);
    map['vencimento'] = Variable<int>(vencimento);
    if (!nullToAbsent || cor != null) {
      map['cor'] = Variable<int>(cor);
    }
    if (!nullToAbsent || limite != null) {
      map['limite'] = Variable<int>(limite);
    }
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<int>(contaId);
    }
    if (!nullToAbsent || pessoaId != null) {
      map['pessoa_id'] = Variable<int>(pessoaId);
    }
    return map;
  }

  CartoesDeCreditoCompanion toCompanion(bool nullToAbsent) {
    return CartoesDeCreditoCompanion(
      id: Value(id),
      nome: Value(nome),
      fechamento: Value(fechamento),
      vencimento: Value(vencimento),
      cor: cor == null && nullToAbsent ? const Value.absent() : Value(cor),
      limite: limite == null && nullToAbsent
          ? const Value.absent()
          : Value(limite),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
      pessoaId: pessoaId == null && nullToAbsent
          ? const Value.absent()
          : Value(pessoaId),
    );
  }

  factory CartaoDeCredito.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartaoDeCredito(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      fechamento: serializer.fromJson<int>(json['fechamento']),
      vencimento: serializer.fromJson<int>(json['vencimento']),
      cor: serializer.fromJson<int?>(json['cor']),
      limite: serializer.fromJson<int?>(json['limite']),
      contaId: serializer.fromJson<int?>(json['contaId']),
      pessoaId: serializer.fromJson<int?>(json['pessoaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'fechamento': serializer.toJson<int>(fechamento),
      'vencimento': serializer.toJson<int>(vencimento),
      'cor': serializer.toJson<int?>(cor),
      'limite': serializer.toJson<int?>(limite),
      'contaId': serializer.toJson<int?>(contaId),
      'pessoaId': serializer.toJson<int?>(pessoaId),
    };
  }

  CartaoDeCredito copyWith({
    int? id,
    String? nome,
    int? fechamento,
    int? vencimento,
    Value<int?> cor = const Value.absent(),
    Value<int?> limite = const Value.absent(),
    Value<int?> contaId = const Value.absent(),
    Value<int?> pessoaId = const Value.absent(),
  }) => CartaoDeCredito(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    fechamento: fechamento ?? this.fechamento,
    vencimento: vencimento ?? this.vencimento,
    cor: cor.present ? cor.value : this.cor,
    limite: limite.present ? limite.value : this.limite,
    contaId: contaId.present ? contaId.value : this.contaId,
    pessoaId: pessoaId.present ? pessoaId.value : this.pessoaId,
  );
  CartaoDeCredito copyWithCompanion(CartoesDeCreditoCompanion data) {
    return CartaoDeCredito(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      fechamento: data.fechamento.present
          ? data.fechamento.value
          : this.fechamento,
      vencimento: data.vencimento.present
          ? data.vencimento.value
          : this.vencimento,
      cor: data.cor.present ? data.cor.value : this.cor,
      limite: data.limite.present ? data.limite.value : this.limite,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
      pessoaId: data.pessoaId.present ? data.pessoaId.value : this.pessoaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartaoDeCredito(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('fechamento: $fechamento, ')
          ..write('vencimento: $vencimento, ')
          ..write('cor: $cor, ')
          ..write('limite: $limite, ')
          ..write('contaId: $contaId, ')
          ..write('pessoaId: $pessoaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    fechamento,
    vencimento,
    cor,
    limite,
    contaId,
    pessoaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartaoDeCredito &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.fechamento == this.fechamento &&
          other.vencimento == this.vencimento &&
          other.cor == this.cor &&
          other.limite == this.limite &&
          other.contaId == this.contaId &&
          other.pessoaId == this.pessoaId);
}

class CartoesDeCreditoCompanion extends UpdateCompanion<CartaoDeCredito> {
  final Value<int> id;
  final Value<String> nome;
  final Value<int> fechamento;
  final Value<int> vencimento;
  final Value<int?> cor;
  final Value<int?> limite;
  final Value<int?> contaId;
  final Value<int?> pessoaId;
  const CartoesDeCreditoCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.fechamento = const Value.absent(),
    this.vencimento = const Value.absent(),
    this.cor = const Value.absent(),
    this.limite = const Value.absent(),
    this.contaId = const Value.absent(),
    this.pessoaId = const Value.absent(),
  });
  CartoesDeCreditoCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required int fechamento,
    required int vencimento,
    this.cor = const Value.absent(),
    this.limite = const Value.absent(),
    this.contaId = const Value.absent(),
    this.pessoaId = const Value.absent(),
  }) : nome = Value(nome),
       fechamento = Value(fechamento),
       vencimento = Value(vencimento);
  static Insertable<CartaoDeCredito> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<int>? fechamento,
    Expression<int>? vencimento,
    Expression<int>? cor,
    Expression<int>? limite,
    Expression<int>? contaId,
    Expression<int>? pessoaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (fechamento != null) 'fechamento': fechamento,
      if (vencimento != null) 'vencimento': vencimento,
      if (cor != null) 'cor': cor,
      if (limite != null) 'limite': limite,
      if (contaId != null) 'conta_id': contaId,
      if (pessoaId != null) 'pessoa_id': pessoaId,
    });
  }

  CartoesDeCreditoCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<int>? fechamento,
    Value<int>? vencimento,
    Value<int?>? cor,
    Value<int?>? limite,
    Value<int?>? contaId,
    Value<int?>? pessoaId,
  }) {
    return CartoesDeCreditoCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      fechamento: fechamento ?? this.fechamento,
      vencimento: vencimento ?? this.vencimento,
      cor: cor ?? this.cor,
      limite: limite ?? this.limite,
      contaId: contaId ?? this.contaId,
      pessoaId: pessoaId ?? this.pessoaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (fechamento.present) {
      map['fechamento'] = Variable<int>(fechamento.value);
    }
    if (vencimento.present) {
      map['vencimento'] = Variable<int>(vencimento.value);
    }
    if (cor.present) {
      map['cor'] = Variable<int>(cor.value);
    }
    if (limite.present) {
      map['limite'] = Variable<int>(limite.value);
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    if (pessoaId.present) {
      map['pessoa_id'] = Variable<int>(pessoaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CartoesDeCreditoCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('fechamento: $fechamento, ')
          ..write('vencimento: $vencimento, ')
          ..write('cor: $cor, ')
          ..write('limite: $limite, ')
          ..write('contaId: $contaId, ')
          ..write('pessoaId: $pessoaId')
          ..write(')'))
        .toString();
  }
}

class $BoletosTable extends Boletos with TableInfo<$BoletosTable, Boleto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BoletosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorCentavosMeta = const VerificationMeta(
    'valorCentavos',
  );
  @override
  late final GeneratedColumn<int> valorCentavos = GeneratedColumn<int>(
    'valor_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> vencimento =
      GeneratedColumn<String>(
        'vencimento',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BoletosTable.$convertervencimento);
  static const VerificationMeta _codigoBarrasMeta = const VerificationMeta(
    'codigoBarras',
  );
  @override
  late final GeneratedColumn<String> codigoBarras = GeneratedColumn<String>(
    'codigo_barras',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linhaDigitavelMeta = const VerificationMeta(
    'linhaDigitavel',
  );
  @override
  late final GeneratedColumn<String> linhaDigitavel = GeneratedColumn<String>(
    'linha_digitavel',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chavePixMeta = const VerificationMeta(
    'chavePix',
  );
  @override
  late final GeneratedColumn<String> chavePix = GeneratedColumn<String>(
    'chave_pix',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 512,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _responsavelIdMeta = const VerificationMeta(
    'responsavelId',
  );
  @override
  late final GeneratedColumn<int> responsavelId = GeneratedColumn<int>(
    'responsavel_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuemArca, String> quemArca =
      GeneratedColumn<String>(
        'quem_arca',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<QuemArca>($BoletosTable.$converterquemArca);
  static const VerificationMeta _enviadoEmMeta = const VerificationMeta(
    'enviadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> enviadoEm = GeneratedColumn<DateTime>(
    'enviado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> pagoEm =
      GeneratedColumn<String>(
        'pago_em',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($BoletosTable.$converterpagoEmn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> repasseEm =
      GeneratedColumn<String>(
        'repasse_em',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($BoletosTable.$converterrepasseEmn);
  static const VerificationMeta _recorrenciaIdMeta = const VerificationMeta(
    'recorrenciaId',
  );
  @override
  late final GeneratedColumn<int> recorrenciaId = GeneratedColumn<int>(
    'recorrencia_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recorrencias (id)',
    ),
  );
  static const VerificationMeta _competenciaMeta = const VerificationMeta(
    'competencia',
  );
  @override
  late final GeneratedColumn<String> competencia = GeneratedColumn<String>(
    'competencia',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _cartaoIdMeta = const VerificationMeta(
    'cartaoId',
  );
  @override
  late final GeneratedColumn<int> cartaoId = GeneratedColumn<int>(
    'cartao_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cartoes_de_credito (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _valorDigitadoMeta = const VerificationMeta(
    'valorDigitado',
  );
  @override
  late final GeneratedColumn<bool> valorDigitado = GeneratedColumn<bool>(
    'valor_digitado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("valor_digitado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _valorPagoMeta = const VerificationMeta(
    'valorPago',
  );
  @override
  late final GeneratedColumn<int> valorPago = GeneratedColumn<int>(
    'valor_pago',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mesDoOrcamentoMeta = const VerificationMeta(
    'mesDoOrcamento',
  );
  @override
  late final GeneratedColumn<String> mesDoOrcamento = GeneratedColumn<String>(
    'mes_do_orcamento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    descricao,
    valorCentavos,
    vencimento,
    codigoBarras,
    linhaDigitavel,
    chavePix,
    responsavelId,
    quemArca,
    enviadoEm,
    pagoEm,
    repasseEm,
    recorrenciaId,
    competencia,
    categoriaId,
    cartaoId,
    valorDigitado,
    valorPago,
    mesDoOrcamento,
    contaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'boletos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Boleto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('valor_centavos')) {
      context.handle(
        _valorCentavosMeta,
        valorCentavos.isAcceptableOrUnknown(
          data['valor_centavos']!,
          _valorCentavosMeta,
        ),
      );
    }
    if (data.containsKey('codigo_barras')) {
      context.handle(
        _codigoBarrasMeta,
        codigoBarras.isAcceptableOrUnknown(
          data['codigo_barras']!,
          _codigoBarrasMeta,
        ),
      );
    }
    if (data.containsKey('linha_digitavel')) {
      context.handle(
        _linhaDigitavelMeta,
        linhaDigitavel.isAcceptableOrUnknown(
          data['linha_digitavel']!,
          _linhaDigitavelMeta,
        ),
      );
    }
    if (data.containsKey('chave_pix')) {
      context.handle(
        _chavePixMeta,
        chavePix.isAcceptableOrUnknown(data['chave_pix']!, _chavePixMeta),
      );
    }
    if (data.containsKey('responsavel_id')) {
      context.handle(
        _responsavelIdMeta,
        responsavelId.isAcceptableOrUnknown(
          data['responsavel_id']!,
          _responsavelIdMeta,
        ),
      );
    }
    if (data.containsKey('enviado_em')) {
      context.handle(
        _enviadoEmMeta,
        enviadoEm.isAcceptableOrUnknown(data['enviado_em']!, _enviadoEmMeta),
      );
    }
    if (data.containsKey('recorrencia_id')) {
      context.handle(
        _recorrenciaIdMeta,
        recorrenciaId.isAcceptableOrUnknown(
          data['recorrencia_id']!,
          _recorrenciaIdMeta,
        ),
      );
    }
    if (data.containsKey('competencia')) {
      context.handle(
        _competenciaMeta,
        competencia.isAcceptableOrUnknown(
          data['competencia']!,
          _competenciaMeta,
        ),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('cartao_id')) {
      context.handle(
        _cartaoIdMeta,
        cartaoId.isAcceptableOrUnknown(data['cartao_id']!, _cartaoIdMeta),
      );
    }
    if (data.containsKey('valor_digitado')) {
      context.handle(
        _valorDigitadoMeta,
        valorDigitado.isAcceptableOrUnknown(
          data['valor_digitado']!,
          _valorDigitadoMeta,
        ),
      );
    }
    if (data.containsKey('valor_pago')) {
      context.handle(
        _valorPagoMeta,
        valorPago.isAcceptableOrUnknown(data['valor_pago']!, _valorPagoMeta),
      );
    }
    if (data.containsKey('mes_do_orcamento')) {
      context.handle(
        _mesDoOrcamentoMeta,
        mesDoOrcamento.isAcceptableOrUnknown(
          data['mes_do_orcamento']!,
          _mesDoOrcamentoMeta,
        ),
      );
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Boleto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Boleto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      valorCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_centavos'],
      ),
      vencimento: $BoletosTable.$convertervencimento.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vencimento'],
        )!,
      ),
      codigoBarras: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo_barras'],
      ),
      linhaDigitavel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linha_digitavel'],
      ),
      chavePix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave_pix'],
      ),
      responsavelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}responsavel_id'],
      ),
      quemArca: $BoletosTable.$converterquemArca.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}quem_arca'],
        )!,
      ),
      enviadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}enviado_em'],
      ),
      pagoEm: $BoletosTable.$converterpagoEmn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}pago_em'],
        ),
      ),
      repasseEm: $BoletosTable.$converterrepasseEmn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}repasse_em'],
        ),
      ),
      recorrenciaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorrencia_id'],
      ),
      competencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competencia'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      ),
      cartaoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cartao_id'],
      ),
      valorDigitado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}valor_digitado'],
      )!,
      valorPago: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_pago'],
      ),
      mesDoOrcamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mes_do_orcamento'],
      ),
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      ),
    );
  }

  @override
  $BoletosTable createAlias(String alias) {
    return $BoletosTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertervencimento =
      const ConversorDia();
  static JsonTypeConverter2<QuemArca, String, String> $converterquemArca =
      const EnumNameConverter<QuemArca>(QuemArca.values);
  static TypeConverter<DateTime, String> $converterpagoEm =
      const ConversorDia();
  static TypeConverter<DateTime?, String?> $converterpagoEmn =
      NullAwareTypeConverter.wrap($converterpagoEm);
  static TypeConverter<DateTime, String> $converterrepasseEm =
      const ConversorDia();
  static TypeConverter<DateTime?, String?> $converterrepasseEmn =
      NullAwareTypeConverter.wrap($converterrepasseEm);
}

class Boleto extends DataClass implements Insertable<Boleto> {
  final int id;
  final String descricao;
  final int? valorCentavos;
  final DateTime vencimento;
  final String? codigoBarras;
  final String? linhaDigitavel;
  final String? chavePix;
  final int? responsavelId;
  final QuemArca quemArca;
  final DateTime? enviadoEm;
  final DateTime? pagoEm;
  final DateTime? repasseEm;
  final int? recorrenciaId;
  final String? competencia;
  final int? categoriaId;
  final int? cartaoId;
  final bool valorDigitado;

  /// Quanto saiu de fato da conta. Fica nulo quando é igual ao valor do
  /// boleto; serve para multa, juros, desconto e pagamento parcial.
  final int? valorPago;

  /// Mês (AAAA-MM) em que a conta pesa no orçamento, quando não é o do
  /// vencimento: a de janeiro paga em dezembro com o dinheiro de dezembro.
  final String? mesDoOrcamento;
  final int? contaId;
  const Boleto({
    required this.id,
    required this.descricao,
    this.valorCentavos,
    required this.vencimento,
    this.codigoBarras,
    this.linhaDigitavel,
    this.chavePix,
    this.responsavelId,
    required this.quemArca,
    this.enviadoEm,
    this.pagoEm,
    this.repasseEm,
    this.recorrenciaId,
    this.competencia,
    this.categoriaId,
    this.cartaoId,
    required this.valorDigitado,
    this.valorPago,
    this.mesDoOrcamento,
    this.contaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['descricao'] = Variable<String>(descricao);
    if (!nullToAbsent || valorCentavos != null) {
      map['valor_centavos'] = Variable<int>(valorCentavos);
    }
    {
      map['vencimento'] = Variable<String>(
        $BoletosTable.$convertervencimento.toSql(vencimento),
      );
    }
    if (!nullToAbsent || codigoBarras != null) {
      map['codigo_barras'] = Variable<String>(codigoBarras);
    }
    if (!nullToAbsent || linhaDigitavel != null) {
      map['linha_digitavel'] = Variable<String>(linhaDigitavel);
    }
    if (!nullToAbsent || chavePix != null) {
      map['chave_pix'] = Variable<String>(chavePix);
    }
    if (!nullToAbsent || responsavelId != null) {
      map['responsavel_id'] = Variable<int>(responsavelId);
    }
    {
      map['quem_arca'] = Variable<String>(
        $BoletosTable.$converterquemArca.toSql(quemArca),
      );
    }
    if (!nullToAbsent || enviadoEm != null) {
      map['enviado_em'] = Variable<DateTime>(enviadoEm);
    }
    if (!nullToAbsent || pagoEm != null) {
      map['pago_em'] = Variable<String>(
        $BoletosTable.$converterpagoEmn.toSql(pagoEm),
      );
    }
    if (!nullToAbsent || repasseEm != null) {
      map['repasse_em'] = Variable<String>(
        $BoletosTable.$converterrepasseEmn.toSql(repasseEm),
      );
    }
    if (!nullToAbsent || recorrenciaId != null) {
      map['recorrencia_id'] = Variable<int>(recorrenciaId);
    }
    if (!nullToAbsent || competencia != null) {
      map['competencia'] = Variable<String>(competencia);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<int>(categoriaId);
    }
    if (!nullToAbsent || cartaoId != null) {
      map['cartao_id'] = Variable<int>(cartaoId);
    }
    map['valor_digitado'] = Variable<bool>(valorDigitado);
    if (!nullToAbsent || valorPago != null) {
      map['valor_pago'] = Variable<int>(valorPago);
    }
    if (!nullToAbsent || mesDoOrcamento != null) {
      map['mes_do_orcamento'] = Variable<String>(mesDoOrcamento);
    }
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<int>(contaId);
    }
    return map;
  }

  BoletosCompanion toCompanion(bool nullToAbsent) {
    return BoletosCompanion(
      id: Value(id),
      descricao: Value(descricao),
      valorCentavos: valorCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(valorCentavos),
      vencimento: Value(vencimento),
      codigoBarras: codigoBarras == null && nullToAbsent
          ? const Value.absent()
          : Value(codigoBarras),
      linhaDigitavel: linhaDigitavel == null && nullToAbsent
          ? const Value.absent()
          : Value(linhaDigitavel),
      chavePix: chavePix == null && nullToAbsent
          ? const Value.absent()
          : Value(chavePix),
      responsavelId: responsavelId == null && nullToAbsent
          ? const Value.absent()
          : Value(responsavelId),
      quemArca: Value(quemArca),
      enviadoEm: enviadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(enviadoEm),
      pagoEm: pagoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(pagoEm),
      repasseEm: repasseEm == null && nullToAbsent
          ? const Value.absent()
          : Value(repasseEm),
      recorrenciaId: recorrenciaId == null && nullToAbsent
          ? const Value.absent()
          : Value(recorrenciaId),
      competencia: competencia == null && nullToAbsent
          ? const Value.absent()
          : Value(competencia),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      cartaoId: cartaoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cartaoId),
      valorDigitado: Value(valorDigitado),
      valorPago: valorPago == null && nullToAbsent
          ? const Value.absent()
          : Value(valorPago),
      mesDoOrcamento: mesDoOrcamento == null && nullToAbsent
          ? const Value.absent()
          : Value(mesDoOrcamento),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
    );
  }

  factory Boleto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Boleto(
      id: serializer.fromJson<int>(json['id']),
      descricao: serializer.fromJson<String>(json['descricao']),
      valorCentavos: serializer.fromJson<int?>(json['valorCentavos']),
      vencimento: serializer.fromJson<DateTime>(json['vencimento']),
      codigoBarras: serializer.fromJson<String?>(json['codigoBarras']),
      linhaDigitavel: serializer.fromJson<String?>(json['linhaDigitavel']),
      chavePix: serializer.fromJson<String?>(json['chavePix']),
      responsavelId: serializer.fromJson<int?>(json['responsavelId']),
      quemArca: $BoletosTable.$converterquemArca.fromJson(
        serializer.fromJson<String>(json['quemArca']),
      ),
      enviadoEm: serializer.fromJson<DateTime?>(json['enviadoEm']),
      pagoEm: serializer.fromJson<DateTime?>(json['pagoEm']),
      repasseEm: serializer.fromJson<DateTime?>(json['repasseEm']),
      recorrenciaId: serializer.fromJson<int?>(json['recorrenciaId']),
      competencia: serializer.fromJson<String?>(json['competencia']),
      categoriaId: serializer.fromJson<int?>(json['categoriaId']),
      cartaoId: serializer.fromJson<int?>(json['cartaoId']),
      valorDigitado: serializer.fromJson<bool>(json['valorDigitado']),
      valorPago: serializer.fromJson<int?>(json['valorPago']),
      mesDoOrcamento: serializer.fromJson<String?>(json['mesDoOrcamento']),
      contaId: serializer.fromJson<int?>(json['contaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'descricao': serializer.toJson<String>(descricao),
      'valorCentavos': serializer.toJson<int?>(valorCentavos),
      'vencimento': serializer.toJson<DateTime>(vencimento),
      'codigoBarras': serializer.toJson<String?>(codigoBarras),
      'linhaDigitavel': serializer.toJson<String?>(linhaDigitavel),
      'chavePix': serializer.toJson<String?>(chavePix),
      'responsavelId': serializer.toJson<int?>(responsavelId),
      'quemArca': serializer.toJson<String>(
        $BoletosTable.$converterquemArca.toJson(quemArca),
      ),
      'enviadoEm': serializer.toJson<DateTime?>(enviadoEm),
      'pagoEm': serializer.toJson<DateTime?>(pagoEm),
      'repasseEm': serializer.toJson<DateTime?>(repasseEm),
      'recorrenciaId': serializer.toJson<int?>(recorrenciaId),
      'competencia': serializer.toJson<String?>(competencia),
      'categoriaId': serializer.toJson<int?>(categoriaId),
      'cartaoId': serializer.toJson<int?>(cartaoId),
      'valorDigitado': serializer.toJson<bool>(valorDigitado),
      'valorPago': serializer.toJson<int?>(valorPago),
      'mesDoOrcamento': serializer.toJson<String?>(mesDoOrcamento),
      'contaId': serializer.toJson<int?>(contaId),
    };
  }

  Boleto copyWith({
    int? id,
    String? descricao,
    Value<int?> valorCentavos = const Value.absent(),
    DateTime? vencimento,
    Value<String?> codigoBarras = const Value.absent(),
    Value<String?> linhaDigitavel = const Value.absent(),
    Value<String?> chavePix = const Value.absent(),
    Value<int?> responsavelId = const Value.absent(),
    QuemArca? quemArca,
    Value<DateTime?> enviadoEm = const Value.absent(),
    Value<DateTime?> pagoEm = const Value.absent(),
    Value<DateTime?> repasseEm = const Value.absent(),
    Value<int?> recorrenciaId = const Value.absent(),
    Value<String?> competencia = const Value.absent(),
    Value<int?> categoriaId = const Value.absent(),
    Value<int?> cartaoId = const Value.absent(),
    bool? valorDigitado,
    Value<int?> valorPago = const Value.absent(),
    Value<String?> mesDoOrcamento = const Value.absent(),
    Value<int?> contaId = const Value.absent(),
  }) => Boleto(
    id: id ?? this.id,
    descricao: descricao ?? this.descricao,
    valorCentavos: valorCentavos.present
        ? valorCentavos.value
        : this.valorCentavos,
    vencimento: vencimento ?? this.vencimento,
    codigoBarras: codigoBarras.present ? codigoBarras.value : this.codigoBarras,
    linhaDigitavel: linhaDigitavel.present
        ? linhaDigitavel.value
        : this.linhaDigitavel,
    chavePix: chavePix.present ? chavePix.value : this.chavePix,
    responsavelId: responsavelId.present
        ? responsavelId.value
        : this.responsavelId,
    quemArca: quemArca ?? this.quemArca,
    enviadoEm: enviadoEm.present ? enviadoEm.value : this.enviadoEm,
    pagoEm: pagoEm.present ? pagoEm.value : this.pagoEm,
    repasseEm: repasseEm.present ? repasseEm.value : this.repasseEm,
    recorrenciaId: recorrenciaId.present
        ? recorrenciaId.value
        : this.recorrenciaId,
    competencia: competencia.present ? competencia.value : this.competencia,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    cartaoId: cartaoId.present ? cartaoId.value : this.cartaoId,
    valorDigitado: valorDigitado ?? this.valorDigitado,
    valorPago: valorPago.present ? valorPago.value : this.valorPago,
    mesDoOrcamento: mesDoOrcamento.present
        ? mesDoOrcamento.value
        : this.mesDoOrcamento,
    contaId: contaId.present ? contaId.value : this.contaId,
  );
  Boleto copyWithCompanion(BoletosCompanion data) {
    return Boleto(
      id: data.id.present ? data.id.value : this.id,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      valorCentavos: data.valorCentavos.present
          ? data.valorCentavos.value
          : this.valorCentavos,
      vencimento: data.vencimento.present
          ? data.vencimento.value
          : this.vencimento,
      codigoBarras: data.codigoBarras.present
          ? data.codigoBarras.value
          : this.codigoBarras,
      linhaDigitavel: data.linhaDigitavel.present
          ? data.linhaDigitavel.value
          : this.linhaDigitavel,
      chavePix: data.chavePix.present ? data.chavePix.value : this.chavePix,
      responsavelId: data.responsavelId.present
          ? data.responsavelId.value
          : this.responsavelId,
      quemArca: data.quemArca.present ? data.quemArca.value : this.quemArca,
      enviadoEm: data.enviadoEm.present ? data.enviadoEm.value : this.enviadoEm,
      pagoEm: data.pagoEm.present ? data.pagoEm.value : this.pagoEm,
      repasseEm: data.repasseEm.present ? data.repasseEm.value : this.repasseEm,
      recorrenciaId: data.recorrenciaId.present
          ? data.recorrenciaId.value
          : this.recorrenciaId,
      competencia: data.competencia.present
          ? data.competencia.value
          : this.competencia,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      cartaoId: data.cartaoId.present ? data.cartaoId.value : this.cartaoId,
      valorDigitado: data.valorDigitado.present
          ? data.valorDigitado.value
          : this.valorDigitado,
      valorPago: data.valorPago.present ? data.valorPago.value : this.valorPago,
      mesDoOrcamento: data.mesDoOrcamento.present
          ? data.mesDoOrcamento.value
          : this.mesDoOrcamento,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Boleto(')
          ..write('id: $id, ')
          ..write('descricao: $descricao, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('vencimento: $vencimento, ')
          ..write('codigoBarras: $codigoBarras, ')
          ..write('linhaDigitavel: $linhaDigitavel, ')
          ..write('chavePix: $chavePix, ')
          ..write('responsavelId: $responsavelId, ')
          ..write('quemArca: $quemArca, ')
          ..write('enviadoEm: $enviadoEm, ')
          ..write('pagoEm: $pagoEm, ')
          ..write('repasseEm: $repasseEm, ')
          ..write('recorrenciaId: $recorrenciaId, ')
          ..write('competencia: $competencia, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('cartaoId: $cartaoId, ')
          ..write('valorDigitado: $valorDigitado, ')
          ..write('valorPago: $valorPago, ')
          ..write('mesDoOrcamento: $mesDoOrcamento, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    descricao,
    valorCentavos,
    vencimento,
    codigoBarras,
    linhaDigitavel,
    chavePix,
    responsavelId,
    quemArca,
    enviadoEm,
    pagoEm,
    repasseEm,
    recorrenciaId,
    competencia,
    categoriaId,
    cartaoId,
    valorDigitado,
    valorPago,
    mesDoOrcamento,
    contaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Boleto &&
          other.id == this.id &&
          other.descricao == this.descricao &&
          other.valorCentavos == this.valorCentavos &&
          other.vencimento == this.vencimento &&
          other.codigoBarras == this.codigoBarras &&
          other.linhaDigitavel == this.linhaDigitavel &&
          other.chavePix == this.chavePix &&
          other.responsavelId == this.responsavelId &&
          other.quemArca == this.quemArca &&
          other.enviadoEm == this.enviadoEm &&
          other.pagoEm == this.pagoEm &&
          other.repasseEm == this.repasseEm &&
          other.recorrenciaId == this.recorrenciaId &&
          other.competencia == this.competencia &&
          other.categoriaId == this.categoriaId &&
          other.cartaoId == this.cartaoId &&
          other.valorDigitado == this.valorDigitado &&
          other.valorPago == this.valorPago &&
          other.mesDoOrcamento == this.mesDoOrcamento &&
          other.contaId == this.contaId);
}

class BoletosCompanion extends UpdateCompanion<Boleto> {
  final Value<int> id;
  final Value<String> descricao;
  final Value<int?> valorCentavos;
  final Value<DateTime> vencimento;
  final Value<String?> codigoBarras;
  final Value<String?> linhaDigitavel;
  final Value<String?> chavePix;
  final Value<int?> responsavelId;
  final Value<QuemArca> quemArca;
  final Value<DateTime?> enviadoEm;
  final Value<DateTime?> pagoEm;
  final Value<DateTime?> repasseEm;
  final Value<int?> recorrenciaId;
  final Value<String?> competencia;
  final Value<int?> categoriaId;
  final Value<int?> cartaoId;
  final Value<bool> valorDigitado;
  final Value<int?> valorPago;
  final Value<String?> mesDoOrcamento;
  final Value<int?> contaId;
  const BoletosCompanion({
    this.id = const Value.absent(),
    this.descricao = const Value.absent(),
    this.valorCentavos = const Value.absent(),
    this.vencimento = const Value.absent(),
    this.codigoBarras = const Value.absent(),
    this.linhaDigitavel = const Value.absent(),
    this.chavePix = const Value.absent(),
    this.responsavelId = const Value.absent(),
    this.quemArca = const Value.absent(),
    this.enviadoEm = const Value.absent(),
    this.pagoEm = const Value.absent(),
    this.repasseEm = const Value.absent(),
    this.recorrenciaId = const Value.absent(),
    this.competencia = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.cartaoId = const Value.absent(),
    this.valorDigitado = const Value.absent(),
    this.valorPago = const Value.absent(),
    this.mesDoOrcamento = const Value.absent(),
    this.contaId = const Value.absent(),
  });
  BoletosCompanion.insert({
    this.id = const Value.absent(),
    required String descricao,
    this.valorCentavos = const Value.absent(),
    required DateTime vencimento,
    this.codigoBarras = const Value.absent(),
    this.linhaDigitavel = const Value.absent(),
    this.chavePix = const Value.absent(),
    this.responsavelId = const Value.absent(),
    required QuemArca quemArca,
    this.enviadoEm = const Value.absent(),
    this.pagoEm = const Value.absent(),
    this.repasseEm = const Value.absent(),
    this.recorrenciaId = const Value.absent(),
    this.competencia = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.cartaoId = const Value.absent(),
    this.valorDigitado = const Value.absent(),
    this.valorPago = const Value.absent(),
    this.mesDoOrcamento = const Value.absent(),
    this.contaId = const Value.absent(),
  }) : descricao = Value(descricao),
       vencimento = Value(vencimento),
       quemArca = Value(quemArca);
  static Insertable<Boleto> custom({
    Expression<int>? id,
    Expression<String>? descricao,
    Expression<int>? valorCentavos,
    Expression<String>? vencimento,
    Expression<String>? codigoBarras,
    Expression<String>? linhaDigitavel,
    Expression<String>? chavePix,
    Expression<int>? responsavelId,
    Expression<String>? quemArca,
    Expression<DateTime>? enviadoEm,
    Expression<String>? pagoEm,
    Expression<String>? repasseEm,
    Expression<int>? recorrenciaId,
    Expression<String>? competencia,
    Expression<int>? categoriaId,
    Expression<int>? cartaoId,
    Expression<bool>? valorDigitado,
    Expression<int>? valorPago,
    Expression<String>? mesDoOrcamento,
    Expression<int>? contaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (descricao != null) 'descricao': descricao,
      if (valorCentavos != null) 'valor_centavos': valorCentavos,
      if (vencimento != null) 'vencimento': vencimento,
      if (codigoBarras != null) 'codigo_barras': codigoBarras,
      if (linhaDigitavel != null) 'linha_digitavel': linhaDigitavel,
      if (chavePix != null) 'chave_pix': chavePix,
      if (responsavelId != null) 'responsavel_id': responsavelId,
      if (quemArca != null) 'quem_arca': quemArca,
      if (enviadoEm != null) 'enviado_em': enviadoEm,
      if (pagoEm != null) 'pago_em': pagoEm,
      if (repasseEm != null) 'repasse_em': repasseEm,
      if (recorrenciaId != null) 'recorrencia_id': recorrenciaId,
      if (competencia != null) 'competencia': competencia,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (cartaoId != null) 'cartao_id': cartaoId,
      if (valorDigitado != null) 'valor_digitado': valorDigitado,
      if (valorPago != null) 'valor_pago': valorPago,
      if (mesDoOrcamento != null) 'mes_do_orcamento': mesDoOrcamento,
      if (contaId != null) 'conta_id': contaId,
    });
  }

  BoletosCompanion copyWith({
    Value<int>? id,
    Value<String>? descricao,
    Value<int?>? valorCentavos,
    Value<DateTime>? vencimento,
    Value<String?>? codigoBarras,
    Value<String?>? linhaDigitavel,
    Value<String?>? chavePix,
    Value<int?>? responsavelId,
    Value<QuemArca>? quemArca,
    Value<DateTime?>? enviadoEm,
    Value<DateTime?>? pagoEm,
    Value<DateTime?>? repasseEm,
    Value<int?>? recorrenciaId,
    Value<String?>? competencia,
    Value<int?>? categoriaId,
    Value<int?>? cartaoId,
    Value<bool>? valorDigitado,
    Value<int?>? valorPago,
    Value<String?>? mesDoOrcamento,
    Value<int?>? contaId,
  }) {
    return BoletosCompanion(
      id: id ?? this.id,
      descricao: descricao ?? this.descricao,
      valorCentavos: valorCentavos ?? this.valorCentavos,
      vencimento: vencimento ?? this.vencimento,
      codigoBarras: codigoBarras ?? this.codigoBarras,
      linhaDigitavel: linhaDigitavel ?? this.linhaDigitavel,
      chavePix: chavePix ?? this.chavePix,
      responsavelId: responsavelId ?? this.responsavelId,
      quemArca: quemArca ?? this.quemArca,
      enviadoEm: enviadoEm ?? this.enviadoEm,
      pagoEm: pagoEm ?? this.pagoEm,
      repasseEm: repasseEm ?? this.repasseEm,
      recorrenciaId: recorrenciaId ?? this.recorrenciaId,
      competencia: competencia ?? this.competencia,
      categoriaId: categoriaId ?? this.categoriaId,
      cartaoId: cartaoId ?? this.cartaoId,
      valorDigitado: valorDigitado ?? this.valorDigitado,
      valorPago: valorPago ?? this.valorPago,
      mesDoOrcamento: mesDoOrcamento ?? this.mesDoOrcamento,
      contaId: contaId ?? this.contaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (valorCentavos.present) {
      map['valor_centavos'] = Variable<int>(valorCentavos.value);
    }
    if (vencimento.present) {
      map['vencimento'] = Variable<String>(
        $BoletosTable.$convertervencimento.toSql(vencimento.value),
      );
    }
    if (codigoBarras.present) {
      map['codigo_barras'] = Variable<String>(codigoBarras.value);
    }
    if (linhaDigitavel.present) {
      map['linha_digitavel'] = Variable<String>(linhaDigitavel.value);
    }
    if (chavePix.present) {
      map['chave_pix'] = Variable<String>(chavePix.value);
    }
    if (responsavelId.present) {
      map['responsavel_id'] = Variable<int>(responsavelId.value);
    }
    if (quemArca.present) {
      map['quem_arca'] = Variable<String>(
        $BoletosTable.$converterquemArca.toSql(quemArca.value),
      );
    }
    if (enviadoEm.present) {
      map['enviado_em'] = Variable<DateTime>(enviadoEm.value);
    }
    if (pagoEm.present) {
      map['pago_em'] = Variable<String>(
        $BoletosTable.$converterpagoEmn.toSql(pagoEm.value),
      );
    }
    if (repasseEm.present) {
      map['repasse_em'] = Variable<String>(
        $BoletosTable.$converterrepasseEmn.toSql(repasseEm.value),
      );
    }
    if (recorrenciaId.present) {
      map['recorrencia_id'] = Variable<int>(recorrenciaId.value);
    }
    if (competencia.present) {
      map['competencia'] = Variable<String>(competencia.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (cartaoId.present) {
      map['cartao_id'] = Variable<int>(cartaoId.value);
    }
    if (valorDigitado.present) {
      map['valor_digitado'] = Variable<bool>(valorDigitado.value);
    }
    if (valorPago.present) {
      map['valor_pago'] = Variable<int>(valorPago.value);
    }
    if (mesDoOrcamento.present) {
      map['mes_do_orcamento'] = Variable<String>(mesDoOrcamento.value);
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BoletosCompanion(')
          ..write('id: $id, ')
          ..write('descricao: $descricao, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('vencimento: $vencimento, ')
          ..write('codigoBarras: $codigoBarras, ')
          ..write('linhaDigitavel: $linhaDigitavel, ')
          ..write('chavePix: $chavePix, ')
          ..write('responsavelId: $responsavelId, ')
          ..write('quemArca: $quemArca, ')
          ..write('enviadoEm: $enviadoEm, ')
          ..write('pagoEm: $pagoEm, ')
          ..write('repasseEm: $repasseEm, ')
          ..write('recorrenciaId: $recorrenciaId, ')
          ..write('competencia: $competencia, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('cartaoId: $cartaoId, ')
          ..write('valorDigitado: $valorDigitado, ')
          ..write('valorPago: $valorPago, ')
          ..write('mesDoOrcamento: $mesDoOrcamento, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }
}

class $GruposTable extends Grupos with TableInfo<$GruposTable, Grupo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GruposTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> encerradoEm =
      GeneratedColumn<String>(
        'encerrado_em',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($GruposTable.$converterencerradoEmn);
  @override
  List<GeneratedColumn> get $columns => [id, nome, encerradoEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grupos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Grupo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Grupo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Grupo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      encerradoEm: $GruposTable.$converterencerradoEmn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}encerrado_em'],
        ),
      ),
    );
  }

  @override
  $GruposTable createAlias(String alias) {
    return $GruposTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterencerradoEm =
      const ConversorDia();
  static TypeConverter<DateTime?, String?> $converterencerradoEmn =
      NullAwareTypeConverter.wrap($converterencerradoEm);
}

class Grupo extends DataClass implements Insertable<Grupo> {
  final int id;
  final String nome;
  final DateTime? encerradoEm;
  const Grupo({required this.id, required this.nome, this.encerradoEm});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || encerradoEm != null) {
      map['encerrado_em'] = Variable<String>(
        $GruposTable.$converterencerradoEmn.toSql(encerradoEm),
      );
    }
    return map;
  }

  GruposCompanion toCompanion(bool nullToAbsent) {
    return GruposCompanion(
      id: Value(id),
      nome: Value(nome),
      encerradoEm: encerradoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(encerradoEm),
    );
  }

  factory Grupo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Grupo(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      encerradoEm: serializer.fromJson<DateTime?>(json['encerradoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'encerradoEm': serializer.toJson<DateTime?>(encerradoEm),
    };
  }

  Grupo copyWith({
    int? id,
    String? nome,
    Value<DateTime?> encerradoEm = const Value.absent(),
  }) => Grupo(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    encerradoEm: encerradoEm.present ? encerradoEm.value : this.encerradoEm,
  );
  Grupo copyWithCompanion(GruposCompanion data) {
    return Grupo(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      encerradoEm: data.encerradoEm.present
          ? data.encerradoEm.value
          : this.encerradoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Grupo(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('encerradoEm: $encerradoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, encerradoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Grupo &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.encerradoEm == this.encerradoEm);
}

class GruposCompanion extends UpdateCompanion<Grupo> {
  final Value<int> id;
  final Value<String> nome;
  final Value<DateTime?> encerradoEm;
  const GruposCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.encerradoEm = const Value.absent(),
  });
  GruposCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.encerradoEm = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Grupo> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? encerradoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (encerradoEm != null) 'encerrado_em': encerradoEm,
    });
  }

  GruposCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<DateTime?>? encerradoEm,
  }) {
    return GruposCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      encerradoEm: encerradoEm ?? this.encerradoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (encerradoEm.present) {
      map['encerrado_em'] = Variable<String>(
        $GruposTable.$converterencerradoEmn.toSql(encerradoEm.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GruposCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('encerradoEm: $encerradoEm')
          ..write(')'))
        .toString();
  }
}

class $ComprasTable extends Compras with TableInfo<$ComprasTable, Compra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComprasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> dataCompra =
      GeneratedColumn<String>(
        'data_compra',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ComprasTable.$converterdataCompra);
  static const VerificationMeta _valorTotalMeta = const VerificationMeta(
    'valorTotal',
  );
  @override
  late final GeneratedColumn<int> valorTotal = GeneratedColumn<int>(
    'valor_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtdParcelasMeta = const VerificationMeta(
    'qtdParcelas',
  );
  @override
  late final GeneratedColumn<int> qtdParcelas = GeneratedColumn<int>(
    'qtd_parcelas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _mensalMeta = const VerificationMeta('mensal');
  @override
  late final GeneratedColumn<bool> mensal = GeneratedColumn<bool>(
    'mensal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("mensal" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ultimaCompetenciaMeta = const VerificationMeta(
    'ultimaCompetencia',
  );
  @override
  late final GeneratedColumn<String> ultimaCompetencia =
      GeneratedColumn<String>(
        'ultima_competencia',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _grupoIdMeta = const VerificationMeta(
    'grupoId',
  );
  @override
  late final GeneratedColumn<int> grupoId = GeneratedColumn<int>(
    'grupo_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grupos (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _cartaoIdMeta = const VerificationMeta(
    'cartaoId',
  );
  @override
  late final GeneratedColumn<int> cartaoId = GeneratedColumn<int>(
    'cartao_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cartoes_de_credito (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _estornoDeIdMeta = const VerificationMeta(
    'estornoDeId',
  );
  @override
  late final GeneratedColumn<int> estornoDeId = GeneratedColumn<int>(
    'estorno_de_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    descricao,
    dataCompra,
    valorTotal,
    qtdParcelas,
    mensal,
    ultimaCompetencia,
    categoriaId,
    grupoId,
    cartaoId,
    contaId,
    estornoDeId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'compras';
  @override
  VerificationContext validateIntegrity(
    Insertable<Compra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('valor_total')) {
      context.handle(
        _valorTotalMeta,
        valorTotal.isAcceptableOrUnknown(data['valor_total']!, _valorTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_valorTotalMeta);
    }
    if (data.containsKey('qtd_parcelas')) {
      context.handle(
        _qtdParcelasMeta,
        qtdParcelas.isAcceptableOrUnknown(
          data['qtd_parcelas']!,
          _qtdParcelasMeta,
        ),
      );
    }
    if (data.containsKey('mensal')) {
      context.handle(
        _mensalMeta,
        mensal.isAcceptableOrUnknown(data['mensal']!, _mensalMeta),
      );
    }
    if (data.containsKey('ultima_competencia')) {
      context.handle(
        _ultimaCompetenciaMeta,
        ultimaCompetencia.isAcceptableOrUnknown(
          data['ultima_competencia']!,
          _ultimaCompetenciaMeta,
        ),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('grupo_id')) {
      context.handle(
        _grupoIdMeta,
        grupoId.isAcceptableOrUnknown(data['grupo_id']!, _grupoIdMeta),
      );
    }
    if (data.containsKey('cartao_id')) {
      context.handle(
        _cartaoIdMeta,
        cartaoId.isAcceptableOrUnknown(data['cartao_id']!, _cartaoIdMeta),
      );
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    if (data.containsKey('estorno_de_id')) {
      context.handle(
        _estornoDeIdMeta,
        estornoDeId.isAcceptableOrUnknown(
          data['estorno_de_id']!,
          _estornoDeIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Compra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Compra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      dataCompra: $ComprasTable.$converterdataCompra.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data_compra'],
        )!,
      ),
      valorTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_total'],
      )!,
      qtdParcelas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qtd_parcelas'],
      )!,
      mensal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mensal'],
      )!,
      ultimaCompetencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultima_competencia'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      ),
      grupoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grupo_id'],
      ),
      cartaoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cartao_id'],
      ),
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      ),
      estornoDeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estorno_de_id'],
      ),
    );
  }

  @override
  $ComprasTable createAlias(String alias) {
    return $ComprasTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdataCompra =
      const ConversorDia();
}

class Compra extends DataClass implements Insertable<Compra> {
  final int id;
  final String descricao;
  final DateTime dataCompra;
  final int valorTotal;
  final int qtdParcelas;
  final bool mensal;
  final String? ultimaCompetencia;
  final int? categoriaId;
  final int? grupoId;
  final int? cartaoId;
  final int? contaId;

  /// Compra de onde este estorno saiu. Sem chave estrangeira de propósito: a
  /// restauração do backup e a sincronização gravam as compras em qualquer
  /// ordem, e um estorno não deve sumir junto com a compra apagada.
  final int? estornoDeId;
  const Compra({
    required this.id,
    required this.descricao,
    required this.dataCompra,
    required this.valorTotal,
    required this.qtdParcelas,
    required this.mensal,
    this.ultimaCompetencia,
    this.categoriaId,
    this.grupoId,
    this.cartaoId,
    this.contaId,
    this.estornoDeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['descricao'] = Variable<String>(descricao);
    {
      map['data_compra'] = Variable<String>(
        $ComprasTable.$converterdataCompra.toSql(dataCompra),
      );
    }
    map['valor_total'] = Variable<int>(valorTotal);
    map['qtd_parcelas'] = Variable<int>(qtdParcelas);
    map['mensal'] = Variable<bool>(mensal);
    if (!nullToAbsent || ultimaCompetencia != null) {
      map['ultima_competencia'] = Variable<String>(ultimaCompetencia);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<int>(categoriaId);
    }
    if (!nullToAbsent || grupoId != null) {
      map['grupo_id'] = Variable<int>(grupoId);
    }
    if (!nullToAbsent || cartaoId != null) {
      map['cartao_id'] = Variable<int>(cartaoId);
    }
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<int>(contaId);
    }
    if (!nullToAbsent || estornoDeId != null) {
      map['estorno_de_id'] = Variable<int>(estornoDeId);
    }
    return map;
  }

  ComprasCompanion toCompanion(bool nullToAbsent) {
    return ComprasCompanion(
      id: Value(id),
      descricao: Value(descricao),
      dataCompra: Value(dataCompra),
      valorTotal: Value(valorTotal),
      qtdParcelas: Value(qtdParcelas),
      mensal: Value(mensal),
      ultimaCompetencia: ultimaCompetencia == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaCompetencia),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      grupoId: grupoId == null && nullToAbsent
          ? const Value.absent()
          : Value(grupoId),
      cartaoId: cartaoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cartaoId),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
      estornoDeId: estornoDeId == null && nullToAbsent
          ? const Value.absent()
          : Value(estornoDeId),
    );
  }

  factory Compra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Compra(
      id: serializer.fromJson<int>(json['id']),
      descricao: serializer.fromJson<String>(json['descricao']),
      dataCompra: serializer.fromJson<DateTime>(json['dataCompra']),
      valorTotal: serializer.fromJson<int>(json['valorTotal']),
      qtdParcelas: serializer.fromJson<int>(json['qtdParcelas']),
      mensal: serializer.fromJson<bool>(json['mensal']),
      ultimaCompetencia: serializer.fromJson<String?>(
        json['ultimaCompetencia'],
      ),
      categoriaId: serializer.fromJson<int?>(json['categoriaId']),
      grupoId: serializer.fromJson<int?>(json['grupoId']),
      cartaoId: serializer.fromJson<int?>(json['cartaoId']),
      contaId: serializer.fromJson<int?>(json['contaId']),
      estornoDeId: serializer.fromJson<int?>(json['estornoDeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'descricao': serializer.toJson<String>(descricao),
      'dataCompra': serializer.toJson<DateTime>(dataCompra),
      'valorTotal': serializer.toJson<int>(valorTotal),
      'qtdParcelas': serializer.toJson<int>(qtdParcelas),
      'mensal': serializer.toJson<bool>(mensal),
      'ultimaCompetencia': serializer.toJson<String?>(ultimaCompetencia),
      'categoriaId': serializer.toJson<int?>(categoriaId),
      'grupoId': serializer.toJson<int?>(grupoId),
      'cartaoId': serializer.toJson<int?>(cartaoId),
      'contaId': serializer.toJson<int?>(contaId),
      'estornoDeId': serializer.toJson<int?>(estornoDeId),
    };
  }

  Compra copyWith({
    int? id,
    String? descricao,
    DateTime? dataCompra,
    int? valorTotal,
    int? qtdParcelas,
    bool? mensal,
    Value<String?> ultimaCompetencia = const Value.absent(),
    Value<int?> categoriaId = const Value.absent(),
    Value<int?> grupoId = const Value.absent(),
    Value<int?> cartaoId = const Value.absent(),
    Value<int?> contaId = const Value.absent(),
    Value<int?> estornoDeId = const Value.absent(),
  }) => Compra(
    id: id ?? this.id,
    descricao: descricao ?? this.descricao,
    dataCompra: dataCompra ?? this.dataCompra,
    valorTotal: valorTotal ?? this.valorTotal,
    qtdParcelas: qtdParcelas ?? this.qtdParcelas,
    mensal: mensal ?? this.mensal,
    ultimaCompetencia: ultimaCompetencia.present
        ? ultimaCompetencia.value
        : this.ultimaCompetencia,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    grupoId: grupoId.present ? grupoId.value : this.grupoId,
    cartaoId: cartaoId.present ? cartaoId.value : this.cartaoId,
    contaId: contaId.present ? contaId.value : this.contaId,
    estornoDeId: estornoDeId.present ? estornoDeId.value : this.estornoDeId,
  );
  Compra copyWithCompanion(ComprasCompanion data) {
    return Compra(
      id: data.id.present ? data.id.value : this.id,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      dataCompra: data.dataCompra.present
          ? data.dataCompra.value
          : this.dataCompra,
      valorTotal: data.valorTotal.present
          ? data.valorTotal.value
          : this.valorTotal,
      qtdParcelas: data.qtdParcelas.present
          ? data.qtdParcelas.value
          : this.qtdParcelas,
      mensal: data.mensal.present ? data.mensal.value : this.mensal,
      ultimaCompetencia: data.ultimaCompetencia.present
          ? data.ultimaCompetencia.value
          : this.ultimaCompetencia,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      grupoId: data.grupoId.present ? data.grupoId.value : this.grupoId,
      cartaoId: data.cartaoId.present ? data.cartaoId.value : this.cartaoId,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
      estornoDeId: data.estornoDeId.present
          ? data.estornoDeId.value
          : this.estornoDeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Compra(')
          ..write('id: $id, ')
          ..write('descricao: $descricao, ')
          ..write('dataCompra: $dataCompra, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('qtdParcelas: $qtdParcelas, ')
          ..write('mensal: $mensal, ')
          ..write('ultimaCompetencia: $ultimaCompetencia, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('grupoId: $grupoId, ')
          ..write('cartaoId: $cartaoId, ')
          ..write('contaId: $contaId, ')
          ..write('estornoDeId: $estornoDeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    descricao,
    dataCompra,
    valorTotal,
    qtdParcelas,
    mensal,
    ultimaCompetencia,
    categoriaId,
    grupoId,
    cartaoId,
    contaId,
    estornoDeId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Compra &&
          other.id == this.id &&
          other.descricao == this.descricao &&
          other.dataCompra == this.dataCompra &&
          other.valorTotal == this.valorTotal &&
          other.qtdParcelas == this.qtdParcelas &&
          other.mensal == this.mensal &&
          other.ultimaCompetencia == this.ultimaCompetencia &&
          other.categoriaId == this.categoriaId &&
          other.grupoId == this.grupoId &&
          other.cartaoId == this.cartaoId &&
          other.contaId == this.contaId &&
          other.estornoDeId == this.estornoDeId);
}

class ComprasCompanion extends UpdateCompanion<Compra> {
  final Value<int> id;
  final Value<String> descricao;
  final Value<DateTime> dataCompra;
  final Value<int> valorTotal;
  final Value<int> qtdParcelas;
  final Value<bool> mensal;
  final Value<String?> ultimaCompetencia;
  final Value<int?> categoriaId;
  final Value<int?> grupoId;
  final Value<int?> cartaoId;
  final Value<int?> contaId;
  final Value<int?> estornoDeId;
  const ComprasCompanion({
    this.id = const Value.absent(),
    this.descricao = const Value.absent(),
    this.dataCompra = const Value.absent(),
    this.valorTotal = const Value.absent(),
    this.qtdParcelas = const Value.absent(),
    this.mensal = const Value.absent(),
    this.ultimaCompetencia = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.cartaoId = const Value.absent(),
    this.contaId = const Value.absent(),
    this.estornoDeId = const Value.absent(),
  });
  ComprasCompanion.insert({
    this.id = const Value.absent(),
    required String descricao,
    required DateTime dataCompra,
    required int valorTotal,
    this.qtdParcelas = const Value.absent(),
    this.mensal = const Value.absent(),
    this.ultimaCompetencia = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.cartaoId = const Value.absent(),
    this.contaId = const Value.absent(),
    this.estornoDeId = const Value.absent(),
  }) : descricao = Value(descricao),
       dataCompra = Value(dataCompra),
       valorTotal = Value(valorTotal);
  static Insertable<Compra> custom({
    Expression<int>? id,
    Expression<String>? descricao,
    Expression<String>? dataCompra,
    Expression<int>? valorTotal,
    Expression<int>? qtdParcelas,
    Expression<bool>? mensal,
    Expression<String>? ultimaCompetencia,
    Expression<int>? categoriaId,
    Expression<int>? grupoId,
    Expression<int>? cartaoId,
    Expression<int>? contaId,
    Expression<int>? estornoDeId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (descricao != null) 'descricao': descricao,
      if (dataCompra != null) 'data_compra': dataCompra,
      if (valorTotal != null) 'valor_total': valorTotal,
      if (qtdParcelas != null) 'qtd_parcelas': qtdParcelas,
      if (mensal != null) 'mensal': mensal,
      if (ultimaCompetencia != null) 'ultima_competencia': ultimaCompetencia,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (grupoId != null) 'grupo_id': grupoId,
      if (cartaoId != null) 'cartao_id': cartaoId,
      if (contaId != null) 'conta_id': contaId,
      if (estornoDeId != null) 'estorno_de_id': estornoDeId,
    });
  }

  ComprasCompanion copyWith({
    Value<int>? id,
    Value<String>? descricao,
    Value<DateTime>? dataCompra,
    Value<int>? valorTotal,
    Value<int>? qtdParcelas,
    Value<bool>? mensal,
    Value<String?>? ultimaCompetencia,
    Value<int?>? categoriaId,
    Value<int?>? grupoId,
    Value<int?>? cartaoId,
    Value<int?>? contaId,
    Value<int?>? estornoDeId,
  }) {
    return ComprasCompanion(
      id: id ?? this.id,
      descricao: descricao ?? this.descricao,
      dataCompra: dataCompra ?? this.dataCompra,
      valorTotal: valorTotal ?? this.valorTotal,
      qtdParcelas: qtdParcelas ?? this.qtdParcelas,
      mensal: mensal ?? this.mensal,
      ultimaCompetencia: ultimaCompetencia ?? this.ultimaCompetencia,
      categoriaId: categoriaId ?? this.categoriaId,
      grupoId: grupoId ?? this.grupoId,
      cartaoId: cartaoId ?? this.cartaoId,
      contaId: contaId ?? this.contaId,
      estornoDeId: estornoDeId ?? this.estornoDeId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (dataCompra.present) {
      map['data_compra'] = Variable<String>(
        $ComprasTable.$converterdataCompra.toSql(dataCompra.value),
      );
    }
    if (valorTotal.present) {
      map['valor_total'] = Variable<int>(valorTotal.value);
    }
    if (qtdParcelas.present) {
      map['qtd_parcelas'] = Variable<int>(qtdParcelas.value);
    }
    if (mensal.present) {
      map['mensal'] = Variable<bool>(mensal.value);
    }
    if (ultimaCompetencia.present) {
      map['ultima_competencia'] = Variable<String>(ultimaCompetencia.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (grupoId.present) {
      map['grupo_id'] = Variable<int>(grupoId.value);
    }
    if (cartaoId.present) {
      map['cartao_id'] = Variable<int>(cartaoId.value);
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    if (estornoDeId.present) {
      map['estorno_de_id'] = Variable<int>(estornoDeId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComprasCompanion(')
          ..write('id: $id, ')
          ..write('descricao: $descricao, ')
          ..write('dataCompra: $dataCompra, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('qtdParcelas: $qtdParcelas, ')
          ..write('mensal: $mensal, ')
          ..write('ultimaCompetencia: $ultimaCompetencia, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('grupoId: $grupoId, ')
          ..write('cartaoId: $cartaoId, ')
          ..write('contaId: $contaId, ')
          ..write('estornoDeId: $estornoDeId')
          ..write(')'))
        .toString();
  }
}

class $ParcelasTable extends Parcelas with TableInfo<$ParcelasTable, Parcela> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParcelasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _compraIdMeta = const VerificationMeta(
    'compraId',
  );
  @override
  late final GeneratedColumn<int> compraId = GeneratedColumn<int>(
    'compra_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES compras (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<int> numero = GeneratedColumn<int>(
    'numero',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _competenciaMeta = const VerificationMeta(
    'competencia',
  );
  @override
  late final GeneratedColumn<String> competencia = GeneratedColumn<String>(
    'competencia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    compraId,
    numero,
    competencia,
    valor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parcelas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Parcela> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('compra_id')) {
      context.handle(
        _compraIdMeta,
        compraId.isAcceptableOrUnknown(data['compra_id']!, _compraIdMeta),
      );
    } else if (isInserting) {
      context.missing(_compraIdMeta);
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    if (data.containsKey('competencia')) {
      context.handle(
        _competenciaMeta,
        competencia.isAcceptableOrUnknown(
          data['competencia']!,
          _competenciaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competenciaMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {compraId, numero},
  ];
  @override
  Parcela map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Parcela(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      compraId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}compra_id'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero'],
      )!,
      competencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competencia'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $ParcelasTable createAlias(String alias) {
    return $ParcelasTable(attachedDatabase, alias);
  }
}

class Parcela extends DataClass implements Insertable<Parcela> {
  final int id;
  final int compraId;
  final int numero;
  final String competencia;
  final int valor;
  const Parcela({
    required this.id,
    required this.compraId,
    required this.numero,
    required this.competencia,
    required this.valor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['compra_id'] = Variable<int>(compraId);
    map['numero'] = Variable<int>(numero);
    map['competencia'] = Variable<String>(competencia);
    map['valor'] = Variable<int>(valor);
    return map;
  }

  ParcelasCompanion toCompanion(bool nullToAbsent) {
    return ParcelasCompanion(
      id: Value(id),
      compraId: Value(compraId),
      numero: Value(numero),
      competencia: Value(competencia),
      valor: Value(valor),
    );
  }

  factory Parcela.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Parcela(
      id: serializer.fromJson<int>(json['id']),
      compraId: serializer.fromJson<int>(json['compraId']),
      numero: serializer.fromJson<int>(json['numero']),
      competencia: serializer.fromJson<String>(json['competencia']),
      valor: serializer.fromJson<int>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'compraId': serializer.toJson<int>(compraId),
      'numero': serializer.toJson<int>(numero),
      'competencia': serializer.toJson<String>(competencia),
      'valor': serializer.toJson<int>(valor),
    };
  }

  Parcela copyWith({
    int? id,
    int? compraId,
    int? numero,
    String? competencia,
    int? valor,
  }) => Parcela(
    id: id ?? this.id,
    compraId: compraId ?? this.compraId,
    numero: numero ?? this.numero,
    competencia: competencia ?? this.competencia,
    valor: valor ?? this.valor,
  );
  Parcela copyWithCompanion(ParcelasCompanion data) {
    return Parcela(
      id: data.id.present ? data.id.value : this.id,
      compraId: data.compraId.present ? data.compraId.value : this.compraId,
      numero: data.numero.present ? data.numero.value : this.numero,
      competencia: data.competencia.present
          ? data.competencia.value
          : this.competencia,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Parcela(')
          ..write('id: $id, ')
          ..write('compraId: $compraId, ')
          ..write('numero: $numero, ')
          ..write('competencia: $competencia, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, compraId, numero, competencia, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Parcela &&
          other.id == this.id &&
          other.compraId == this.compraId &&
          other.numero == this.numero &&
          other.competencia == this.competencia &&
          other.valor == this.valor);
}

class ParcelasCompanion extends UpdateCompanion<Parcela> {
  final Value<int> id;
  final Value<int> compraId;
  final Value<int> numero;
  final Value<String> competencia;
  final Value<int> valor;
  const ParcelasCompanion({
    this.id = const Value.absent(),
    this.compraId = const Value.absent(),
    this.numero = const Value.absent(),
    this.competencia = const Value.absent(),
    this.valor = const Value.absent(),
  });
  ParcelasCompanion.insert({
    this.id = const Value.absent(),
    required int compraId,
    required int numero,
    required String competencia,
    required int valor,
  }) : compraId = Value(compraId),
       numero = Value(numero),
       competencia = Value(competencia),
       valor = Value(valor);
  static Insertable<Parcela> custom({
    Expression<int>? id,
    Expression<int>? compraId,
    Expression<int>? numero,
    Expression<String>? competencia,
    Expression<int>? valor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (compraId != null) 'compra_id': compraId,
      if (numero != null) 'numero': numero,
      if (competencia != null) 'competencia': competencia,
      if (valor != null) 'valor': valor,
    });
  }

  ParcelasCompanion copyWith({
    Value<int>? id,
    Value<int>? compraId,
    Value<int>? numero,
    Value<String>? competencia,
    Value<int>? valor,
  }) {
    return ParcelasCompanion(
      id: id ?? this.id,
      compraId: compraId ?? this.compraId,
      numero: numero ?? this.numero,
      competencia: competencia ?? this.competencia,
      valor: valor ?? this.valor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (compraId.present) {
      map['compra_id'] = Variable<int>(compraId.value);
    }
    if (numero.present) {
      map['numero'] = Variable<int>(numero.value);
    }
    if (competencia.present) {
      map['competencia'] = Variable<String>(competencia.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParcelasCompanion(')
          ..write('id: $id, ')
          ..write('compraId: $compraId, ')
          ..write('numero: $numero, ')
          ..write('competencia: $competencia, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }
}

class $CobrancasTable extends Cobrancas
    with TableInfo<$CobrancasTable, Cobranca> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CobrancasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _parcelaIdMeta = const VerificationMeta(
    'parcelaId',
  );
  @override
  late final GeneratedColumn<int> parcelaId = GeneratedColumn<int>(
    'parcela_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES parcelas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pessoaIdMeta = const VerificationMeta(
    'pessoaId',
  );
  @override
  late final GeneratedColumn<int> pessoaId = GeneratedColumn<int>(
    'pessoa_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id)',
    ),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> vencimento =
      GeneratedColumn<String>(
        'vencimento',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CobrancasTable.$convertervencimento);
  static const VerificationMeta _enviadaEmMeta = const VerificationMeta(
    'enviadaEm',
  );
  @override
  late final GeneratedColumn<DateTime> enviadaEm = GeneratedColumn<DateTime>(
    'enviada_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parcelaId,
    pessoaId,
    valor,
    vencimento,
    enviadaEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cobrancas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cobranca> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('parcela_id')) {
      context.handle(
        _parcelaIdMeta,
        parcelaId.isAcceptableOrUnknown(data['parcela_id']!, _parcelaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_parcelaIdMeta);
    }
    if (data.containsKey('pessoa_id')) {
      context.handle(
        _pessoaIdMeta,
        pessoaId.isAcceptableOrUnknown(data['pessoa_id']!, _pessoaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pessoaIdMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('enviada_em')) {
      context.handle(
        _enviadaEmMeta,
        enviadaEm.isAcceptableOrUnknown(data['enviada_em']!, _enviadaEmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cobranca map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cobranca(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      parcelaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parcela_id'],
      )!,
      pessoaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pessoa_id'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      vencimento: $CobrancasTable.$convertervencimento.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vencimento'],
        )!,
      ),
      enviadaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}enviada_em'],
      ),
    );
  }

  @override
  $CobrancasTable createAlias(String alias) {
    return $CobrancasTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertervencimento =
      const ConversorDia();
}

class Cobranca extends DataClass implements Insertable<Cobranca> {
  final int id;
  final int parcelaId;
  final int pessoaId;
  final int valor;
  final DateTime vencimento;
  final DateTime? enviadaEm;
  const Cobranca({
    required this.id,
    required this.parcelaId,
    required this.pessoaId,
    required this.valor,
    required this.vencimento,
    this.enviadaEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['parcela_id'] = Variable<int>(parcelaId);
    map['pessoa_id'] = Variable<int>(pessoaId);
    map['valor'] = Variable<int>(valor);
    {
      map['vencimento'] = Variable<String>(
        $CobrancasTable.$convertervencimento.toSql(vencimento),
      );
    }
    if (!nullToAbsent || enviadaEm != null) {
      map['enviada_em'] = Variable<DateTime>(enviadaEm);
    }
    return map;
  }

  CobrancasCompanion toCompanion(bool nullToAbsent) {
    return CobrancasCompanion(
      id: Value(id),
      parcelaId: Value(parcelaId),
      pessoaId: Value(pessoaId),
      valor: Value(valor),
      vencimento: Value(vencimento),
      enviadaEm: enviadaEm == null && nullToAbsent
          ? const Value.absent()
          : Value(enviadaEm),
    );
  }

  factory Cobranca.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cobranca(
      id: serializer.fromJson<int>(json['id']),
      parcelaId: serializer.fromJson<int>(json['parcelaId']),
      pessoaId: serializer.fromJson<int>(json['pessoaId']),
      valor: serializer.fromJson<int>(json['valor']),
      vencimento: serializer.fromJson<DateTime>(json['vencimento']),
      enviadaEm: serializer.fromJson<DateTime?>(json['enviadaEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'parcelaId': serializer.toJson<int>(parcelaId),
      'pessoaId': serializer.toJson<int>(pessoaId),
      'valor': serializer.toJson<int>(valor),
      'vencimento': serializer.toJson<DateTime>(vencimento),
      'enviadaEm': serializer.toJson<DateTime?>(enviadaEm),
    };
  }

  Cobranca copyWith({
    int? id,
    int? parcelaId,
    int? pessoaId,
    int? valor,
    DateTime? vencimento,
    Value<DateTime?> enviadaEm = const Value.absent(),
  }) => Cobranca(
    id: id ?? this.id,
    parcelaId: parcelaId ?? this.parcelaId,
    pessoaId: pessoaId ?? this.pessoaId,
    valor: valor ?? this.valor,
    vencimento: vencimento ?? this.vencimento,
    enviadaEm: enviadaEm.present ? enviadaEm.value : this.enviadaEm,
  );
  Cobranca copyWithCompanion(CobrancasCompanion data) {
    return Cobranca(
      id: data.id.present ? data.id.value : this.id,
      parcelaId: data.parcelaId.present ? data.parcelaId.value : this.parcelaId,
      pessoaId: data.pessoaId.present ? data.pessoaId.value : this.pessoaId,
      valor: data.valor.present ? data.valor.value : this.valor,
      vencimento: data.vencimento.present
          ? data.vencimento.value
          : this.vencimento,
      enviadaEm: data.enviadaEm.present ? data.enviadaEm.value : this.enviadaEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cobranca(')
          ..write('id: $id, ')
          ..write('parcelaId: $parcelaId, ')
          ..write('pessoaId: $pessoaId, ')
          ..write('valor: $valor, ')
          ..write('vencimento: $vencimento, ')
          ..write('enviadaEm: $enviadaEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, parcelaId, pessoaId, valor, vencimento, enviadaEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cobranca &&
          other.id == this.id &&
          other.parcelaId == this.parcelaId &&
          other.pessoaId == this.pessoaId &&
          other.valor == this.valor &&
          other.vencimento == this.vencimento &&
          other.enviadaEm == this.enviadaEm);
}

class CobrancasCompanion extends UpdateCompanion<Cobranca> {
  final Value<int> id;
  final Value<int> parcelaId;
  final Value<int> pessoaId;
  final Value<int> valor;
  final Value<DateTime> vencimento;
  final Value<DateTime?> enviadaEm;
  const CobrancasCompanion({
    this.id = const Value.absent(),
    this.parcelaId = const Value.absent(),
    this.pessoaId = const Value.absent(),
    this.valor = const Value.absent(),
    this.vencimento = const Value.absent(),
    this.enviadaEm = const Value.absent(),
  });
  CobrancasCompanion.insert({
    this.id = const Value.absent(),
    required int parcelaId,
    required int pessoaId,
    required int valor,
    required DateTime vencimento,
    this.enviadaEm = const Value.absent(),
  }) : parcelaId = Value(parcelaId),
       pessoaId = Value(pessoaId),
       valor = Value(valor),
       vencimento = Value(vencimento);
  static Insertable<Cobranca> custom({
    Expression<int>? id,
    Expression<int>? parcelaId,
    Expression<int>? pessoaId,
    Expression<int>? valor,
    Expression<String>? vencimento,
    Expression<DateTime>? enviadaEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parcelaId != null) 'parcela_id': parcelaId,
      if (pessoaId != null) 'pessoa_id': pessoaId,
      if (valor != null) 'valor': valor,
      if (vencimento != null) 'vencimento': vencimento,
      if (enviadaEm != null) 'enviada_em': enviadaEm,
    });
  }

  CobrancasCompanion copyWith({
    Value<int>? id,
    Value<int>? parcelaId,
    Value<int>? pessoaId,
    Value<int>? valor,
    Value<DateTime>? vencimento,
    Value<DateTime?>? enviadaEm,
  }) {
    return CobrancasCompanion(
      id: id ?? this.id,
      parcelaId: parcelaId ?? this.parcelaId,
      pessoaId: pessoaId ?? this.pessoaId,
      valor: valor ?? this.valor,
      vencimento: vencimento ?? this.vencimento,
      enviadaEm: enviadaEm ?? this.enviadaEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (parcelaId.present) {
      map['parcela_id'] = Variable<int>(parcelaId.value);
    }
    if (pessoaId.present) {
      map['pessoa_id'] = Variable<int>(pessoaId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (vencimento.present) {
      map['vencimento'] = Variable<String>(
        $CobrancasTable.$convertervencimento.toSql(vencimento.value),
      );
    }
    if (enviadaEm.present) {
      map['enviada_em'] = Variable<DateTime>(enviadaEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CobrancasCompanion(')
          ..write('id: $id, ')
          ..write('parcelaId: $parcelaId, ')
          ..write('pessoaId: $pessoaId, ')
          ..write('valor: $valor, ')
          ..write('vencimento: $vencimento, ')
          ..write('enviadaEm: $enviadaEm')
          ..write(')'))
        .toString();
  }
}

class $RecebimentosTable extends Recebimentos
    with TableInfo<$RecebimentosTable, Recebimento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecebimentosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cobrancaIdMeta = const VerificationMeta(
    'cobrancaId',
  );
  @override
  late final GeneratedColumn<int> cobrancaId = GeneratedColumn<int>(
    'cobranca_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cobrancas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> recebidoEm =
      GeneratedColumn<String>(
        'recebido_em',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RecebimentosTable.$converterrecebidoEm);
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cobrancaId,
    valor,
    recebidoEm,
    contaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recebimentos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recebimento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cobranca_id')) {
      context.handle(
        _cobrancaIdMeta,
        cobrancaId.isAcceptableOrUnknown(data['cobranca_id']!, _cobrancaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cobrancaIdMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recebimento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recebimento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cobrancaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cobranca_id'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      recebidoEm: $RecebimentosTable.$converterrecebidoEm.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recebido_em'],
        )!,
      ),
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      ),
    );
  }

  @override
  $RecebimentosTable createAlias(String alias) {
    return $RecebimentosTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterrecebidoEm =
      const ConversorDia();
}

class Recebimento extends DataClass implements Insertable<Recebimento> {
  final int id;
  final int cobrancaId;
  final int valor;
  final DateTime recebidoEm;

  /// Conta em que o dinheiro caiu de volta.
  final int? contaId;
  const Recebimento({
    required this.id,
    required this.cobrancaId,
    required this.valor,
    required this.recebidoEm,
    this.contaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cobranca_id'] = Variable<int>(cobrancaId);
    map['valor'] = Variable<int>(valor);
    {
      map['recebido_em'] = Variable<String>(
        $RecebimentosTable.$converterrecebidoEm.toSql(recebidoEm),
      );
    }
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<int>(contaId);
    }
    return map;
  }

  RecebimentosCompanion toCompanion(bool nullToAbsent) {
    return RecebimentosCompanion(
      id: Value(id),
      cobrancaId: Value(cobrancaId),
      valor: Value(valor),
      recebidoEm: Value(recebidoEm),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
    );
  }

  factory Recebimento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recebimento(
      id: serializer.fromJson<int>(json['id']),
      cobrancaId: serializer.fromJson<int>(json['cobrancaId']),
      valor: serializer.fromJson<int>(json['valor']),
      recebidoEm: serializer.fromJson<DateTime>(json['recebidoEm']),
      contaId: serializer.fromJson<int?>(json['contaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cobrancaId': serializer.toJson<int>(cobrancaId),
      'valor': serializer.toJson<int>(valor),
      'recebidoEm': serializer.toJson<DateTime>(recebidoEm),
      'contaId': serializer.toJson<int?>(contaId),
    };
  }

  Recebimento copyWith({
    int? id,
    int? cobrancaId,
    int? valor,
    DateTime? recebidoEm,
    Value<int?> contaId = const Value.absent(),
  }) => Recebimento(
    id: id ?? this.id,
    cobrancaId: cobrancaId ?? this.cobrancaId,
    valor: valor ?? this.valor,
    recebidoEm: recebidoEm ?? this.recebidoEm,
    contaId: contaId.present ? contaId.value : this.contaId,
  );
  Recebimento copyWithCompanion(RecebimentosCompanion data) {
    return Recebimento(
      id: data.id.present ? data.id.value : this.id,
      cobrancaId: data.cobrancaId.present
          ? data.cobrancaId.value
          : this.cobrancaId,
      valor: data.valor.present ? data.valor.value : this.valor,
      recebidoEm: data.recebidoEm.present
          ? data.recebidoEm.value
          : this.recebidoEm,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recebimento(')
          ..write('id: $id, ')
          ..write('cobrancaId: $cobrancaId, ')
          ..write('valor: $valor, ')
          ..write('recebidoEm: $recebidoEm, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cobrancaId, valor, recebidoEm, contaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recebimento &&
          other.id == this.id &&
          other.cobrancaId == this.cobrancaId &&
          other.valor == this.valor &&
          other.recebidoEm == this.recebidoEm &&
          other.contaId == this.contaId);
}

class RecebimentosCompanion extends UpdateCompanion<Recebimento> {
  final Value<int> id;
  final Value<int> cobrancaId;
  final Value<int> valor;
  final Value<DateTime> recebidoEm;
  final Value<int?> contaId;
  const RecebimentosCompanion({
    this.id = const Value.absent(),
    this.cobrancaId = const Value.absent(),
    this.valor = const Value.absent(),
    this.recebidoEm = const Value.absent(),
    this.contaId = const Value.absent(),
  });
  RecebimentosCompanion.insert({
    this.id = const Value.absent(),
    required int cobrancaId,
    required int valor,
    required DateTime recebidoEm,
    this.contaId = const Value.absent(),
  }) : cobrancaId = Value(cobrancaId),
       valor = Value(valor),
       recebidoEm = Value(recebidoEm);
  static Insertable<Recebimento> custom({
    Expression<int>? id,
    Expression<int>? cobrancaId,
    Expression<int>? valor,
    Expression<String>? recebidoEm,
    Expression<int>? contaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cobrancaId != null) 'cobranca_id': cobrancaId,
      if (valor != null) 'valor': valor,
      if (recebidoEm != null) 'recebido_em': recebidoEm,
      if (contaId != null) 'conta_id': contaId,
    });
  }

  RecebimentosCompanion copyWith({
    Value<int>? id,
    Value<int>? cobrancaId,
    Value<int>? valor,
    Value<DateTime>? recebidoEm,
    Value<int?>? contaId,
  }) {
    return RecebimentosCompanion(
      id: id ?? this.id,
      cobrancaId: cobrancaId ?? this.cobrancaId,
      valor: valor ?? this.valor,
      recebidoEm: recebidoEm ?? this.recebidoEm,
      contaId: contaId ?? this.contaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cobrancaId.present) {
      map['cobranca_id'] = Variable<int>(cobrancaId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (recebidoEm.present) {
      map['recebido_em'] = Variable<String>(
        $RecebimentosTable.$converterrecebidoEm.toSql(recebidoEm.value),
      );
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecebimentosCompanion(')
          ..write('id: $id, ')
          ..write('cobrancaId: $cobrancaId, ')
          ..write('valor: $valor, ')
          ..write('recebidoEm: $recebidoEm, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }
}

class $TransferenciasTable extends Transferencias
    with TableInfo<$TransferenciasTable, TransferenciaDeConta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransferenciasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _deContaIdMeta = const VerificationMeta(
    'deContaId',
  );
  @override
  late final GeneratedColumn<int> deContaId = GeneratedColumn<int>(
    'de_conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _paraContaIdMeta = const VerificationMeta(
    'paraContaId',
  );
  @override
  late final GeneratedColumn<int> paraContaId = GeneratedColumn<int>(
    'para_conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> data =
      GeneratedColumn<String>(
        'data',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TransferenciasTable.$converterdata);
  static const VerificationMeta _observacaoMeta = const VerificationMeta(
    'observacao',
  );
  @override
  late final GeneratedColumn<String> observacao = GeneratedColumn<String>(
    'observacao',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 120),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deContaId,
    paraContaId,
    valor,
    data,
    observacao,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transferencias';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransferenciaDeConta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('de_conta_id')) {
      context.handle(
        _deContaIdMeta,
        deContaId.isAcceptableOrUnknown(data['de_conta_id']!, _deContaIdMeta),
      );
    }
    if (data.containsKey('para_conta_id')) {
      context.handle(
        _paraContaIdMeta,
        paraContaId.isAcceptableOrUnknown(
          data['para_conta_id']!,
          _paraContaIdMeta,
        ),
      );
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('observacao')) {
      context.handle(
        _observacaoMeta,
        observacao.isAcceptableOrUnknown(data['observacao']!, _observacaoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransferenciaDeConta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransferenciaDeConta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deContaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}de_conta_id'],
      ),
      paraContaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}para_conta_id'],
      ),
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      data: $TransferenciasTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
      observacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacao'],
      ),
    );
  }

  @override
  $TransferenciasTable createAlias(String alias) {
    return $TransferenciasTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdata = const ConversorDia();
}

class TransferenciaDeConta extends DataClass
    implements Insertable<TransferenciaDeConta> {
  final int id;
  final int? deContaId;
  final int? paraContaId;
  final int valor;
  final DateTime data;
  final String? observacao;
  const TransferenciaDeConta({
    required this.id,
    this.deContaId,
    this.paraContaId,
    required this.valor,
    required this.data,
    this.observacao,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || deContaId != null) {
      map['de_conta_id'] = Variable<int>(deContaId);
    }
    if (!nullToAbsent || paraContaId != null) {
      map['para_conta_id'] = Variable<int>(paraContaId);
    }
    map['valor'] = Variable<int>(valor);
    {
      map['data'] = Variable<String>(
        $TransferenciasTable.$converterdata.toSql(data),
      );
    }
    if (!nullToAbsent || observacao != null) {
      map['observacao'] = Variable<String>(observacao);
    }
    return map;
  }

  TransferenciasCompanion toCompanion(bool nullToAbsent) {
    return TransferenciasCompanion(
      id: Value(id),
      deContaId: deContaId == null && nullToAbsent
          ? const Value.absent()
          : Value(deContaId),
      paraContaId: paraContaId == null && nullToAbsent
          ? const Value.absent()
          : Value(paraContaId),
      valor: Value(valor),
      data: Value(data),
      observacao: observacao == null && nullToAbsent
          ? const Value.absent()
          : Value(observacao),
    );
  }

  factory TransferenciaDeConta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransferenciaDeConta(
      id: serializer.fromJson<int>(json['id']),
      deContaId: serializer.fromJson<int?>(json['deContaId']),
      paraContaId: serializer.fromJson<int?>(json['paraContaId']),
      valor: serializer.fromJson<int>(json['valor']),
      data: serializer.fromJson<DateTime>(json['data']),
      observacao: serializer.fromJson<String?>(json['observacao']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deContaId': serializer.toJson<int?>(deContaId),
      'paraContaId': serializer.toJson<int?>(paraContaId),
      'valor': serializer.toJson<int>(valor),
      'data': serializer.toJson<DateTime>(data),
      'observacao': serializer.toJson<String?>(observacao),
    };
  }

  TransferenciaDeConta copyWith({
    int? id,
    Value<int?> deContaId = const Value.absent(),
    Value<int?> paraContaId = const Value.absent(),
    int? valor,
    DateTime? data,
    Value<String?> observacao = const Value.absent(),
  }) => TransferenciaDeConta(
    id: id ?? this.id,
    deContaId: deContaId.present ? deContaId.value : this.deContaId,
    paraContaId: paraContaId.present ? paraContaId.value : this.paraContaId,
    valor: valor ?? this.valor,
    data: data ?? this.data,
    observacao: observacao.present ? observacao.value : this.observacao,
  );
  TransferenciaDeConta copyWithCompanion(TransferenciasCompanion data) {
    return TransferenciaDeConta(
      id: data.id.present ? data.id.value : this.id,
      deContaId: data.deContaId.present ? data.deContaId.value : this.deContaId,
      paraContaId: data.paraContaId.present
          ? data.paraContaId.value
          : this.paraContaId,
      valor: data.valor.present ? data.valor.value : this.valor,
      data: data.data.present ? data.data.value : this.data,
      observacao: data.observacao.present
          ? data.observacao.value
          : this.observacao,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransferenciaDeConta(')
          ..write('id: $id, ')
          ..write('deContaId: $deContaId, ')
          ..write('paraContaId: $paraContaId, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('observacao: $observacao')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deContaId, paraContaId, valor, data, observacao);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransferenciaDeConta &&
          other.id == this.id &&
          other.deContaId == this.deContaId &&
          other.paraContaId == this.paraContaId &&
          other.valor == this.valor &&
          other.data == this.data &&
          other.observacao == this.observacao);
}

class TransferenciasCompanion extends UpdateCompanion<TransferenciaDeConta> {
  final Value<int> id;
  final Value<int?> deContaId;
  final Value<int?> paraContaId;
  final Value<int> valor;
  final Value<DateTime> data;
  final Value<String?> observacao;
  const TransferenciasCompanion({
    this.id = const Value.absent(),
    this.deContaId = const Value.absent(),
    this.paraContaId = const Value.absent(),
    this.valor = const Value.absent(),
    this.data = const Value.absent(),
    this.observacao = const Value.absent(),
  });
  TransferenciasCompanion.insert({
    this.id = const Value.absent(),
    this.deContaId = const Value.absent(),
    this.paraContaId = const Value.absent(),
    required int valor,
    required DateTime data,
    this.observacao = const Value.absent(),
  }) : valor = Value(valor),
       data = Value(data);
  static Insertable<TransferenciaDeConta> custom({
    Expression<int>? id,
    Expression<int>? deContaId,
    Expression<int>? paraContaId,
    Expression<int>? valor,
    Expression<String>? data,
    Expression<String>? observacao,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deContaId != null) 'de_conta_id': deContaId,
      if (paraContaId != null) 'para_conta_id': paraContaId,
      if (valor != null) 'valor': valor,
      if (data != null) 'data': data,
      if (observacao != null) 'observacao': observacao,
    });
  }

  TransferenciasCompanion copyWith({
    Value<int>? id,
    Value<int?>? deContaId,
    Value<int?>? paraContaId,
    Value<int>? valor,
    Value<DateTime>? data,
    Value<String?>? observacao,
  }) {
    return TransferenciasCompanion(
      id: id ?? this.id,
      deContaId: deContaId ?? this.deContaId,
      paraContaId: paraContaId ?? this.paraContaId,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      observacao: observacao ?? this.observacao,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deContaId.present) {
      map['de_conta_id'] = Variable<int>(deContaId.value);
    }
    if (paraContaId.present) {
      map['para_conta_id'] = Variable<int>(paraContaId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $TransferenciasTable.$converterdata.toSql(data.value),
      );
    }
    if (observacao.present) {
      map['observacao'] = Variable<String>(observacao.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransferenciasCompanion(')
          ..write('id: $id, ')
          ..write('deContaId: $deContaId, ')
          ..write('paraContaId: $paraContaId, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('observacao: $observacao')
          ..write(')'))
        .toString();
  }
}

class $ChavesPixTable extends ChavesPix
    with TableInfo<$ChavesPixTable, ChavePix> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChavesPixTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _apelidoMeta = const VerificationMeta(
    'apelido',
  );
  @override
  late final GeneratedColumn<String> apelido = GeneratedColumn<String>(
    'apelido',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chaveMeta = const VerificationMeta('chave');
  @override
  late final GeneratedColumn<String> chave = GeneratedColumn<String>(
    'chave',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 140,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _padraoMeta = const VerificationMeta('padrao');
  @override
  late final GeneratedColumn<bool> padrao = GeneratedColumn<bool>(
    'padrao',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("padrao" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _titularMeta = const VerificationMeta(
    'titular',
  );
  @override
  late final GeneratedColumn<String> titular = GeneratedColumn<String>(
    'titular',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cidadeMeta = const VerificationMeta('cidade');
  @override
  late final GeneratedColumn<String> cidade = GeneratedColumn<String>(
    'cidade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    apelido,
    tipo,
    chave,
    padrao,
    titular,
    cidade,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chaves_pix';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChavePix> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('apelido')) {
      context.handle(
        _apelidoMeta,
        apelido.isAcceptableOrUnknown(data['apelido']!, _apelidoMeta),
      );
    } else if (isInserting) {
      context.missing(_apelidoMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('chave')) {
      context.handle(
        _chaveMeta,
        chave.isAcceptableOrUnknown(data['chave']!, _chaveMeta),
      );
    } else if (isInserting) {
      context.missing(_chaveMeta);
    }
    if (data.containsKey('padrao')) {
      context.handle(
        _padraoMeta,
        padrao.isAcceptableOrUnknown(data['padrao']!, _padraoMeta),
      );
    }
    if (data.containsKey('titular')) {
      context.handle(
        _titularMeta,
        titular.isAcceptableOrUnknown(data['titular']!, _titularMeta),
      );
    }
    if (data.containsKey('cidade')) {
      context.handle(
        _cidadeMeta,
        cidade.isAcceptableOrUnknown(data['cidade']!, _cidadeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChavePix map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChavePix(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      apelido: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apelido'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      chave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave'],
      )!,
      padrao: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}padrao'],
      )!,
      titular: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titular'],
      ),
      cidade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cidade'],
      ),
    );
  }

  @override
  $ChavesPixTable createAlias(String alias) {
    return $ChavesPixTable(attachedDatabase, alias);
  }
}

class ChavePix extends DataClass implements Insertable<ChavePix> {
  final int id;
  final String apelido;
  final String tipo;
  final String chave;
  final bool padrao;
  final String? titular;
  final String? cidade;
  const ChavePix({
    required this.id,
    required this.apelido,
    required this.tipo,
    required this.chave,
    required this.padrao,
    this.titular,
    this.cidade,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['apelido'] = Variable<String>(apelido);
    map['tipo'] = Variable<String>(tipo);
    map['chave'] = Variable<String>(chave);
    map['padrao'] = Variable<bool>(padrao);
    if (!nullToAbsent || titular != null) {
      map['titular'] = Variable<String>(titular);
    }
    if (!nullToAbsent || cidade != null) {
      map['cidade'] = Variable<String>(cidade);
    }
    return map;
  }

  ChavesPixCompanion toCompanion(bool nullToAbsent) {
    return ChavesPixCompanion(
      id: Value(id),
      apelido: Value(apelido),
      tipo: Value(tipo),
      chave: Value(chave),
      padrao: Value(padrao),
      titular: titular == null && nullToAbsent
          ? const Value.absent()
          : Value(titular),
      cidade: cidade == null && nullToAbsent
          ? const Value.absent()
          : Value(cidade),
    );
  }

  factory ChavePix.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChavePix(
      id: serializer.fromJson<int>(json['id']),
      apelido: serializer.fromJson<String>(json['apelido']),
      tipo: serializer.fromJson<String>(json['tipo']),
      chave: serializer.fromJson<String>(json['chave']),
      padrao: serializer.fromJson<bool>(json['padrao']),
      titular: serializer.fromJson<String?>(json['titular']),
      cidade: serializer.fromJson<String?>(json['cidade']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'apelido': serializer.toJson<String>(apelido),
      'tipo': serializer.toJson<String>(tipo),
      'chave': serializer.toJson<String>(chave),
      'padrao': serializer.toJson<bool>(padrao),
      'titular': serializer.toJson<String?>(titular),
      'cidade': serializer.toJson<String?>(cidade),
    };
  }

  ChavePix copyWith({
    int? id,
    String? apelido,
    String? tipo,
    String? chave,
    bool? padrao,
    Value<String?> titular = const Value.absent(),
    Value<String?> cidade = const Value.absent(),
  }) => ChavePix(
    id: id ?? this.id,
    apelido: apelido ?? this.apelido,
    tipo: tipo ?? this.tipo,
    chave: chave ?? this.chave,
    padrao: padrao ?? this.padrao,
    titular: titular.present ? titular.value : this.titular,
    cidade: cidade.present ? cidade.value : this.cidade,
  );
  ChavePix copyWithCompanion(ChavesPixCompanion data) {
    return ChavePix(
      id: data.id.present ? data.id.value : this.id,
      apelido: data.apelido.present ? data.apelido.value : this.apelido,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      chave: data.chave.present ? data.chave.value : this.chave,
      padrao: data.padrao.present ? data.padrao.value : this.padrao,
      titular: data.titular.present ? data.titular.value : this.titular,
      cidade: data.cidade.present ? data.cidade.value : this.cidade,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChavePix(')
          ..write('id: $id, ')
          ..write('apelido: $apelido, ')
          ..write('tipo: $tipo, ')
          ..write('chave: $chave, ')
          ..write('padrao: $padrao, ')
          ..write('titular: $titular, ')
          ..write('cidade: $cidade')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, apelido, tipo, chave, padrao, titular, cidade);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChavePix &&
          other.id == this.id &&
          other.apelido == this.apelido &&
          other.tipo == this.tipo &&
          other.chave == this.chave &&
          other.padrao == this.padrao &&
          other.titular == this.titular &&
          other.cidade == this.cidade);
}

class ChavesPixCompanion extends UpdateCompanion<ChavePix> {
  final Value<int> id;
  final Value<String> apelido;
  final Value<String> tipo;
  final Value<String> chave;
  final Value<bool> padrao;
  final Value<String?> titular;
  final Value<String?> cidade;
  const ChavesPixCompanion({
    this.id = const Value.absent(),
    this.apelido = const Value.absent(),
    this.tipo = const Value.absent(),
    this.chave = const Value.absent(),
    this.padrao = const Value.absent(),
    this.titular = const Value.absent(),
    this.cidade = const Value.absent(),
  });
  ChavesPixCompanion.insert({
    this.id = const Value.absent(),
    required String apelido,
    required String tipo,
    required String chave,
    this.padrao = const Value.absent(),
    this.titular = const Value.absent(),
    this.cidade = const Value.absent(),
  }) : apelido = Value(apelido),
       tipo = Value(tipo),
       chave = Value(chave);
  static Insertable<ChavePix> custom({
    Expression<int>? id,
    Expression<String>? apelido,
    Expression<String>? tipo,
    Expression<String>? chave,
    Expression<bool>? padrao,
    Expression<String>? titular,
    Expression<String>? cidade,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (apelido != null) 'apelido': apelido,
      if (tipo != null) 'tipo': tipo,
      if (chave != null) 'chave': chave,
      if (padrao != null) 'padrao': padrao,
      if (titular != null) 'titular': titular,
      if (cidade != null) 'cidade': cidade,
    });
  }

  ChavesPixCompanion copyWith({
    Value<int>? id,
    Value<String>? apelido,
    Value<String>? tipo,
    Value<String>? chave,
    Value<bool>? padrao,
    Value<String?>? titular,
    Value<String?>? cidade,
  }) {
    return ChavesPixCompanion(
      id: id ?? this.id,
      apelido: apelido ?? this.apelido,
      tipo: tipo ?? this.tipo,
      chave: chave ?? this.chave,
      padrao: padrao ?? this.padrao,
      titular: titular ?? this.titular,
      cidade: cidade ?? this.cidade,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (apelido.present) {
      map['apelido'] = Variable<String>(apelido.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (chave.present) {
      map['chave'] = Variable<String>(chave.value);
    }
    if (padrao.present) {
      map['padrao'] = Variable<bool>(padrao.value);
    }
    if (titular.present) {
      map['titular'] = Variable<String>(titular.value);
    }
    if (cidade.present) {
      map['cidade'] = Variable<String>(cidade.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChavesPixCompanion(')
          ..write('id: $id, ')
          ..write('apelido: $apelido, ')
          ..write('tipo: $tipo, ')
          ..write('chave: $chave, ')
          ..write('padrao: $padrao, ')
          ..write('titular: $titular, ')
          ..write('cidade: $cidade')
          ..write(')'))
        .toString();
  }
}

class $EntradasTable extends Entradas with TableInfo<$EntradasTable, Entrada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntradasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> data =
      GeneratedColumn<String>(
        'data',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EntradasTable.$converterdata);
  @override
  late final GeneratedColumnWithTypeConverter<TipoDeEntrada, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('outro'),
      ).withConverter<TipoDeEntrada>($EntradasTable.$convertertipo);
  static const VerificationMeta _repetirMeta = const VerificationMeta(
    'repetir',
  );
  @override
  late final GeneratedColumn<bool> repetir = GeneratedColumn<bool>(
    'repetir',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("repetir" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ultimaCompetenciaMeta = const VerificationMeta(
    'ultimaCompetencia',
  );
  @override
  late final GeneratedColumn<String> ultimaCompetencia =
      GeneratedColumn<String>(
        'ultima_competencia',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _serieIdMeta = const VerificationMeta(
    'serieId',
  );
  @override
  late final GeneratedColumn<int> serieId = GeneratedColumn<int>(
    'serie_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Frequencia, String> frequencia =
      GeneratedColumn<String>(
        'frequencia',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('mensal'),
      ).withConverter<Frequencia>($EntradasTable.$converterfrequencia);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> recebidoEm =
      GeneratedColumn<String>(
        'recebido_em',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EntradasTable.$converterrecebidoEmn);
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    descricao,
    valor,
    data,
    tipo,
    repetir,
    ultimaCompetencia,
    serieId,
    frequencia,
    recebidoEm,
    contaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entradas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entrada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('repetir')) {
      context.handle(
        _repetirMeta,
        repetir.isAcceptableOrUnknown(data['repetir']!, _repetirMeta),
      );
    }
    if (data.containsKey('ultima_competencia')) {
      context.handle(
        _ultimaCompetenciaMeta,
        ultimaCompetencia.isAcceptableOrUnknown(
          data['ultima_competencia']!,
          _ultimaCompetenciaMeta,
        ),
      );
    }
    if (data.containsKey('serie_id')) {
      context.handle(
        _serieIdMeta,
        serieId.isAcceptableOrUnknown(data['serie_id']!, _serieIdMeta),
      );
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entrada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entrada(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      data: $EntradasTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
      tipo: $EntradasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      repetir: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}repetir'],
      )!,
      ultimaCompetencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultima_competencia'],
      ),
      serieId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serie_id'],
      ),
      frequencia: $EntradasTable.$converterfrequencia.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}frequencia'],
        )!,
      ),
      recebidoEm: $EntradasTable.$converterrecebidoEmn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recebido_em'],
        ),
      ),
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      ),
    );
  }

  @override
  $EntradasTable createAlias(String alias) {
    return $EntradasTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdata = const ConversorDia();
  static JsonTypeConverter2<TipoDeEntrada, String, String> $convertertipo =
      const EnumNameConverter<TipoDeEntrada>(TipoDeEntrada.values);
  static JsonTypeConverter2<Frequencia, String, String> $converterfrequencia =
      const EnumNameConverter<Frequencia>(Frequencia.values);
  static TypeConverter<DateTime, String> $converterrecebidoEm =
      const ConversorDia();
  static TypeConverter<DateTime?, String?> $converterrecebidoEmn =
      NullAwareTypeConverter.wrap($converterrecebidoEm);
}

class Entrada extends DataClass implements Insertable<Entrada> {
  final int id;
  final String descricao;
  final int valor;
  final DateTime data;
  final TipoDeEntrada tipo;
  final bool repetir;
  final String? ultimaCompetencia;
  final int? serieId;
  final Frequencia frequencia;
  final DateTime? recebidoEm;
  final int? contaId;
  const Entrada({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.data,
    required this.tipo,
    required this.repetir,
    this.ultimaCompetencia,
    this.serieId,
    required this.frequencia,
    this.recebidoEm,
    this.contaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['descricao'] = Variable<String>(descricao);
    map['valor'] = Variable<int>(valor);
    {
      map['data'] = Variable<String>($EntradasTable.$converterdata.toSql(data));
    }
    {
      map['tipo'] = Variable<String>($EntradasTable.$convertertipo.toSql(tipo));
    }
    map['repetir'] = Variable<bool>(repetir);
    if (!nullToAbsent || ultimaCompetencia != null) {
      map['ultima_competencia'] = Variable<String>(ultimaCompetencia);
    }
    if (!nullToAbsent || serieId != null) {
      map['serie_id'] = Variable<int>(serieId);
    }
    {
      map['frequencia'] = Variable<String>(
        $EntradasTable.$converterfrequencia.toSql(frequencia),
      );
    }
    if (!nullToAbsent || recebidoEm != null) {
      map['recebido_em'] = Variable<String>(
        $EntradasTable.$converterrecebidoEmn.toSql(recebidoEm),
      );
    }
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<int>(contaId);
    }
    return map;
  }

  EntradasCompanion toCompanion(bool nullToAbsent) {
    return EntradasCompanion(
      id: Value(id),
      descricao: Value(descricao),
      valor: Value(valor),
      data: Value(data),
      tipo: Value(tipo),
      repetir: Value(repetir),
      ultimaCompetencia: ultimaCompetencia == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaCompetencia),
      serieId: serieId == null && nullToAbsent
          ? const Value.absent()
          : Value(serieId),
      frequencia: Value(frequencia),
      recebidoEm: recebidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(recebidoEm),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
    );
  }

  factory Entrada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entrada(
      id: serializer.fromJson<int>(json['id']),
      descricao: serializer.fromJson<String>(json['descricao']),
      valor: serializer.fromJson<int>(json['valor']),
      data: serializer.fromJson<DateTime>(json['data']),
      tipo: $EntradasTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      repetir: serializer.fromJson<bool>(json['repetir']),
      ultimaCompetencia: serializer.fromJson<String?>(
        json['ultimaCompetencia'],
      ),
      serieId: serializer.fromJson<int?>(json['serieId']),
      frequencia: $EntradasTable.$converterfrequencia.fromJson(
        serializer.fromJson<String>(json['frequencia']),
      ),
      recebidoEm: serializer.fromJson<DateTime?>(json['recebidoEm']),
      contaId: serializer.fromJson<int?>(json['contaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'descricao': serializer.toJson<String>(descricao),
      'valor': serializer.toJson<int>(valor),
      'data': serializer.toJson<DateTime>(data),
      'tipo': serializer.toJson<String>(
        $EntradasTable.$convertertipo.toJson(tipo),
      ),
      'repetir': serializer.toJson<bool>(repetir),
      'ultimaCompetencia': serializer.toJson<String?>(ultimaCompetencia),
      'serieId': serializer.toJson<int?>(serieId),
      'frequencia': serializer.toJson<String>(
        $EntradasTable.$converterfrequencia.toJson(frequencia),
      ),
      'recebidoEm': serializer.toJson<DateTime?>(recebidoEm),
      'contaId': serializer.toJson<int?>(contaId),
    };
  }

  Entrada copyWith({
    int? id,
    String? descricao,
    int? valor,
    DateTime? data,
    TipoDeEntrada? tipo,
    bool? repetir,
    Value<String?> ultimaCompetencia = const Value.absent(),
    Value<int?> serieId = const Value.absent(),
    Frequencia? frequencia,
    Value<DateTime?> recebidoEm = const Value.absent(),
    Value<int?> contaId = const Value.absent(),
  }) => Entrada(
    id: id ?? this.id,
    descricao: descricao ?? this.descricao,
    valor: valor ?? this.valor,
    data: data ?? this.data,
    tipo: tipo ?? this.tipo,
    repetir: repetir ?? this.repetir,
    ultimaCompetencia: ultimaCompetencia.present
        ? ultimaCompetencia.value
        : this.ultimaCompetencia,
    serieId: serieId.present ? serieId.value : this.serieId,
    frequencia: frequencia ?? this.frequencia,
    recebidoEm: recebidoEm.present ? recebidoEm.value : this.recebidoEm,
    contaId: contaId.present ? contaId.value : this.contaId,
  );
  Entrada copyWithCompanion(EntradasCompanion data) {
    return Entrada(
      id: data.id.present ? data.id.value : this.id,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      valor: data.valor.present ? data.valor.value : this.valor,
      data: data.data.present ? data.data.value : this.data,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      repetir: data.repetir.present ? data.repetir.value : this.repetir,
      ultimaCompetencia: data.ultimaCompetencia.present
          ? data.ultimaCompetencia.value
          : this.ultimaCompetencia,
      serieId: data.serieId.present ? data.serieId.value : this.serieId,
      frequencia: data.frequencia.present
          ? data.frequencia.value
          : this.frequencia,
      recebidoEm: data.recebidoEm.present
          ? data.recebidoEm.value
          : this.recebidoEm,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entrada(')
          ..write('id: $id, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('tipo: $tipo, ')
          ..write('repetir: $repetir, ')
          ..write('ultimaCompetencia: $ultimaCompetencia, ')
          ..write('serieId: $serieId, ')
          ..write('frequencia: $frequencia, ')
          ..write('recebidoEm: $recebidoEm, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    descricao,
    valor,
    data,
    tipo,
    repetir,
    ultimaCompetencia,
    serieId,
    frequencia,
    recebidoEm,
    contaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entrada &&
          other.id == this.id &&
          other.descricao == this.descricao &&
          other.valor == this.valor &&
          other.data == this.data &&
          other.tipo == this.tipo &&
          other.repetir == this.repetir &&
          other.ultimaCompetencia == this.ultimaCompetencia &&
          other.serieId == this.serieId &&
          other.frequencia == this.frequencia &&
          other.recebidoEm == this.recebidoEm &&
          other.contaId == this.contaId);
}

class EntradasCompanion extends UpdateCompanion<Entrada> {
  final Value<int> id;
  final Value<String> descricao;
  final Value<int> valor;
  final Value<DateTime> data;
  final Value<TipoDeEntrada> tipo;
  final Value<bool> repetir;
  final Value<String?> ultimaCompetencia;
  final Value<int?> serieId;
  final Value<Frequencia> frequencia;
  final Value<DateTime?> recebidoEm;
  final Value<int?> contaId;
  const EntradasCompanion({
    this.id = const Value.absent(),
    this.descricao = const Value.absent(),
    this.valor = const Value.absent(),
    this.data = const Value.absent(),
    this.tipo = const Value.absent(),
    this.repetir = const Value.absent(),
    this.ultimaCompetencia = const Value.absent(),
    this.serieId = const Value.absent(),
    this.frequencia = const Value.absent(),
    this.recebidoEm = const Value.absent(),
    this.contaId = const Value.absent(),
  });
  EntradasCompanion.insert({
    this.id = const Value.absent(),
    required String descricao,
    required int valor,
    required DateTime data,
    this.tipo = const Value.absent(),
    this.repetir = const Value.absent(),
    this.ultimaCompetencia = const Value.absent(),
    this.serieId = const Value.absent(),
    this.frequencia = const Value.absent(),
    this.recebidoEm = const Value.absent(),
    this.contaId = const Value.absent(),
  }) : descricao = Value(descricao),
       valor = Value(valor),
       data = Value(data);
  static Insertable<Entrada> custom({
    Expression<int>? id,
    Expression<String>? descricao,
    Expression<int>? valor,
    Expression<String>? data,
    Expression<String>? tipo,
    Expression<bool>? repetir,
    Expression<String>? ultimaCompetencia,
    Expression<int>? serieId,
    Expression<String>? frequencia,
    Expression<String>? recebidoEm,
    Expression<int>? contaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (descricao != null) 'descricao': descricao,
      if (valor != null) 'valor': valor,
      if (data != null) 'data': data,
      if (tipo != null) 'tipo': tipo,
      if (repetir != null) 'repetir': repetir,
      if (ultimaCompetencia != null) 'ultima_competencia': ultimaCompetencia,
      if (serieId != null) 'serie_id': serieId,
      if (frequencia != null) 'frequencia': frequencia,
      if (recebidoEm != null) 'recebido_em': recebidoEm,
      if (contaId != null) 'conta_id': contaId,
    });
  }

  EntradasCompanion copyWith({
    Value<int>? id,
    Value<String>? descricao,
    Value<int>? valor,
    Value<DateTime>? data,
    Value<TipoDeEntrada>? tipo,
    Value<bool>? repetir,
    Value<String?>? ultimaCompetencia,
    Value<int?>? serieId,
    Value<Frequencia>? frequencia,
    Value<DateTime?>? recebidoEm,
    Value<int?>? contaId,
  }) {
    return EntradasCompanion(
      id: id ?? this.id,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      tipo: tipo ?? this.tipo,
      repetir: repetir ?? this.repetir,
      ultimaCompetencia: ultimaCompetencia ?? this.ultimaCompetencia,
      serieId: serieId ?? this.serieId,
      frequencia: frequencia ?? this.frequencia,
      recebidoEm: recebidoEm ?? this.recebidoEm,
      contaId: contaId ?? this.contaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $EntradasTable.$converterdata.toSql(data.value),
      );
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $EntradasTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (repetir.present) {
      map['repetir'] = Variable<bool>(repetir.value);
    }
    if (ultimaCompetencia.present) {
      map['ultima_competencia'] = Variable<String>(ultimaCompetencia.value);
    }
    if (serieId.present) {
      map['serie_id'] = Variable<int>(serieId.value);
    }
    if (frequencia.present) {
      map['frequencia'] = Variable<String>(
        $EntradasTable.$converterfrequencia.toSql(frequencia.value),
      );
    }
    if (recebidoEm.present) {
      map['recebido_em'] = Variable<String>(
        $EntradasTable.$converterrecebidoEmn.toSql(recebidoEm.value),
      );
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntradasCompanion(')
          ..write('id: $id, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('tipo: $tipo, ')
          ..write('repetir: $repetir, ')
          ..write('ultimaCompetencia: $ultimaCompetencia, ')
          ..write('serieId: $serieId, ')
          ..write('frequencia: $frequencia, ')
          ..write('recebidoEm: $recebidoEm, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }
}

class $AnexosTable extends Anexos with TableInfo<$AnexosTable, Anexo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnexosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _boletoIdMeta = const VerificationMeta(
    'boletoId',
  );
  @override
  late final GeneratedColumn<int> boletoId = GeneratedColumn<int>(
    'boleto_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES boletos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _cobrancaIdMeta = const VerificationMeta(
    'cobrancaId',
  );
  @override
  late final GeneratedColumn<int> cobrancaId = GeneratedColumn<int>(
    'cobranca_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cobrancas (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoDeAnexo, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoDeAnexo>($AnexosTable.$convertertipo);
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 160,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dadosMeta = const VerificationMeta('dados');
  @override
  late final GeneratedColumn<Uint8List> dados = GeneratedColumn<Uint8List>(
    'dados',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    boletoId,
    cobrancaId,
    tipo,
    nome,
    dados,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anexos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Anexo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('boleto_id')) {
      context.handle(
        _boletoIdMeta,
        boletoId.isAcceptableOrUnknown(data['boleto_id']!, _boletoIdMeta),
      );
    }
    if (data.containsKey('cobranca_id')) {
      context.handle(
        _cobrancaIdMeta,
        cobrancaId.isAcceptableOrUnknown(data['cobranca_id']!, _cobrancaIdMeta),
      );
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('dados')) {
      context.handle(
        _dadosMeta,
        dados.isAcceptableOrUnknown(data['dados']!, _dadosMeta),
      );
    } else if (isInserting) {
      context.missing(_dadosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Anexo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Anexo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      boletoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}boleto_id'],
      ),
      cobrancaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cobranca_id'],
      ),
      tipo: $AnexosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      dados: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}dados'],
      )!,
    );
  }

  @override
  $AnexosTable createAlias(String alias) {
    return $AnexosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoDeAnexo, String, String> $convertertipo =
      const EnumNameConverter<TipoDeAnexo>(TipoDeAnexo.values);
}

class Anexo extends DataClass implements Insertable<Anexo> {
  final int id;
  final int? boletoId;
  final int? cobrancaId;
  final TipoDeAnexo tipo;
  final String nome;
  final Uint8List dados;
  const Anexo({
    required this.id,
    this.boletoId,
    this.cobrancaId,
    required this.tipo,
    required this.nome,
    required this.dados,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || boletoId != null) {
      map['boleto_id'] = Variable<int>(boletoId);
    }
    if (!nullToAbsent || cobrancaId != null) {
      map['cobranca_id'] = Variable<int>(cobrancaId);
    }
    {
      map['tipo'] = Variable<String>($AnexosTable.$convertertipo.toSql(tipo));
    }
    map['nome'] = Variable<String>(nome);
    map['dados'] = Variable<Uint8List>(dados);
    return map;
  }

  AnexosCompanion toCompanion(bool nullToAbsent) {
    return AnexosCompanion(
      id: Value(id),
      boletoId: boletoId == null && nullToAbsent
          ? const Value.absent()
          : Value(boletoId),
      cobrancaId: cobrancaId == null && nullToAbsent
          ? const Value.absent()
          : Value(cobrancaId),
      tipo: Value(tipo),
      nome: Value(nome),
      dados: Value(dados),
    );
  }

  factory Anexo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Anexo(
      id: serializer.fromJson<int>(json['id']),
      boletoId: serializer.fromJson<int?>(json['boletoId']),
      cobrancaId: serializer.fromJson<int?>(json['cobrancaId']),
      tipo: $AnexosTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      nome: serializer.fromJson<String>(json['nome']),
      dados: serializer.fromJson<Uint8List>(json['dados']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'boletoId': serializer.toJson<int?>(boletoId),
      'cobrancaId': serializer.toJson<int?>(cobrancaId),
      'tipo': serializer.toJson<String>(
        $AnexosTable.$convertertipo.toJson(tipo),
      ),
      'nome': serializer.toJson<String>(nome),
      'dados': serializer.toJson<Uint8List>(dados),
    };
  }

  Anexo copyWith({
    int? id,
    Value<int?> boletoId = const Value.absent(),
    Value<int?> cobrancaId = const Value.absent(),
    TipoDeAnexo? tipo,
    String? nome,
    Uint8List? dados,
  }) => Anexo(
    id: id ?? this.id,
    boletoId: boletoId.present ? boletoId.value : this.boletoId,
    cobrancaId: cobrancaId.present ? cobrancaId.value : this.cobrancaId,
    tipo: tipo ?? this.tipo,
    nome: nome ?? this.nome,
    dados: dados ?? this.dados,
  );
  Anexo copyWithCompanion(AnexosCompanion data) {
    return Anexo(
      id: data.id.present ? data.id.value : this.id,
      boletoId: data.boletoId.present ? data.boletoId.value : this.boletoId,
      cobrancaId: data.cobrancaId.present
          ? data.cobrancaId.value
          : this.cobrancaId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      nome: data.nome.present ? data.nome.value : this.nome,
      dados: data.dados.present ? data.dados.value : this.dados,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Anexo(')
          ..write('id: $id, ')
          ..write('boletoId: $boletoId, ')
          ..write('cobrancaId: $cobrancaId, ')
          ..write('tipo: $tipo, ')
          ..write('nome: $nome, ')
          ..write('dados: $dados')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    boletoId,
    cobrancaId,
    tipo,
    nome,
    $driftBlobEquality.hash(dados),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Anexo &&
          other.id == this.id &&
          other.boletoId == this.boletoId &&
          other.cobrancaId == this.cobrancaId &&
          other.tipo == this.tipo &&
          other.nome == this.nome &&
          $driftBlobEquality.equals(other.dados, this.dados));
}

class AnexosCompanion extends UpdateCompanion<Anexo> {
  final Value<int> id;
  final Value<int?> boletoId;
  final Value<int?> cobrancaId;
  final Value<TipoDeAnexo> tipo;
  final Value<String> nome;
  final Value<Uint8List> dados;
  const AnexosCompanion({
    this.id = const Value.absent(),
    this.boletoId = const Value.absent(),
    this.cobrancaId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.nome = const Value.absent(),
    this.dados = const Value.absent(),
  });
  AnexosCompanion.insert({
    this.id = const Value.absent(),
    this.boletoId = const Value.absent(),
    this.cobrancaId = const Value.absent(),
    required TipoDeAnexo tipo,
    required String nome,
    required Uint8List dados,
  }) : tipo = Value(tipo),
       nome = Value(nome),
       dados = Value(dados);
  static Insertable<Anexo> custom({
    Expression<int>? id,
    Expression<int>? boletoId,
    Expression<int>? cobrancaId,
    Expression<String>? tipo,
    Expression<String>? nome,
    Expression<Uint8List>? dados,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boletoId != null) 'boleto_id': boletoId,
      if (cobrancaId != null) 'cobranca_id': cobrancaId,
      if (tipo != null) 'tipo': tipo,
      if (nome != null) 'nome': nome,
      if (dados != null) 'dados': dados,
    });
  }

  AnexosCompanion copyWith({
    Value<int>? id,
    Value<int?>? boletoId,
    Value<int?>? cobrancaId,
    Value<TipoDeAnexo>? tipo,
    Value<String>? nome,
    Value<Uint8List>? dados,
  }) {
    return AnexosCompanion(
      id: id ?? this.id,
      boletoId: boletoId ?? this.boletoId,
      cobrancaId: cobrancaId ?? this.cobrancaId,
      tipo: tipo ?? this.tipo,
      nome: nome ?? this.nome,
      dados: dados ?? this.dados,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (boletoId.present) {
      map['boleto_id'] = Variable<int>(boletoId.value);
    }
    if (cobrancaId.present) {
      map['cobranca_id'] = Variable<int>(cobrancaId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $AnexosTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (dados.present) {
      map['dados'] = Variable<Uint8List>(dados.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnexosCompanion(')
          ..write('id: $id, ')
          ..write('boletoId: $boletoId, ')
          ..write('cobrancaId: $cobrancaId, ')
          ..write('tipo: $tipo, ')
          ..write('nome: $nome, ')
          ..write('dados: $dados')
          ..write(')'))
        .toString();
  }
}

class $MembrosDoGrupoTable extends MembrosDoGrupo
    with TableInfo<$MembrosDoGrupoTable, MembroDoGrupo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembrosDoGrupoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _grupoIdMeta = const VerificationMeta(
    'grupoId',
  );
  @override
  late final GeneratedColumn<int> grupoId = GeneratedColumn<int>(
    'grupo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grupos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pessoaIdMeta = const VerificationMeta(
    'pessoaId',
  );
  @override
  late final GeneratedColumn<int> pessoaId = GeneratedColumn<int>(
    'pessoa_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id)',
    ),
  );
  static const VerificationMeta _cotasMeta = const VerificationMeta('cotas');
  @override
  late final GeneratedColumn<int> cotas = GeneratedColumn<int>(
    'cotas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, grupoId, pessoaId, cotas];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'membros_do_grupo';
  @override
  VerificationContext validateIntegrity(
    Insertable<MembroDoGrupo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('grupo_id')) {
      context.handle(
        _grupoIdMeta,
        grupoId.isAcceptableOrUnknown(data['grupo_id']!, _grupoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_grupoIdMeta);
    }
    if (data.containsKey('pessoa_id')) {
      context.handle(
        _pessoaIdMeta,
        pessoaId.isAcceptableOrUnknown(data['pessoa_id']!, _pessoaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pessoaIdMeta);
    }
    if (data.containsKey('cotas')) {
      context.handle(
        _cotasMeta,
        cotas.isAcceptableOrUnknown(data['cotas']!, _cotasMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {grupoId, pessoaId},
  ];
  @override
  MembroDoGrupo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MembroDoGrupo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      grupoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grupo_id'],
      )!,
      pessoaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pessoa_id'],
      )!,
      cotas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cotas'],
      )!,
    );
  }

  @override
  $MembrosDoGrupoTable createAlias(String alias) {
    return $MembrosDoGrupoTable(attachedDatabase, alias);
  }
}

class MembroDoGrupo extends DataClass implements Insertable<MembroDoGrupo> {
  final int id;
  final int grupoId;
  final int pessoaId;
  final int cotas;
  const MembroDoGrupo({
    required this.id,
    required this.grupoId,
    required this.pessoaId,
    required this.cotas,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['grupo_id'] = Variable<int>(grupoId);
    map['pessoa_id'] = Variable<int>(pessoaId);
    map['cotas'] = Variable<int>(cotas);
    return map;
  }

  MembrosDoGrupoCompanion toCompanion(bool nullToAbsent) {
    return MembrosDoGrupoCompanion(
      id: Value(id),
      grupoId: Value(grupoId),
      pessoaId: Value(pessoaId),
      cotas: Value(cotas),
    );
  }

  factory MembroDoGrupo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MembroDoGrupo(
      id: serializer.fromJson<int>(json['id']),
      grupoId: serializer.fromJson<int>(json['grupoId']),
      pessoaId: serializer.fromJson<int>(json['pessoaId']),
      cotas: serializer.fromJson<int>(json['cotas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'grupoId': serializer.toJson<int>(grupoId),
      'pessoaId': serializer.toJson<int>(pessoaId),
      'cotas': serializer.toJson<int>(cotas),
    };
  }

  MembroDoGrupo copyWith({int? id, int? grupoId, int? pessoaId, int? cotas}) =>
      MembroDoGrupo(
        id: id ?? this.id,
        grupoId: grupoId ?? this.grupoId,
        pessoaId: pessoaId ?? this.pessoaId,
        cotas: cotas ?? this.cotas,
      );
  MembroDoGrupo copyWithCompanion(MembrosDoGrupoCompanion data) {
    return MembroDoGrupo(
      id: data.id.present ? data.id.value : this.id,
      grupoId: data.grupoId.present ? data.grupoId.value : this.grupoId,
      pessoaId: data.pessoaId.present ? data.pessoaId.value : this.pessoaId,
      cotas: data.cotas.present ? data.cotas.value : this.cotas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MembroDoGrupo(')
          ..write('id: $id, ')
          ..write('grupoId: $grupoId, ')
          ..write('pessoaId: $pessoaId, ')
          ..write('cotas: $cotas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, grupoId, pessoaId, cotas);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MembroDoGrupo &&
          other.id == this.id &&
          other.grupoId == this.grupoId &&
          other.pessoaId == this.pessoaId &&
          other.cotas == this.cotas);
}

class MembrosDoGrupoCompanion extends UpdateCompanion<MembroDoGrupo> {
  final Value<int> id;
  final Value<int> grupoId;
  final Value<int> pessoaId;
  final Value<int> cotas;
  const MembrosDoGrupoCompanion({
    this.id = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.pessoaId = const Value.absent(),
    this.cotas = const Value.absent(),
  });
  MembrosDoGrupoCompanion.insert({
    this.id = const Value.absent(),
    required int grupoId,
    required int pessoaId,
    this.cotas = const Value.absent(),
  }) : grupoId = Value(grupoId),
       pessoaId = Value(pessoaId);
  static Insertable<MembroDoGrupo> custom({
    Expression<int>? id,
    Expression<int>? grupoId,
    Expression<int>? pessoaId,
    Expression<int>? cotas,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (grupoId != null) 'grupo_id': grupoId,
      if (pessoaId != null) 'pessoa_id': pessoaId,
      if (cotas != null) 'cotas': cotas,
    });
  }

  MembrosDoGrupoCompanion copyWith({
    Value<int>? id,
    Value<int>? grupoId,
    Value<int>? pessoaId,
    Value<int>? cotas,
  }) {
    return MembrosDoGrupoCompanion(
      id: id ?? this.id,
      grupoId: grupoId ?? this.grupoId,
      pessoaId: pessoaId ?? this.pessoaId,
      cotas: cotas ?? this.cotas,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (grupoId.present) {
      map['grupo_id'] = Variable<int>(grupoId.value);
    }
    if (pessoaId.present) {
      map['pessoa_id'] = Variable<int>(pessoaId.value);
    }
    if (cotas.present) {
      map['cotas'] = Variable<int>(cotas.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembrosDoGrupoCompanion(')
          ..write('id: $id, ')
          ..write('grupoId: $grupoId, ')
          ..write('pessoaId: $pessoaId, ')
          ..write('cotas: $cotas')
          ..write(')'))
        .toString();
  }
}

class $ReservasTable extends Reservas with TableInfo<$ReservasTable, Reserva> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReservasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<int> meta = GeneratedColumn<int>(
    'meta',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nome, meta];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reservas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reserva> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reserva map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reserva(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meta'],
      ),
    );
  }

  @override
  $ReservasTable createAlias(String alias) {
    return $ReservasTable(attachedDatabase, alias);
  }
}

class Reserva extends DataClass implements Insertable<Reserva> {
  final int id;
  final String nome;
  final int? meta;
  const Reserva({required this.id, required this.nome, this.meta});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || meta != null) {
      map['meta'] = Variable<int>(meta);
    }
    return map;
  }

  ReservasCompanion toCompanion(bool nullToAbsent) {
    return ReservasCompanion(
      id: Value(id),
      nome: Value(nome),
      meta: meta == null && nullToAbsent ? const Value.absent() : Value(meta),
    );
  }

  factory Reserva.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reserva(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      meta: serializer.fromJson<int?>(json['meta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'meta': serializer.toJson<int?>(meta),
    };
  }

  Reserva copyWith({
    int? id,
    String? nome,
    Value<int?> meta = const Value.absent(),
  }) => Reserva(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    meta: meta.present ? meta.value : this.meta,
  );
  Reserva copyWithCompanion(ReservasCompanion data) {
    return Reserva(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      meta: data.meta.present ? data.meta.value : this.meta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reserva(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('meta: $meta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, meta);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reserva &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.meta == this.meta);
}

class ReservasCompanion extends UpdateCompanion<Reserva> {
  final Value<int> id;
  final Value<String> nome;
  final Value<int?> meta;
  const ReservasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.meta = const Value.absent(),
  });
  ReservasCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.meta = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Reserva> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<int>? meta,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (meta != null) 'meta': meta,
    });
  }

  ReservasCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<int?>? meta,
  }) {
    return ReservasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      meta: meta ?? this.meta,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (meta.present) {
      map['meta'] = Variable<int>(meta.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('meta: $meta')
          ..write(')'))
        .toString();
  }
}

class $MovimentosDeReservaTable extends MovimentosDeReserva
    with TableInfo<$MovimentosDeReservaTable, MovimentoDeReserva> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimentosDeReservaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _reservaIdMeta = const VerificationMeta(
    'reservaId',
  );
  @override
  late final GeneratedColumn<int> reservaId = GeneratedColumn<int>(
    'reserva_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reservas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> data =
      GeneratedColumn<String>(
        'data',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MovimentosDeReservaTable.$converterdata);
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, reservaId, valor, data, contaId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimentos_de_reserva';
  @override
  VerificationContext validateIntegrity(
    Insertable<MovimentoDeReserva> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reserva_id')) {
      context.handle(
        _reservaIdMeta,
        reservaId.isAcceptableOrUnknown(data['reserva_id']!, _reservaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reservaIdMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MovimentoDeReserva map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovimentoDeReserva(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reservaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reserva_id'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      data: $MovimentosDeReservaTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      ),
    );
  }

  @override
  $MovimentosDeReservaTable createAlias(String alias) {
    return $MovimentosDeReservaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdata = const ConversorDia();
}

class MovimentoDeReserva extends DataClass
    implements Insertable<MovimentoDeReserva> {
  final int id;
  final int reservaId;
  final int valor;
  final DateTime data;

  /// Conta de onde o dinheiro saiu para ser guardado (ou para onde voltou na
  /// retirada). Sem ela a reserva cresce sem que nenhuma conta diminua.
  final int? contaId;
  const MovimentoDeReserva({
    required this.id,
    required this.reservaId,
    required this.valor,
    required this.data,
    this.contaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reserva_id'] = Variable<int>(reservaId);
    map['valor'] = Variable<int>(valor);
    {
      map['data'] = Variable<String>(
        $MovimentosDeReservaTable.$converterdata.toSql(data),
      );
    }
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<int>(contaId);
    }
    return map;
  }

  MovimentosDeReservaCompanion toCompanion(bool nullToAbsent) {
    return MovimentosDeReservaCompanion(
      id: Value(id),
      reservaId: Value(reservaId),
      valor: Value(valor),
      data: Value(data),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
    );
  }

  factory MovimentoDeReserva.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovimentoDeReserva(
      id: serializer.fromJson<int>(json['id']),
      reservaId: serializer.fromJson<int>(json['reservaId']),
      valor: serializer.fromJson<int>(json['valor']),
      data: serializer.fromJson<DateTime>(json['data']),
      contaId: serializer.fromJson<int?>(json['contaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reservaId': serializer.toJson<int>(reservaId),
      'valor': serializer.toJson<int>(valor),
      'data': serializer.toJson<DateTime>(data),
      'contaId': serializer.toJson<int?>(contaId),
    };
  }

  MovimentoDeReserva copyWith({
    int? id,
    int? reservaId,
    int? valor,
    DateTime? data,
    Value<int?> contaId = const Value.absent(),
  }) => MovimentoDeReserva(
    id: id ?? this.id,
    reservaId: reservaId ?? this.reservaId,
    valor: valor ?? this.valor,
    data: data ?? this.data,
    contaId: contaId.present ? contaId.value : this.contaId,
  );
  MovimentoDeReserva copyWithCompanion(MovimentosDeReservaCompanion data) {
    return MovimentoDeReserva(
      id: data.id.present ? data.id.value : this.id,
      reservaId: data.reservaId.present ? data.reservaId.value : this.reservaId,
      valor: data.valor.present ? data.valor.value : this.valor,
      data: data.data.present ? data.data.value : this.data,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MovimentoDeReserva(')
          ..write('id: $id, ')
          ..write('reservaId: $reservaId, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, reservaId, valor, data, contaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovimentoDeReserva &&
          other.id == this.id &&
          other.reservaId == this.reservaId &&
          other.valor == this.valor &&
          other.data == this.data &&
          other.contaId == this.contaId);
}

class MovimentosDeReservaCompanion extends UpdateCompanion<MovimentoDeReserva> {
  final Value<int> id;
  final Value<int> reservaId;
  final Value<int> valor;
  final Value<DateTime> data;
  final Value<int?> contaId;
  const MovimentosDeReservaCompanion({
    this.id = const Value.absent(),
    this.reservaId = const Value.absent(),
    this.valor = const Value.absent(),
    this.data = const Value.absent(),
    this.contaId = const Value.absent(),
  });
  MovimentosDeReservaCompanion.insert({
    this.id = const Value.absent(),
    required int reservaId,
    required int valor,
    required DateTime data,
    this.contaId = const Value.absent(),
  }) : reservaId = Value(reservaId),
       valor = Value(valor),
       data = Value(data);
  static Insertable<MovimentoDeReserva> custom({
    Expression<int>? id,
    Expression<int>? reservaId,
    Expression<int>? valor,
    Expression<String>? data,
    Expression<int>? contaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reservaId != null) 'reserva_id': reservaId,
      if (valor != null) 'valor': valor,
      if (data != null) 'data': data,
      if (contaId != null) 'conta_id': contaId,
    });
  }

  MovimentosDeReservaCompanion copyWith({
    Value<int>? id,
    Value<int>? reservaId,
    Value<int>? valor,
    Value<DateTime>? data,
    Value<int?>? contaId,
  }) {
    return MovimentosDeReservaCompanion(
      id: id ?? this.id,
      reservaId: reservaId ?? this.reservaId,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      contaId: contaId ?? this.contaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reservaId.present) {
      map['reserva_id'] = Variable<int>(reservaId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $MovimentosDeReservaTable.$converterdata.toSql(data.value),
      );
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimentosDeReservaCompanion(')
          ..write('id: $id, ')
          ..write('reservaId: $reservaId, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }
}

class $PagamentosDeGrupoTable extends PagamentosDeGrupo
    with TableInfo<$PagamentosDeGrupoTable, PagamentoDeGrupo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagamentosDeGrupoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _grupoIdMeta = const VerificationMeta(
    'grupoId',
  );
  @override
  late final GeneratedColumn<int> grupoId = GeneratedColumn<int>(
    'grupo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grupos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pagadorIdMeta = const VerificationMeta(
    'pagadorId',
  );
  @override
  late final GeneratedColumn<int> pagadorId = GeneratedColumn<int>(
    'pagador_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id)',
    ),
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> data =
      GeneratedColumn<String>(
        'data',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PagamentosDeGrupoTable.$converterdata);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    grupoId,
    pagadorId,
    descricao,
    valor,
    data,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagamentos_de_grupo';
  @override
  VerificationContext validateIntegrity(
    Insertable<PagamentoDeGrupo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('grupo_id')) {
      context.handle(
        _grupoIdMeta,
        grupoId.isAcceptableOrUnknown(data['grupo_id']!, _grupoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_grupoIdMeta);
    }
    if (data.containsKey('pagador_id')) {
      context.handle(
        _pagadorIdMeta,
        pagadorId.isAcceptableOrUnknown(data['pagador_id']!, _pagadorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pagadorIdMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PagamentoDeGrupo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PagamentoDeGrupo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      grupoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grupo_id'],
      )!,
      pagadorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pagador_id'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      data: $PagamentosDeGrupoTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
    );
  }

  @override
  $PagamentosDeGrupoTable createAlias(String alias) {
    return $PagamentosDeGrupoTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdata = const ConversorDia();
}

class PagamentoDeGrupo extends DataClass
    implements Insertable<PagamentoDeGrupo> {
  final int id;
  final int grupoId;
  final int pagadorId;
  final String descricao;
  final int valor;
  final DateTime data;
  const PagamentoDeGrupo({
    required this.id,
    required this.grupoId,
    required this.pagadorId,
    required this.descricao,
    required this.valor,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['grupo_id'] = Variable<int>(grupoId);
    map['pagador_id'] = Variable<int>(pagadorId);
    map['descricao'] = Variable<String>(descricao);
    map['valor'] = Variable<int>(valor);
    {
      map['data'] = Variable<String>(
        $PagamentosDeGrupoTable.$converterdata.toSql(data),
      );
    }
    return map;
  }

  PagamentosDeGrupoCompanion toCompanion(bool nullToAbsent) {
    return PagamentosDeGrupoCompanion(
      id: Value(id),
      grupoId: Value(grupoId),
      pagadorId: Value(pagadorId),
      descricao: Value(descricao),
      valor: Value(valor),
      data: Value(data),
    );
  }

  factory PagamentoDeGrupo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PagamentoDeGrupo(
      id: serializer.fromJson<int>(json['id']),
      grupoId: serializer.fromJson<int>(json['grupoId']),
      pagadorId: serializer.fromJson<int>(json['pagadorId']),
      descricao: serializer.fromJson<String>(json['descricao']),
      valor: serializer.fromJson<int>(json['valor']),
      data: serializer.fromJson<DateTime>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'grupoId': serializer.toJson<int>(grupoId),
      'pagadorId': serializer.toJson<int>(pagadorId),
      'descricao': serializer.toJson<String>(descricao),
      'valor': serializer.toJson<int>(valor),
      'data': serializer.toJson<DateTime>(data),
    };
  }

  PagamentoDeGrupo copyWith({
    int? id,
    int? grupoId,
    int? pagadorId,
    String? descricao,
    int? valor,
    DateTime? data,
  }) => PagamentoDeGrupo(
    id: id ?? this.id,
    grupoId: grupoId ?? this.grupoId,
    pagadorId: pagadorId ?? this.pagadorId,
    descricao: descricao ?? this.descricao,
    valor: valor ?? this.valor,
    data: data ?? this.data,
  );
  PagamentoDeGrupo copyWithCompanion(PagamentosDeGrupoCompanion data) {
    return PagamentoDeGrupo(
      id: data.id.present ? data.id.value : this.id,
      grupoId: data.grupoId.present ? data.grupoId.value : this.grupoId,
      pagadorId: data.pagadorId.present ? data.pagadorId.value : this.pagadorId,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      valor: data.valor.present ? data.valor.value : this.valor,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PagamentoDeGrupo(')
          ..write('id: $id, ')
          ..write('grupoId: $grupoId, ')
          ..write('pagadorId: $pagadorId, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, grupoId, pagadorId, descricao, valor, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagamentoDeGrupo &&
          other.id == this.id &&
          other.grupoId == this.grupoId &&
          other.pagadorId == this.pagadorId &&
          other.descricao == this.descricao &&
          other.valor == this.valor &&
          other.data == this.data);
}

class PagamentosDeGrupoCompanion extends UpdateCompanion<PagamentoDeGrupo> {
  final Value<int> id;
  final Value<int> grupoId;
  final Value<int> pagadorId;
  final Value<String> descricao;
  final Value<int> valor;
  final Value<DateTime> data;
  const PagamentosDeGrupoCompanion({
    this.id = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.pagadorId = const Value.absent(),
    this.descricao = const Value.absent(),
    this.valor = const Value.absent(),
    this.data = const Value.absent(),
  });
  PagamentosDeGrupoCompanion.insert({
    this.id = const Value.absent(),
    required int grupoId,
    required int pagadorId,
    required String descricao,
    required int valor,
    required DateTime data,
  }) : grupoId = Value(grupoId),
       pagadorId = Value(pagadorId),
       descricao = Value(descricao),
       valor = Value(valor),
       data = Value(data);
  static Insertable<PagamentoDeGrupo> custom({
    Expression<int>? id,
    Expression<int>? grupoId,
    Expression<int>? pagadorId,
    Expression<String>? descricao,
    Expression<int>? valor,
    Expression<String>? data,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (grupoId != null) 'grupo_id': grupoId,
      if (pagadorId != null) 'pagador_id': pagadorId,
      if (descricao != null) 'descricao': descricao,
      if (valor != null) 'valor': valor,
      if (data != null) 'data': data,
    });
  }

  PagamentosDeGrupoCompanion copyWith({
    Value<int>? id,
    Value<int>? grupoId,
    Value<int>? pagadorId,
    Value<String>? descricao,
    Value<int>? valor,
    Value<DateTime>? data,
  }) {
    return PagamentosDeGrupoCompanion(
      id: id ?? this.id,
      grupoId: grupoId ?? this.grupoId,
      pagadorId: pagadorId ?? this.pagadorId,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      data: data ?? this.data,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (grupoId.present) {
      map['grupo_id'] = Variable<int>(grupoId.value);
    }
    if (pagadorId.present) {
      map['pagador_id'] = Variable<int>(pagadorId.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $PagamentosDeGrupoTable.$converterdata.toSql(data.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagamentosDeGrupoCompanion(')
          ..write('id: $id, ')
          ..write('grupoId: $grupoId, ')
          ..write('pagadorId: $pagadorId, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

class $PartesDePagamentoTable extends PartesDePagamento
    with TableInfo<$PartesDePagamentoTable, ParteDePagamento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartesDePagamentoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _pagamentoIdMeta = const VerificationMeta(
    'pagamentoId',
  );
  @override
  late final GeneratedColumn<int> pagamentoId = GeneratedColumn<int>(
    'pagamento_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pagamentos_de_grupo (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pessoaIdMeta = const VerificationMeta(
    'pessoaId',
  );
  @override
  late final GeneratedColumn<int> pessoaId = GeneratedColumn<int>(
    'pessoa_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id)',
    ),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, pagamentoId, pessoaId, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partes_de_pagamento';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParteDePagamento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pagamento_id')) {
      context.handle(
        _pagamentoIdMeta,
        pagamentoId.isAcceptableOrUnknown(
          data['pagamento_id']!,
          _pagamentoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pagamentoIdMeta);
    }
    if (data.containsKey('pessoa_id')) {
      context.handle(
        _pessoaIdMeta,
        pessoaId.isAcceptableOrUnknown(data['pessoa_id']!, _pessoaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pessoaIdMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParteDePagamento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParteDePagamento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pagamentoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pagamento_id'],
      )!,
      pessoaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pessoa_id'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $PartesDePagamentoTable createAlias(String alias) {
    return $PartesDePagamentoTable(attachedDatabase, alias);
  }
}

class ParteDePagamento extends DataClass
    implements Insertable<ParteDePagamento> {
  final int id;
  final int pagamentoId;
  final int pessoaId;
  final int valor;
  const ParteDePagamento({
    required this.id,
    required this.pagamentoId,
    required this.pessoaId,
    required this.valor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pagamento_id'] = Variable<int>(pagamentoId);
    map['pessoa_id'] = Variable<int>(pessoaId);
    map['valor'] = Variable<int>(valor);
    return map;
  }

  PartesDePagamentoCompanion toCompanion(bool nullToAbsent) {
    return PartesDePagamentoCompanion(
      id: Value(id),
      pagamentoId: Value(pagamentoId),
      pessoaId: Value(pessoaId),
      valor: Value(valor),
    );
  }

  factory ParteDePagamento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParteDePagamento(
      id: serializer.fromJson<int>(json['id']),
      pagamentoId: serializer.fromJson<int>(json['pagamentoId']),
      pessoaId: serializer.fromJson<int>(json['pessoaId']),
      valor: serializer.fromJson<int>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pagamentoId': serializer.toJson<int>(pagamentoId),
      'pessoaId': serializer.toJson<int>(pessoaId),
      'valor': serializer.toJson<int>(valor),
    };
  }

  ParteDePagamento copyWith({
    int? id,
    int? pagamentoId,
    int? pessoaId,
    int? valor,
  }) => ParteDePagamento(
    id: id ?? this.id,
    pagamentoId: pagamentoId ?? this.pagamentoId,
    pessoaId: pessoaId ?? this.pessoaId,
    valor: valor ?? this.valor,
  );
  ParteDePagamento copyWithCompanion(PartesDePagamentoCompanion data) {
    return ParteDePagamento(
      id: data.id.present ? data.id.value : this.id,
      pagamentoId: data.pagamentoId.present
          ? data.pagamentoId.value
          : this.pagamentoId,
      pessoaId: data.pessoaId.present ? data.pessoaId.value : this.pessoaId,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParteDePagamento(')
          ..write('id: $id, ')
          ..write('pagamentoId: $pagamentoId, ')
          ..write('pessoaId: $pessoaId, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, pagamentoId, pessoaId, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParteDePagamento &&
          other.id == this.id &&
          other.pagamentoId == this.pagamentoId &&
          other.pessoaId == this.pessoaId &&
          other.valor == this.valor);
}

class PartesDePagamentoCompanion extends UpdateCompanion<ParteDePagamento> {
  final Value<int> id;
  final Value<int> pagamentoId;
  final Value<int> pessoaId;
  final Value<int> valor;
  const PartesDePagamentoCompanion({
    this.id = const Value.absent(),
    this.pagamentoId = const Value.absent(),
    this.pessoaId = const Value.absent(),
    this.valor = const Value.absent(),
  });
  PartesDePagamentoCompanion.insert({
    this.id = const Value.absent(),
    required int pagamentoId,
    required int pessoaId,
    required int valor,
  }) : pagamentoId = Value(pagamentoId),
       pessoaId = Value(pessoaId),
       valor = Value(valor);
  static Insertable<ParteDePagamento> custom({
    Expression<int>? id,
    Expression<int>? pagamentoId,
    Expression<int>? pessoaId,
    Expression<int>? valor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pagamentoId != null) 'pagamento_id': pagamentoId,
      if (pessoaId != null) 'pessoa_id': pessoaId,
      if (valor != null) 'valor': valor,
    });
  }

  PartesDePagamentoCompanion copyWith({
    Value<int>? id,
    Value<int>? pagamentoId,
    Value<int>? pessoaId,
    Value<int>? valor,
  }) {
    return PartesDePagamentoCompanion(
      id: id ?? this.id,
      pagamentoId: pagamentoId ?? this.pagamentoId,
      pessoaId: pessoaId ?? this.pessoaId,
      valor: valor ?? this.valor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pagamentoId.present) {
      map['pagamento_id'] = Variable<int>(pagamentoId.value);
    }
    if (pessoaId.present) {
      map['pessoa_id'] = Variable<int>(pessoaId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartesDePagamentoCompanion(')
          ..write('id: $id, ')
          ..write('pagamentoId: $pagamentoId, ')
          ..write('pessoaId: $pessoaId, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }
}

class $InvestimentosTable extends Investimentos
    with TableInfo<$InvestimentosTable, Investimento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestimentosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoDeInvestimento, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('cdb'),
      ).withConverter<TipoDeInvestimento>($InvestimentosTable.$convertertipo);
  static const VerificationMeta _instituicaoMeta = const VerificationMeta(
    'instituicao',
  );
  @override
  late final GeneratedColumn<String> instituicao = GeneratedColumn<String>(
    'instituicao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Indexador, String> indexador =
      GeneratedColumn<String>(
        'indexador',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('cdi'),
      ).withConverter<Indexador>($InvestimentosTable.$converterindexador);
  static const VerificationMeta _taxaMeta = const VerificationMeta('taxa');
  @override
  late final GeneratedColumn<int> taxa = GeneratedColumn<int>(
    'taxa',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> aplicadoEm =
      GeneratedColumn<String>(
        'aplicado_em',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InvestimentosTable.$converteraplicadoEm);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> vencimento =
      GeneratedColumn<String>(
        'vencimento',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($InvestimentosTable.$convertervencimenton);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> carenciaAte =
      GeneratedColumn<String>(
        'carencia_ate',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($InvestimentosTable.$convertercarenciaAten);
  static const VerificationMeta _liquidezDiariaMeta = const VerificationMeta(
    'liquidezDiaria',
  );
  @override
  late final GeneratedColumn<bool> liquidezDiaria = GeneratedColumn<bool>(
    'liquidez_diaria',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("liquidez_diaria" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _valorAtualMeta = const VerificationMeta(
    'valorAtual',
  );
  @override
  late final GeneratedColumn<int> valorAtual = GeneratedColumn<int>(
    'valor_atual',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> atualizadoEm =
      GeneratedColumn<String>(
        'atualizado_em',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($InvestimentosTable.$converteratualizadoEmn);
  static const VerificationMeta _observacaoMeta = const VerificationMeta(
    'observacao',
  );
  @override
  late final GeneratedColumn<String> observacao = GeneratedColumn<String>(
    'observacao',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corMeta = const VerificationMeta('cor');
  @override
  late final GeneratedColumn<int> cor = GeneratedColumn<int>(
    'cor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pessoaIdMeta = const VerificationMeta(
    'pessoaId',
  );
  @override
  late final GeneratedColumn<int> pessoaId = GeneratedColumn<int>(
    'pessoa_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pessoas (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    tipo,
    instituicao,
    indexador,
    taxa,
    aplicadoEm,
    vencimento,
    carenciaAte,
    liquidezDiaria,
    valorAtual,
    atualizadoEm,
    observacao,
    cor,
    pessoaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investimentos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Investimento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('instituicao')) {
      context.handle(
        _instituicaoMeta,
        instituicao.isAcceptableOrUnknown(
          data['instituicao']!,
          _instituicaoMeta,
        ),
      );
    }
    if (data.containsKey('taxa')) {
      context.handle(
        _taxaMeta,
        taxa.isAcceptableOrUnknown(data['taxa']!, _taxaMeta),
      );
    }
    if (data.containsKey('liquidez_diaria')) {
      context.handle(
        _liquidezDiariaMeta,
        liquidezDiaria.isAcceptableOrUnknown(
          data['liquidez_diaria']!,
          _liquidezDiariaMeta,
        ),
      );
    }
    if (data.containsKey('valor_atual')) {
      context.handle(
        _valorAtualMeta,
        valorAtual.isAcceptableOrUnknown(data['valor_atual']!, _valorAtualMeta),
      );
    }
    if (data.containsKey('observacao')) {
      context.handle(
        _observacaoMeta,
        observacao.isAcceptableOrUnknown(data['observacao']!, _observacaoMeta),
      );
    }
    if (data.containsKey('cor')) {
      context.handle(
        _corMeta,
        cor.isAcceptableOrUnknown(data['cor']!, _corMeta),
      );
    }
    if (data.containsKey('pessoa_id')) {
      context.handle(
        _pessoaIdMeta,
        pessoaId.isAcceptableOrUnknown(data['pessoa_id']!, _pessoaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Investimento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Investimento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      tipo: $InvestimentosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      instituicao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instituicao'],
      ),
      indexador: $InvestimentosTable.$converterindexador.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}indexador'],
        )!,
      ),
      taxa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taxa'],
      ),
      aplicadoEm: $InvestimentosTable.$converteraplicadoEm.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aplicado_em'],
        )!,
      ),
      vencimento: $InvestimentosTable.$convertervencimenton.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vencimento'],
        ),
      ),
      carenciaAte: $InvestimentosTable.$convertercarenciaAten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}carencia_ate'],
        ),
      ),
      liquidezDiaria: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}liquidez_diaria'],
      )!,
      valorAtual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_atual'],
      ),
      atualizadoEm: $InvestimentosTable.$converteratualizadoEmn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}atualizado_em'],
        ),
      ),
      observacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacao'],
      ),
      cor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cor'],
      ),
      pessoaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pessoa_id'],
      ),
    );
  }

  @override
  $InvestimentosTable createAlias(String alias) {
    return $InvestimentosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoDeInvestimento, String, String> $convertertipo =
      const EnumNameConverter<TipoDeInvestimento>(TipoDeInvestimento.values);
  static JsonTypeConverter2<Indexador, String, String> $converterindexador =
      const EnumNameConverter<Indexador>(Indexador.values);
  static TypeConverter<DateTime, String> $converteraplicadoEm =
      const ConversorDia();
  static TypeConverter<DateTime, String> $convertervencimento =
      const ConversorDia();
  static TypeConverter<DateTime?, String?> $convertervencimenton =
      NullAwareTypeConverter.wrap($convertervencimento);
  static TypeConverter<DateTime, String> $convertercarenciaAte =
      const ConversorDia();
  static TypeConverter<DateTime?, String?> $convertercarenciaAten =
      NullAwareTypeConverter.wrap($convertercarenciaAte);
  static TypeConverter<DateTime, String> $converteratualizadoEm =
      const ConversorDia();
  static TypeConverter<DateTime?, String?> $converteratualizadoEmn =
      NullAwareTypeConverter.wrap($converteratualizadoEm);
}

class Investimento extends DataClass implements Insertable<Investimento> {
  final int id;
  final String nome;
  final TipoDeInvestimento tipo;
  final String? instituicao;
  final Indexador indexador;

  /// Centésimos de ponto percentual: 110% do CDI é 11000.
  final int? taxa;
  final DateTime aplicadoEm;

  /// Quando o dinheiro volta de vez. Vazio nos que não têm prazo.
  final DateTime? vencimento;

  /// Antes dessa data não dá para resgatar (carência).
  final DateTime? carenciaAte;
  final bool liquidezDiaria;

  /// Quanto vale hoje, como informado. Vazio = ainda o que foi aplicado.
  final int? valorAtual;
  final DateTime? atualizadoEm;
  final String? observacao;

  /// Cor do cartão na lista, para distinguir um investimento do outro.
  final int? cor;
  final int? pessoaId;
  const Investimento({
    required this.id,
    required this.nome,
    required this.tipo,
    this.instituicao,
    required this.indexador,
    this.taxa,
    required this.aplicadoEm,
    this.vencimento,
    this.carenciaAte,
    required this.liquidezDiaria,
    this.valorAtual,
    this.atualizadoEm,
    this.observacao,
    this.cor,
    this.pessoaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    {
      map['tipo'] = Variable<String>(
        $InvestimentosTable.$convertertipo.toSql(tipo),
      );
    }
    if (!nullToAbsent || instituicao != null) {
      map['instituicao'] = Variable<String>(instituicao);
    }
    {
      map['indexador'] = Variable<String>(
        $InvestimentosTable.$converterindexador.toSql(indexador),
      );
    }
    if (!nullToAbsent || taxa != null) {
      map['taxa'] = Variable<int>(taxa);
    }
    {
      map['aplicado_em'] = Variable<String>(
        $InvestimentosTable.$converteraplicadoEm.toSql(aplicadoEm),
      );
    }
    if (!nullToAbsent || vencimento != null) {
      map['vencimento'] = Variable<String>(
        $InvestimentosTable.$convertervencimenton.toSql(vencimento),
      );
    }
    if (!nullToAbsent || carenciaAte != null) {
      map['carencia_ate'] = Variable<String>(
        $InvestimentosTable.$convertercarenciaAten.toSql(carenciaAte),
      );
    }
    map['liquidez_diaria'] = Variable<bool>(liquidezDiaria);
    if (!nullToAbsent || valorAtual != null) {
      map['valor_atual'] = Variable<int>(valorAtual);
    }
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<String>(
        $InvestimentosTable.$converteratualizadoEmn.toSql(atualizadoEm),
      );
    }
    if (!nullToAbsent || observacao != null) {
      map['observacao'] = Variable<String>(observacao);
    }
    if (!nullToAbsent || cor != null) {
      map['cor'] = Variable<int>(cor);
    }
    if (!nullToAbsent || pessoaId != null) {
      map['pessoa_id'] = Variable<int>(pessoaId);
    }
    return map;
  }

  InvestimentosCompanion toCompanion(bool nullToAbsent) {
    return InvestimentosCompanion(
      id: Value(id),
      nome: Value(nome),
      tipo: Value(tipo),
      instituicao: instituicao == null && nullToAbsent
          ? const Value.absent()
          : Value(instituicao),
      indexador: Value(indexador),
      taxa: taxa == null && nullToAbsent ? const Value.absent() : Value(taxa),
      aplicadoEm: Value(aplicadoEm),
      vencimento: vencimento == null && nullToAbsent
          ? const Value.absent()
          : Value(vencimento),
      carenciaAte: carenciaAte == null && nullToAbsent
          ? const Value.absent()
          : Value(carenciaAte),
      liquidezDiaria: Value(liquidezDiaria),
      valorAtual: valorAtual == null && nullToAbsent
          ? const Value.absent()
          : Value(valorAtual),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      observacao: observacao == null && nullToAbsent
          ? const Value.absent()
          : Value(observacao),
      cor: cor == null && nullToAbsent ? const Value.absent() : Value(cor),
      pessoaId: pessoaId == null && nullToAbsent
          ? const Value.absent()
          : Value(pessoaId),
    );
  }

  factory Investimento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Investimento(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      tipo: $InvestimentosTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      instituicao: serializer.fromJson<String?>(json['instituicao']),
      indexador: $InvestimentosTable.$converterindexador.fromJson(
        serializer.fromJson<String>(json['indexador']),
      ),
      taxa: serializer.fromJson<int?>(json['taxa']),
      aplicadoEm: serializer.fromJson<DateTime>(json['aplicadoEm']),
      vencimento: serializer.fromJson<DateTime?>(json['vencimento']),
      carenciaAte: serializer.fromJson<DateTime?>(json['carenciaAte']),
      liquidezDiaria: serializer.fromJson<bool>(json['liquidezDiaria']),
      valorAtual: serializer.fromJson<int?>(json['valorAtual']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      observacao: serializer.fromJson<String?>(json['observacao']),
      cor: serializer.fromJson<int?>(json['cor']),
      pessoaId: serializer.fromJson<int?>(json['pessoaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'tipo': serializer.toJson<String>(
        $InvestimentosTable.$convertertipo.toJson(tipo),
      ),
      'instituicao': serializer.toJson<String?>(instituicao),
      'indexador': serializer.toJson<String>(
        $InvestimentosTable.$converterindexador.toJson(indexador),
      ),
      'taxa': serializer.toJson<int?>(taxa),
      'aplicadoEm': serializer.toJson<DateTime>(aplicadoEm),
      'vencimento': serializer.toJson<DateTime?>(vencimento),
      'carenciaAte': serializer.toJson<DateTime?>(carenciaAte),
      'liquidezDiaria': serializer.toJson<bool>(liquidezDiaria),
      'valorAtual': serializer.toJson<int?>(valorAtual),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'observacao': serializer.toJson<String?>(observacao),
      'cor': serializer.toJson<int?>(cor),
      'pessoaId': serializer.toJson<int?>(pessoaId),
    };
  }

  Investimento copyWith({
    int? id,
    String? nome,
    TipoDeInvestimento? tipo,
    Value<String?> instituicao = const Value.absent(),
    Indexador? indexador,
    Value<int?> taxa = const Value.absent(),
    DateTime? aplicadoEm,
    Value<DateTime?> vencimento = const Value.absent(),
    Value<DateTime?> carenciaAte = const Value.absent(),
    bool? liquidezDiaria,
    Value<int?> valorAtual = const Value.absent(),
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<String?> observacao = const Value.absent(),
    Value<int?> cor = const Value.absent(),
    Value<int?> pessoaId = const Value.absent(),
  }) => Investimento(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    tipo: tipo ?? this.tipo,
    instituicao: instituicao.present ? instituicao.value : this.instituicao,
    indexador: indexador ?? this.indexador,
    taxa: taxa.present ? taxa.value : this.taxa,
    aplicadoEm: aplicadoEm ?? this.aplicadoEm,
    vencimento: vencimento.present ? vencimento.value : this.vencimento,
    carenciaAte: carenciaAte.present ? carenciaAte.value : this.carenciaAte,
    liquidezDiaria: liquidezDiaria ?? this.liquidezDiaria,
    valorAtual: valorAtual.present ? valorAtual.value : this.valorAtual,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    observacao: observacao.present ? observacao.value : this.observacao,
    cor: cor.present ? cor.value : this.cor,
    pessoaId: pessoaId.present ? pessoaId.value : this.pessoaId,
  );
  Investimento copyWithCompanion(InvestimentosCompanion data) {
    return Investimento(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      instituicao: data.instituicao.present
          ? data.instituicao.value
          : this.instituicao,
      indexador: data.indexador.present ? data.indexador.value : this.indexador,
      taxa: data.taxa.present ? data.taxa.value : this.taxa,
      aplicadoEm: data.aplicadoEm.present
          ? data.aplicadoEm.value
          : this.aplicadoEm,
      vencimento: data.vencimento.present
          ? data.vencimento.value
          : this.vencimento,
      carenciaAte: data.carenciaAte.present
          ? data.carenciaAte.value
          : this.carenciaAte,
      liquidezDiaria: data.liquidezDiaria.present
          ? data.liquidezDiaria.value
          : this.liquidezDiaria,
      valorAtual: data.valorAtual.present
          ? data.valorAtual.value
          : this.valorAtual,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      observacao: data.observacao.present
          ? data.observacao.value
          : this.observacao,
      cor: data.cor.present ? data.cor.value : this.cor,
      pessoaId: data.pessoaId.present ? data.pessoaId.value : this.pessoaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Investimento(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('instituicao: $instituicao, ')
          ..write('indexador: $indexador, ')
          ..write('taxa: $taxa, ')
          ..write('aplicadoEm: $aplicadoEm, ')
          ..write('vencimento: $vencimento, ')
          ..write('carenciaAte: $carenciaAte, ')
          ..write('liquidezDiaria: $liquidezDiaria, ')
          ..write('valorAtual: $valorAtual, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('observacao: $observacao, ')
          ..write('cor: $cor, ')
          ..write('pessoaId: $pessoaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    tipo,
    instituicao,
    indexador,
    taxa,
    aplicadoEm,
    vencimento,
    carenciaAte,
    liquidezDiaria,
    valorAtual,
    atualizadoEm,
    observacao,
    cor,
    pessoaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Investimento &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.tipo == this.tipo &&
          other.instituicao == this.instituicao &&
          other.indexador == this.indexador &&
          other.taxa == this.taxa &&
          other.aplicadoEm == this.aplicadoEm &&
          other.vencimento == this.vencimento &&
          other.carenciaAte == this.carenciaAte &&
          other.liquidezDiaria == this.liquidezDiaria &&
          other.valorAtual == this.valorAtual &&
          other.atualizadoEm == this.atualizadoEm &&
          other.observacao == this.observacao &&
          other.cor == this.cor &&
          other.pessoaId == this.pessoaId);
}

class InvestimentosCompanion extends UpdateCompanion<Investimento> {
  final Value<int> id;
  final Value<String> nome;
  final Value<TipoDeInvestimento> tipo;
  final Value<String?> instituicao;
  final Value<Indexador> indexador;
  final Value<int?> taxa;
  final Value<DateTime> aplicadoEm;
  final Value<DateTime?> vencimento;
  final Value<DateTime?> carenciaAte;
  final Value<bool> liquidezDiaria;
  final Value<int?> valorAtual;
  final Value<DateTime?> atualizadoEm;
  final Value<String?> observacao;
  final Value<int?> cor;
  final Value<int?> pessoaId;
  const InvestimentosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.tipo = const Value.absent(),
    this.instituicao = const Value.absent(),
    this.indexador = const Value.absent(),
    this.taxa = const Value.absent(),
    this.aplicadoEm = const Value.absent(),
    this.vencimento = const Value.absent(),
    this.carenciaAte = const Value.absent(),
    this.liquidezDiaria = const Value.absent(),
    this.valorAtual = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.observacao = const Value.absent(),
    this.cor = const Value.absent(),
    this.pessoaId = const Value.absent(),
  });
  InvestimentosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.tipo = const Value.absent(),
    this.instituicao = const Value.absent(),
    this.indexador = const Value.absent(),
    this.taxa = const Value.absent(),
    required DateTime aplicadoEm,
    this.vencimento = const Value.absent(),
    this.carenciaAte = const Value.absent(),
    this.liquidezDiaria = const Value.absent(),
    this.valorAtual = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.observacao = const Value.absent(),
    this.cor = const Value.absent(),
    this.pessoaId = const Value.absent(),
  }) : nome = Value(nome),
       aplicadoEm = Value(aplicadoEm);
  static Insertable<Investimento> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? tipo,
    Expression<String>? instituicao,
    Expression<String>? indexador,
    Expression<int>? taxa,
    Expression<String>? aplicadoEm,
    Expression<String>? vencimento,
    Expression<String>? carenciaAte,
    Expression<bool>? liquidezDiaria,
    Expression<int>? valorAtual,
    Expression<String>? atualizadoEm,
    Expression<String>? observacao,
    Expression<int>? cor,
    Expression<int>? pessoaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (tipo != null) 'tipo': tipo,
      if (instituicao != null) 'instituicao': instituicao,
      if (indexador != null) 'indexador': indexador,
      if (taxa != null) 'taxa': taxa,
      if (aplicadoEm != null) 'aplicado_em': aplicadoEm,
      if (vencimento != null) 'vencimento': vencimento,
      if (carenciaAte != null) 'carencia_ate': carenciaAte,
      if (liquidezDiaria != null) 'liquidez_diaria': liquidezDiaria,
      if (valorAtual != null) 'valor_atual': valorAtual,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (observacao != null) 'observacao': observacao,
      if (cor != null) 'cor': cor,
      if (pessoaId != null) 'pessoa_id': pessoaId,
    });
  }

  InvestimentosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<TipoDeInvestimento>? tipo,
    Value<String?>? instituicao,
    Value<Indexador>? indexador,
    Value<int?>? taxa,
    Value<DateTime>? aplicadoEm,
    Value<DateTime?>? vencimento,
    Value<DateTime?>? carenciaAte,
    Value<bool>? liquidezDiaria,
    Value<int?>? valorAtual,
    Value<DateTime?>? atualizadoEm,
    Value<String?>? observacao,
    Value<int?>? cor,
    Value<int?>? pessoaId,
  }) {
    return InvestimentosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      tipo: tipo ?? this.tipo,
      instituicao: instituicao ?? this.instituicao,
      indexador: indexador ?? this.indexador,
      taxa: taxa ?? this.taxa,
      aplicadoEm: aplicadoEm ?? this.aplicadoEm,
      vencimento: vencimento ?? this.vencimento,
      carenciaAte: carenciaAte ?? this.carenciaAte,
      liquidezDiaria: liquidezDiaria ?? this.liquidezDiaria,
      valorAtual: valorAtual ?? this.valorAtual,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      observacao: observacao ?? this.observacao,
      cor: cor ?? this.cor,
      pessoaId: pessoaId ?? this.pessoaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $InvestimentosTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (instituicao.present) {
      map['instituicao'] = Variable<String>(instituicao.value);
    }
    if (indexador.present) {
      map['indexador'] = Variable<String>(
        $InvestimentosTable.$converterindexador.toSql(indexador.value),
      );
    }
    if (taxa.present) {
      map['taxa'] = Variable<int>(taxa.value);
    }
    if (aplicadoEm.present) {
      map['aplicado_em'] = Variable<String>(
        $InvestimentosTable.$converteraplicadoEm.toSql(aplicadoEm.value),
      );
    }
    if (vencimento.present) {
      map['vencimento'] = Variable<String>(
        $InvestimentosTable.$convertervencimenton.toSql(vencimento.value),
      );
    }
    if (carenciaAte.present) {
      map['carencia_ate'] = Variable<String>(
        $InvestimentosTable.$convertercarenciaAten.toSql(carenciaAte.value),
      );
    }
    if (liquidezDiaria.present) {
      map['liquidez_diaria'] = Variable<bool>(liquidezDiaria.value);
    }
    if (valorAtual.present) {
      map['valor_atual'] = Variable<int>(valorAtual.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<String>(
        $InvestimentosTable.$converteratualizadoEmn.toSql(atualizadoEm.value),
      );
    }
    if (observacao.present) {
      map['observacao'] = Variable<String>(observacao.value);
    }
    if (cor.present) {
      map['cor'] = Variable<int>(cor.value);
    }
    if (pessoaId.present) {
      map['pessoa_id'] = Variable<int>(pessoaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestimentosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('instituicao: $instituicao, ')
          ..write('indexador: $indexador, ')
          ..write('taxa: $taxa, ')
          ..write('aplicadoEm: $aplicadoEm, ')
          ..write('vencimento: $vencimento, ')
          ..write('carenciaAte: $carenciaAte, ')
          ..write('liquidezDiaria: $liquidezDiaria, ')
          ..write('valorAtual: $valorAtual, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('observacao: $observacao, ')
          ..write('cor: $cor, ')
          ..write('pessoaId: $pessoaId')
          ..write(')'))
        .toString();
  }
}

class $MovimentosDeInvestimentoTable extends MovimentosDeInvestimento
    with TableInfo<$MovimentosDeInvestimentoTable, MovimentoDeInvestimento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimentosDeInvestimentoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _investimentoIdMeta = const VerificationMeta(
    'investimentoId',
  );
  @override
  late final GeneratedColumn<int> investimentoId = GeneratedColumn<int>(
    'investimento_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES investimentos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> data =
      GeneratedColumn<String>(
        'data',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MovimentosDeInvestimentoTable.$converterdata);
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_bancarias (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    investimentoId,
    valor,
    data,
    contaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimentos_de_investimento';
  @override
  VerificationContext validateIntegrity(
    Insertable<MovimentoDeInvestimento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('investimento_id')) {
      context.handle(
        _investimentoIdMeta,
        investimentoId.isAcceptableOrUnknown(
          data['investimento_id']!,
          _investimentoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_investimentoIdMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MovimentoDeInvestimento map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovimentoDeInvestimento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      investimentoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}investimento_id'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      data: $MovimentosDeInvestimentoTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      ),
    );
  }

  @override
  $MovimentosDeInvestimentoTable createAlias(String alias) {
    return $MovimentosDeInvestimentoTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdata = const ConversorDia();
}

class MovimentoDeInvestimento extends DataClass
    implements Insertable<MovimentoDeInvestimento> {
  final int id;
  final int investimentoId;

  /// Positivo é aporte; negativo é resgate.
  final int valor;
  final DateTime data;
  final int? contaId;
  const MovimentoDeInvestimento({
    required this.id,
    required this.investimentoId,
    required this.valor,
    required this.data,
    this.contaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['investimento_id'] = Variable<int>(investimentoId);
    map['valor'] = Variable<int>(valor);
    {
      map['data'] = Variable<String>(
        $MovimentosDeInvestimentoTable.$converterdata.toSql(data),
      );
    }
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<int>(contaId);
    }
    return map;
  }

  MovimentosDeInvestimentoCompanion toCompanion(bool nullToAbsent) {
    return MovimentosDeInvestimentoCompanion(
      id: Value(id),
      investimentoId: Value(investimentoId),
      valor: Value(valor),
      data: Value(data),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
    );
  }

  factory MovimentoDeInvestimento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovimentoDeInvestimento(
      id: serializer.fromJson<int>(json['id']),
      investimentoId: serializer.fromJson<int>(json['investimentoId']),
      valor: serializer.fromJson<int>(json['valor']),
      data: serializer.fromJson<DateTime>(json['data']),
      contaId: serializer.fromJson<int?>(json['contaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'investimentoId': serializer.toJson<int>(investimentoId),
      'valor': serializer.toJson<int>(valor),
      'data': serializer.toJson<DateTime>(data),
      'contaId': serializer.toJson<int?>(contaId),
    };
  }

  MovimentoDeInvestimento copyWith({
    int? id,
    int? investimentoId,
    int? valor,
    DateTime? data,
    Value<int?> contaId = const Value.absent(),
  }) => MovimentoDeInvestimento(
    id: id ?? this.id,
    investimentoId: investimentoId ?? this.investimentoId,
    valor: valor ?? this.valor,
    data: data ?? this.data,
    contaId: contaId.present ? contaId.value : this.contaId,
  );
  MovimentoDeInvestimento copyWithCompanion(
    MovimentosDeInvestimentoCompanion data,
  ) {
    return MovimentoDeInvestimento(
      id: data.id.present ? data.id.value : this.id,
      investimentoId: data.investimentoId.present
          ? data.investimentoId.value
          : this.investimentoId,
      valor: data.valor.present ? data.valor.value : this.valor,
      data: data.data.present ? data.data.value : this.data,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MovimentoDeInvestimento(')
          ..write('id: $id, ')
          ..write('investimentoId: $investimentoId, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, investimentoId, valor, data, contaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovimentoDeInvestimento &&
          other.id == this.id &&
          other.investimentoId == this.investimentoId &&
          other.valor == this.valor &&
          other.data == this.data &&
          other.contaId == this.contaId);
}

class MovimentosDeInvestimentoCompanion
    extends UpdateCompanion<MovimentoDeInvestimento> {
  final Value<int> id;
  final Value<int> investimentoId;
  final Value<int> valor;
  final Value<DateTime> data;
  final Value<int?> contaId;
  const MovimentosDeInvestimentoCompanion({
    this.id = const Value.absent(),
    this.investimentoId = const Value.absent(),
    this.valor = const Value.absent(),
    this.data = const Value.absent(),
    this.contaId = const Value.absent(),
  });
  MovimentosDeInvestimentoCompanion.insert({
    this.id = const Value.absent(),
    required int investimentoId,
    required int valor,
    required DateTime data,
    this.contaId = const Value.absent(),
  }) : investimentoId = Value(investimentoId),
       valor = Value(valor),
       data = Value(data);
  static Insertable<MovimentoDeInvestimento> custom({
    Expression<int>? id,
    Expression<int>? investimentoId,
    Expression<int>? valor,
    Expression<String>? data,
    Expression<int>? contaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (investimentoId != null) 'investimento_id': investimentoId,
      if (valor != null) 'valor': valor,
      if (data != null) 'data': data,
      if (contaId != null) 'conta_id': contaId,
    });
  }

  MovimentosDeInvestimentoCompanion copyWith({
    Value<int>? id,
    Value<int>? investimentoId,
    Value<int>? valor,
    Value<DateTime>? data,
    Value<int?>? contaId,
  }) {
    return MovimentosDeInvestimentoCompanion(
      id: id ?? this.id,
      investimentoId: investimentoId ?? this.investimentoId,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      contaId: contaId ?? this.contaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (investimentoId.present) {
      map['investimento_id'] = Variable<int>(investimentoId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $MovimentosDeInvestimentoTable.$converterdata.toSql(data.value),
      );
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimentosDeInvestimentoCompanion(')
          ..write('id: $id, ')
          ..write('investimentoId: $investimentoId, ')
          ..write('valor: $valor, ')
          ..write('data: $data, ')
          ..write('contaId: $contaId')
          ..write(')'))
        .toString();
  }
}

class $ValoresDeInvestimentoTable extends ValoresDeInvestimento
    with TableInfo<$ValoresDeInvestimentoTable, ValorDeInvestimento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ValoresDeInvestimentoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _investimentoIdMeta = const VerificationMeta(
    'investimentoId',
  );
  @override
  late final GeneratedColumn<int> investimentoId = GeneratedColumn<int>(
    'investimento_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES investimentos (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> data =
      GeneratedColumn<String>(
        'data',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ValoresDeInvestimentoTable.$converterdata);
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, investimentoId, data, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'valores_de_investimento';
  @override
  VerificationContext validateIntegrity(
    Insertable<ValorDeInvestimento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('investimento_id')) {
      context.handle(
        _investimentoIdMeta,
        investimentoId.isAcceptableOrUnknown(
          data['investimento_id']!,
          _investimentoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_investimentoIdMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ValorDeInvestimento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ValorDeInvestimento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      investimentoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}investimento_id'],
      )!,
      data: $ValoresDeInvestimentoTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $ValoresDeInvestimentoTable createAlias(String alias) {
    return $ValoresDeInvestimentoTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdata = const ConversorDia();
}

class ValorDeInvestimento extends DataClass
    implements Insertable<ValorDeInvestimento> {
  final int id;
  final int investimentoId;
  final DateTime data;
  final int valor;
  const ValorDeInvestimento({
    required this.id,
    required this.investimentoId,
    required this.data,
    required this.valor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['investimento_id'] = Variable<int>(investimentoId);
    {
      map['data'] = Variable<String>(
        $ValoresDeInvestimentoTable.$converterdata.toSql(data),
      );
    }
    map['valor'] = Variable<int>(valor);
    return map;
  }

  ValoresDeInvestimentoCompanion toCompanion(bool nullToAbsent) {
    return ValoresDeInvestimentoCompanion(
      id: Value(id),
      investimentoId: Value(investimentoId),
      data: Value(data),
      valor: Value(valor),
    );
  }

  factory ValorDeInvestimento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ValorDeInvestimento(
      id: serializer.fromJson<int>(json['id']),
      investimentoId: serializer.fromJson<int>(json['investimentoId']),
      data: serializer.fromJson<DateTime>(json['data']),
      valor: serializer.fromJson<int>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'investimentoId': serializer.toJson<int>(investimentoId),
      'data': serializer.toJson<DateTime>(data),
      'valor': serializer.toJson<int>(valor),
    };
  }

  ValorDeInvestimento copyWith({
    int? id,
    int? investimentoId,
    DateTime? data,
    int? valor,
  }) => ValorDeInvestimento(
    id: id ?? this.id,
    investimentoId: investimentoId ?? this.investimentoId,
    data: data ?? this.data,
    valor: valor ?? this.valor,
  );
  ValorDeInvestimento copyWithCompanion(ValoresDeInvestimentoCompanion data) {
    return ValorDeInvestimento(
      id: data.id.present ? data.id.value : this.id,
      investimentoId: data.investimentoId.present
          ? data.investimentoId.value
          : this.investimentoId,
      data: data.data.present ? data.data.value : this.data,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ValorDeInvestimento(')
          ..write('id: $id, ')
          ..write('investimentoId: $investimentoId, ')
          ..write('data: $data, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, investimentoId, data, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ValorDeInvestimento &&
          other.id == this.id &&
          other.investimentoId == this.investimentoId &&
          other.data == this.data &&
          other.valor == this.valor);
}

class ValoresDeInvestimentoCompanion
    extends UpdateCompanion<ValorDeInvestimento> {
  final Value<int> id;
  final Value<int> investimentoId;
  final Value<DateTime> data;
  final Value<int> valor;
  const ValoresDeInvestimentoCompanion({
    this.id = const Value.absent(),
    this.investimentoId = const Value.absent(),
    this.data = const Value.absent(),
    this.valor = const Value.absent(),
  });
  ValoresDeInvestimentoCompanion.insert({
    this.id = const Value.absent(),
    required int investimentoId,
    required DateTime data,
    required int valor,
  }) : investimentoId = Value(investimentoId),
       data = Value(data),
       valor = Value(valor);
  static Insertable<ValorDeInvestimento> custom({
    Expression<int>? id,
    Expression<int>? investimentoId,
    Expression<String>? data,
    Expression<int>? valor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (investimentoId != null) 'investimento_id': investimentoId,
      if (data != null) 'data': data,
      if (valor != null) 'valor': valor,
    });
  }

  ValoresDeInvestimentoCompanion copyWith({
    Value<int>? id,
    Value<int>? investimentoId,
    Value<DateTime>? data,
    Value<int>? valor,
  }) {
    return ValoresDeInvestimentoCompanion(
      id: id ?? this.id,
      investimentoId: investimentoId ?? this.investimentoId,
      data: data ?? this.data,
      valor: valor ?? this.valor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (investimentoId.present) {
      map['investimento_id'] = Variable<int>(investimentoId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $ValoresDeInvestimentoTable.$converterdata.toSql(data.value),
      );
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ValoresDeInvestimentoCompanion(')
          ..write('id: $id, ')
          ..write('investimentoId: $investimentoId, ')
          ..write('data: $data, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }
}

class $FilaDeEnvioTable extends FilaDeEnvio
    with TableInfo<$FilaDeEnvioTable, FilaDeEnvioData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FilaDeEnvioTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tabelaMeta = const VerificationMeta('tabela');
  @override
  late final GeneratedColumn<String> tabela = GeneratedColumn<String>(
    'tabela',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linhaIdMeta = const VerificationMeta(
    'linhaId',
  );
  @override
  late final GeneratedColumn<int> linhaId = GeneratedColumn<int>(
    'linha_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, tabela, linhaId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fila_de_envio';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaDeEnvioData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tabela')) {
      context.handle(
        _tabelaMeta,
        tabela.isAcceptableOrUnknown(data['tabela']!, _tabelaMeta),
      );
    } else if (isInserting) {
      context.missing(_tabelaMeta);
    }
    if (data.containsKey('linha_id')) {
      context.handle(
        _linhaIdMeta,
        linhaId.isAcceptableOrUnknown(data['linha_id']!, _linhaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_linhaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaDeEnvioData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaDeEnvioData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tabela: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabela'],
      )!,
      linhaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linha_id'],
      )!,
    );
  }

  @override
  $FilaDeEnvioTable createAlias(String alias) {
    return $FilaDeEnvioTable(attachedDatabase, alias);
  }
}

class FilaDeEnvioData extends DataClass implements Insertable<FilaDeEnvioData> {
  final int id;
  final String tabela;
  final int linhaId;
  const FilaDeEnvioData({
    required this.id,
    required this.tabela,
    required this.linhaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tabela'] = Variable<String>(tabela);
    map['linha_id'] = Variable<int>(linhaId);
    return map;
  }

  FilaDeEnvioCompanion toCompanion(bool nullToAbsent) {
    return FilaDeEnvioCompanion(
      id: Value(id),
      tabela: Value(tabela),
      linhaId: Value(linhaId),
    );
  }

  factory FilaDeEnvioData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaDeEnvioData(
      id: serializer.fromJson<int>(json['id']),
      tabela: serializer.fromJson<String>(json['tabela']),
      linhaId: serializer.fromJson<int>(json['linhaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tabela': serializer.toJson<String>(tabela),
      'linhaId': serializer.toJson<int>(linhaId),
    };
  }

  FilaDeEnvioData copyWith({int? id, String? tabela, int? linhaId}) =>
      FilaDeEnvioData(
        id: id ?? this.id,
        tabela: tabela ?? this.tabela,
        linhaId: linhaId ?? this.linhaId,
      );
  FilaDeEnvioData copyWithCompanion(FilaDeEnvioCompanion data) {
    return FilaDeEnvioData(
      id: data.id.present ? data.id.value : this.id,
      tabela: data.tabela.present ? data.tabela.value : this.tabela,
      linhaId: data.linhaId.present ? data.linhaId.value : this.linhaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaDeEnvioData(')
          ..write('id: $id, ')
          ..write('tabela: $tabela, ')
          ..write('linhaId: $linhaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tabela, linhaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaDeEnvioData &&
          other.id == this.id &&
          other.tabela == this.tabela &&
          other.linhaId == this.linhaId);
}

class FilaDeEnvioCompanion extends UpdateCompanion<FilaDeEnvioData> {
  final Value<int> id;
  final Value<String> tabela;
  final Value<int> linhaId;
  const FilaDeEnvioCompanion({
    this.id = const Value.absent(),
    this.tabela = const Value.absent(),
    this.linhaId = const Value.absent(),
  });
  FilaDeEnvioCompanion.insert({
    this.id = const Value.absent(),
    required String tabela,
    required int linhaId,
  }) : tabela = Value(tabela),
       linhaId = Value(linhaId);
  static Insertable<FilaDeEnvioData> custom({
    Expression<int>? id,
    Expression<String>? tabela,
    Expression<int>? linhaId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tabela != null) 'tabela': tabela,
      if (linhaId != null) 'linha_id': linhaId,
    });
  }

  FilaDeEnvioCompanion copyWith({
    Value<int>? id,
    Value<String>? tabela,
    Value<int>? linhaId,
  }) {
    return FilaDeEnvioCompanion(
      id: id ?? this.id,
      tabela: tabela ?? this.tabela,
      linhaId: linhaId ?? this.linhaId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tabela.present) {
      map['tabela'] = Variable<String>(tabela.value);
    }
    if (linhaId.present) {
      map['linha_id'] = Variable<int>(linhaId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FilaDeEnvioCompanion(')
          ..write('id: $id, ')
          ..write('tabela: $tabela, ')
          ..write('linhaId: $linhaId')
          ..write(')'))
        .toString();
  }
}

abstract class _$Banco extends GeneratedDatabase {
  _$Banco(QueryExecutor e) : super(e);
  $BancoManager get managers => $BancoManager(this);
  late final $PessoasTable pessoas = $PessoasTable(this);
  late final $RecorrenciasTable recorrencias = $RecorrenciasTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $ContasBancariasTable contasBancarias = $ContasBancariasTable(
    this,
  );
  late final $CartoesDeCreditoTable cartoesDeCredito = $CartoesDeCreditoTable(
    this,
  );
  late final $BoletosTable boletos = $BoletosTable(this);
  late final $GruposTable grupos = $GruposTable(this);
  late final $ComprasTable compras = $ComprasTable(this);
  late final $ParcelasTable parcelas = $ParcelasTable(this);
  late final $CobrancasTable cobrancas = $CobrancasTable(this);
  late final $RecebimentosTable recebimentos = $RecebimentosTable(this);
  late final $TransferenciasTable transferencias = $TransferenciasTable(this);
  late final $ChavesPixTable chavesPix = $ChavesPixTable(this);
  late final $EntradasTable entradas = $EntradasTable(this);
  late final $AnexosTable anexos = $AnexosTable(this);
  late final $MembrosDoGrupoTable membrosDoGrupo = $MembrosDoGrupoTable(this);
  late final $ReservasTable reservas = $ReservasTable(this);
  late final $MovimentosDeReservaTable movimentosDeReserva =
      $MovimentosDeReservaTable(this);
  late final $PagamentosDeGrupoTable pagamentosDeGrupo =
      $PagamentosDeGrupoTable(this);
  late final $PartesDePagamentoTable partesDePagamento =
      $PartesDePagamentoTable(this);
  late final $InvestimentosTable investimentos = $InvestimentosTable(this);
  late final $MovimentosDeInvestimentoTable movimentosDeInvestimento =
      $MovimentosDeInvestimentoTable(this);
  late final $ValoresDeInvestimentoTable valoresDeInvestimento =
      $ValoresDeInvestimentoTable(this);
  late final $FilaDeEnvioTable filaDeEnvio = $FilaDeEnvioTable(this);
  late final Index boletoPorCompetencia = Index(
    'boleto_por_competencia',
    'CREATE UNIQUE INDEX boleto_por_competencia ON boletos (recorrencia_id, competencia)',
  );
  late final Index faturaPorCompetencia = Index(
    'fatura_por_competencia',
    'CREATE UNIQUE INDEX fatura_por_competencia ON boletos (cartao_id, competencia)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    pessoas,
    recorrencias,
    categorias,
    contasBancarias,
    cartoesDeCredito,
    boletos,
    grupos,
    compras,
    parcelas,
    cobrancas,
    recebimentos,
    transferencias,
    chavesPix,
    entradas,
    anexos,
    membrosDoGrupo,
    reservas,
    movimentosDeReserva,
    pagamentosDeGrupo,
    partesDePagamento,
    investimentos,
    movimentosDeInvestimento,
    valoresDeInvestimento,
    filaDeEnvio,
    boletoPorCompetencia,
    faturaPorCompetencia,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pessoas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('contas_bancarias', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cartoes_de_credito', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pessoas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cartoes_de_credito', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categorias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('boletos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cartoes_de_credito',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('boletos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('boletos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categorias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('compras', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'grupos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('compras', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cartoes_de_credito',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('compras', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('compras', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'compras',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parcelas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'parcelas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cobrancas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cobrancas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recebimentos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recebimentos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transferencias', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transferencias', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entradas', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'boletos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('anexos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cobrancas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('anexos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'grupos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('membros_do_grupo', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reservas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('movimentos_de_reserva', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('movimentos_de_reserva', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'grupos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pagamentos_de_grupo', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pagamentos_de_grupo',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('partes_de_pagamento', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pessoas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('investimentos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'investimentos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('movimentos_de_investimento', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_bancarias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('movimentos_de_investimento', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'investimentos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('valores_de_investimento', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PessoasTableCreateCompanionBuilder = PessoasCompanion Function({
  Value<int> id,
  required String nome,
  Value<String?> telefone,
  Value<String?> chavePix,
  Value<String?> email,
  Value<bool> ativo,
  Value<bool> ehEu,
});
typedef $$PessoasTableUpdateCompanionBuilder = PessoasCompanion Function({
  Value<int> id,
  Value<String> nome,
  Value<String?> telefone,
  Value<String?> chavePix,
  Value<String?> email,
  Value<bool> ativo,
  Value<bool> ehEu,
});

final class $$PessoasTableReferences
    extends BaseReferences<_$Banco, $PessoasTable, Pessoa> {
  $$PessoasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecorrenciasTable, List<Recorrencia>>
  _recorrenciasRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.recorrencias,
    aliasName: 'pessoas__id__recorrencias__responsavel_id',
  );

  $$RecorrenciasTableProcessedTableManager get recorrenciasRefs {
    final manager = $$RecorrenciasTableTableManager(
      $_db,
      $_db.recorrencias,
    ).filter((f) => f.responsavelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recorrenciasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ContasBancariasTable, List<ContaBancaria>>
  _contasBancariasRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.contasBancarias,
    aliasName: 'pessoas__id__contas_bancarias__pessoa_id',
  );

  $$ContasBancariasTableProcessedTableManager get contasBancariasRefs {
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.pessoaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _contasBancariasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CartoesDeCreditoTable, List<CartaoDeCredito>>
  _cartoesDeCreditoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.cartoesDeCredito,
    aliasName: 'pessoas__id__cartoes_de_credito__pessoa_id',
  );

  $$CartoesDeCreditoTableProcessedTableManager get cartoesDeCreditoRefs {
    final manager = $$CartoesDeCreditoTableTableManager(
      $_db,
      $_db.cartoesDeCredito,
    ).filter((f) => f.pessoaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cartoesDeCreditoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BoletosTable, List<Boleto>> _boletosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.boletos,
    aliasName: 'pessoas__id__boletos__responsavel_id',
  );

  $$BoletosTableProcessedTableManager get boletosRefs {
    final manager = $$BoletosTableTableManager(
      $_db,
      $_db.boletos,
    ).filter((f) => f.responsavelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_boletosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CobrancasTable, List<Cobranca>>
  _cobrancasRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.cobrancas,
    aliasName: 'pessoas__id__cobrancas__pessoa_id',
  );

  $$CobrancasTableProcessedTableManager get cobrancasRefs {
    final manager = $$CobrancasTableTableManager(
      $_db,
      $_db.cobrancas,
    ).filter((f) => f.pessoaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cobrancasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MembrosDoGrupoTable, List<MembroDoGrupo>>
  _membrosDoGrupoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.membrosDoGrupo,
    aliasName: 'pessoas__id__membros_do_grupo__pessoa_id',
  );

  $$MembrosDoGrupoTableProcessedTableManager get membrosDoGrupoRefs {
    final manager = $$MembrosDoGrupoTableTableManager(
      $_db,
      $_db.membrosDoGrupo,
    ).filter((f) => f.pessoaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_membrosDoGrupoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PagamentosDeGrupoTable, List<PagamentoDeGrupo>>
  _pagamentosDeGrupoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.pagamentosDeGrupo,
    aliasName: 'pessoas__id__pagamentos_de_grupo__pagador_id',
  );

  $$PagamentosDeGrupoTableProcessedTableManager get pagamentosDeGrupoRefs {
    final manager = $$PagamentosDeGrupoTableTableManager(
      $_db,
      $_db.pagamentosDeGrupo,
    ).filter((f) => f.pagadorId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pagamentosDeGrupoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PartesDePagamentoTable, List<ParteDePagamento>>
  _partesDePagamentoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.partesDePagamento,
    aliasName: 'pessoas__id__partes_de_pagamento__pessoa_id',
  );

  $$PartesDePagamentoTableProcessedTableManager get partesDePagamentoRefs {
    final manager = $$PartesDePagamentoTableTableManager(
      $_db,
      $_db.partesDePagamento,
    ).filter((f) => f.pessoaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _partesDePagamentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvestimentosTable, List<Investimento>>
  _investimentosRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.investimentos,
    aliasName: 'pessoas__id__investimentos__pessoa_id',
  );

  $$InvestimentosTableProcessedTableManager get investimentosRefs {
    final manager = $$InvestimentosTableTableManager(
      $_db,
      $_db.investimentos,
    ).filter((f) => f.pessoaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_investimentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PessoasTableFilterComposer extends Composer<_$Banco, $PessoasTable> {
  $$PessoasTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chavePix => $composableBuilder(
    column: $table.chavePix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ehEu => $composableBuilder(
    column: $table.ehEu,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recorrenciasRefs(
    Expression<bool> Function($$RecorrenciasTableFilterComposer f) f,
  ) {
    final $$RecorrenciasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recorrencias,
      getReferencedColumn: (t) => t.responsavelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecorrenciasTableFilterComposer(
            $db: $db,
            $table: $db.recorrencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contasBancariasRefs(
    Expression<bool> Function($$ContasBancariasTableFilterComposer f) f,
  ) {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cartoesDeCreditoRefs(
    Expression<bool> Function($$CartoesDeCreditoTableFilterComposer f) f,
  ) {
    final $$CartoesDeCreditoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableFilterComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> boletosRefs(
    Expression<bool> Function($$BoletosTableFilterComposer f) f,
  ) {
    final $$BoletosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.responsavelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableFilterComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cobrancasRefs(
    Expression<bool> Function($$CobrancasTableFilterComposer f) f,
  ) {
    final $$CobrancasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableFilterComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> membrosDoGrupoRefs(
    Expression<bool> Function($$MembrosDoGrupoTableFilterComposer f) f,
  ) {
    final $$MembrosDoGrupoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.membrosDoGrupo,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembrosDoGrupoTableFilterComposer(
            $db: $db,
            $table: $db.membrosDoGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pagamentosDeGrupoRefs(
    Expression<bool> Function($$PagamentosDeGrupoTableFilterComposer f) f,
  ) {
    final $$PagamentosDeGrupoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagamentosDeGrupo,
      getReferencedColumn: (t) => t.pagadorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosDeGrupoTableFilterComposer(
            $db: $db,
            $table: $db.pagamentosDeGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> partesDePagamentoRefs(
    Expression<bool> Function($$PartesDePagamentoTableFilterComposer f) f,
  ) {
    final $$PartesDePagamentoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partesDePagamento,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartesDePagamentoTableFilterComposer(
            $db: $db,
            $table: $db.partesDePagamento,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> investimentosRefs(
    Expression<bool> Function($$InvestimentosTableFilterComposer f) f,
  ) {
    final $$InvestimentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableFilterComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PessoasTableOrderingComposer extends Composer<_$Banco, $PessoasTable> {
  $$PessoasTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chavePix => $composableBuilder(
    column: $table.chavePix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ehEu => $composableBuilder(
    column: $table.ehEu,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PessoasTableAnnotationComposer
    extends Composer<_$Banco, $PessoasTable> {
  $$PessoasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get telefone =>
      $composableBuilder(column: $table.telefone, builder: (column) => column);

  GeneratedColumn<String> get chavePix =>
      $composableBuilder(column: $table.chavePix, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<bool> get ehEu =>
      $composableBuilder(column: $table.ehEu, builder: (column) => column);

  Expression<T> recorrenciasRefs<T extends Object>(
    Expression<T> Function($$RecorrenciasTableAnnotationComposer a) f,
  ) {
    final $$RecorrenciasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recorrencias,
      getReferencedColumn: (t) => t.responsavelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecorrenciasTableAnnotationComposer(
            $db: $db,
            $table: $db.recorrencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> contasBancariasRefs<T extends Object>(
    Expression<T> Function($$ContasBancariasTableAnnotationComposer a) f,
  ) {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cartoesDeCreditoRefs<T extends Object>(
    Expression<T> Function($$CartoesDeCreditoTableAnnotationComposer a) f,
  ) {
    final $$CartoesDeCreditoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableAnnotationComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> boletosRefs<T extends Object>(
    Expression<T> Function($$BoletosTableAnnotationComposer a) f,
  ) {
    final $$BoletosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.responsavelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableAnnotationComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cobrancasRefs<T extends Object>(
    Expression<T> Function($$CobrancasTableAnnotationComposer a) f,
  ) {
    final $$CobrancasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableAnnotationComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> membrosDoGrupoRefs<T extends Object>(
    Expression<T> Function($$MembrosDoGrupoTableAnnotationComposer a) f,
  ) {
    final $$MembrosDoGrupoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.membrosDoGrupo,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembrosDoGrupoTableAnnotationComposer(
            $db: $db,
            $table: $db.membrosDoGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pagamentosDeGrupoRefs<T extends Object>(
    Expression<T> Function($$PagamentosDeGrupoTableAnnotationComposer a) f,
  ) {
    final $$PagamentosDeGrupoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pagamentosDeGrupo,
          getReferencedColumn: (t) => t.pagadorId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PagamentosDeGrupoTableAnnotationComposer(
                $db: $db,
                $table: $db.pagamentosDeGrupo,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> partesDePagamentoRefs<T extends Object>(
    Expression<T> Function($$PartesDePagamentoTableAnnotationComposer a) f,
  ) {
    final $$PartesDePagamentoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.partesDePagamento,
          getReferencedColumn: (t) => t.pessoaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PartesDePagamentoTableAnnotationComposer(
                $db: $db,
                $table: $db.partesDePagamento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> investimentosRefs<T extends Object>(
    Expression<T> Function($$InvestimentosTableAnnotationComposer a) f,
  ) {
    final $$InvestimentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.pessoaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableAnnotationComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PessoasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $PessoasTable,
          Pessoa,
          $$PessoasTableFilterComposer,
          $$PessoasTableOrderingComposer,
          $$PessoasTableAnnotationComposer,
          $$PessoasTableCreateCompanionBuilder,
          $$PessoasTableUpdateCompanionBuilder,
          (Pessoa, $$PessoasTableReferences),
          Pessoa,
          PrefetchHooks Function({
            bool recorrenciasRefs,
            bool contasBancariasRefs,
            bool cartoesDeCreditoRefs,
            bool boletosRefs,
            bool cobrancasRefs,
            bool membrosDoGrupoRefs,
            bool pagamentosDeGrupoRefs,
            bool partesDePagamentoRefs,
            bool investimentosRefs,
          })
        > {
  $$PessoasTableTableManager(_$Banco db, $PessoasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PessoasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PessoasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PessoasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> telefone = const Value.absent(),
                Value<String?> chavePix = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<bool> ehEu = const Value.absent(),
              }) => PessoasCompanion(
                id: id,
                nome: nome,
                telefone: telefone,
                chavePix: chavePix,
                email: email,
                ativo: ativo,
                ehEu: ehEu,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String?> telefone = const Value.absent(),
                Value<String?> chavePix = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<bool> ehEu = const Value.absent(),
              }) => PessoasCompanion.insert(
                id: id,
                nome: nome,
                telefone: telefone,
                chavePix: chavePix,
                email: email,
                ativo: ativo,
                ehEu: ehEu,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PessoasTable, Pessoa>(table),
                  $$PessoasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recorrenciasRefs = false,
                contasBancariasRefs = false,
                cartoesDeCreditoRefs = false,
                boletosRefs = false,
                cobrancasRefs = false,
                membrosDoGrupoRefs = false,
                pagamentosDeGrupoRefs = false,
                partesDePagamentoRefs = false,
                investimentosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recorrenciasRefs) db.recorrencias,
                    if (contasBancariasRefs) db.contasBancarias,
                    if (cartoesDeCreditoRefs) db.cartoesDeCredito,
                    if (boletosRefs) db.boletos,
                    if (cobrancasRefs) db.cobrancas,
                    if (membrosDoGrupoRefs) db.membrosDoGrupo,
                    if (pagamentosDeGrupoRefs) db.pagamentosDeGrupo,
                    if (partesDePagamentoRefs) db.partesDePagamento,
                    if (investimentosRefs) db.investimentos,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recorrenciasRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          Recorrencia,
                          $RecorrenciasTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._recorrenciasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).recorrenciasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'responsavel_id',
                          typedResults: items,
                        ),
                      if (contasBancariasRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          ContaBancaria,
                          $ContasBancariasTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._contasBancariasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).contasBancariasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pessoa_id',
                          typedResults: items,
                        ),
                      if (cartoesDeCreditoRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          CartaoDeCredito,
                          $CartoesDeCreditoTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._cartoesDeCreditoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).cartoesDeCreditoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pessoa_id',
                          typedResults: items,
                        ),
                      if (boletosRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          Boleto,
                          $BoletosTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._boletosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).boletosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'responsavel_id',
                          typedResults: items,
                        ),
                      if (cobrancasRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          Cobranca,
                          $CobrancasTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._cobrancasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).cobrancasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pessoa_id',
                          typedResults: items,
                        ),
                      if (membrosDoGrupoRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          MembroDoGrupo,
                          $MembrosDoGrupoTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._membrosDoGrupoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).membrosDoGrupoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pessoa_id',
                          typedResults: items,
                        ),
                      if (pagamentosDeGrupoRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          PagamentoDeGrupo,
                          $PagamentosDeGrupoTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._pagamentosDeGrupoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).pagamentosDeGrupoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pagador_id',
                          typedResults: items,
                        ),
                      if (partesDePagamentoRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          ParteDePagamento,
                          $PartesDePagamentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._partesDePagamentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).partesDePagamentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pessoa_id',
                          typedResults: items,
                        ),
                      if (investimentosRefs)
                        await $_getPrefetchedDataByColumns<
                          Pessoa,
                          $PessoasTable,
                          Investimento,
                          $InvestimentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$PessoasTableReferences
                              ._investimentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PessoasTableReferences(
                                db,
                                table,
                                p0,
                              ).investimentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pessoa_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PessoasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $PessoasTable,
      Pessoa,
      $$PessoasTableFilterComposer,
      $$PessoasTableOrderingComposer,
      $$PessoasTableAnnotationComposer,
      $$PessoasTableCreateCompanionBuilder,
      $$PessoasTableUpdateCompanionBuilder,
      (Pessoa, $$PessoasTableReferences),
      Pessoa,
      PrefetchHooks Function({
        bool recorrenciasRefs,
        bool contasBancariasRefs,
        bool cartoesDeCreditoRefs,
        bool boletosRefs,
        bool cobrancasRefs,
        bool membrosDoGrupoRefs,
        bool pagamentosDeGrupoRefs,
        bool partesDePagamentoRefs,
        bool investimentosRefs,
      })
    >;
typedef $$RecorrenciasTableCreateCompanionBuilder =
    RecorrenciasCompanion Function({
      Value<int> id,
      required String nome,
      required int diaVencimento,
      Value<int?> valorEstimado,
      Value<int?> responsavelId,
      required QuemArca quemArca,
      Value<bool> ativa,
      required String ultimaCompetencia,
      Value<Frequencia> frequencia,
    });
typedef $$RecorrenciasTableUpdateCompanionBuilder =
    RecorrenciasCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<int> diaVencimento,
      Value<int?> valorEstimado,
      Value<int?> responsavelId,
      Value<QuemArca> quemArca,
      Value<bool> ativa,
      Value<String> ultimaCompetencia,
      Value<Frequencia> frequencia,
    });

final class $$RecorrenciasTableReferences
    extends BaseReferences<_$Banco, $RecorrenciasTable, Recorrencia> {
  $$RecorrenciasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PessoasTable _responsavelIdTable(_$Banco db) =>
      db.pessoas.createAlias('recorrencias__responsavel_id__pessoas__id');

  $$PessoasTableProcessedTableManager? get responsavelId {
    final $_column = $_itemColumn<int>('responsavel_id');
    if ($_column == null) return null;
    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_responsavelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BoletosTable, List<Boleto>> _boletosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.boletos,
    aliasName: 'recorrencias__id__boletos__recorrencia_id',
  );

  $$BoletosTableProcessedTableManager get boletosRefs {
    final manager = $$BoletosTableTableManager(
      $_db,
      $_db.boletos,
    ).filter((f) => f.recorrenciaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_boletosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecorrenciasTableFilterComposer
    extends Composer<_$Banco, $RecorrenciasTable> {
  $$RecorrenciasTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diaVencimento => $composableBuilder(
    column: $table.diaVencimento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorEstimado => $composableBuilder(
    column: $table.valorEstimado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuemArca, QuemArca, String> get quemArca =>
      $composableBuilder(
        column: $table.quemArca,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get ativa => $composableBuilder(
    column: $table.ativa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Frequencia, Frequencia, String>
  get frequencia => $composableBuilder(
    column: $table.frequencia,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$PessoasTableFilterComposer get responsavelId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responsavelId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> boletosRefs(
    Expression<bool> Function($$BoletosTableFilterComposer f) f,
  ) {
    final $$BoletosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.recorrenciaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableFilterComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecorrenciasTableOrderingComposer
    extends Composer<_$Banco, $RecorrenciasTable> {
  $$RecorrenciasTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaVencimento => $composableBuilder(
    column: $table.diaVencimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorEstimado => $composableBuilder(
    column: $table.valorEstimado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quemArca => $composableBuilder(
    column: $table.quemArca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativa => $composableBuilder(
    column: $table.ativa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequencia => $composableBuilder(
    column: $table.frequencia,
    builder: (column) => ColumnOrderings(column),
  );

  $$PessoasTableOrderingComposer get responsavelId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responsavelId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecorrenciasTableAnnotationComposer
    extends Composer<_$Banco, $RecorrenciasTable> {
  $$RecorrenciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<int> get diaVencimento => $composableBuilder(
    column: $table.diaVencimento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valorEstimado => $composableBuilder(
    column: $table.valorEstimado,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<QuemArca, String> get quemArca =>
      $composableBuilder(column: $table.quemArca, builder: (column) => column);

  GeneratedColumn<bool> get ativa =>
      $composableBuilder(column: $table.ativa, builder: (column) => column);

  GeneratedColumn<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Frequencia, String> get frequencia =>
      $composableBuilder(
        column: $table.frequencia,
        builder: (column) => column,
      );

  $$PessoasTableAnnotationComposer get responsavelId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responsavelId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> boletosRefs<T extends Object>(
    Expression<T> Function($$BoletosTableAnnotationComposer a) f,
  ) {
    final $$BoletosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.recorrenciaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableAnnotationComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecorrenciasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $RecorrenciasTable,
          Recorrencia,
          $$RecorrenciasTableFilterComposer,
          $$RecorrenciasTableOrderingComposer,
          $$RecorrenciasTableAnnotationComposer,
          $$RecorrenciasTableCreateCompanionBuilder,
          $$RecorrenciasTableUpdateCompanionBuilder,
          (Recorrencia, $$RecorrenciasTableReferences),
          Recorrencia,
          PrefetchHooks Function({bool responsavelId, bool boletosRefs})
        > {
  $$RecorrenciasTableTableManager(_$Banco db, $RecorrenciasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecorrenciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecorrenciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecorrenciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<int> diaVencimento = const Value.absent(),
                Value<int?> valorEstimado = const Value.absent(),
                Value<int?> responsavelId = const Value.absent(),
                Value<QuemArca> quemArca = const Value.absent(),
                Value<bool> ativa = const Value.absent(),
                Value<String> ultimaCompetencia = const Value.absent(),
                Value<Frequencia> frequencia = const Value.absent(),
              }) => RecorrenciasCompanion(
                id: id,
                nome: nome,
                diaVencimento: diaVencimento,
                valorEstimado: valorEstimado,
                responsavelId: responsavelId,
                quemArca: quemArca,
                ativa: ativa,
                ultimaCompetencia: ultimaCompetencia,
                frequencia: frequencia,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required int diaVencimento,
                Value<int?> valorEstimado = const Value.absent(),
                Value<int?> responsavelId = const Value.absent(),
                required QuemArca quemArca,
                Value<bool> ativa = const Value.absent(),
                required String ultimaCompetencia,
                Value<Frequencia> frequencia = const Value.absent(),
              }) => RecorrenciasCompanion.insert(
                id: id,
                nome: nome,
                diaVencimento: diaVencimento,
                valorEstimado: valorEstimado,
                responsavelId: responsavelId,
                quemArca: quemArca,
                ativa: ativa,
                ultimaCompetencia: ultimaCompetencia,
                frequencia: frequencia,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecorrenciasTable, Recorrencia>(table),
                  $$RecorrenciasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({responsavelId = false, boletosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (boletosRefs) db.boletos],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (responsavelId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.responsavelId,
                            referencedTable: $$RecorrenciasTableReferences
                                ._responsavelIdTable(db),
                            referencedColumn: $$RecorrenciasTableReferences
                                ._responsavelIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (boletosRefs)
                        await $_getPrefetchedDataByColumns<
                          Recorrencia,
                          $RecorrenciasTable,
                          Boleto,
                          $BoletosTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecorrenciasTableReferences
                              ._boletosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecorrenciasTableReferences(
                                db,
                                table,
                                p0,
                              ).boletosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recorrencia_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecorrenciasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $RecorrenciasTable,
      Recorrencia,
      $$RecorrenciasTableFilterComposer,
      $$RecorrenciasTableOrderingComposer,
      $$RecorrenciasTableAnnotationComposer,
      $$RecorrenciasTableCreateCompanionBuilder,
      $$RecorrenciasTableUpdateCompanionBuilder,
      (Recorrencia, $$RecorrenciasTableReferences),
      Recorrencia,
      PrefetchHooks Function({bool responsavelId, bool boletosRefs})
    >;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  required String nome,
  Value<int?> limiteMensal,
  Value<int?> cor,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  Value<String> nome,
  Value<int?> limiteMensal,
  Value<int?> cor,
});

final class $$CategoriasTableReferences
    extends BaseReferences<_$Banco, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BoletosTable, List<Boleto>> _boletosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.boletos,
    aliasName: 'categorias__id__boletos__categoria_id',
  );

  $$BoletosTableProcessedTableManager get boletosRefs {
    final manager = $$BoletosTableTableManager(
      $_db,
      $_db.boletos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_boletosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ComprasTable, List<Compra>> _comprasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.compras,
    aliasName: 'categorias__id__compras__categoria_id',
  );

  $$ComprasTableProcessedTableManager get comprasRefs {
    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$Banco, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limiteMensal => $composableBuilder(
    column: $table.limiteMensal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> boletosRefs(
    Expression<bool> Function($$BoletosTableFilterComposer f) f,
  ) {
    final $$BoletosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableFilterComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> comprasRefs(
    Expression<bool> Function($$ComprasTableFilterComposer f) f,
  ) {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$Banco, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limiteMensal => $composableBuilder(
    column: $table.limiteMensal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$Banco, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<int> get limiteMensal => $composableBuilder(
    column: $table.limiteMensal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cor =>
      $composableBuilder(column: $table.cor, builder: (column) => column);

  Expression<T> boletosRefs<T extends Object>(
    Expression<T> Function($$BoletosTableAnnotationComposer a) f,
  ) {
    final $$BoletosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableAnnotationComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> comprasRefs<T extends Object>(
    Expression<T> Function($$ComprasTableAnnotationComposer a) f,
  ) {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({bool boletosRefs, bool comprasRefs})
        > {
  $$CategoriasTableTableManager(_$Banco db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<int?> limiteMensal = const Value.absent(),
                Value<int?> cor = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                nome: nome,
                limiteMensal: limiteMensal,
                cor: cor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<int?> limiteMensal = const Value.absent(),
                Value<int?> cor = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                nome: nome,
                limiteMensal: limiteMensal,
                cor: cor,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({boletosRefs = false, comprasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (boletosRefs) db.boletos,
                if (comprasRefs) db.compras,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (boletosRefs)
                    await $_getPrefetchedDataByColumns<
                      Categoria,
                      $CategoriasTable,
                      Boleto,
                      $BoletosTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriasTableReferences
                          ._boletosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriasTableReferences(
                            db,
                            table,
                            p0,
                          ).boletosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'categoria_id',
                      typedResults: items,
                    ),
                  if (comprasRefs)
                    await $_getPrefetchedDataByColumns<
                      Categoria,
                      $CategoriasTable,
                      Compra,
                      $ComprasTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriasTableReferences
                          ._comprasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriasTableReferences(
                            db,
                            table,
                            p0,
                          ).comprasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'categoria_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({bool boletosRefs, bool comprasRefs})
    >;
typedef $$ContasBancariasTableCreateCompanionBuilder =
    ContasBancariasCompanion Function({
      Value<int> id,
      required String nome,
      Value<String?> banco,
      Value<String?> agencia,
      Value<String?> numero,
      Value<int?> cor,
      Value<String> tipo,
      Value<bool> empresa,
      Value<String?> documento,
      Value<int?> saldoInicial,
      Value<bool> principal,
      Value<int?> pessoaId,
    });
typedef $$ContasBancariasTableUpdateCompanionBuilder =
    ContasBancariasCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String?> banco,
      Value<String?> agencia,
      Value<String?> numero,
      Value<int?> cor,
      Value<String> tipo,
      Value<bool> empresa,
      Value<String?> documento,
      Value<int?> saldoInicial,
      Value<bool> principal,
      Value<int?> pessoaId,
    });

final class $$ContasBancariasTableReferences
    extends BaseReferences<_$Banco, $ContasBancariasTable, ContaBancaria> {
  $$ContasBancariasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PessoasTable _pessoaIdTable(_$Banco db) =>
      db.pessoas.createAlias('contas_bancarias__pessoa_id__pessoas__id');

  $$PessoasTableProcessedTableManager? get pessoaId {
    final $_column = $_itemColumn<int>('pessoa_id');
    if ($_column == null) return null;
    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pessoaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CartoesDeCreditoTable, List<CartaoDeCredito>>
  _cartoesDeCreditoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.cartoesDeCredito,
    aliasName: 'contas_bancarias__id__cartoes_de_credito__conta_id',
  );

  $$CartoesDeCreditoTableProcessedTableManager get cartoesDeCreditoRefs {
    final manager = $$CartoesDeCreditoTableTableManager(
      $_db,
      $_db.cartoesDeCredito,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cartoesDeCreditoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BoletosTable, List<Boleto>> _boletosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.boletos,
    aliasName: 'contas_bancarias__id__boletos__conta_id',
  );

  $$BoletosTableProcessedTableManager get boletosRefs {
    final manager = $$BoletosTableTableManager(
      $_db,
      $_db.boletos,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_boletosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ComprasTable, List<Compra>> _comprasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.compras,
    aliasName: 'contas_bancarias__id__compras__conta_id',
  );

  $$ComprasTableProcessedTableManager get comprasRefs {
    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecebimentosTable, List<Recebimento>>
  _recebimentosRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.recebimentos,
    aliasName: 'contas_bancarias__id__recebimentos__conta_id',
  );

  $$RecebimentosTableProcessedTableManager get recebimentosRefs {
    final manager = $$RecebimentosTableTableManager(
      $_db,
      $_db.recebimentos,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recebimentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntradasTable, List<Entrada>> _entradasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.entradas,
    aliasName: 'contas_bancarias__id__entradas__conta_id',
  );

  $$EntradasTableProcessedTableManager get entradasRefs {
    final manager = $$EntradasTableTableManager(
      $_db,
      $_db.entradas,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entradasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MovimentosDeReservaTable,
    List<MovimentoDeReserva>
  >
  _movimentosDeReservaRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.movimentosDeReserva,
    aliasName: 'contas_bancarias__id__movimentos_de_reserva__conta_id',
  );

  $$MovimentosDeReservaTableProcessedTableManager get movimentosDeReservaRefs {
    final manager = $$MovimentosDeReservaTableTableManager(
      $_db,
      $_db.movimentosDeReserva,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _movimentosDeReservaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MovimentosDeInvestimentoTable,
    List<MovimentoDeInvestimento>
  >
  _movimentosDeInvestimentoRefsTable(_$Banco db) =>
      MultiTypedResultKey.fromTable(
        db.movimentosDeInvestimento,
        aliasName: 'contas_bancarias__id__movimentos_de_investimento__conta_id',
      );

  $$MovimentosDeInvestimentoTableProcessedTableManager
  get movimentosDeInvestimentoRefs {
    final manager = $$MovimentosDeInvestimentoTableTableManager(
      $_db,
      $_db.movimentosDeInvestimento,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _movimentosDeInvestimentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ContasBancariasTableFilterComposer
    extends Composer<_$Banco, $ContasBancariasTable> {
  $$ContasBancariasTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get banco => $composableBuilder(
    column: $table.banco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get agencia => $composableBuilder(
    column: $table.agencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get empresa => $composableBuilder(
    column: $table.empresa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documento => $composableBuilder(
    column: $table.documento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnFilters(column),
  );

  $$PessoasTableFilterComposer get pessoaId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> cartoesDeCreditoRefs(
    Expression<bool> Function($$CartoesDeCreditoTableFilterComposer f) f,
  ) {
    final $$CartoesDeCreditoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableFilterComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> boletosRefs(
    Expression<bool> Function($$BoletosTableFilterComposer f) f,
  ) {
    final $$BoletosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableFilterComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> comprasRefs(
    Expression<bool> Function($$ComprasTableFilterComposer f) f,
  ) {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recebimentosRefs(
    Expression<bool> Function($$RecebimentosTableFilterComposer f) f,
  ) {
    final $$RecebimentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recebimentos,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecebimentosTableFilterComposer(
            $db: $db,
            $table: $db.recebimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entradasRefs(
    Expression<bool> Function($$EntradasTableFilterComposer f) f,
  ) {
    final $$EntradasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entradas,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntradasTableFilterComposer(
            $db: $db,
            $table: $db.entradas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimentosDeReservaRefs(
    Expression<bool> Function($$MovimentosDeReservaTableFilterComposer f) f,
  ) {
    final $$MovimentosDeReservaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimentosDeReserva,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimentosDeReservaTableFilterComposer(
            $db: $db,
            $table: $db.movimentosDeReserva,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimentosDeInvestimentoRefs(
    Expression<bool> Function($$MovimentosDeInvestimentoTableFilterComposer f)
    f,
  ) {
    final $$MovimentosDeInvestimentoTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentosDeInvestimento,
          getReferencedColumn: (t) => t.contaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentosDeInvestimentoTableFilterComposer(
                $db: $db,
                $table: $db.movimentosDeInvestimento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ContasBancariasTableOrderingComposer
    extends Composer<_$Banco, $ContasBancariasTable> {
  $$ContasBancariasTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get banco => $composableBuilder(
    column: $table.banco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get agencia => $composableBuilder(
    column: $table.agencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get empresa => $composableBuilder(
    column: $table.empresa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documento => $composableBuilder(
    column: $table.documento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnOrderings(column),
  );

  $$PessoasTableOrderingComposer get pessoaId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContasBancariasTableAnnotationComposer
    extends Composer<_$Banco, $ContasBancariasTable> {
  $$ContasBancariasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get banco =>
      $composableBuilder(column: $table.banco, builder: (column) => column);

  GeneratedColumn<String> get agencia =>
      $composableBuilder(column: $table.agencia, builder: (column) => column);

  GeneratedColumn<String> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<int> get cor =>
      $composableBuilder(column: $table.cor, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<bool> get empresa =>
      $composableBuilder(column: $table.empresa, builder: (column) => column);

  GeneratedColumn<String> get documento =>
      $composableBuilder(column: $table.documento, builder: (column) => column);

  GeneratedColumn<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get principal =>
      $composableBuilder(column: $table.principal, builder: (column) => column);

  $$PessoasTableAnnotationComposer get pessoaId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> cartoesDeCreditoRefs<T extends Object>(
    Expression<T> Function($$CartoesDeCreditoTableAnnotationComposer a) f,
  ) {
    final $$CartoesDeCreditoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableAnnotationComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> boletosRefs<T extends Object>(
    Expression<T> Function($$BoletosTableAnnotationComposer a) f,
  ) {
    final $$BoletosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableAnnotationComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> comprasRefs<T extends Object>(
    Expression<T> Function($$ComprasTableAnnotationComposer a) f,
  ) {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recebimentosRefs<T extends Object>(
    Expression<T> Function($$RecebimentosTableAnnotationComposer a) f,
  ) {
    final $$RecebimentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recebimentos,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecebimentosTableAnnotationComposer(
            $db: $db,
            $table: $db.recebimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entradasRefs<T extends Object>(
    Expression<T> Function($$EntradasTableAnnotationComposer a) f,
  ) {
    final $$EntradasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entradas,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntradasTableAnnotationComposer(
            $db: $db,
            $table: $db.entradas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimentosDeReservaRefs<T extends Object>(
    Expression<T> Function($$MovimentosDeReservaTableAnnotationComposer a) f,
  ) {
    final $$MovimentosDeReservaTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentosDeReserva,
          getReferencedColumn: (t) => t.contaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentosDeReservaTableAnnotationComposer(
                $db: $db,
                $table: $db.movimentosDeReserva,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> movimentosDeInvestimentoRefs<T extends Object>(
    Expression<T> Function($$MovimentosDeInvestimentoTableAnnotationComposer a)
    f,
  ) {
    final $$MovimentosDeInvestimentoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentosDeInvestimento,
          getReferencedColumn: (t) => t.contaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentosDeInvestimentoTableAnnotationComposer(
                $db: $db,
                $table: $db.movimentosDeInvestimento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ContasBancariasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ContasBancariasTable,
          ContaBancaria,
          $$ContasBancariasTableFilterComposer,
          $$ContasBancariasTableOrderingComposer,
          $$ContasBancariasTableAnnotationComposer,
          $$ContasBancariasTableCreateCompanionBuilder,
          $$ContasBancariasTableUpdateCompanionBuilder,
          (ContaBancaria, $$ContasBancariasTableReferences),
          ContaBancaria,
          PrefetchHooks Function({
            bool pessoaId,
            bool cartoesDeCreditoRefs,
            bool boletosRefs,
            bool comprasRefs,
            bool recebimentosRefs,
            bool entradasRefs,
            bool movimentosDeReservaRefs,
            bool movimentosDeInvestimentoRefs,
          })
        > {
  $$ContasBancariasTableTableManager(_$Banco db, $ContasBancariasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContasBancariasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContasBancariasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContasBancariasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> banco = const Value.absent(),
                Value<String?> agencia = const Value.absent(),
                Value<String?> numero = const Value.absent(),
                Value<int?> cor = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<bool> empresa = const Value.absent(),
                Value<String?> documento = const Value.absent(),
                Value<int?> saldoInicial = const Value.absent(),
                Value<bool> principal = const Value.absent(),
                Value<int?> pessoaId = const Value.absent(),
              }) => ContasBancariasCompanion(
                id: id,
                nome: nome,
                banco: banco,
                agencia: agencia,
                numero: numero,
                cor: cor,
                tipo: tipo,
                empresa: empresa,
                documento: documento,
                saldoInicial: saldoInicial,
                principal: principal,
                pessoaId: pessoaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String?> banco = const Value.absent(),
                Value<String?> agencia = const Value.absent(),
                Value<String?> numero = const Value.absent(),
                Value<int?> cor = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<bool> empresa = const Value.absent(),
                Value<String?> documento = const Value.absent(),
                Value<int?> saldoInicial = const Value.absent(),
                Value<bool> principal = const Value.absent(),
                Value<int?> pessoaId = const Value.absent(),
              }) => ContasBancariasCompanion.insert(
                id: id,
                nome: nome,
                banco: banco,
                agencia: agencia,
                numero: numero,
                cor: cor,
                tipo: tipo,
                empresa: empresa,
                documento: documento,
                saldoInicial: saldoInicial,
                principal: principal,
                pessoaId: pessoaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContasBancariasTable, ContaBancaria>(table),
                  $$ContasBancariasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pessoaId = false,
                cartoesDeCreditoRefs = false,
                boletosRefs = false,
                comprasRefs = false,
                recebimentosRefs = false,
                entradasRefs = false,
                movimentosDeReservaRefs = false,
                movimentosDeInvestimentoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cartoesDeCreditoRefs) db.cartoesDeCredito,
                    if (boletosRefs) db.boletos,
                    if (comprasRefs) db.compras,
                    if (recebimentosRefs) db.recebimentos,
                    if (entradasRefs) db.entradas,
                    if (movimentosDeReservaRefs) db.movimentosDeReserva,
                    if (movimentosDeInvestimentoRefs)
                      db.movimentosDeInvestimento,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (pessoaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pessoaId,
                            referencedTable: $$ContasBancariasTableReferences
                                ._pessoaIdTable(db),
                            referencedColumn: $$ContasBancariasTableReferences
                                ._pessoaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cartoesDeCreditoRefs)
                        await $_getPrefetchedDataByColumns<
                          ContaBancaria,
                          $ContasBancariasTable,
                          CartaoDeCredito,
                          $CartoesDeCreditoTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContasBancariasTableReferences
                              ._cartoesDeCreditoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContasBancariasTableReferences(
                                db,
                                table,
                                p0,
                              ).cartoesDeCreditoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conta_id',
                          typedResults: items,
                        ),
                      if (boletosRefs)
                        await $_getPrefetchedDataByColumns<
                          ContaBancaria,
                          $ContasBancariasTable,
                          Boleto,
                          $BoletosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContasBancariasTableReferences
                              ._boletosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContasBancariasTableReferences(
                                db,
                                table,
                                p0,
                              ).boletosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conta_id',
                          typedResults: items,
                        ),
                      if (comprasRefs)
                        await $_getPrefetchedDataByColumns<
                          ContaBancaria,
                          $ContasBancariasTable,
                          Compra,
                          $ComprasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContasBancariasTableReferences
                              ._comprasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContasBancariasTableReferences(
                                db,
                                table,
                                p0,
                              ).comprasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conta_id',
                          typedResults: items,
                        ),
                      if (recebimentosRefs)
                        await $_getPrefetchedDataByColumns<
                          ContaBancaria,
                          $ContasBancariasTable,
                          Recebimento,
                          $RecebimentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContasBancariasTableReferences
                              ._recebimentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContasBancariasTableReferences(
                                db,
                                table,
                                p0,
                              ).recebimentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conta_id',
                          typedResults: items,
                        ),
                      if (entradasRefs)
                        await $_getPrefetchedDataByColumns<
                          ContaBancaria,
                          $ContasBancariasTable,
                          Entrada,
                          $EntradasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContasBancariasTableReferences
                              ._entradasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContasBancariasTableReferences(
                                db,
                                table,
                                p0,
                              ).entradasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conta_id',
                          typedResults: items,
                        ),
                      if (movimentosDeReservaRefs)
                        await $_getPrefetchedDataByColumns<
                          ContaBancaria,
                          $ContasBancariasTable,
                          MovimentoDeReserva,
                          $MovimentosDeReservaTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContasBancariasTableReferences
                              ._movimentosDeReservaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContasBancariasTableReferences(
                                db,
                                table,
                                p0,
                              ).movimentosDeReservaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conta_id',
                          typedResults: items,
                        ),
                      if (movimentosDeInvestimentoRefs)
                        await $_getPrefetchedDataByColumns<
                          ContaBancaria,
                          $ContasBancariasTable,
                          MovimentoDeInvestimento,
                          $MovimentosDeInvestimentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContasBancariasTableReferences
                              ._movimentosDeInvestimentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContasBancariasTableReferences(
                                db,
                                table,
                                p0,
                              ).movimentosDeInvestimentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conta_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ContasBancariasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ContasBancariasTable,
      ContaBancaria,
      $$ContasBancariasTableFilterComposer,
      $$ContasBancariasTableOrderingComposer,
      $$ContasBancariasTableAnnotationComposer,
      $$ContasBancariasTableCreateCompanionBuilder,
      $$ContasBancariasTableUpdateCompanionBuilder,
      (ContaBancaria, $$ContasBancariasTableReferences),
      ContaBancaria,
      PrefetchHooks Function({
        bool pessoaId,
        bool cartoesDeCreditoRefs,
        bool boletosRefs,
        bool comprasRefs,
        bool recebimentosRefs,
        bool entradasRefs,
        bool movimentosDeReservaRefs,
        bool movimentosDeInvestimentoRefs,
      })
    >;
typedef $$CartoesDeCreditoTableCreateCompanionBuilder =
    CartoesDeCreditoCompanion Function({
      Value<int> id,
      required String nome,
      required int fechamento,
      required int vencimento,
      Value<int?> cor,
      Value<int?> limite,
      Value<int?> contaId,
      Value<int?> pessoaId,
    });
typedef $$CartoesDeCreditoTableUpdateCompanionBuilder =
    CartoesDeCreditoCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<int> fechamento,
      Value<int> vencimento,
      Value<int?> cor,
      Value<int?> limite,
      Value<int?> contaId,
      Value<int?> pessoaId,
    });

final class $$CartoesDeCreditoTableReferences
    extends BaseReferences<_$Banco, $CartoesDeCreditoTable, CartaoDeCredito> {
  $$CartoesDeCreditoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContasBancariasTable _contaIdTable(_$Banco db) => db.contasBancarias
      .createAlias('cartoes_de_credito__conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get contaId {
    final $_column = $_itemColumn<int>('conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PessoasTable _pessoaIdTable(_$Banco db) =>
      db.pessoas.createAlias('cartoes_de_credito__pessoa_id__pessoas__id');

  $$PessoasTableProcessedTableManager? get pessoaId {
    final $_column = $_itemColumn<int>('pessoa_id');
    if ($_column == null) return null;
    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pessoaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BoletosTable, List<Boleto>> _boletosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.boletos,
    aliasName: 'cartoes_de_credito__id__boletos__cartao_id',
  );

  $$BoletosTableProcessedTableManager get boletosRefs {
    final manager = $$BoletosTableTableManager(
      $_db,
      $_db.boletos,
    ).filter((f) => f.cartaoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_boletosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ComprasTable, List<Compra>> _comprasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.compras,
    aliasName: 'cartoes_de_credito__id__compras__cartao_id',
  );

  $$ComprasTableProcessedTableManager get comprasRefs {
    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.cartaoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CartoesDeCreditoTableFilterComposer
    extends Composer<_$Banco, $CartoesDeCreditoTable> {
  $$CartoesDeCreditoTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fechamento => $composableBuilder(
    column: $table.fechamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vencimento => $composableBuilder(
    column: $table.vencimento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limite => $composableBuilder(
    column: $table.limite,
    builder: (column) => ColumnFilters(column),
  );

  $$ContasBancariasTableFilterComposer get contaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableFilterComposer get pessoaId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> boletosRefs(
    Expression<bool> Function($$BoletosTableFilterComposer f) f,
  ) {
    final $$BoletosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.cartaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableFilterComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> comprasRefs(
    Expression<bool> Function($$ComprasTableFilterComposer f) f,
  ) {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.cartaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CartoesDeCreditoTableOrderingComposer
    extends Composer<_$Banco, $CartoesDeCreditoTable> {
  $$CartoesDeCreditoTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fechamento => $composableBuilder(
    column: $table.fechamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vencimento => $composableBuilder(
    column: $table.vencimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limite => $composableBuilder(
    column: $table.limite,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContasBancariasTableOrderingComposer get contaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableOrderingComposer get pessoaId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartoesDeCreditoTableAnnotationComposer
    extends Composer<_$Banco, $CartoesDeCreditoTable> {
  $$CartoesDeCreditoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<int> get fechamento => $composableBuilder(
    column: $table.fechamento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get vencimento => $composableBuilder(
    column: $table.vencimento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cor =>
      $composableBuilder(column: $table.cor, builder: (column) => column);

  GeneratedColumn<int> get limite =>
      $composableBuilder(column: $table.limite, builder: (column) => column);

  $$ContasBancariasTableAnnotationComposer get contaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableAnnotationComposer get pessoaId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> boletosRefs<T extends Object>(
    Expression<T> Function($$BoletosTableAnnotationComposer a) f,
  ) {
    final $$BoletosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.cartaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableAnnotationComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> comprasRefs<T extends Object>(
    Expression<T> Function($$ComprasTableAnnotationComposer a) f,
  ) {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.cartaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CartoesDeCreditoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $CartoesDeCreditoTable,
          CartaoDeCredito,
          $$CartoesDeCreditoTableFilterComposer,
          $$CartoesDeCreditoTableOrderingComposer,
          $$CartoesDeCreditoTableAnnotationComposer,
          $$CartoesDeCreditoTableCreateCompanionBuilder,
          $$CartoesDeCreditoTableUpdateCompanionBuilder,
          (CartaoDeCredito, $$CartoesDeCreditoTableReferences),
          CartaoDeCredito,
          PrefetchHooks Function({
            bool contaId,
            bool pessoaId,
            bool boletosRefs,
            bool comprasRefs,
          })
        > {
  $$CartoesDeCreditoTableTableManager(_$Banco db, $CartoesDeCreditoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartoesDeCreditoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CartoesDeCreditoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CartoesDeCreditoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<int> fechamento = const Value.absent(),
                Value<int> vencimento = const Value.absent(),
                Value<int?> cor = const Value.absent(),
                Value<int?> limite = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
                Value<int?> pessoaId = const Value.absent(),
              }) => CartoesDeCreditoCompanion(
                id: id,
                nome: nome,
                fechamento: fechamento,
                vencimento: vencimento,
                cor: cor,
                limite: limite,
                contaId: contaId,
                pessoaId: pessoaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required int fechamento,
                required int vencimento,
                Value<int?> cor = const Value.absent(),
                Value<int?> limite = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
                Value<int?> pessoaId = const Value.absent(),
              }) => CartoesDeCreditoCompanion.insert(
                id: id,
                nome: nome,
                fechamento: fechamento,
                vencimento: vencimento,
                cor: cor,
                limite: limite,
                contaId: contaId,
                pessoaId: pessoaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CartoesDeCreditoTable, CartaoDeCredito>(table),
                  $$CartoesDeCreditoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                contaId = false,
                pessoaId = false,
                boletosRefs = false,
                comprasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (boletosRefs) db.boletos,
                    if (comprasRefs) db.compras,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (contaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.contaId,
                            referencedTable: $$CartoesDeCreditoTableReferences
                                ._contaIdTable(db),
                            referencedColumn: $$CartoesDeCreditoTableReferences
                                ._contaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (pessoaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pessoaId,
                            referencedTable: $$CartoesDeCreditoTableReferences
                                ._pessoaIdTable(db),
                            referencedColumn: $$CartoesDeCreditoTableReferences
                                ._pessoaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (boletosRefs)
                        await $_getPrefetchedDataByColumns<
                          CartaoDeCredito,
                          $CartoesDeCreditoTable,
                          Boleto,
                          $BoletosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CartoesDeCreditoTableReferences
                              ._boletosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CartoesDeCreditoTableReferences(
                                db,
                                table,
                                p0,
                              ).boletosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cartao_id',
                          typedResults: items,
                        ),
                      if (comprasRefs)
                        await $_getPrefetchedDataByColumns<
                          CartaoDeCredito,
                          $CartoesDeCreditoTable,
                          Compra,
                          $ComprasTable
                        >(
                          currentTable: table,
                          referencedTable: $$CartoesDeCreditoTableReferences
                              ._comprasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CartoesDeCreditoTableReferences(
                                db,
                                table,
                                p0,
                              ).comprasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cartao_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CartoesDeCreditoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $CartoesDeCreditoTable,
      CartaoDeCredito,
      $$CartoesDeCreditoTableFilterComposer,
      $$CartoesDeCreditoTableOrderingComposer,
      $$CartoesDeCreditoTableAnnotationComposer,
      $$CartoesDeCreditoTableCreateCompanionBuilder,
      $$CartoesDeCreditoTableUpdateCompanionBuilder,
      (CartaoDeCredito, $$CartoesDeCreditoTableReferences),
      CartaoDeCredito,
      PrefetchHooks Function({
        bool contaId,
        bool pessoaId,
        bool boletosRefs,
        bool comprasRefs,
      })
    >;
typedef $$BoletosTableCreateCompanionBuilder = BoletosCompanion Function({
  Value<int> id,
  required String descricao,
  Value<int?> valorCentavos,
  required DateTime vencimento,
  Value<String?> codigoBarras,
  Value<String?> linhaDigitavel,
  Value<String?> chavePix,
  Value<int?> responsavelId,
  required QuemArca quemArca,
  Value<DateTime?> enviadoEm,
  Value<DateTime?> pagoEm,
  Value<DateTime?> repasseEm,
  Value<int?> recorrenciaId,
  Value<String?> competencia,
  Value<int?> categoriaId,
  Value<int?> cartaoId,
  Value<bool> valorDigitado,
  Value<int?> valorPago,
  Value<String?> mesDoOrcamento,
  Value<int?> contaId,
});
typedef $$BoletosTableUpdateCompanionBuilder = BoletosCompanion Function({
  Value<int> id,
  Value<String> descricao,
  Value<int?> valorCentavos,
  Value<DateTime> vencimento,
  Value<String?> codigoBarras,
  Value<String?> linhaDigitavel,
  Value<String?> chavePix,
  Value<int?> responsavelId,
  Value<QuemArca> quemArca,
  Value<DateTime?> enviadoEm,
  Value<DateTime?> pagoEm,
  Value<DateTime?> repasseEm,
  Value<int?> recorrenciaId,
  Value<String?> competencia,
  Value<int?> categoriaId,
  Value<int?> cartaoId,
  Value<bool> valorDigitado,
  Value<int?> valorPago,
  Value<String?> mesDoOrcamento,
  Value<int?> contaId,
});

final class $$BoletosTableReferences
    extends BaseReferences<_$Banco, $BoletosTable, Boleto> {
  $$BoletosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PessoasTable _responsavelIdTable(_$Banco db) =>
      db.pessoas.createAlias('boletos__responsavel_id__pessoas__id');

  $$PessoasTableProcessedTableManager? get responsavelId {
    final $_column = $_itemColumn<int>('responsavel_id');
    if ($_column == null) return null;
    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_responsavelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecorrenciasTable _recorrenciaIdTable(_$Banco db) =>
      db.recorrencias.createAlias('boletos__recorrencia_id__recorrencias__id');

  $$RecorrenciasTableProcessedTableManager? get recorrenciaId {
    final $_column = $_itemColumn<int>('recorrencia_id');
    if ($_column == null) return null;
    final manager = $$RecorrenciasTableTableManager(
      $_db,
      $_db.recorrencias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recorrenciaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$Banco db) =>
      db.categorias.createAlias('boletos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CartoesDeCreditoTable _cartaoIdTable(_$Banco db) => db
      .cartoesDeCredito
      .createAlias('boletos__cartao_id__cartoes_de_credito__id');

  $$CartoesDeCreditoTableProcessedTableManager? get cartaoId {
    final $_column = $_itemColumn<int>('cartao_id');
    if ($_column == null) return null;
    final manager = $$CartoesDeCreditoTableTableManager(
      $_db,
      $_db.cartoesDeCredito,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cartaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContasBancariasTable _contaIdTable(_$Banco db) =>
      db.contasBancarias.createAlias('boletos__conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get contaId {
    final $_column = $_itemColumn<int>('conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AnexosTable, List<Anexo>> _anexosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.anexos,
    aliasName: 'boletos__id__anexos__boleto_id',
  );

  $$AnexosTableProcessedTableManager get anexosRefs {
    final manager = $$AnexosTableTableManager(
      $_db,
      $_db.anexos,
    ).filter((f) => f.boletoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_anexosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BoletosTableFilterComposer extends Composer<_$Banco, $BoletosTable> {
  $$BoletosTableFilterComposer({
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

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get vencimento =>
      $composableBuilder(
        column: $table.vencimento,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linhaDigitavel => $composableBuilder(
    column: $table.linhaDigitavel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chavePix => $composableBuilder(
    column: $table.chavePix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuemArca, QuemArca, String> get quemArca =>
      $composableBuilder(
        column: $table.quemArca,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get enviadoEm => $composableBuilder(
    column: $table.enviadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get pagoEm =>
      $composableBuilder(
        column: $table.pagoEm,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get repasseEm =>
      $composableBuilder(
        column: $table.repasseEm,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get valorDigitado => $composableBuilder(
    column: $table.valorDigitado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorPago => $composableBuilder(
    column: $table.valorPago,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mesDoOrcamento => $composableBuilder(
    column: $table.mesDoOrcamento,
    builder: (column) => ColumnFilters(column),
  );

  $$PessoasTableFilterComposer get responsavelId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responsavelId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecorrenciasTableFilterComposer get recorrenciaId {
    final $$RecorrenciasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recorrenciaId,
      referencedTable: $db.recorrencias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecorrenciasTableFilterComposer(
            $db: $db,
            $table: $db.recorrencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CartoesDeCreditoTableFilterComposer get cartaoId {
    final $$CartoesDeCreditoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartaoId,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableFilterComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableFilterComposer get contaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> anexosRefs(
    Expression<bool> Function($$AnexosTableFilterComposer f) f,
  ) {
    final $$AnexosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anexos,
      getReferencedColumn: (t) => t.boletoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnexosTableFilterComposer(
            $db: $db,
            $table: $db.anexos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BoletosTableOrderingComposer extends Composer<_$Banco, $BoletosTable> {
  $$BoletosTableOrderingComposer({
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

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vencimento => $composableBuilder(
    column: $table.vencimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linhaDigitavel => $composableBuilder(
    column: $table.linhaDigitavel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chavePix => $composableBuilder(
    column: $table.chavePix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quemArca => $composableBuilder(
    column: $table.quemArca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enviadoEm => $composableBuilder(
    column: $table.enviadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pagoEm => $composableBuilder(
    column: $table.pagoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repasseEm => $composableBuilder(
    column: $table.repasseEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get valorDigitado => $composableBuilder(
    column: $table.valorDigitado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorPago => $composableBuilder(
    column: $table.valorPago,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mesDoOrcamento => $composableBuilder(
    column: $table.mesDoOrcamento,
    builder: (column) => ColumnOrderings(column),
  );

  $$PessoasTableOrderingComposer get responsavelId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responsavelId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecorrenciasTableOrderingComposer get recorrenciaId {
    final $$RecorrenciasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recorrenciaId,
      referencedTable: $db.recorrencias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecorrenciasTableOrderingComposer(
            $db: $db,
            $table: $db.recorrencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CartoesDeCreditoTableOrderingComposer get cartaoId {
    final $$CartoesDeCreditoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartaoId,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableOrderingComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableOrderingComposer get contaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BoletosTableAnnotationComposer
    extends Composer<_$Banco, $BoletosTable> {
  $$BoletosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get vencimento =>
      $composableBuilder(
        column: $table.vencimento,
        builder: (column) => column,
      );

  GeneratedColumn<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linhaDigitavel => $composableBuilder(
    column: $table.linhaDigitavel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chavePix =>
      $composableBuilder(column: $table.chavePix, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuemArca, String> get quemArca =>
      $composableBuilder(column: $table.quemArca, builder: (column) => column);

  GeneratedColumn<DateTime> get enviadoEm =>
      $composableBuilder(column: $table.enviadoEm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get pagoEm =>
      $composableBuilder(column: $table.pagoEm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get repasseEm =>
      $composableBuilder(column: $table.repasseEm, builder: (column) => column);

  GeneratedColumn<String> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get valorDigitado => $composableBuilder(
    column: $table.valorDigitado,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valorPago =>
      $composableBuilder(column: $table.valorPago, builder: (column) => column);

  GeneratedColumn<String> get mesDoOrcamento => $composableBuilder(
    column: $table.mesDoOrcamento,
    builder: (column) => column,
  );

  $$PessoasTableAnnotationComposer get responsavelId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responsavelId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecorrenciasTableAnnotationComposer get recorrenciaId {
    final $$RecorrenciasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recorrenciaId,
      referencedTable: $db.recorrencias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecorrenciasTableAnnotationComposer(
            $db: $db,
            $table: $db.recorrencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CartoesDeCreditoTableAnnotationComposer get cartaoId {
    final $$CartoesDeCreditoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartaoId,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableAnnotationComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableAnnotationComposer get contaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> anexosRefs<T extends Object>(
    Expression<T> Function($$AnexosTableAnnotationComposer a) f,
  ) {
    final $$AnexosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anexos,
      getReferencedColumn: (t) => t.boletoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnexosTableAnnotationComposer(
            $db: $db,
            $table: $db.anexos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BoletosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $BoletosTable,
          Boleto,
          $$BoletosTableFilterComposer,
          $$BoletosTableOrderingComposer,
          $$BoletosTableAnnotationComposer,
          $$BoletosTableCreateCompanionBuilder,
          $$BoletosTableUpdateCompanionBuilder,
          (Boleto, $$BoletosTableReferences),
          Boleto,
          PrefetchHooks Function({
            bool responsavelId,
            bool recorrenciaId,
            bool categoriaId,
            bool cartaoId,
            bool contaId,
            bool anexosRefs,
          })
        > {
  $$BoletosTableTableManager(_$Banco db, $BoletosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BoletosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BoletosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BoletosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<int?> valorCentavos = const Value.absent(),
                Value<DateTime> vencimento = const Value.absent(),
                Value<String?> codigoBarras = const Value.absent(),
                Value<String?> linhaDigitavel = const Value.absent(),
                Value<String?> chavePix = const Value.absent(),
                Value<int?> responsavelId = const Value.absent(),
                Value<QuemArca> quemArca = const Value.absent(),
                Value<DateTime?> enviadoEm = const Value.absent(),
                Value<DateTime?> pagoEm = const Value.absent(),
                Value<DateTime?> repasseEm = const Value.absent(),
                Value<int?> recorrenciaId = const Value.absent(),
                Value<String?> competencia = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<int?> cartaoId = const Value.absent(),
                Value<bool> valorDigitado = const Value.absent(),
                Value<int?> valorPago = const Value.absent(),
                Value<String?> mesDoOrcamento = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
              }) => BoletosCompanion(
                id: id,
                descricao: descricao,
                valorCentavos: valorCentavos,
                vencimento: vencimento,
                codigoBarras: codigoBarras,
                linhaDigitavel: linhaDigitavel,
                chavePix: chavePix,
                responsavelId: responsavelId,
                quemArca: quemArca,
                enviadoEm: enviadoEm,
                pagoEm: pagoEm,
                repasseEm: repasseEm,
                recorrenciaId: recorrenciaId,
                competencia: competencia,
                categoriaId: categoriaId,
                cartaoId: cartaoId,
                valorDigitado: valorDigitado,
                valorPago: valorPago,
                mesDoOrcamento: mesDoOrcamento,
                contaId: contaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String descricao,
                Value<int?> valorCentavos = const Value.absent(),
                required DateTime vencimento,
                Value<String?> codigoBarras = const Value.absent(),
                Value<String?> linhaDigitavel = const Value.absent(),
                Value<String?> chavePix = const Value.absent(),
                Value<int?> responsavelId = const Value.absent(),
                required QuemArca quemArca,
                Value<DateTime?> enviadoEm = const Value.absent(),
                Value<DateTime?> pagoEm = const Value.absent(),
                Value<DateTime?> repasseEm = const Value.absent(),
                Value<int?> recorrenciaId = const Value.absent(),
                Value<String?> competencia = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<int?> cartaoId = const Value.absent(),
                Value<bool> valorDigitado = const Value.absent(),
                Value<int?> valorPago = const Value.absent(),
                Value<String?> mesDoOrcamento = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
              }) => BoletosCompanion.insert(
                id: id,
                descricao: descricao,
                valorCentavos: valorCentavos,
                vencimento: vencimento,
                codigoBarras: codigoBarras,
                linhaDigitavel: linhaDigitavel,
                chavePix: chavePix,
                responsavelId: responsavelId,
                quemArca: quemArca,
                enviadoEm: enviadoEm,
                pagoEm: pagoEm,
                repasseEm: repasseEm,
                recorrenciaId: recorrenciaId,
                competencia: competencia,
                categoriaId: categoriaId,
                cartaoId: cartaoId,
                valorDigitado: valorDigitado,
                valorPago: valorPago,
                mesDoOrcamento: mesDoOrcamento,
                contaId: contaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BoletosTable, Boleto>(table),
                  $$BoletosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                responsavelId = false,
                recorrenciaId = false,
                categoriaId = false,
                cartaoId = false,
                contaId = false,
                anexosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (anexosRefs) db.anexos],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (responsavelId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.responsavelId,
                            referencedTable: $$BoletosTableReferences
                                ._responsavelIdTable(db),
                            referencedColumn: $$BoletosTableReferences
                                ._responsavelIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recorrenciaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recorrenciaId,
                            referencedTable: $$BoletosTableReferences
                                ._recorrenciaIdTable(db),
                            referencedColumn: $$BoletosTableReferences
                                ._recorrenciaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$BoletosTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$BoletosTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cartaoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cartaoId,
                            referencedTable: $$BoletosTableReferences
                                ._cartaoIdTable(db),
                            referencedColumn: $$BoletosTableReferences
                                ._cartaoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (contaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.contaId,
                            referencedTable: $$BoletosTableReferences
                                ._contaIdTable(db),
                            referencedColumn: $$BoletosTableReferences
                                ._contaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (anexosRefs)
                        await $_getPrefetchedDataByColumns<
                          Boleto,
                          $BoletosTable,
                          Anexo,
                          $AnexosTable
                        >(
                          currentTable: table,
                          referencedTable: $$BoletosTableReferences
                              ._anexosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BoletosTableReferences(
                                db,
                                table,
                                p0,
                              ).anexosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'boleto_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BoletosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $BoletosTable,
      Boleto,
      $$BoletosTableFilterComposer,
      $$BoletosTableOrderingComposer,
      $$BoletosTableAnnotationComposer,
      $$BoletosTableCreateCompanionBuilder,
      $$BoletosTableUpdateCompanionBuilder,
      (Boleto, $$BoletosTableReferences),
      Boleto,
      PrefetchHooks Function({
        bool responsavelId,
        bool recorrenciaId,
        bool categoriaId,
        bool cartaoId,
        bool contaId,
        bool anexosRefs,
      })
    >;
typedef $$GruposTableCreateCompanionBuilder = GruposCompanion Function({
  Value<int> id,
  required String nome,
  Value<DateTime?> encerradoEm,
});
typedef $$GruposTableUpdateCompanionBuilder = GruposCompanion Function({
  Value<int> id,
  Value<String> nome,
  Value<DateTime?> encerradoEm,
});

final class $$GruposTableReferences
    extends BaseReferences<_$Banco, $GruposTable, Grupo> {
  $$GruposTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ComprasTable, List<Compra>> _comprasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.compras,
    aliasName: 'grupos__id__compras__grupo_id',
  );

  $$ComprasTableProcessedTableManager get comprasRefs {
    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.grupoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MembrosDoGrupoTable, List<MembroDoGrupo>>
  _membrosDoGrupoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.membrosDoGrupo,
    aliasName: 'grupos__id__membros_do_grupo__grupo_id',
  );

  $$MembrosDoGrupoTableProcessedTableManager get membrosDoGrupoRefs {
    final manager = $$MembrosDoGrupoTableTableManager(
      $_db,
      $_db.membrosDoGrupo,
    ).filter((f) => f.grupoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_membrosDoGrupoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PagamentosDeGrupoTable, List<PagamentoDeGrupo>>
  _pagamentosDeGrupoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.pagamentosDeGrupo,
    aliasName: 'grupos__id__pagamentos_de_grupo__grupo_id',
  );

  $$PagamentosDeGrupoTableProcessedTableManager get pagamentosDeGrupoRefs {
    final manager = $$PagamentosDeGrupoTableTableManager(
      $_db,
      $_db.pagamentosDeGrupo,
    ).filter((f) => f.grupoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pagamentosDeGrupoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GruposTableFilterComposer extends Composer<_$Banco, $GruposTable> {
  $$GruposTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get encerradoEm =>
      $composableBuilder(
        column: $table.encerradoEm,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> comprasRefs(
    Expression<bool> Function($$ComprasTableFilterComposer f) f,
  ) {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.grupoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> membrosDoGrupoRefs(
    Expression<bool> Function($$MembrosDoGrupoTableFilterComposer f) f,
  ) {
    final $$MembrosDoGrupoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.membrosDoGrupo,
      getReferencedColumn: (t) => t.grupoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembrosDoGrupoTableFilterComposer(
            $db: $db,
            $table: $db.membrosDoGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pagamentosDeGrupoRefs(
    Expression<bool> Function($$PagamentosDeGrupoTableFilterComposer f) f,
  ) {
    final $$PagamentosDeGrupoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagamentosDeGrupo,
      getReferencedColumn: (t) => t.grupoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosDeGrupoTableFilterComposer(
            $db: $db,
            $table: $db.pagamentosDeGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GruposTableOrderingComposer extends Composer<_$Banco, $GruposTable> {
  $$GruposTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encerradoEm => $composableBuilder(
    column: $table.encerradoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GruposTableAnnotationComposer extends Composer<_$Banco, $GruposTable> {
  $$GruposTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get encerradoEm =>
      $composableBuilder(
        column: $table.encerradoEm,
        builder: (column) => column,
      );

  Expression<T> comprasRefs<T extends Object>(
    Expression<T> Function($$ComprasTableAnnotationComposer a) f,
  ) {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.grupoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> membrosDoGrupoRefs<T extends Object>(
    Expression<T> Function($$MembrosDoGrupoTableAnnotationComposer a) f,
  ) {
    final $$MembrosDoGrupoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.membrosDoGrupo,
      getReferencedColumn: (t) => t.grupoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembrosDoGrupoTableAnnotationComposer(
            $db: $db,
            $table: $db.membrosDoGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pagamentosDeGrupoRefs<T extends Object>(
    Expression<T> Function($$PagamentosDeGrupoTableAnnotationComposer a) f,
  ) {
    final $$PagamentosDeGrupoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pagamentosDeGrupo,
          getReferencedColumn: (t) => t.grupoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PagamentosDeGrupoTableAnnotationComposer(
                $db: $db,
                $table: $db.pagamentosDeGrupo,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$GruposTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $GruposTable,
          Grupo,
          $$GruposTableFilterComposer,
          $$GruposTableOrderingComposer,
          $$GruposTableAnnotationComposer,
          $$GruposTableCreateCompanionBuilder,
          $$GruposTableUpdateCompanionBuilder,
          (Grupo, $$GruposTableReferences),
          Grupo,
          PrefetchHooks Function({
            bool comprasRefs,
            bool membrosDoGrupoRefs,
            bool pagamentosDeGrupoRefs,
          })
        > {
  $$GruposTableTableManager(_$Banco db, $GruposTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GruposTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GruposTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GruposTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nome = const Value.absent(),
            Value<DateTime?> encerradoEm = const Value.absent(),
          }) => GruposCompanion(id: id, nome: nome, encerradoEm: encerradoEm),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<DateTime?> encerradoEm = const Value.absent(),
              }) => GruposCompanion.insert(
                id: id,
                nome: nome,
                encerradoEm: encerradoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GruposTable, Grupo>(table),
                  $$GruposTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                comprasRefs = false,
                membrosDoGrupoRefs = false,
                pagamentosDeGrupoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (comprasRefs) db.compras,
                    if (membrosDoGrupoRefs) db.membrosDoGrupo,
                    if (pagamentosDeGrupoRefs) db.pagamentosDeGrupo,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (comprasRefs)
                        await $_getPrefetchedDataByColumns<
                          Grupo,
                          $GruposTable,
                          Compra,
                          $ComprasTable
                        >(
                          currentTable: table,
                          referencedTable: $$GruposTableReferences
                              ._comprasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GruposTableReferences(
                                db,
                                table,
                                p0,
                              ).comprasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'grupo_id',
                          typedResults: items,
                        ),
                      if (membrosDoGrupoRefs)
                        await $_getPrefetchedDataByColumns<
                          Grupo,
                          $GruposTable,
                          MembroDoGrupo,
                          $MembrosDoGrupoTable
                        >(
                          currentTable: table,
                          referencedTable: $$GruposTableReferences
                              ._membrosDoGrupoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GruposTableReferences(
                                db,
                                table,
                                p0,
                              ).membrosDoGrupoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'grupo_id',
                          typedResults: items,
                        ),
                      if (pagamentosDeGrupoRefs)
                        await $_getPrefetchedDataByColumns<
                          Grupo,
                          $GruposTable,
                          PagamentoDeGrupo,
                          $PagamentosDeGrupoTable
                        >(
                          currentTable: table,
                          referencedTable: $$GruposTableReferences
                              ._pagamentosDeGrupoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GruposTableReferences(
                                db,
                                table,
                                p0,
                              ).pagamentosDeGrupoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'grupo_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GruposTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $GruposTable,
      Grupo,
      $$GruposTableFilterComposer,
      $$GruposTableOrderingComposer,
      $$GruposTableAnnotationComposer,
      $$GruposTableCreateCompanionBuilder,
      $$GruposTableUpdateCompanionBuilder,
      (Grupo, $$GruposTableReferences),
      Grupo,
      PrefetchHooks Function({
        bool comprasRefs,
        bool membrosDoGrupoRefs,
        bool pagamentosDeGrupoRefs,
      })
    >;
typedef $$ComprasTableCreateCompanionBuilder = ComprasCompanion Function({
  Value<int> id,
  required String descricao,
  required DateTime dataCompra,
  required int valorTotal,
  Value<int> qtdParcelas,
  Value<bool> mensal,
  Value<String?> ultimaCompetencia,
  Value<int?> categoriaId,
  Value<int?> grupoId,
  Value<int?> cartaoId,
  Value<int?> contaId,
  Value<int?> estornoDeId,
});
typedef $$ComprasTableUpdateCompanionBuilder = ComprasCompanion Function({
  Value<int> id,
  Value<String> descricao,
  Value<DateTime> dataCompra,
  Value<int> valorTotal,
  Value<int> qtdParcelas,
  Value<bool> mensal,
  Value<String?> ultimaCompetencia,
  Value<int?> categoriaId,
  Value<int?> grupoId,
  Value<int?> cartaoId,
  Value<int?> contaId,
  Value<int?> estornoDeId,
});

final class $$ComprasTableReferences
    extends BaseReferences<_$Banco, $ComprasTable, Compra> {
  $$ComprasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _categoriaIdTable(_$Banco db) =>
      db.categorias.createAlias('compras__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GruposTable _grupoIdTable(_$Banco db) =>
      db.grupos.createAlias('compras__grupo_id__grupos__id');

  $$GruposTableProcessedTableManager? get grupoId {
    final $_column = $_itemColumn<int>('grupo_id');
    if ($_column == null) return null;
    final manager = $$GruposTableTableManager(
      $_db,
      $_db.grupos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_grupoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CartoesDeCreditoTable _cartaoIdTable(_$Banco db) => db
      .cartoesDeCredito
      .createAlias('compras__cartao_id__cartoes_de_credito__id');

  $$CartoesDeCreditoTableProcessedTableManager? get cartaoId {
    final $_column = $_itemColumn<int>('cartao_id');
    if ($_column == null) return null;
    final manager = $$CartoesDeCreditoTableTableManager(
      $_db,
      $_db.cartoesDeCredito,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cartaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContasBancariasTable _contaIdTable(_$Banco db) =>
      db.contasBancarias.createAlias('compras__conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get contaId {
    final $_column = $_itemColumn<int>('conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ParcelasTable, List<Parcela>> _parcelasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.parcelas,
    aliasName: 'compras__id__parcelas__compra_id',
  );

  $$ParcelasTableProcessedTableManager get parcelasRefs {
    final manager = $$ParcelasTableTableManager(
      $_db,
      $_db.parcelas,
    ).filter((f) => f.compraId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_parcelasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ComprasTableFilterComposer extends Composer<_$Banco, $ComprasTable> {
  $$ComprasTableFilterComposer({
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

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get dataCompra =>
      $composableBuilder(
        column: $table.dataCompra,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qtdParcelas => $composableBuilder(
    column: $table.qtdParcelas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mensal => $composableBuilder(
    column: $table.mensal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estornoDeId => $composableBuilder(
    column: $table.estornoDeId,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GruposTableFilterComposer get grupoId {
    final $$GruposTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableFilterComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CartoesDeCreditoTableFilterComposer get cartaoId {
    final $$CartoesDeCreditoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartaoId,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableFilterComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableFilterComposer get contaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> parcelasRefs(
    Expression<bool> Function($$ParcelasTableFilterComposer f) f,
  ) {
    final $$ParcelasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parcelas,
      getReferencedColumn: (t) => t.compraId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelasTableFilterComposer(
            $db: $db,
            $table: $db.parcelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComprasTableOrderingComposer extends Composer<_$Banco, $ComprasTable> {
  $$ComprasTableOrderingComposer({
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

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataCompra => $composableBuilder(
    column: $table.dataCompra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qtdParcelas => $composableBuilder(
    column: $table.qtdParcelas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mensal => $composableBuilder(
    column: $table.mensal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estornoDeId => $composableBuilder(
    column: $table.estornoDeId,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GruposTableOrderingComposer get grupoId {
    final $$GruposTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableOrderingComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CartoesDeCreditoTableOrderingComposer get cartaoId {
    final $$CartoesDeCreditoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartaoId,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableOrderingComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableOrderingComposer get contaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasTableAnnotationComposer
    extends Composer<_$Banco, $ComprasTable> {
  $$ComprasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get dataCompra =>
      $composableBuilder(
        column: $table.dataCompra,
        builder: (column) => column,
      );

  GeneratedColumn<int> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get qtdParcelas => $composableBuilder(
    column: $table.qtdParcelas,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get mensal =>
      $composableBuilder(column: $table.mensal, builder: (column) => column);

  GeneratedColumn<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estornoDeId => $composableBuilder(
    column: $table.estornoDeId,
    builder: (column) => column,
  );

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GruposTableAnnotationComposer get grupoId {
    final $$GruposTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableAnnotationComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CartoesDeCreditoTableAnnotationComposer get cartaoId {
    final $$CartoesDeCreditoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartaoId,
      referencedTable: $db.cartoesDeCredito,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartoesDeCreditoTableAnnotationComposer(
            $db: $db,
            $table: $db.cartoesDeCredito,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableAnnotationComposer get contaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> parcelasRefs<T extends Object>(
    Expression<T> Function($$ParcelasTableAnnotationComposer a) f,
  ) {
    final $$ParcelasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parcelas,
      getReferencedColumn: (t) => t.compraId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelasTableAnnotationComposer(
            $db: $db,
            $table: $db.parcelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComprasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ComprasTable,
          Compra,
          $$ComprasTableFilterComposer,
          $$ComprasTableOrderingComposer,
          $$ComprasTableAnnotationComposer,
          $$ComprasTableCreateCompanionBuilder,
          $$ComprasTableUpdateCompanionBuilder,
          (Compra, $$ComprasTableReferences),
          Compra,
          PrefetchHooks Function({
            bool categoriaId,
            bool grupoId,
            bool cartaoId,
            bool contaId,
            bool parcelasRefs,
          })
        > {
  $$ComprasTableTableManager(_$Banco db, $ComprasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComprasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComprasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComprasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<DateTime> dataCompra = const Value.absent(),
                Value<int> valorTotal = const Value.absent(),
                Value<int> qtdParcelas = const Value.absent(),
                Value<bool> mensal = const Value.absent(),
                Value<String?> ultimaCompetencia = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<int?> grupoId = const Value.absent(),
                Value<int?> cartaoId = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
                Value<int?> estornoDeId = const Value.absent(),
              }) => ComprasCompanion(
                id: id,
                descricao: descricao,
                dataCompra: dataCompra,
                valorTotal: valorTotal,
                qtdParcelas: qtdParcelas,
                mensal: mensal,
                ultimaCompetencia: ultimaCompetencia,
                categoriaId: categoriaId,
                grupoId: grupoId,
                cartaoId: cartaoId,
                contaId: contaId,
                estornoDeId: estornoDeId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String descricao,
                required DateTime dataCompra,
                required int valorTotal,
                Value<int> qtdParcelas = const Value.absent(),
                Value<bool> mensal = const Value.absent(),
                Value<String?> ultimaCompetencia = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<int?> grupoId = const Value.absent(),
                Value<int?> cartaoId = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
                Value<int?> estornoDeId = const Value.absent(),
              }) => ComprasCompanion.insert(
                id: id,
                descricao: descricao,
                dataCompra: dataCompra,
                valorTotal: valorTotal,
                qtdParcelas: qtdParcelas,
                mensal: mensal,
                ultimaCompetencia: ultimaCompetencia,
                categoriaId: categoriaId,
                grupoId: grupoId,
                cartaoId: cartaoId,
                contaId: contaId,
                estornoDeId: estornoDeId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComprasTable, Compra>(table),
                  $$ComprasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoriaId = false,
                grupoId = false,
                cartaoId = false,
                contaId = false,
                parcelasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (parcelasRefs) db.parcelas],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$ComprasTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$ComprasTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (grupoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.grupoId,
                            referencedTable: $$ComprasTableReferences
                                ._grupoIdTable(db),
                            referencedColumn: $$ComprasTableReferences
                                ._grupoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cartaoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cartaoId,
                            referencedTable: $$ComprasTableReferences
                                ._cartaoIdTable(db),
                            referencedColumn: $$ComprasTableReferences
                                ._cartaoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (contaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.contaId,
                            referencedTable: $$ComprasTableReferences
                                ._contaIdTable(db),
                            referencedColumn: $$ComprasTableReferences
                                ._contaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (parcelasRefs)
                        await $_getPrefetchedDataByColumns<
                          Compra,
                          $ComprasTable,
                          Parcela,
                          $ParcelasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComprasTableReferences
                              ._parcelasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComprasTableReferences(
                                db,
                                table,
                                p0,
                              ).parcelasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'compra_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComprasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ComprasTable,
      Compra,
      $$ComprasTableFilterComposer,
      $$ComprasTableOrderingComposer,
      $$ComprasTableAnnotationComposer,
      $$ComprasTableCreateCompanionBuilder,
      $$ComprasTableUpdateCompanionBuilder,
      (Compra, $$ComprasTableReferences),
      Compra,
      PrefetchHooks Function({
        bool categoriaId,
        bool grupoId,
        bool cartaoId,
        bool contaId,
        bool parcelasRefs,
      })
    >;
typedef $$ParcelasTableCreateCompanionBuilder = ParcelasCompanion Function({
  Value<int> id,
  required int compraId,
  required int numero,
  required String competencia,
  required int valor,
});
typedef $$ParcelasTableUpdateCompanionBuilder = ParcelasCompanion Function({
  Value<int> id,
  Value<int> compraId,
  Value<int> numero,
  Value<String> competencia,
  Value<int> valor,
});

final class $$ParcelasTableReferences
    extends BaseReferences<_$Banco, $ParcelasTable, Parcela> {
  $$ParcelasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComprasTable _compraIdTable(_$Banco db) =>
      db.compras.createAlias('parcelas__compra_id__compras__id');

  $$ComprasTableProcessedTableManager get compraId {
    final $_column = $_itemColumn<int>('compra_id')!;

    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_compraIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CobrancasTable, List<Cobranca>>
  _cobrancasRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.cobrancas,
    aliasName: 'parcelas__id__cobrancas__parcela_id',
  );

  $$CobrancasTableProcessedTableManager get cobrancasRefs {
    final manager = $$CobrancasTableTableManager(
      $_db,
      $_db.cobrancas,
    ).filter((f) => f.parcelaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cobrancasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ParcelasTableFilterComposer extends Composer<_$Banco, $ParcelasTable> {
  $$ParcelasTableFilterComposer({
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

  ColumnFilters<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  $$ComprasTableFilterComposer get compraId {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> cobrancasRefs(
    Expression<bool> Function($$CobrancasTableFilterComposer f) f,
  ) {
    final $$CobrancasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.parcelaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableFilterComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParcelasTableOrderingComposer
    extends Composer<_$Banco, $ParcelasTable> {
  $$ParcelasTableOrderingComposer({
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

  ColumnOrderings<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComprasTableOrderingComposer get compraId {
    final $$ComprasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableOrderingComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParcelasTableAnnotationComposer
    extends Composer<_$Banco, $ParcelasTable> {
  $$ParcelasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<String> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  $$ComprasTableAnnotationComposer get compraId {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> cobrancasRefs<T extends Object>(
    Expression<T> Function($$CobrancasTableAnnotationComposer a) f,
  ) {
    final $$CobrancasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.parcelaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableAnnotationComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParcelasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ParcelasTable,
          Parcela,
          $$ParcelasTableFilterComposer,
          $$ParcelasTableOrderingComposer,
          $$ParcelasTableAnnotationComposer,
          $$ParcelasTableCreateCompanionBuilder,
          $$ParcelasTableUpdateCompanionBuilder,
          (Parcela, $$ParcelasTableReferences),
          Parcela,
          PrefetchHooks Function({bool compraId, bool cobrancasRefs})
        > {
  $$ParcelasTableTableManager(_$Banco db, $ParcelasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParcelasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParcelasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParcelasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> compraId = const Value.absent(),
                Value<int> numero = const Value.absent(),
                Value<String> competencia = const Value.absent(),
                Value<int> valor = const Value.absent(),
              }) => ParcelasCompanion(
                id: id,
                compraId: compraId,
                numero: numero,
                competencia: competencia,
                valor: valor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int compraId,
                required int numero,
                required String competencia,
                required int valor,
              }) => ParcelasCompanion.insert(
                id: id,
                compraId: compraId,
                numero: numero,
                competencia: competencia,
                valor: valor,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParcelasTable, Parcela>(table),
                  $$ParcelasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({compraId = false, cobrancasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cobrancasRefs) db.cobrancas],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (compraId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.compraId,
                        referencedTable: $$ParcelasTableReferences
                            ._compraIdTable(db),
                        referencedColumn: $$ParcelasTableReferences
                            ._compraIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cobrancasRefs)
                    await $_getPrefetchedDataByColumns<
                      Parcela,
                      $ParcelasTable,
                      Cobranca,
                      $CobrancasTable
                    >(
                      currentTable: table,
                      referencedTable: $$ParcelasTableReferences
                          ._cobrancasRefsTable(db),
                      managerFromTypedResult: (p0) => $$ParcelasTableReferences(
                        db,
                        table,
                        p0,
                      ).cobrancasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'parcela_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ParcelasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ParcelasTable,
      Parcela,
      $$ParcelasTableFilterComposer,
      $$ParcelasTableOrderingComposer,
      $$ParcelasTableAnnotationComposer,
      $$ParcelasTableCreateCompanionBuilder,
      $$ParcelasTableUpdateCompanionBuilder,
      (Parcela, $$ParcelasTableReferences),
      Parcela,
      PrefetchHooks Function({bool compraId, bool cobrancasRefs})
    >;
typedef $$CobrancasTableCreateCompanionBuilder = CobrancasCompanion Function({
  Value<int> id,
  required int parcelaId,
  required int pessoaId,
  required int valor,
  required DateTime vencimento,
  Value<DateTime?> enviadaEm,
});
typedef $$CobrancasTableUpdateCompanionBuilder = CobrancasCompanion Function({
  Value<int> id,
  Value<int> parcelaId,
  Value<int> pessoaId,
  Value<int> valor,
  Value<DateTime> vencimento,
  Value<DateTime?> enviadaEm,
});

final class $$CobrancasTableReferences
    extends BaseReferences<_$Banco, $CobrancasTable, Cobranca> {
  $$CobrancasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ParcelasTable _parcelaIdTable(_$Banco db) =>
      db.parcelas.createAlias('cobrancas__parcela_id__parcelas__id');

  $$ParcelasTableProcessedTableManager get parcelaId {
    final $_column = $_itemColumn<int>('parcela_id')!;

    final manager = $$ParcelasTableTableManager(
      $_db,
      $_db.parcelas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parcelaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PessoasTable _pessoaIdTable(_$Banco db) =>
      db.pessoas.createAlias('cobrancas__pessoa_id__pessoas__id');

  $$PessoasTableProcessedTableManager get pessoaId {
    final $_column = $_itemColumn<int>('pessoa_id')!;

    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pessoaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RecebimentosTable, List<Recebimento>>
  _recebimentosRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.recebimentos,
    aliasName: 'cobrancas__id__recebimentos__cobranca_id',
  );

  $$RecebimentosTableProcessedTableManager get recebimentosRefs {
    final manager = $$RecebimentosTableTableManager(
      $_db,
      $_db.recebimentos,
    ).filter((f) => f.cobrancaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recebimentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnexosTable, List<Anexo>> _anexosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.anexos,
    aliasName: 'cobrancas__id__anexos__cobranca_id',
  );

  $$AnexosTableProcessedTableManager get anexosRefs {
    final manager = $$AnexosTableTableManager(
      $_db,
      $_db.anexos,
    ).filter((f) => f.cobrancaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_anexosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CobrancasTableFilterComposer
    extends Composer<_$Banco, $CobrancasTable> {
  $$CobrancasTableFilterComposer({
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

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get vencimento =>
      $composableBuilder(
        column: $table.vencimento,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get enviadaEm => $composableBuilder(
    column: $table.enviadaEm,
    builder: (column) => ColumnFilters(column),
  );

  $$ParcelasTableFilterComposer get parcelaId {
    final $$ParcelasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelaId,
      referencedTable: $db.parcelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelasTableFilterComposer(
            $db: $db,
            $table: $db.parcelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableFilterComposer get pessoaId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> recebimentosRefs(
    Expression<bool> Function($$RecebimentosTableFilterComposer f) f,
  ) {
    final $$RecebimentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recebimentos,
      getReferencedColumn: (t) => t.cobrancaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecebimentosTableFilterComposer(
            $db: $db,
            $table: $db.recebimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> anexosRefs(
    Expression<bool> Function($$AnexosTableFilterComposer f) f,
  ) {
    final $$AnexosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anexos,
      getReferencedColumn: (t) => t.cobrancaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnexosTableFilterComposer(
            $db: $db,
            $table: $db.anexos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CobrancasTableOrderingComposer
    extends Composer<_$Banco, $CobrancasTable> {
  $$CobrancasTableOrderingComposer({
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

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vencimento => $composableBuilder(
    column: $table.vencimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enviadaEm => $composableBuilder(
    column: $table.enviadaEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParcelasTableOrderingComposer get parcelaId {
    final $$ParcelasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelaId,
      referencedTable: $db.parcelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelasTableOrderingComposer(
            $db: $db,
            $table: $db.parcelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableOrderingComposer get pessoaId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CobrancasTableAnnotationComposer
    extends Composer<_$Banco, $CobrancasTable> {
  $$CobrancasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get vencimento =>
      $composableBuilder(
        column: $table.vencimento,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get enviadaEm =>
      $composableBuilder(column: $table.enviadaEm, builder: (column) => column);

  $$ParcelasTableAnnotationComposer get parcelaId {
    final $$ParcelasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelaId,
      referencedTable: $db.parcelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelasTableAnnotationComposer(
            $db: $db,
            $table: $db.parcelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableAnnotationComposer get pessoaId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> recebimentosRefs<T extends Object>(
    Expression<T> Function($$RecebimentosTableAnnotationComposer a) f,
  ) {
    final $$RecebimentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recebimentos,
      getReferencedColumn: (t) => t.cobrancaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecebimentosTableAnnotationComposer(
            $db: $db,
            $table: $db.recebimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> anexosRefs<T extends Object>(
    Expression<T> Function($$AnexosTableAnnotationComposer a) f,
  ) {
    final $$AnexosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anexos,
      getReferencedColumn: (t) => t.cobrancaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnexosTableAnnotationComposer(
            $db: $db,
            $table: $db.anexos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CobrancasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $CobrancasTable,
          Cobranca,
          $$CobrancasTableFilterComposer,
          $$CobrancasTableOrderingComposer,
          $$CobrancasTableAnnotationComposer,
          $$CobrancasTableCreateCompanionBuilder,
          $$CobrancasTableUpdateCompanionBuilder,
          (Cobranca, $$CobrancasTableReferences),
          Cobranca,
          PrefetchHooks Function({
            bool parcelaId,
            bool pessoaId,
            bool recebimentosRefs,
            bool anexosRefs,
          })
        > {
  $$CobrancasTableTableManager(_$Banco db, $CobrancasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CobrancasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CobrancasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CobrancasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> parcelaId = const Value.absent(),
                Value<int> pessoaId = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> vencimento = const Value.absent(),
                Value<DateTime?> enviadaEm = const Value.absent(),
              }) => CobrancasCompanion(
                id: id,
                parcelaId: parcelaId,
                pessoaId: pessoaId,
                valor: valor,
                vencimento: vencimento,
                enviadaEm: enviadaEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int parcelaId,
                required int pessoaId,
                required int valor,
                required DateTime vencimento,
                Value<DateTime?> enviadaEm = const Value.absent(),
              }) => CobrancasCompanion.insert(
                id: id,
                parcelaId: parcelaId,
                pessoaId: pessoaId,
                valor: valor,
                vencimento: vencimento,
                enviadaEm: enviadaEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CobrancasTable, Cobranca>(table),
                  $$CobrancasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                parcelaId = false,
                pessoaId = false,
                recebimentosRefs = false,
                anexosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recebimentosRefs) db.recebimentos,
                    if (anexosRefs) db.anexos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (parcelaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parcelaId,
                            referencedTable: $$CobrancasTableReferences
                                ._parcelaIdTable(db),
                            referencedColumn: $$CobrancasTableReferences
                                ._parcelaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (pessoaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pessoaId,
                            referencedTable: $$CobrancasTableReferences
                                ._pessoaIdTable(db),
                            referencedColumn: $$CobrancasTableReferences
                                ._pessoaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recebimentosRefs)
                        await $_getPrefetchedDataByColumns<
                          Cobranca,
                          $CobrancasTable,
                          Recebimento,
                          $RecebimentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CobrancasTableReferences
                              ._recebimentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CobrancasTableReferences(
                                db,
                                table,
                                p0,
                              ).recebimentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cobranca_id',
                          typedResults: items,
                        ),
                      if (anexosRefs)
                        await $_getPrefetchedDataByColumns<
                          Cobranca,
                          $CobrancasTable,
                          Anexo,
                          $AnexosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CobrancasTableReferences
                              ._anexosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CobrancasTableReferences(
                                db,
                                table,
                                p0,
                              ).anexosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cobranca_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CobrancasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $CobrancasTable,
      Cobranca,
      $$CobrancasTableFilterComposer,
      $$CobrancasTableOrderingComposer,
      $$CobrancasTableAnnotationComposer,
      $$CobrancasTableCreateCompanionBuilder,
      $$CobrancasTableUpdateCompanionBuilder,
      (Cobranca, $$CobrancasTableReferences),
      Cobranca,
      PrefetchHooks Function({
        bool parcelaId,
        bool pessoaId,
        bool recebimentosRefs,
        bool anexosRefs,
      })
    >;
typedef $$RecebimentosTableCreateCompanionBuilder =
    RecebimentosCompanion Function({
      Value<int> id,
      required int cobrancaId,
      required int valor,
      required DateTime recebidoEm,
      Value<int?> contaId,
    });
typedef $$RecebimentosTableUpdateCompanionBuilder =
    RecebimentosCompanion Function({
      Value<int> id,
      Value<int> cobrancaId,
      Value<int> valor,
      Value<DateTime> recebidoEm,
      Value<int?> contaId,
    });

final class $$RecebimentosTableReferences
    extends BaseReferences<_$Banco, $RecebimentosTable, Recebimento> {
  $$RecebimentosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CobrancasTable _cobrancaIdTable(_$Banco db) =>
      db.cobrancas.createAlias('recebimentos__cobranca_id__cobrancas__id');

  $$CobrancasTableProcessedTableManager get cobrancaId {
    final $_column = $_itemColumn<int>('cobranca_id')!;

    final manager = $$CobrancasTableTableManager(
      $_db,
      $_db.cobrancas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cobrancaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContasBancariasTable _contaIdTable(_$Banco db) => db.contasBancarias
      .createAlias('recebimentos__conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get contaId {
    final $_column = $_itemColumn<int>('conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecebimentosTableFilterComposer
    extends Composer<_$Banco, $RecebimentosTable> {
  $$RecebimentosTableFilterComposer({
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

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get recebidoEm =>
      $composableBuilder(
        column: $table.recebidoEm,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$CobrancasTableFilterComposer get cobrancaId {
    final $$CobrancasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobrancaId,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableFilterComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableFilterComposer get contaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecebimentosTableOrderingComposer
    extends Composer<_$Banco, $RecebimentosTable> {
  $$RecebimentosTableOrderingComposer({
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

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recebidoEm => $composableBuilder(
    column: $table.recebidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$CobrancasTableOrderingComposer get cobrancaId {
    final $$CobrancasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobrancaId,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableOrderingComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableOrderingComposer get contaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecebimentosTableAnnotationComposer
    extends Composer<_$Banco, $RecebimentosTable> {
  $$RecebimentosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get recebidoEm =>
      $composableBuilder(
        column: $table.recebidoEm,
        builder: (column) => column,
      );

  $$CobrancasTableAnnotationComposer get cobrancaId {
    final $$CobrancasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobrancaId,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableAnnotationComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableAnnotationComposer get contaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecebimentosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $RecebimentosTable,
          Recebimento,
          $$RecebimentosTableFilterComposer,
          $$RecebimentosTableOrderingComposer,
          $$RecebimentosTableAnnotationComposer,
          $$RecebimentosTableCreateCompanionBuilder,
          $$RecebimentosTableUpdateCompanionBuilder,
          (Recebimento, $$RecebimentosTableReferences),
          Recebimento,
          PrefetchHooks Function({bool cobrancaId, bool contaId})
        > {
  $$RecebimentosTableTableManager(_$Banco db, $RecebimentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecebimentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecebimentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecebimentosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cobrancaId = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> recebidoEm = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
              }) => RecebimentosCompanion(
                id: id,
                cobrancaId: cobrancaId,
                valor: valor,
                recebidoEm: recebidoEm,
                contaId: contaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cobrancaId,
                required int valor,
                required DateTime recebidoEm,
                Value<int?> contaId = const Value.absent(),
              }) => RecebimentosCompanion.insert(
                id: id,
                cobrancaId: cobrancaId,
                valor: valor,
                recebidoEm: recebidoEm,
                contaId: contaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecebimentosTable, Recebimento>(table),
                  $$RecebimentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cobrancaId = false, contaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cobrancaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cobrancaId,
                        referencedTable: $$RecebimentosTableReferences
                            ._cobrancaIdTable(db),
                        referencedColumn: $$RecebimentosTableReferences
                            ._cobrancaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (contaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.contaId,
                        referencedTable: $$RecebimentosTableReferences
                            ._contaIdTable(db),
                        referencedColumn: $$RecebimentosTableReferences
                            ._contaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecebimentosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $RecebimentosTable,
      Recebimento,
      $$RecebimentosTableFilterComposer,
      $$RecebimentosTableOrderingComposer,
      $$RecebimentosTableAnnotationComposer,
      $$RecebimentosTableCreateCompanionBuilder,
      $$RecebimentosTableUpdateCompanionBuilder,
      (Recebimento, $$RecebimentosTableReferences),
      Recebimento,
      PrefetchHooks Function({bool cobrancaId, bool contaId})
    >;
typedef $$TransferenciasTableCreateCompanionBuilder =
    TransferenciasCompanion Function({
      Value<int> id,
      Value<int?> deContaId,
      Value<int?> paraContaId,
      required int valor,
      required DateTime data,
      Value<String?> observacao,
    });
typedef $$TransferenciasTableUpdateCompanionBuilder =
    TransferenciasCompanion Function({
      Value<int> id,
      Value<int?> deContaId,
      Value<int?> paraContaId,
      Value<int> valor,
      Value<DateTime> data,
      Value<String?> observacao,
    });

final class $$TransferenciasTableReferences
    extends
        BaseReferences<_$Banco, $TransferenciasTable, TransferenciaDeConta> {
  $$TransferenciasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContasBancariasTable _deContaIdTable(_$Banco db) => db.contasBancarias
      .createAlias('transferencias__de_conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get deContaId {
    final $_column = $_itemColumn<int>('de_conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deContaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContasBancariasTable _paraContaIdTable(_$Banco db) => db
      .contasBancarias
      .createAlias('transferencias__para_conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get paraContaId {
    final $_column = $_itemColumn<int>('para_conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paraContaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransferenciasTableFilterComposer
    extends Composer<_$Banco, $TransferenciasTable> {
  $$TransferenciasTableFilterComposer({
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

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get data =>
      $composableBuilder(
        column: $table.data,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnFilters(column),
  );

  $$ContasBancariasTableFilterComposer get deContaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deContaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableFilterComposer get paraContaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paraContaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransferenciasTableOrderingComposer
    extends Composer<_$Banco, $TransferenciasTable> {
  $$TransferenciasTableOrderingComposer({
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

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContasBancariasTableOrderingComposer get deContaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deContaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableOrderingComposer get paraContaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paraContaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransferenciasTableAnnotationComposer
    extends Composer<_$Banco, $TransferenciasTable> {
  $$TransferenciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => column,
  );

  $$ContasBancariasTableAnnotationComposer get deContaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deContaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableAnnotationComposer get paraContaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paraContaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransferenciasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $TransferenciasTable,
          TransferenciaDeConta,
          $$TransferenciasTableFilterComposer,
          $$TransferenciasTableOrderingComposer,
          $$TransferenciasTableAnnotationComposer,
          $$TransferenciasTableCreateCompanionBuilder,
          $$TransferenciasTableUpdateCompanionBuilder,
          (TransferenciaDeConta, $$TransferenciasTableReferences),
          TransferenciaDeConta,
          PrefetchHooks Function({bool deContaId, bool paraContaId})
        > {
  $$TransferenciasTableTableManager(_$Banco db, $TransferenciasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransferenciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransferenciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransferenciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> deContaId = const Value.absent(),
                Value<int?> paraContaId = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
              }) => TransferenciasCompanion(
                id: id,
                deContaId: deContaId,
                paraContaId: paraContaId,
                valor: valor,
                data: data,
                observacao: observacao,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> deContaId = const Value.absent(),
                Value<int?> paraContaId = const Value.absent(),
                required int valor,
                required DateTime data,
                Value<String?> observacao = const Value.absent(),
              }) => TransferenciasCompanion.insert(
                id: id,
                deContaId: deContaId,
                paraContaId: paraContaId,
                valor: valor,
                data: data,
                observacao: observacao,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransferenciasTable, TransferenciaDeConta>(
                    table,
                  ),
                  $$TransferenciasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deContaId = false, paraContaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (deContaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deContaId,
                        referencedTable: $$TransferenciasTableReferences
                            ._deContaIdTable(db),
                        referencedColumn: $$TransferenciasTableReferences
                            ._deContaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (paraContaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.paraContaId,
                        referencedTable: $$TransferenciasTableReferences
                            ._paraContaIdTable(db),
                        referencedColumn: $$TransferenciasTableReferences
                            ._paraContaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TransferenciasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $TransferenciasTable,
      TransferenciaDeConta,
      $$TransferenciasTableFilterComposer,
      $$TransferenciasTableOrderingComposer,
      $$TransferenciasTableAnnotationComposer,
      $$TransferenciasTableCreateCompanionBuilder,
      $$TransferenciasTableUpdateCompanionBuilder,
      (TransferenciaDeConta, $$TransferenciasTableReferences),
      TransferenciaDeConta,
      PrefetchHooks Function({bool deContaId, bool paraContaId})
    >;
typedef $$ChavesPixTableCreateCompanionBuilder = ChavesPixCompanion Function({
  Value<int> id,
  required String apelido,
  required String tipo,
  required String chave,
  Value<bool> padrao,
  Value<String?> titular,
  Value<String?> cidade,
});
typedef $$ChavesPixTableUpdateCompanionBuilder = ChavesPixCompanion Function({
  Value<int> id,
  Value<String> apelido,
  Value<String> tipo,
  Value<String> chave,
  Value<bool> padrao,
  Value<String?> titular,
  Value<String?> cidade,
});

class $$ChavesPixTableFilterComposer
    extends Composer<_$Banco, $ChavesPixTable> {
  $$ChavesPixTableFilterComposer({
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

  ColumnFilters<String> get apelido => $composableBuilder(
    column: $table.apelido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get padrao => $composableBuilder(
    column: $table.padrao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titular => $composableBuilder(
    column: $table.titular,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cidade => $composableBuilder(
    column: $table.cidade,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChavesPixTableOrderingComposer
    extends Composer<_$Banco, $ChavesPixTable> {
  $$ChavesPixTableOrderingComposer({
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

  ColumnOrderings<String> get apelido => $composableBuilder(
    column: $table.apelido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get padrao => $composableBuilder(
    column: $table.padrao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titular => $composableBuilder(
    column: $table.titular,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cidade => $composableBuilder(
    column: $table.cidade,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChavesPixTableAnnotationComposer
    extends Composer<_$Banco, $ChavesPixTable> {
  $$ChavesPixTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get apelido =>
      $composableBuilder(column: $table.apelido, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get chave =>
      $composableBuilder(column: $table.chave, builder: (column) => column);

  GeneratedColumn<bool> get padrao =>
      $composableBuilder(column: $table.padrao, builder: (column) => column);

  GeneratedColumn<String> get titular =>
      $composableBuilder(column: $table.titular, builder: (column) => column);

  GeneratedColumn<String> get cidade =>
      $composableBuilder(column: $table.cidade, builder: (column) => column);
}

class $$ChavesPixTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ChavesPixTable,
          ChavePix,
          $$ChavesPixTableFilterComposer,
          $$ChavesPixTableOrderingComposer,
          $$ChavesPixTableAnnotationComposer,
          $$ChavesPixTableCreateCompanionBuilder,
          $$ChavesPixTableUpdateCompanionBuilder,
          (ChavePix, BaseReferences<_$Banco, $ChavesPixTable, ChavePix>),
          ChavePix,
          PrefetchHooks Function()
        > {
  $$ChavesPixTableTableManager(_$Banco db, $ChavesPixTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChavesPixTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChavesPixTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChavesPixTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> apelido = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> chave = const Value.absent(),
                Value<bool> padrao = const Value.absent(),
                Value<String?> titular = const Value.absent(),
                Value<String?> cidade = const Value.absent(),
              }) => ChavesPixCompanion(
                id: id,
                apelido: apelido,
                tipo: tipo,
                chave: chave,
                padrao: padrao,
                titular: titular,
                cidade: cidade,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String apelido,
                required String tipo,
                required String chave,
                Value<bool> padrao = const Value.absent(),
                Value<String?> titular = const Value.absent(),
                Value<String?> cidade = const Value.absent(),
              }) => ChavesPixCompanion.insert(
                id: id,
                apelido: apelido,
                tipo: tipo,
                chave: chave,
                padrao: padrao,
                titular: titular,
                cidade: cidade,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChavesPixTable, ChavePix>(table),
                  BaseReferences<_$Banco, $ChavesPixTable, ChavePix>(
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

typedef $$ChavesPixTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ChavesPixTable,
      ChavePix,
      $$ChavesPixTableFilterComposer,
      $$ChavesPixTableOrderingComposer,
      $$ChavesPixTableAnnotationComposer,
      $$ChavesPixTableCreateCompanionBuilder,
      $$ChavesPixTableUpdateCompanionBuilder,
      (ChavePix, BaseReferences<_$Banco, $ChavesPixTable, ChavePix>),
      ChavePix,
      PrefetchHooks Function()
    >;
typedef $$EntradasTableCreateCompanionBuilder = EntradasCompanion Function({
  Value<int> id,
  required String descricao,
  required int valor,
  required DateTime data,
  Value<TipoDeEntrada> tipo,
  Value<bool> repetir,
  Value<String?> ultimaCompetencia,
  Value<int?> serieId,
  Value<Frequencia> frequencia,
  Value<DateTime?> recebidoEm,
  Value<int?> contaId,
});
typedef $$EntradasTableUpdateCompanionBuilder = EntradasCompanion Function({
  Value<int> id,
  Value<String> descricao,
  Value<int> valor,
  Value<DateTime> data,
  Value<TipoDeEntrada> tipo,
  Value<bool> repetir,
  Value<String?> ultimaCompetencia,
  Value<int?> serieId,
  Value<Frequencia> frequencia,
  Value<DateTime?> recebidoEm,
  Value<int?> contaId,
});

final class $$EntradasTableReferences
    extends BaseReferences<_$Banco, $EntradasTable, Entrada> {
  $$EntradasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContasBancariasTable _contaIdTable(_$Banco db) => db.contasBancarias
      .createAlias('entradas__conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get contaId {
    final $_column = $_itemColumn<int>('conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntradasTableFilterComposer extends Composer<_$Banco, $EntradasTable> {
  $$EntradasTableFilterComposer({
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

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get data =>
      $composableBuilder(
        column: $table.data,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<TipoDeEntrada, TipoDeEntrada, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get repetir => $composableBuilder(
    column: $table.repetir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serieId => $composableBuilder(
    column: $table.serieId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Frequencia, Frequencia, String>
  get frequencia => $composableBuilder(
    column: $table.frequencia,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get recebidoEm =>
      $composableBuilder(
        column: $table.recebidoEm,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ContasBancariasTableFilterComposer get contaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntradasTableOrderingComposer
    extends Composer<_$Banco, $EntradasTable> {
  $$EntradasTableOrderingComposer({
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

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get repetir => $composableBuilder(
    column: $table.repetir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serieId => $composableBuilder(
    column: $table.serieId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequencia => $composableBuilder(
    column: $table.frequencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recebidoEm => $composableBuilder(
    column: $table.recebidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContasBancariasTableOrderingComposer get contaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntradasTableAnnotationComposer
    extends Composer<_$Banco, $EntradasTable> {
  $$EntradasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoDeEntrada, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<bool> get repetir =>
      $composableBuilder(column: $table.repetir, builder: (column) => column);

  GeneratedColumn<String> get ultimaCompetencia => $composableBuilder(
    column: $table.ultimaCompetencia,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serieId =>
      $composableBuilder(column: $table.serieId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Frequencia, String> get frequencia =>
      $composableBuilder(
        column: $table.frequencia,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get recebidoEm =>
      $composableBuilder(
        column: $table.recebidoEm,
        builder: (column) => column,
      );

  $$ContasBancariasTableAnnotationComposer get contaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntradasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $EntradasTable,
          Entrada,
          $$EntradasTableFilterComposer,
          $$EntradasTableOrderingComposer,
          $$EntradasTableAnnotationComposer,
          $$EntradasTableCreateCompanionBuilder,
          $$EntradasTableUpdateCompanionBuilder,
          (Entrada, $$EntradasTableReferences),
          Entrada,
          PrefetchHooks Function({bool contaId})
        > {
  $$EntradasTableTableManager(_$Banco db, $EntradasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntradasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntradasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntradasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<TipoDeEntrada> tipo = const Value.absent(),
                Value<bool> repetir = const Value.absent(),
                Value<String?> ultimaCompetencia = const Value.absent(),
                Value<int?> serieId = const Value.absent(),
                Value<Frequencia> frequencia = const Value.absent(),
                Value<DateTime?> recebidoEm = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
              }) => EntradasCompanion(
                id: id,
                descricao: descricao,
                valor: valor,
                data: data,
                tipo: tipo,
                repetir: repetir,
                ultimaCompetencia: ultimaCompetencia,
                serieId: serieId,
                frequencia: frequencia,
                recebidoEm: recebidoEm,
                contaId: contaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String descricao,
                required int valor,
                required DateTime data,
                Value<TipoDeEntrada> tipo = const Value.absent(),
                Value<bool> repetir = const Value.absent(),
                Value<String?> ultimaCompetencia = const Value.absent(),
                Value<int?> serieId = const Value.absent(),
                Value<Frequencia> frequencia = const Value.absent(),
                Value<DateTime?> recebidoEm = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
              }) => EntradasCompanion.insert(
                id: id,
                descricao: descricao,
                valor: valor,
                data: data,
                tipo: tipo,
                repetir: repetir,
                ultimaCompetencia: ultimaCompetencia,
                serieId: serieId,
                frequencia: frequencia,
                recebidoEm: recebidoEm,
                contaId: contaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntradasTable, Entrada>(table),
                  $$EntradasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({contaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (contaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.contaId,
                        referencedTable: $$EntradasTableReferences
                            ._contaIdTable(db),
                        referencedColumn: $$EntradasTableReferences
                            ._contaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EntradasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $EntradasTable,
      Entrada,
      $$EntradasTableFilterComposer,
      $$EntradasTableOrderingComposer,
      $$EntradasTableAnnotationComposer,
      $$EntradasTableCreateCompanionBuilder,
      $$EntradasTableUpdateCompanionBuilder,
      (Entrada, $$EntradasTableReferences),
      Entrada,
      PrefetchHooks Function({bool contaId})
    >;
typedef $$AnexosTableCreateCompanionBuilder = AnexosCompanion Function({
  Value<int> id,
  Value<int?> boletoId,
  Value<int?> cobrancaId,
  required TipoDeAnexo tipo,
  required String nome,
  required Uint8List dados,
});
typedef $$AnexosTableUpdateCompanionBuilder = AnexosCompanion Function({
  Value<int> id,
  Value<int?> boletoId,
  Value<int?> cobrancaId,
  Value<TipoDeAnexo> tipo,
  Value<String> nome,
  Value<Uint8List> dados,
});

final class $$AnexosTableReferences
    extends BaseReferences<_$Banco, $AnexosTable, Anexo> {
  $$AnexosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BoletosTable _boletoIdTable(_$Banco db) =>
      db.boletos.createAlias('anexos__boleto_id__boletos__id');

  $$BoletosTableProcessedTableManager? get boletoId {
    final $_column = $_itemColumn<int>('boleto_id');
    if ($_column == null) return null;
    final manager = $$BoletosTableTableManager(
      $_db,
      $_db.boletos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boletoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CobrancasTable _cobrancaIdTable(_$Banco db) =>
      db.cobrancas.createAlias('anexos__cobranca_id__cobrancas__id');

  $$CobrancasTableProcessedTableManager? get cobrancaId {
    final $_column = $_itemColumn<int>('cobranca_id');
    if ($_column == null) return null;
    final manager = $$CobrancasTableTableManager(
      $_db,
      $_db.cobrancas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cobrancaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnexosTableFilterComposer extends Composer<_$Banco, $AnexosTable> {
  $$AnexosTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TipoDeAnexo, TipoDeAnexo, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get dados => $composableBuilder(
    column: $table.dados,
    builder: (column) => ColumnFilters(column),
  );

  $$BoletosTableFilterComposer get boletoId {
    final $$BoletosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boletoId,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableFilterComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CobrancasTableFilterComposer get cobrancaId {
    final $$CobrancasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobrancaId,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableFilterComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnexosTableOrderingComposer extends Composer<_$Banco, $AnexosTable> {
  $$AnexosTableOrderingComposer({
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

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get dados => $composableBuilder(
    column: $table.dados,
    builder: (column) => ColumnOrderings(column),
  );

  $$BoletosTableOrderingComposer get boletoId {
    final $$BoletosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boletoId,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableOrderingComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CobrancasTableOrderingComposer get cobrancaId {
    final $$CobrancasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobrancaId,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableOrderingComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnexosTableAnnotationComposer extends Composer<_$Banco, $AnexosTable> {
  $$AnexosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoDeAnexo, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<Uint8List> get dados =>
      $composableBuilder(column: $table.dados, builder: (column) => column);

  $$BoletosTableAnnotationComposer get boletoId {
    final $$BoletosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boletoId,
      referencedTable: $db.boletos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoletosTableAnnotationComposer(
            $db: $db,
            $table: $db.boletos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CobrancasTableAnnotationComposer get cobrancaId {
    final $$CobrancasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobrancaId,
      referencedTable: $db.cobrancas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CobrancasTableAnnotationComposer(
            $db: $db,
            $table: $db.cobrancas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnexosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $AnexosTable,
          Anexo,
          $$AnexosTableFilterComposer,
          $$AnexosTableOrderingComposer,
          $$AnexosTableAnnotationComposer,
          $$AnexosTableCreateCompanionBuilder,
          $$AnexosTableUpdateCompanionBuilder,
          (Anexo, $$AnexosTableReferences),
          Anexo,
          PrefetchHooks Function({bool boletoId, bool cobrancaId})
        > {
  $$AnexosTableTableManager(_$Banco db, $AnexosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnexosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnexosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnexosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> boletoId = const Value.absent(),
                Value<int?> cobrancaId = const Value.absent(),
                Value<TipoDeAnexo> tipo = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<Uint8List> dados = const Value.absent(),
              }) => AnexosCompanion(
                id: id,
                boletoId: boletoId,
                cobrancaId: cobrancaId,
                tipo: tipo,
                nome: nome,
                dados: dados,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> boletoId = const Value.absent(),
                Value<int?> cobrancaId = const Value.absent(),
                required TipoDeAnexo tipo,
                required String nome,
                required Uint8List dados,
              }) => AnexosCompanion.insert(
                id: id,
                boletoId: boletoId,
                cobrancaId: cobrancaId,
                tipo: tipo,
                nome: nome,
                dados: dados,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnexosTable, Anexo>(table),
                  $$AnexosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({boletoId = false, cobrancaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (boletoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.boletoId,
                        referencedTable: $$AnexosTableReferences._boletoIdTable(
                          db,
                        ),
                        referencedColumn: $$AnexosTableReferences
                            ._boletoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (cobrancaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cobrancaId,
                        referencedTable: $$AnexosTableReferences
                            ._cobrancaIdTable(db),
                        referencedColumn: $$AnexosTableReferences
                            ._cobrancaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnexosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $AnexosTable,
      Anexo,
      $$AnexosTableFilterComposer,
      $$AnexosTableOrderingComposer,
      $$AnexosTableAnnotationComposer,
      $$AnexosTableCreateCompanionBuilder,
      $$AnexosTableUpdateCompanionBuilder,
      (Anexo, $$AnexosTableReferences),
      Anexo,
      PrefetchHooks Function({bool boletoId, bool cobrancaId})
    >;
typedef $$MembrosDoGrupoTableCreateCompanionBuilder =
    MembrosDoGrupoCompanion Function({
      Value<int> id,
      required int grupoId,
      required int pessoaId,
      Value<int> cotas,
    });
typedef $$MembrosDoGrupoTableUpdateCompanionBuilder =
    MembrosDoGrupoCompanion Function({
      Value<int> id,
      Value<int> grupoId,
      Value<int> pessoaId,
      Value<int> cotas,
    });

final class $$MembrosDoGrupoTableReferences
    extends BaseReferences<_$Banco, $MembrosDoGrupoTable, MembroDoGrupo> {
  $$MembrosDoGrupoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GruposTable _grupoIdTable(_$Banco db) =>
      db.grupos.createAlias('membros_do_grupo__grupo_id__grupos__id');

  $$GruposTableProcessedTableManager get grupoId {
    final $_column = $_itemColumn<int>('grupo_id')!;

    final manager = $$GruposTableTableManager(
      $_db,
      $_db.grupos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_grupoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PessoasTable _pessoaIdTable(_$Banco db) =>
      db.pessoas.createAlias('membros_do_grupo__pessoa_id__pessoas__id');

  $$PessoasTableProcessedTableManager get pessoaId {
    final $_column = $_itemColumn<int>('pessoa_id')!;

    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pessoaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MembrosDoGrupoTableFilterComposer
    extends Composer<_$Banco, $MembrosDoGrupoTable> {
  $$MembrosDoGrupoTableFilterComposer({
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

  ColumnFilters<int> get cotas => $composableBuilder(
    column: $table.cotas,
    builder: (column) => ColumnFilters(column),
  );

  $$GruposTableFilterComposer get grupoId {
    final $$GruposTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableFilterComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableFilterComposer get pessoaId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MembrosDoGrupoTableOrderingComposer
    extends Composer<_$Banco, $MembrosDoGrupoTable> {
  $$MembrosDoGrupoTableOrderingComposer({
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

  ColumnOrderings<int> get cotas => $composableBuilder(
    column: $table.cotas,
    builder: (column) => ColumnOrderings(column),
  );

  $$GruposTableOrderingComposer get grupoId {
    final $$GruposTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableOrderingComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableOrderingComposer get pessoaId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MembrosDoGrupoTableAnnotationComposer
    extends Composer<_$Banco, $MembrosDoGrupoTable> {
  $$MembrosDoGrupoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cotas =>
      $composableBuilder(column: $table.cotas, builder: (column) => column);

  $$GruposTableAnnotationComposer get grupoId {
    final $$GruposTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableAnnotationComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableAnnotationComposer get pessoaId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MembrosDoGrupoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $MembrosDoGrupoTable,
          MembroDoGrupo,
          $$MembrosDoGrupoTableFilterComposer,
          $$MembrosDoGrupoTableOrderingComposer,
          $$MembrosDoGrupoTableAnnotationComposer,
          $$MembrosDoGrupoTableCreateCompanionBuilder,
          $$MembrosDoGrupoTableUpdateCompanionBuilder,
          (MembroDoGrupo, $$MembrosDoGrupoTableReferences),
          MembroDoGrupo,
          PrefetchHooks Function({bool grupoId, bool pessoaId})
        > {
  $$MembrosDoGrupoTableTableManager(_$Banco db, $MembrosDoGrupoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembrosDoGrupoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembrosDoGrupoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembrosDoGrupoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> grupoId = const Value.absent(),
                Value<int> pessoaId = const Value.absent(),
                Value<int> cotas = const Value.absent(),
              }) => MembrosDoGrupoCompanion(
                id: id,
                grupoId: grupoId,
                pessoaId: pessoaId,
                cotas: cotas,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int grupoId,
                required int pessoaId,
                Value<int> cotas = const Value.absent(),
              }) => MembrosDoGrupoCompanion.insert(
                id: id,
                grupoId: grupoId,
                pessoaId: pessoaId,
                cotas: cotas,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembrosDoGrupoTable, MembroDoGrupo>(table),
                  $$MembrosDoGrupoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({grupoId = false, pessoaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (grupoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.grupoId,
                        referencedTable: $$MembrosDoGrupoTableReferences
                            ._grupoIdTable(db),
                        referencedColumn: $$MembrosDoGrupoTableReferences
                            ._grupoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (pessoaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pessoaId,
                        referencedTable: $$MembrosDoGrupoTableReferences
                            ._pessoaIdTable(db),
                        referencedColumn: $$MembrosDoGrupoTableReferences
                            ._pessoaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MembrosDoGrupoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $MembrosDoGrupoTable,
      MembroDoGrupo,
      $$MembrosDoGrupoTableFilterComposer,
      $$MembrosDoGrupoTableOrderingComposer,
      $$MembrosDoGrupoTableAnnotationComposer,
      $$MembrosDoGrupoTableCreateCompanionBuilder,
      $$MembrosDoGrupoTableUpdateCompanionBuilder,
      (MembroDoGrupo, $$MembrosDoGrupoTableReferences),
      MembroDoGrupo,
      PrefetchHooks Function({bool grupoId, bool pessoaId})
    >;
typedef $$ReservasTableCreateCompanionBuilder = ReservasCompanion Function({
  Value<int> id,
  required String nome,
  Value<int?> meta,
});
typedef $$ReservasTableUpdateCompanionBuilder = ReservasCompanion Function({
  Value<int> id,
  Value<String> nome,
  Value<int?> meta,
});

final class $$ReservasTableReferences
    extends BaseReferences<_$Banco, $ReservasTable, Reserva> {
  $$ReservasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $MovimentosDeReservaTable,
    List<MovimentoDeReserva>
  >
  _movimentosDeReservaRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.movimentosDeReserva,
    aliasName: 'reservas__id__movimentos_de_reserva__reserva_id',
  );

  $$MovimentosDeReservaTableProcessedTableManager get movimentosDeReservaRefs {
    final manager = $$MovimentosDeReservaTableTableManager(
      $_db,
      $_db.movimentosDeReserva,
    ).filter((f) => f.reservaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _movimentosDeReservaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReservasTableFilterComposer extends Composer<_$Banco, $ReservasTable> {
  $$ReservasTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> movimentosDeReservaRefs(
    Expression<bool> Function($$MovimentosDeReservaTableFilterComposer f) f,
  ) {
    final $$MovimentosDeReservaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimentosDeReserva,
      getReferencedColumn: (t) => t.reservaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimentosDeReservaTableFilterComposer(
            $db: $db,
            $table: $db.movimentosDeReserva,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReservasTableOrderingComposer
    extends Composer<_$Banco, $ReservasTable> {
  $$ReservasTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReservasTableAnnotationComposer
    extends Composer<_$Banco, $ReservasTable> {
  $$ReservasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<int> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  Expression<T> movimentosDeReservaRefs<T extends Object>(
    Expression<T> Function($$MovimentosDeReservaTableAnnotationComposer a) f,
  ) {
    final $$MovimentosDeReservaTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentosDeReserva,
          getReferencedColumn: (t) => t.reservaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentosDeReservaTableAnnotationComposer(
                $db: $db,
                $table: $db.movimentosDeReserva,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ReservasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ReservasTable,
          Reserva,
          $$ReservasTableFilterComposer,
          $$ReservasTableOrderingComposer,
          $$ReservasTableAnnotationComposer,
          $$ReservasTableCreateCompanionBuilder,
          $$ReservasTableUpdateCompanionBuilder,
          (Reserva, $$ReservasTableReferences),
          Reserva,
          PrefetchHooks Function({bool movimentosDeReservaRefs})
        > {
  $$ReservasTableTableManager(_$Banco db, $ReservasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReservasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReservasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReservasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nome = const Value.absent(),
            Value<int?> meta = const Value.absent(),
          }) => ReservasCompanion(id: id, nome: nome, meta: meta),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nome,
            Value<int?> meta = const Value.absent(),
          }) => ReservasCompanion.insert(id: id, nome: nome, meta: meta),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReservasTable, Reserva>(table),
                  $$ReservasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({movimentosDeReservaRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (movimentosDeReservaRefs) db.movimentosDeReserva,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (movimentosDeReservaRefs)
                    await $_getPrefetchedDataByColumns<
                      Reserva,
                      $ReservasTable,
                      MovimentoDeReserva,
                      $MovimentosDeReservaTable
                    >(
                      currentTable: table,
                      referencedTable: $$ReservasTableReferences
                          ._movimentosDeReservaRefsTable(db),
                      managerFromTypedResult: (p0) => $$ReservasTableReferences(
                        db,
                        table,
                        p0,
                      ).movimentosDeReservaRefs,
                      currentColumn: 'id',
                      referencedColumn: 'reserva_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReservasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ReservasTable,
      Reserva,
      $$ReservasTableFilterComposer,
      $$ReservasTableOrderingComposer,
      $$ReservasTableAnnotationComposer,
      $$ReservasTableCreateCompanionBuilder,
      $$ReservasTableUpdateCompanionBuilder,
      (Reserva, $$ReservasTableReferences),
      Reserva,
      PrefetchHooks Function({bool movimentosDeReservaRefs})
    >;
typedef $$MovimentosDeReservaTableCreateCompanionBuilder =
    MovimentosDeReservaCompanion Function({
      Value<int> id,
      required int reservaId,
      required int valor,
      required DateTime data,
      Value<int?> contaId,
    });
typedef $$MovimentosDeReservaTableUpdateCompanionBuilder =
    MovimentosDeReservaCompanion Function({
      Value<int> id,
      Value<int> reservaId,
      Value<int> valor,
      Value<DateTime> data,
      Value<int?> contaId,
    });

final class $$MovimentosDeReservaTableReferences
    extends
        BaseReferences<_$Banco, $MovimentosDeReservaTable, MovimentoDeReserva> {
  $$MovimentosDeReservaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ReservasTable _reservaIdTable(_$Banco db) => db.reservas.createAlias(
    'movimentos_de_reserva__reserva_id__reservas__id',
  );

  $$ReservasTableProcessedTableManager get reservaId {
    final $_column = $_itemColumn<int>('reserva_id')!;

    final manager = $$ReservasTableTableManager(
      $_db,
      $_db.reservas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reservaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContasBancariasTable _contaIdTable(_$Banco db) => db.contasBancarias
      .createAlias('movimentos_de_reserva__conta_id__contas_bancarias__id');

  $$ContasBancariasTableProcessedTableManager? get contaId {
    final $_column = $_itemColumn<int>('conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovimentosDeReservaTableFilterComposer
    extends Composer<_$Banco, $MovimentosDeReservaTable> {
  $$MovimentosDeReservaTableFilterComposer({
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

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get data =>
      $composableBuilder(
        column: $table.data,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ReservasTableFilterComposer get reservaId {
    final $$ReservasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reservaId,
      referencedTable: $db.reservas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservasTableFilterComposer(
            $db: $db,
            $table: $db.reservas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableFilterComposer get contaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentosDeReservaTableOrderingComposer
    extends Composer<_$Banco, $MovimentosDeReservaTable> {
  $$MovimentosDeReservaTableOrderingComposer({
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

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReservasTableOrderingComposer get reservaId {
    final $$ReservasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reservaId,
      referencedTable: $db.reservas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservasTableOrderingComposer(
            $db: $db,
            $table: $db.reservas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableOrderingComposer get contaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentosDeReservaTableAnnotationComposer
    extends Composer<_$Banco, $MovimentosDeReservaTable> {
  $$MovimentosDeReservaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$ReservasTableAnnotationComposer get reservaId {
    final $$ReservasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reservaId,
      referencedTable: $db.reservas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservasTableAnnotationComposer(
            $db: $db,
            $table: $db.reservas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableAnnotationComposer get contaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentosDeReservaTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $MovimentosDeReservaTable,
          MovimentoDeReserva,
          $$MovimentosDeReservaTableFilterComposer,
          $$MovimentosDeReservaTableOrderingComposer,
          $$MovimentosDeReservaTableAnnotationComposer,
          $$MovimentosDeReservaTableCreateCompanionBuilder,
          $$MovimentosDeReservaTableUpdateCompanionBuilder,
          (MovimentoDeReserva, $$MovimentosDeReservaTableReferences),
          MovimentoDeReserva,
          PrefetchHooks Function({bool reservaId, bool contaId})
        > {
  $$MovimentosDeReservaTableTableManager(
    _$Banco db,
    $MovimentosDeReservaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovimentosDeReservaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovimentosDeReservaTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MovimentosDeReservaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> reservaId = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
              }) => MovimentosDeReservaCompanion(
                id: id,
                reservaId: reservaId,
                valor: valor,
                data: data,
                contaId: contaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int reservaId,
                required int valor,
                required DateTime data,
                Value<int?> contaId = const Value.absent(),
              }) => MovimentosDeReservaCompanion.insert(
                id: id,
                reservaId: reservaId,
                valor: valor,
                data: data,
                contaId: contaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MovimentosDeReservaTable, MovimentoDeReserva>(
                    table,
                  ),
                  $$MovimentosDeReservaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reservaId = false, contaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (reservaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reservaId,
                        referencedTable: $$MovimentosDeReservaTableReferences
                            ._reservaIdTable(db),
                        referencedColumn: $$MovimentosDeReservaTableReferences
                            ._reservaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (contaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.contaId,
                        referencedTable: $$MovimentosDeReservaTableReferences
                            ._contaIdTable(db),
                        referencedColumn: $$MovimentosDeReservaTableReferences
                            ._contaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MovimentosDeReservaTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $MovimentosDeReservaTable,
      MovimentoDeReserva,
      $$MovimentosDeReservaTableFilterComposer,
      $$MovimentosDeReservaTableOrderingComposer,
      $$MovimentosDeReservaTableAnnotationComposer,
      $$MovimentosDeReservaTableCreateCompanionBuilder,
      $$MovimentosDeReservaTableUpdateCompanionBuilder,
      (MovimentoDeReserva, $$MovimentosDeReservaTableReferences),
      MovimentoDeReserva,
      PrefetchHooks Function({bool reservaId, bool contaId})
    >;
typedef $$PagamentosDeGrupoTableCreateCompanionBuilder =
    PagamentosDeGrupoCompanion Function({
      Value<int> id,
      required int grupoId,
      required int pagadorId,
      required String descricao,
      required int valor,
      required DateTime data,
    });
typedef $$PagamentosDeGrupoTableUpdateCompanionBuilder =
    PagamentosDeGrupoCompanion Function({
      Value<int> id,
      Value<int> grupoId,
      Value<int> pagadorId,
      Value<String> descricao,
      Value<int> valor,
      Value<DateTime> data,
    });

final class $$PagamentosDeGrupoTableReferences
    extends BaseReferences<_$Banco, $PagamentosDeGrupoTable, PagamentoDeGrupo> {
  $$PagamentosDeGrupoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GruposTable _grupoIdTable(_$Banco db) =>
      db.grupos.createAlias('pagamentos_de_grupo__grupo_id__grupos__id');

  $$GruposTableProcessedTableManager get grupoId {
    final $_column = $_itemColumn<int>('grupo_id')!;

    final manager = $$GruposTableTableManager(
      $_db,
      $_db.grupos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_grupoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PessoasTable _pagadorIdTable(_$Banco db) =>
      db.pessoas.createAlias('pagamentos_de_grupo__pagador_id__pessoas__id');

  $$PessoasTableProcessedTableManager get pagadorId {
    final $_column = $_itemColumn<int>('pagador_id')!;

    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pagadorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PartesDePagamentoTable, List<ParteDePagamento>>
  _partesDePagamentoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.partesDePagamento,
    aliasName: 'pagamentos_de_grupo__id__partes_de_pagamento__pagamento_id',
  );

  $$PartesDePagamentoTableProcessedTableManager get partesDePagamentoRefs {
    final manager = $$PartesDePagamentoTableTableManager(
      $_db,
      $_db.partesDePagamento,
    ).filter((f) => f.pagamentoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _partesDePagamentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PagamentosDeGrupoTableFilterComposer
    extends Composer<_$Banco, $PagamentosDeGrupoTable> {
  $$PagamentosDeGrupoTableFilterComposer({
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

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get data =>
      $composableBuilder(
        column: $table.data,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$GruposTableFilterComposer get grupoId {
    final $$GruposTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableFilterComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableFilterComposer get pagadorId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagadorId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> partesDePagamentoRefs(
    Expression<bool> Function($$PartesDePagamentoTableFilterComposer f) f,
  ) {
    final $$PartesDePagamentoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partesDePagamento,
      getReferencedColumn: (t) => t.pagamentoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartesDePagamentoTableFilterComposer(
            $db: $db,
            $table: $db.partesDePagamento,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PagamentosDeGrupoTableOrderingComposer
    extends Composer<_$Banco, $PagamentosDeGrupoTable> {
  $$PagamentosDeGrupoTableOrderingComposer({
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

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$GruposTableOrderingComposer get grupoId {
    final $$GruposTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableOrderingComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableOrderingComposer get pagadorId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagadorId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagamentosDeGrupoTableAnnotationComposer
    extends Composer<_$Banco, $PagamentosDeGrupoTable> {
  $$PagamentosDeGrupoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$GruposTableAnnotationComposer get grupoId {
    final $$GruposTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grupoId,
      referencedTable: $db.grupos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GruposTableAnnotationComposer(
            $db: $db,
            $table: $db.grupos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableAnnotationComposer get pagadorId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagadorId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> partesDePagamentoRefs<T extends Object>(
    Expression<T> Function($$PartesDePagamentoTableAnnotationComposer a) f,
  ) {
    final $$PartesDePagamentoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.partesDePagamento,
          getReferencedColumn: (t) => t.pagamentoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PartesDePagamentoTableAnnotationComposer(
                $db: $db,
                $table: $db.partesDePagamento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PagamentosDeGrupoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $PagamentosDeGrupoTable,
          PagamentoDeGrupo,
          $$PagamentosDeGrupoTableFilterComposer,
          $$PagamentosDeGrupoTableOrderingComposer,
          $$PagamentosDeGrupoTableAnnotationComposer,
          $$PagamentosDeGrupoTableCreateCompanionBuilder,
          $$PagamentosDeGrupoTableUpdateCompanionBuilder,
          (PagamentoDeGrupo, $$PagamentosDeGrupoTableReferences),
          PagamentoDeGrupo,
          PrefetchHooks Function({
            bool grupoId,
            bool pagadorId,
            bool partesDePagamentoRefs,
          })
        > {
  $$PagamentosDeGrupoTableTableManager(
    _$Banco db,
    $PagamentosDeGrupoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagamentosDeGrupoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagamentosDeGrupoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagamentosDeGrupoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> grupoId = const Value.absent(),
                Value<int> pagadorId = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
              }) => PagamentosDeGrupoCompanion(
                id: id,
                grupoId: grupoId,
                pagadorId: pagadorId,
                descricao: descricao,
                valor: valor,
                data: data,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int grupoId,
                required int pagadorId,
                required String descricao,
                required int valor,
                required DateTime data,
              }) => PagamentosDeGrupoCompanion.insert(
                id: id,
                grupoId: grupoId,
                pagadorId: pagadorId,
                descricao: descricao,
                valor: valor,
                data: data,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagamentosDeGrupoTable, PagamentoDeGrupo>(table),
                  $$PagamentosDeGrupoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                grupoId = false,
                pagadorId = false,
                partesDePagamentoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (partesDePagamentoRefs) db.partesDePagamento,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (grupoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.grupoId,
                            referencedTable: $$PagamentosDeGrupoTableReferences
                                ._grupoIdTable(db),
                            referencedColumn: $$PagamentosDeGrupoTableReferences
                                ._grupoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (pagadorId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pagadorId,
                            referencedTable: $$PagamentosDeGrupoTableReferences
                                ._pagadorIdTable(db),
                            referencedColumn: $$PagamentosDeGrupoTableReferences
                                ._pagadorIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (partesDePagamentoRefs)
                        await $_getPrefetchedDataByColumns<
                          PagamentoDeGrupo,
                          $PagamentosDeGrupoTable,
                          ParteDePagamento,
                          $PartesDePagamentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$PagamentosDeGrupoTableReferences
                              ._partesDePagamentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PagamentosDeGrupoTableReferences(
                                db,
                                table,
                                p0,
                              ).partesDePagamentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pagamento_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PagamentosDeGrupoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $PagamentosDeGrupoTable,
      PagamentoDeGrupo,
      $$PagamentosDeGrupoTableFilterComposer,
      $$PagamentosDeGrupoTableOrderingComposer,
      $$PagamentosDeGrupoTableAnnotationComposer,
      $$PagamentosDeGrupoTableCreateCompanionBuilder,
      $$PagamentosDeGrupoTableUpdateCompanionBuilder,
      (PagamentoDeGrupo, $$PagamentosDeGrupoTableReferences),
      PagamentoDeGrupo,
      PrefetchHooks Function({
        bool grupoId,
        bool pagadorId,
        bool partesDePagamentoRefs,
      })
    >;
typedef $$PartesDePagamentoTableCreateCompanionBuilder =
    PartesDePagamentoCompanion Function({
      Value<int> id,
      required int pagamentoId,
      required int pessoaId,
      required int valor,
    });
typedef $$PartesDePagamentoTableUpdateCompanionBuilder =
    PartesDePagamentoCompanion Function({
      Value<int> id,
      Value<int> pagamentoId,
      Value<int> pessoaId,
      Value<int> valor,
    });

final class $$PartesDePagamentoTableReferences
    extends BaseReferences<_$Banco, $PartesDePagamentoTable, ParteDePagamento> {
  $$PartesDePagamentoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PagamentosDeGrupoTable _pagamentoIdTable(_$Banco db) =>
      db.pagamentosDeGrupo.createAlias(
        'partes_de_pagamento__pagamento_id__pagamentos_de_grupo__id',
      );

  $$PagamentosDeGrupoTableProcessedTableManager get pagamentoId {
    final $_column = $_itemColumn<int>('pagamento_id')!;

    final manager = $$PagamentosDeGrupoTableTableManager(
      $_db,
      $_db.pagamentosDeGrupo,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pagamentoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PessoasTable _pessoaIdTable(_$Banco db) =>
      db.pessoas.createAlias('partes_de_pagamento__pessoa_id__pessoas__id');

  $$PessoasTableProcessedTableManager get pessoaId {
    final $_column = $_itemColumn<int>('pessoa_id')!;

    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pessoaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PartesDePagamentoTableFilterComposer
    extends Composer<_$Banco, $PartesDePagamentoTable> {
  $$PartesDePagamentoTableFilterComposer({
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

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  $$PagamentosDeGrupoTableFilterComposer get pagamentoId {
    final $$PagamentosDeGrupoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagamentoId,
      referencedTable: $db.pagamentosDeGrupo,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosDeGrupoTableFilterComposer(
            $db: $db,
            $table: $db.pagamentosDeGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableFilterComposer get pessoaId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartesDePagamentoTableOrderingComposer
    extends Composer<_$Banco, $PartesDePagamentoTable> {
  $$PartesDePagamentoTableOrderingComposer({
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

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  $$PagamentosDeGrupoTableOrderingComposer get pagamentoId {
    final $$PagamentosDeGrupoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagamentoId,
      referencedTable: $db.pagamentosDeGrupo,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosDeGrupoTableOrderingComposer(
            $db: $db,
            $table: $db.pagamentosDeGrupo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PessoasTableOrderingComposer get pessoaId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartesDePagamentoTableAnnotationComposer
    extends Composer<_$Banco, $PartesDePagamentoTable> {
  $$PartesDePagamentoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  $$PagamentosDeGrupoTableAnnotationComposer get pagamentoId {
    final $$PagamentosDeGrupoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.pagamentoId,
          referencedTable: $db.pagamentosDeGrupo,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PagamentosDeGrupoTableAnnotationComposer(
                $db: $db,
                $table: $db.pagamentosDeGrupo,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PessoasTableAnnotationComposer get pessoaId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartesDePagamentoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $PartesDePagamentoTable,
          ParteDePagamento,
          $$PartesDePagamentoTableFilterComposer,
          $$PartesDePagamentoTableOrderingComposer,
          $$PartesDePagamentoTableAnnotationComposer,
          $$PartesDePagamentoTableCreateCompanionBuilder,
          $$PartesDePagamentoTableUpdateCompanionBuilder,
          (ParteDePagamento, $$PartesDePagamentoTableReferences),
          ParteDePagamento,
          PrefetchHooks Function({bool pagamentoId, bool pessoaId})
        > {
  $$PartesDePagamentoTableTableManager(
    _$Banco db,
    $PartesDePagamentoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartesDePagamentoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartesDePagamentoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartesDePagamentoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> pagamentoId = const Value.absent(),
                Value<int> pessoaId = const Value.absent(),
                Value<int> valor = const Value.absent(),
              }) => PartesDePagamentoCompanion(
                id: id,
                pagamentoId: pagamentoId,
                pessoaId: pessoaId,
                valor: valor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int pagamentoId,
                required int pessoaId,
                required int valor,
              }) => PartesDePagamentoCompanion.insert(
                id: id,
                pagamentoId: pagamentoId,
                pessoaId: pessoaId,
                valor: valor,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PartesDePagamentoTable, ParteDePagamento>(table),
                  $$PartesDePagamentoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pagamentoId = false, pessoaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pagamentoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pagamentoId,
                        referencedTable: $$PartesDePagamentoTableReferences
                            ._pagamentoIdTable(db),
                        referencedColumn: $$PartesDePagamentoTableReferences
                            ._pagamentoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (pessoaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pessoaId,
                        referencedTable: $$PartesDePagamentoTableReferences
                            ._pessoaIdTable(db),
                        referencedColumn: $$PartesDePagamentoTableReferences
                            ._pessoaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PartesDePagamentoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $PartesDePagamentoTable,
      ParteDePagamento,
      $$PartesDePagamentoTableFilterComposer,
      $$PartesDePagamentoTableOrderingComposer,
      $$PartesDePagamentoTableAnnotationComposer,
      $$PartesDePagamentoTableCreateCompanionBuilder,
      $$PartesDePagamentoTableUpdateCompanionBuilder,
      (ParteDePagamento, $$PartesDePagamentoTableReferences),
      ParteDePagamento,
      PrefetchHooks Function({bool pagamentoId, bool pessoaId})
    >;
typedef $$InvestimentosTableCreateCompanionBuilder =
    InvestimentosCompanion Function({
      Value<int> id,
      required String nome,
      Value<TipoDeInvestimento> tipo,
      Value<String?> instituicao,
      Value<Indexador> indexador,
      Value<int?> taxa,
      required DateTime aplicadoEm,
      Value<DateTime?> vencimento,
      Value<DateTime?> carenciaAte,
      Value<bool> liquidezDiaria,
      Value<int?> valorAtual,
      Value<DateTime?> atualizadoEm,
      Value<String?> observacao,
      Value<int?> cor,
      Value<int?> pessoaId,
    });
typedef $$InvestimentosTableUpdateCompanionBuilder =
    InvestimentosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<TipoDeInvestimento> tipo,
      Value<String?> instituicao,
      Value<Indexador> indexador,
      Value<int?> taxa,
      Value<DateTime> aplicadoEm,
      Value<DateTime?> vencimento,
      Value<DateTime?> carenciaAte,
      Value<bool> liquidezDiaria,
      Value<int?> valorAtual,
      Value<DateTime?> atualizadoEm,
      Value<String?> observacao,
      Value<int?> cor,
      Value<int?> pessoaId,
    });

final class $$InvestimentosTableReferences
    extends BaseReferences<_$Banco, $InvestimentosTable, Investimento> {
  $$InvestimentosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PessoasTable _pessoaIdTable(_$Banco db) =>
      db.pessoas.createAlias('investimentos__pessoa_id__pessoas__id');

  $$PessoasTableProcessedTableManager? get pessoaId {
    final $_column = $_itemColumn<int>('pessoa_id');
    if ($_column == null) return null;
    final manager = $$PessoasTableTableManager(
      $_db,
      $_db.pessoas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pessoaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $MovimentosDeInvestimentoTable,
    List<MovimentoDeInvestimento>
  >
  _movimentosDeInvestimentoRefsTable(_$Banco db) =>
      MultiTypedResultKey.fromTable(
        db.movimentosDeInvestimento,
        aliasName:
            'investimentos__id__movimentos_de_investimento__investimento_id',
      );

  $$MovimentosDeInvestimentoTableProcessedTableManager
  get movimentosDeInvestimentoRefs {
    final manager = $$MovimentosDeInvestimentoTableTableManager(
      $_db,
      $_db.movimentosDeInvestimento,
    ).filter((f) => f.investimentoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _movimentosDeInvestimentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ValoresDeInvestimentoTable,
    List<ValorDeInvestimento>
  >
  _valoresDeInvestimentoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.valoresDeInvestimento,
    aliasName: 'investimentos__id__valores_de_investimento__investimento_id',
  );

  $$ValoresDeInvestimentoTableProcessedTableManager
  get valoresDeInvestimentoRefs {
    final manager = $$ValoresDeInvestimentoTableTableManager(
      $_db,
      $_db.valoresDeInvestimento,
    ).filter((f) => f.investimentoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _valoresDeInvestimentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InvestimentosTableFilterComposer
    extends Composer<_$Banco, $InvestimentosTable> {
  $$InvestimentosTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoDeInvestimento, TipoDeInvestimento, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get instituicao => $composableBuilder(
    column: $table.instituicao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Indexador, Indexador, String> get indexador =>
      $composableBuilder(
        column: $table.indexador,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get taxa => $composableBuilder(
    column: $table.taxa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get aplicadoEm =>
      $composableBuilder(
        column: $table.aplicadoEm,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get vencimento =>
      $composableBuilder(
        column: $table.vencimento,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get carenciaAte =>
      $composableBuilder(
        column: $table.carenciaAte,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get liquidezDiaria => $composableBuilder(
    column: $table.liquidezDiaria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorAtual => $composableBuilder(
    column: $table.valorAtual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String>
  get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnFilters(column),
  );

  $$PessoasTableFilterComposer get pessoaId {
    final $$PessoasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableFilterComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movimentosDeInvestimentoRefs(
    Expression<bool> Function($$MovimentosDeInvestimentoTableFilterComposer f)
    f,
  ) {
    final $$MovimentosDeInvestimentoTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentosDeInvestimento,
          getReferencedColumn: (t) => t.investimentoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentosDeInvestimentoTableFilterComposer(
                $db: $db,
                $table: $db.movimentosDeInvestimento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> valoresDeInvestimentoRefs(
    Expression<bool> Function($$ValoresDeInvestimentoTableFilterComposer f) f,
  ) {
    final $$ValoresDeInvestimentoTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.valoresDeInvestimento,
          getReferencedColumn: (t) => t.investimentoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ValoresDeInvestimentoTableFilterComposer(
                $db: $db,
                $table: $db.valoresDeInvestimento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$InvestimentosTableOrderingComposer
    extends Composer<_$Banco, $InvestimentosTable> {
  $$InvestimentosTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instituicao => $composableBuilder(
    column: $table.instituicao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get indexador => $composableBuilder(
    column: $table.indexador,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxa => $composableBuilder(
    column: $table.taxa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aplicadoEm => $composableBuilder(
    column: $table.aplicadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vencimento => $composableBuilder(
    column: $table.vencimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carenciaAte => $composableBuilder(
    column: $table.carenciaAte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get liquidezDiaria => $composableBuilder(
    column: $table.liquidezDiaria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorAtual => $composableBuilder(
    column: $table.valorAtual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnOrderings(column),
  );

  $$PessoasTableOrderingComposer get pessoaId {
    final $$PessoasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableOrderingComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestimentosTableAnnotationComposer
    extends Composer<_$Banco, $InvestimentosTable> {
  $$InvestimentosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoDeInvestimento, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get instituicao => $composableBuilder(
    column: $table.instituicao,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Indexador, String> get indexador =>
      $composableBuilder(column: $table.indexador, builder: (column) => column);

  GeneratedColumn<int> get taxa =>
      $composableBuilder(column: $table.taxa, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get aplicadoEm =>
      $composableBuilder(
        column: $table.aplicadoEm,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get vencimento =>
      $composableBuilder(
        column: $table.vencimento,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get carenciaAte =>
      $composableBuilder(
        column: $table.carenciaAte,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get liquidezDiaria => $composableBuilder(
    column: $table.liquidezDiaria,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valorAtual => $composableBuilder(
    column: $table.valorAtual,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get atualizadoEm =>
      $composableBuilder(
        column: $table.atualizadoEm,
        builder: (column) => column,
      );

  GeneratedColumn<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cor =>
      $composableBuilder(column: $table.cor, builder: (column) => column);

  $$PessoasTableAnnotationComposer get pessoaId {
    final $$PessoasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pessoaId,
      referencedTable: $db.pessoas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PessoasTableAnnotationComposer(
            $db: $db,
            $table: $db.pessoas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movimentosDeInvestimentoRefs<T extends Object>(
    Expression<T> Function($$MovimentosDeInvestimentoTableAnnotationComposer a)
    f,
  ) {
    final $$MovimentosDeInvestimentoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentosDeInvestimento,
          getReferencedColumn: (t) => t.investimentoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentosDeInvestimentoTableAnnotationComposer(
                $db: $db,
                $table: $db.movimentosDeInvestimento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> valoresDeInvestimentoRefs<T extends Object>(
    Expression<T> Function($$ValoresDeInvestimentoTableAnnotationComposer a) f,
  ) {
    final $$ValoresDeInvestimentoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.valoresDeInvestimento,
          getReferencedColumn: (t) => t.investimentoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ValoresDeInvestimentoTableAnnotationComposer(
                $db: $db,
                $table: $db.valoresDeInvestimento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$InvestimentosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $InvestimentosTable,
          Investimento,
          $$InvestimentosTableFilterComposer,
          $$InvestimentosTableOrderingComposer,
          $$InvestimentosTableAnnotationComposer,
          $$InvestimentosTableCreateCompanionBuilder,
          $$InvestimentosTableUpdateCompanionBuilder,
          (Investimento, $$InvestimentosTableReferences),
          Investimento,
          PrefetchHooks Function({
            bool pessoaId,
            bool movimentosDeInvestimentoRefs,
            bool valoresDeInvestimentoRefs,
          })
        > {
  $$InvestimentosTableTableManager(_$Banco db, $InvestimentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestimentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestimentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestimentosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<TipoDeInvestimento> tipo = const Value.absent(),
                Value<String?> instituicao = const Value.absent(),
                Value<Indexador> indexador = const Value.absent(),
                Value<int?> taxa = const Value.absent(),
                Value<DateTime> aplicadoEm = const Value.absent(),
                Value<DateTime?> vencimento = const Value.absent(),
                Value<DateTime?> carenciaAte = const Value.absent(),
                Value<bool> liquidezDiaria = const Value.absent(),
                Value<int?> valorAtual = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
                Value<int?> cor = const Value.absent(),
                Value<int?> pessoaId = const Value.absent(),
              }) => InvestimentosCompanion(
                id: id,
                nome: nome,
                tipo: tipo,
                instituicao: instituicao,
                indexador: indexador,
                taxa: taxa,
                aplicadoEm: aplicadoEm,
                vencimento: vencimento,
                carenciaAte: carenciaAte,
                liquidezDiaria: liquidezDiaria,
                valorAtual: valorAtual,
                atualizadoEm: atualizadoEm,
                observacao: observacao,
                cor: cor,
                pessoaId: pessoaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<TipoDeInvestimento> tipo = const Value.absent(),
                Value<String?> instituicao = const Value.absent(),
                Value<Indexador> indexador = const Value.absent(),
                Value<int?> taxa = const Value.absent(),
                required DateTime aplicadoEm,
                Value<DateTime?> vencimento = const Value.absent(),
                Value<DateTime?> carenciaAte = const Value.absent(),
                Value<bool> liquidezDiaria = const Value.absent(),
                Value<int?> valorAtual = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
                Value<int?> cor = const Value.absent(),
                Value<int?> pessoaId = const Value.absent(),
              }) => InvestimentosCompanion.insert(
                id: id,
                nome: nome,
                tipo: tipo,
                instituicao: instituicao,
                indexador: indexador,
                taxa: taxa,
                aplicadoEm: aplicadoEm,
                vencimento: vencimento,
                carenciaAte: carenciaAte,
                liquidezDiaria: liquidezDiaria,
                valorAtual: valorAtual,
                atualizadoEm: atualizadoEm,
                observacao: observacao,
                cor: cor,
                pessoaId: pessoaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestimentosTable, Investimento>(table),
                  $$InvestimentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pessoaId = false,
                movimentosDeInvestimentoRefs = false,
                valoresDeInvestimentoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (movimentosDeInvestimentoRefs)
                      db.movimentosDeInvestimento,
                    if (valoresDeInvestimentoRefs) db.valoresDeInvestimento,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (pessoaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pessoaId,
                            referencedTable: $$InvestimentosTableReferences
                                ._pessoaIdTable(db),
                            referencedColumn: $$InvestimentosTableReferences
                                ._pessoaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movimentosDeInvestimentoRefs)
                        await $_getPrefetchedDataByColumns<
                          Investimento,
                          $InvestimentosTable,
                          MovimentoDeInvestimento,
                          $MovimentosDeInvestimentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$InvestimentosTableReferences
                              ._movimentosDeInvestimentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InvestimentosTableReferences(
                                db,
                                table,
                                p0,
                              ).movimentosDeInvestimentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'investimento_id',
                          typedResults: items,
                        ),
                      if (valoresDeInvestimentoRefs)
                        await $_getPrefetchedDataByColumns<
                          Investimento,
                          $InvestimentosTable,
                          ValorDeInvestimento,
                          $ValoresDeInvestimentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$InvestimentosTableReferences
                              ._valoresDeInvestimentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InvestimentosTableReferences(
                                db,
                                table,
                                p0,
                              ).valoresDeInvestimentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'investimento_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InvestimentosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $InvestimentosTable,
      Investimento,
      $$InvestimentosTableFilterComposer,
      $$InvestimentosTableOrderingComposer,
      $$InvestimentosTableAnnotationComposer,
      $$InvestimentosTableCreateCompanionBuilder,
      $$InvestimentosTableUpdateCompanionBuilder,
      (Investimento, $$InvestimentosTableReferences),
      Investimento,
      PrefetchHooks Function({
        bool pessoaId,
        bool movimentosDeInvestimentoRefs,
        bool valoresDeInvestimentoRefs,
      })
    >;
typedef $$MovimentosDeInvestimentoTableCreateCompanionBuilder =
    MovimentosDeInvestimentoCompanion Function({
      Value<int> id,
      required int investimentoId,
      required int valor,
      required DateTime data,
      Value<int?> contaId,
    });
typedef $$MovimentosDeInvestimentoTableUpdateCompanionBuilder =
    MovimentosDeInvestimentoCompanion Function({
      Value<int> id,
      Value<int> investimentoId,
      Value<int> valor,
      Value<DateTime> data,
      Value<int?> contaId,
    });

final class $$MovimentosDeInvestimentoTableReferences
    extends
        BaseReferences<
          _$Banco,
          $MovimentosDeInvestimentoTable,
          MovimentoDeInvestimento
        > {
  $$MovimentosDeInvestimentoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InvestimentosTable _investimentoIdTable(_$Banco db) =>
      db.investimentos.createAlias(
        'movimentos_de_investimento__investimento_id__investimentos__id',
      );

  $$InvestimentosTableProcessedTableManager get investimentoId {
    final $_column = $_itemColumn<int>('investimento_id')!;

    final manager = $$InvestimentosTableTableManager(
      $_db,
      $_db.investimentos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_investimentoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContasBancariasTable _contaIdTable(_$Banco db) =>
      db.contasBancarias.createAlias(
        'movimentos_de_investimento__conta_id__contas_bancarias__id',
      );

  $$ContasBancariasTableProcessedTableManager? get contaId {
    final $_column = $_itemColumn<int>('conta_id');
    if ($_column == null) return null;
    final manager = $$ContasBancariasTableTableManager(
      $_db,
      $_db.contasBancarias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovimentosDeInvestimentoTableFilterComposer
    extends Composer<_$Banco, $MovimentosDeInvestimentoTable> {
  $$MovimentosDeInvestimentoTableFilterComposer({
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

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get data =>
      $composableBuilder(
        column: $table.data,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$InvestimentosTableFilterComposer get investimentoId {
    final $$InvestimentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investimentoId,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableFilterComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableFilterComposer get contaId {
    final $$ContasBancariasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableFilterComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentosDeInvestimentoTableOrderingComposer
    extends Composer<_$Banco, $MovimentosDeInvestimentoTable> {
  $$MovimentosDeInvestimentoTableOrderingComposer({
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

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$InvestimentosTableOrderingComposer get investimentoId {
    final $$InvestimentosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investimentoId,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableOrderingComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableOrderingComposer get contaId {
    final $$ContasBancariasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableOrderingComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentosDeInvestimentoTableAnnotationComposer
    extends Composer<_$Banco, $MovimentosDeInvestimentoTable> {
  $$MovimentosDeInvestimentoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$InvestimentosTableAnnotationComposer get investimentoId {
    final $$InvestimentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investimentoId,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableAnnotationComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContasBancariasTableAnnotationComposer get contaId {
    final $$ContasBancariasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasBancarias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasBancariasTableAnnotationComposer(
            $db: $db,
            $table: $db.contasBancarias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentosDeInvestimentoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $MovimentosDeInvestimentoTable,
          MovimentoDeInvestimento,
          $$MovimentosDeInvestimentoTableFilterComposer,
          $$MovimentosDeInvestimentoTableOrderingComposer,
          $$MovimentosDeInvestimentoTableAnnotationComposer,
          $$MovimentosDeInvestimentoTableCreateCompanionBuilder,
          $$MovimentosDeInvestimentoTableUpdateCompanionBuilder,
          (MovimentoDeInvestimento, $$MovimentosDeInvestimentoTableReferences),
          MovimentoDeInvestimento,
          PrefetchHooks Function({bool investimentoId, bool contaId})
        > {
  $$MovimentosDeInvestimentoTableTableManager(
    _$Banco db,
    $MovimentosDeInvestimentoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovimentosDeInvestimentoTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MovimentosDeInvestimentoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MovimentosDeInvestimentoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> investimentoId = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<int?> contaId = const Value.absent(),
              }) => MovimentosDeInvestimentoCompanion(
                id: id,
                investimentoId: investimentoId,
                valor: valor,
                data: data,
                contaId: contaId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int investimentoId,
                required int valor,
                required DateTime data,
                Value<int?> contaId = const Value.absent(),
              }) => MovimentosDeInvestimentoCompanion.insert(
                id: id,
                investimentoId: investimentoId,
                valor: valor,
                data: data,
                contaId: contaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MovimentosDeInvestimentoTable,
                    MovimentoDeInvestimento
                  >(table),
                  $$MovimentosDeInvestimentoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({investimentoId = false, contaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (investimentoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.investimentoId,
                        referencedTable:
                            $$MovimentosDeInvestimentoTableReferences
                                ._investimentoIdTable(db),
                        referencedColumn:
                            $$MovimentosDeInvestimentoTableReferences
                                ._investimentoIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (contaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.contaId,
                        referencedTable:
                            $$MovimentosDeInvestimentoTableReferences
                                ._contaIdTable(db),
                        referencedColumn:
                            $$MovimentosDeInvestimentoTableReferences
                                ._contaIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MovimentosDeInvestimentoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $MovimentosDeInvestimentoTable,
      MovimentoDeInvestimento,
      $$MovimentosDeInvestimentoTableFilterComposer,
      $$MovimentosDeInvestimentoTableOrderingComposer,
      $$MovimentosDeInvestimentoTableAnnotationComposer,
      $$MovimentosDeInvestimentoTableCreateCompanionBuilder,
      $$MovimentosDeInvestimentoTableUpdateCompanionBuilder,
      (MovimentoDeInvestimento, $$MovimentosDeInvestimentoTableReferences),
      MovimentoDeInvestimento,
      PrefetchHooks Function({bool investimentoId, bool contaId})
    >;
typedef $$ValoresDeInvestimentoTableCreateCompanionBuilder =
    ValoresDeInvestimentoCompanion Function({
      Value<int> id,
      required int investimentoId,
      required DateTime data,
      required int valor,
    });
typedef $$ValoresDeInvestimentoTableUpdateCompanionBuilder =
    ValoresDeInvestimentoCompanion Function({
      Value<int> id,
      Value<int> investimentoId,
      Value<DateTime> data,
      Value<int> valor,
    });

final class $$ValoresDeInvestimentoTableReferences
    extends
        BaseReferences<
          _$Banco,
          $ValoresDeInvestimentoTable,
          ValorDeInvestimento
        > {
  $$ValoresDeInvestimentoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InvestimentosTable _investimentoIdTable(_$Banco db) =>
      db.investimentos.createAlias(
        'valores_de_investimento__investimento_id__investimentos__id',
      );

  $$InvestimentosTableProcessedTableManager get investimentoId {
    final $_column = $_itemColumn<int>('investimento_id')!;

    final manager = $$InvestimentosTableTableManager(
      $_db,
      $_db.investimentos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_investimentoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ValoresDeInvestimentoTableFilterComposer
    extends Composer<_$Banco, $ValoresDeInvestimentoTable> {
  $$ValoresDeInvestimentoTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get data =>
      $composableBuilder(
        column: $table.data,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  $$InvestimentosTableFilterComposer get investimentoId {
    final $$InvestimentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investimentoId,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableFilterComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ValoresDeInvestimentoTableOrderingComposer
    extends Composer<_$Banco, $ValoresDeInvestimentoTable> {
  $$ValoresDeInvestimentoTableOrderingComposer({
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

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  $$InvestimentosTableOrderingComposer get investimentoId {
    final $$InvestimentosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investimentoId,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableOrderingComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ValoresDeInvestimentoTableAnnotationComposer
    extends Composer<_$Banco, $ValoresDeInvestimentoTable> {
  $$ValoresDeInvestimentoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  $$InvestimentosTableAnnotationComposer get investimentoId {
    final $$InvestimentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investimentoId,
      referencedTable: $db.investimentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestimentosTableAnnotationComposer(
            $db: $db,
            $table: $db.investimentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ValoresDeInvestimentoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ValoresDeInvestimentoTable,
          ValorDeInvestimento,
          $$ValoresDeInvestimentoTableFilterComposer,
          $$ValoresDeInvestimentoTableOrderingComposer,
          $$ValoresDeInvestimentoTableAnnotationComposer,
          $$ValoresDeInvestimentoTableCreateCompanionBuilder,
          $$ValoresDeInvestimentoTableUpdateCompanionBuilder,
          (ValorDeInvestimento, $$ValoresDeInvestimentoTableReferences),
          ValorDeInvestimento,
          PrefetchHooks Function({bool investimentoId})
        > {
  $$ValoresDeInvestimentoTableTableManager(
    _$Banco db,
    $ValoresDeInvestimentoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ValoresDeInvestimentoTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ValoresDeInvestimentoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ValoresDeInvestimentoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> investimentoId = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<int> valor = const Value.absent(),
              }) => ValoresDeInvestimentoCompanion(
                id: id,
                investimentoId: investimentoId,
                data: data,
                valor: valor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int investimentoId,
                required DateTime data,
                required int valor,
              }) => ValoresDeInvestimentoCompanion.insert(
                id: id,
                investimentoId: investimentoId,
                data: data,
                valor: valor,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ValoresDeInvestimentoTable, ValorDeInvestimento>(
                    table,
                  ),
                  $$ValoresDeInvestimentoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({investimentoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (investimentoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.investimentoId,
                        referencedTable: $$ValoresDeInvestimentoTableReferences
                            ._investimentoIdTable(db),
                        referencedColumn: $$ValoresDeInvestimentoTableReferences
                            ._investimentoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ValoresDeInvestimentoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ValoresDeInvestimentoTable,
      ValorDeInvestimento,
      $$ValoresDeInvestimentoTableFilterComposer,
      $$ValoresDeInvestimentoTableOrderingComposer,
      $$ValoresDeInvestimentoTableAnnotationComposer,
      $$ValoresDeInvestimentoTableCreateCompanionBuilder,
      $$ValoresDeInvestimentoTableUpdateCompanionBuilder,
      (ValorDeInvestimento, $$ValoresDeInvestimentoTableReferences),
      ValorDeInvestimento,
      PrefetchHooks Function({bool investimentoId})
    >;
typedef $$FilaDeEnvioTableCreateCompanionBuilder =
    FilaDeEnvioCompanion Function({
      Value<int> id,
      required String tabela,
      required int linhaId,
    });
typedef $$FilaDeEnvioTableUpdateCompanionBuilder =
    FilaDeEnvioCompanion Function({
      Value<int> id,
      Value<String> tabela,
      Value<int> linhaId,
    });

class $$FilaDeEnvioTableFilterComposer
    extends Composer<_$Banco, $FilaDeEnvioTable> {
  $$FilaDeEnvioTableFilterComposer({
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

  ColumnFilters<String> get tabela => $composableBuilder(
    column: $table.tabela,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get linhaId => $composableBuilder(
    column: $table.linhaId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FilaDeEnvioTableOrderingComposer
    extends Composer<_$Banco, $FilaDeEnvioTable> {
  $$FilaDeEnvioTableOrderingComposer({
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

  ColumnOrderings<String> get tabela => $composableBuilder(
    column: $table.tabela,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get linhaId => $composableBuilder(
    column: $table.linhaId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FilaDeEnvioTableAnnotationComposer
    extends Composer<_$Banco, $FilaDeEnvioTable> {
  $$FilaDeEnvioTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tabela =>
      $composableBuilder(column: $table.tabela, builder: (column) => column);

  GeneratedColumn<int> get linhaId =>
      $composableBuilder(column: $table.linhaId, builder: (column) => column);
}

class $$FilaDeEnvioTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $FilaDeEnvioTable,
          FilaDeEnvioData,
          $$FilaDeEnvioTableFilterComposer,
          $$FilaDeEnvioTableOrderingComposer,
          $$FilaDeEnvioTableAnnotationComposer,
          $$FilaDeEnvioTableCreateCompanionBuilder,
          $$FilaDeEnvioTableUpdateCompanionBuilder,
          (
            FilaDeEnvioData,
            BaseReferences<_$Banco, $FilaDeEnvioTable, FilaDeEnvioData>,
          ),
          FilaDeEnvioData,
          PrefetchHooks Function()
        > {
  $$FilaDeEnvioTableTableManager(_$Banco db, $FilaDeEnvioTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FilaDeEnvioTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FilaDeEnvioTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FilaDeEnvioTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> tabela = const Value.absent(),
            Value<int> linhaId = const Value.absent(),
          }) => FilaDeEnvioCompanion(id: id, tabela: tabela, linhaId: linhaId),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tabela,
                required int linhaId,
              }) => FilaDeEnvioCompanion.insert(
                id: id,
                tabela: tabela,
                linhaId: linhaId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FilaDeEnvioTable, FilaDeEnvioData>(table),
                  BaseReferences<_$Banco, $FilaDeEnvioTable, FilaDeEnvioData>(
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

typedef $$FilaDeEnvioTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $FilaDeEnvioTable,
      FilaDeEnvioData,
      $$FilaDeEnvioTableFilterComposer,
      $$FilaDeEnvioTableOrderingComposer,
      $$FilaDeEnvioTableAnnotationComposer,
      $$FilaDeEnvioTableCreateCompanionBuilder,
      $$FilaDeEnvioTableUpdateCompanionBuilder,
      (
        FilaDeEnvioData,
        BaseReferences<_$Banco, $FilaDeEnvioTable, FilaDeEnvioData>,
      ),
      FilaDeEnvioData,
      PrefetchHooks Function()
    >;

class $BancoManager {
  final _$Banco _db;
  $BancoManager(this._db);
  $$PessoasTableTableManager get pessoas =>
      $$PessoasTableTableManager(_db, _db.pessoas);
  $$RecorrenciasTableTableManager get recorrencias =>
      $$RecorrenciasTableTableManager(_db, _db.recorrencias);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$ContasBancariasTableTableManager get contasBancarias =>
      $$ContasBancariasTableTableManager(_db, _db.contasBancarias);
  $$CartoesDeCreditoTableTableManager get cartoesDeCredito =>
      $$CartoesDeCreditoTableTableManager(_db, _db.cartoesDeCredito);
  $$BoletosTableTableManager get boletos =>
      $$BoletosTableTableManager(_db, _db.boletos);
  $$GruposTableTableManager get grupos =>
      $$GruposTableTableManager(_db, _db.grupos);
  $$ComprasTableTableManager get compras =>
      $$ComprasTableTableManager(_db, _db.compras);
  $$ParcelasTableTableManager get parcelas =>
      $$ParcelasTableTableManager(_db, _db.parcelas);
  $$CobrancasTableTableManager get cobrancas =>
      $$CobrancasTableTableManager(_db, _db.cobrancas);
  $$RecebimentosTableTableManager get recebimentos =>
      $$RecebimentosTableTableManager(_db, _db.recebimentos);
  $$TransferenciasTableTableManager get transferencias =>
      $$TransferenciasTableTableManager(_db, _db.transferencias);
  $$ChavesPixTableTableManager get chavesPix =>
      $$ChavesPixTableTableManager(_db, _db.chavesPix);
  $$EntradasTableTableManager get entradas =>
      $$EntradasTableTableManager(_db, _db.entradas);
  $$AnexosTableTableManager get anexos =>
      $$AnexosTableTableManager(_db, _db.anexos);
  $$MembrosDoGrupoTableTableManager get membrosDoGrupo =>
      $$MembrosDoGrupoTableTableManager(_db, _db.membrosDoGrupo);
  $$ReservasTableTableManager get reservas =>
      $$ReservasTableTableManager(_db, _db.reservas);
  $$MovimentosDeReservaTableTableManager get movimentosDeReserva =>
      $$MovimentosDeReservaTableTableManager(_db, _db.movimentosDeReserva);
  $$PagamentosDeGrupoTableTableManager get pagamentosDeGrupo =>
      $$PagamentosDeGrupoTableTableManager(_db, _db.pagamentosDeGrupo);
  $$PartesDePagamentoTableTableManager get partesDePagamento =>
      $$PartesDePagamentoTableTableManager(_db, _db.partesDePagamento);
  $$InvestimentosTableTableManager get investimentos =>
      $$InvestimentosTableTableManager(_db, _db.investimentos);
  $$MovimentosDeInvestimentoTableTableManager get movimentosDeInvestimento =>
      $$MovimentosDeInvestimentoTableTableManager(
        _db,
        _db.movimentosDeInvestimento,
      );
  $$ValoresDeInvestimentoTableTableManager get valoresDeInvestimento =>
      $$ValoresDeInvestimentoTableTableManager(_db, _db.valoresDeInvestimento);
  $$FilaDeEnvioTableTableManager get filaDeEnvio =>
      $$FilaDeEnvioTableTableManager(_db, _db.filaDeEnvio);
}
