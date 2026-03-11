import 'package:plants_app/Model/plantTypeModel.dart';
import 'package:sqflite/sqflite.dart';
import 'db_helper.dart';

import 'query_table.dart';

class PlantTypeService {
  Future<int> insertPlant(PlantModel plant) async {
    final db = await DBHelper().database;
    return await db.insert(
      QuerryTable.plantTypesTable,
      plant.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PlantModel>> getAllPlants() async {
    final db = await DBHelper().database;
    final result = await db.query(QuerryTable.plantTypesTable);
    return result.map((e) => PlantModel.fromMap(e)).toList();
  }

  Future<int> deletePlant(int id) async {
    final db = await DBHelper().database;
    return await db.delete(
      QuerryTable.plantTypesTable,
      where: "id = ?",
      whereArgs: [id],
    );
  }
  Future<int> updatePlant(PlantModel plant) async {
  final db = await DBHelper().database;
  return await db.update(
    QuerryTable.plantTypesTable,
    plant.toMap(),
    where: "id = ?",
    whereArgs: [plant.id],
  );
}

}
