import 'package:sqflite/sqflite.dart';
import '../../../../core/database/datatabase_helper.dart';
import '../../model/ocorrencia_model.dart';

class OcorrenciaDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> inserir(OcorrenciaModel ocorrencia) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'ocorrencias',
      ocorrencia.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<OcorrenciaModel>> buscarTodas() async {
    final db = await _dbHelper.database;
    final maps = await db.query('ocorrencias', orderBy: 'criado_em DESC');
    return maps.map((map) => OcorrenciaModel.fromMap(map)).toList();
  }

  Future<List<OcorrenciaModel>> buscarPorTipo(String tipo) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'ocorrencias',
      where: 'tipo = ?',
      whereArgs: [tipo],
      orderBy: 'criado_em DESC',
    );
    return maps.map((map) => OcorrenciaModel.fromMap(map)).toList();
  }

  Future<int> atualizar(OcorrenciaModel ocorrencia) async {
    final db = await _dbHelper.database;
    return await db.update(
      'ocorrencias',
      ocorrencia.toMap(),
      where: 'id = ?',
      whereArgs: [ocorrencia.id],
    );
  }

  Future<int> deletar(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('ocorrencias', where: 'id = ?', whereArgs: [id]);
  }
}
