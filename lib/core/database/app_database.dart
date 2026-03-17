import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Future<void> onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ocorrencias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descricao TEXT NOT NULL,
        tipo TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        data_ocorrencia TEXT NOT NULL,
        criado_em TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE feed_noticias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descricao TEXT NOT NULL,
        data_publicacao TEXT NOT NULL
      )
    ''');
  }
}
