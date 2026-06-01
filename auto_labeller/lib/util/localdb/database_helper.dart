import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../localdb/queries.dart';

// dart run sqflite_common_ffi_web:setup
class DatabaseHelper {
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final directory = await getApplicationSupportDirectory();
    final path = join(directory.path, 'local_database.db');

    debugPrint("DB Path: $path");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(Queries.createTableJobInfo);
      },
    );
  }

  // 데이터 삽입
  Future<int> insertItem(String name, int quantity) async {
    final db = await database;
    return await db.insert("items", {"name": name, "quantity": quantity});
  }

  // 데이터 조회
  Future<List<Map<String, dynamic>>> getAllItems() async {
    final db = await database;
    return await db.query("items");
  }

  // 데이터 삭제 (초기화)
  Future<void> clearItems() async {
    final db = await database;
    await db.delete("items");
  }

  // 데이터베이스 닫기
  Future<void> closeDatabase() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }

  Future<void> createTableJobInfo() async {
    final db = await database;
    await db.execute(Queries.createTableJobInfo);
  }

  Future<int> insertJobInfo(
    String cpmyId,
    String cntrId,
    String oprnDt,
    String tnno,
    String woNo,
    String jobNo,
    String rsdcNo,
    String cllNo,
    String loc,
    String prdCd,
    String prdLotNo,
    String prdNm,
    String prdBarcd,
    int drcQty,
    int pikgQty,
    int oosQty,
    String fcltsId,
    String userId,
  ) async {
    final db = await database;
    return await db.rawInsert(Queries.insertJobInfo, [
      cpmyId,
      cntrId,
      oprnDt,
      tnno,
      woNo,
      jobNo,
      rsdcNo,
      cllNo,
      loc,
      prdCd,
      prdLotNo,
      prdNm,
      prdBarcd,
      drcQty,
      pikgQty,
      oosQty,
      fcltsId,
      userId,
    ]);
  }

  Future<List<Map<String, dynamic>>> selectFirstRow() async {
    final db = await database;
    return await db.rawQuery(Queries.selectFirstRow, []);
  }

  Future<List<Map<String, dynamic>>> selectPickInfo(
    String plantCd,
    String wrkDt,
    String dpcName,
  ) async {
    final db = await database;
    return await db.rawQuery(Queries.selectPickInfo, [plantCd, wrkDt, dpcName]);
  }

  Future<List<Map<String, dynamic>>> selectCellMapping(
    String plantCd,
    String wrkDt,
    String dpcName,
  ) async {
    final db = await database;
    return await db.rawQuery(Queries.selectCellMapping, [plantCd, wrkDt, dpcName]);
  }

  Future<List<Map<String, dynamic>>> selectClassfyInfo(
    String cmpyId,
    // String cntrId,
    String oprnDt,
    String fcltsId,
    String loc,
    String prdCd,
    String prdLotNo,
  ) async {
    final db = await database;
    return await db.rawQuery(Queries.selectClassfyInfo, [
      cmpyId,
      oprnDt,
      loc,
      prdCd,
      prdLotNo,
      fcltsId,
    ]);
  }

  Future<int> deleteCellMapping(
    String plantCd,
    String wrkDt,
    String woNo,
    String cellNo,
    String rsdcNo,
    String dpcName,
  ) async {
    final db = await database;
    int nResult = 0;
    await db.transaction((txn) async {
      nResult = await txn.rawUpdate(Queries.deleteCellMapping, [
        plantCd,
        wrkDt,
        woNo,
        cellNo,
        rsdcNo,
        dpcName,
      ]);
    });
    return nResult;
  }

  Future<int> updateCellMapping(
    String plantCd,
    String wrkDt,
    String jobNo,
    String dpcName,
    String cellNo,
  ) async {
    final db = await database;
    int nResult = 0;
    await db.transaction((txn) async {
      nResult = await txn.rawUpdate(Queries.updateCellMapping, [
        dpcName,
        cellNo,
        plantCd,
        wrkDt,
        jobNo,
      ]);
    });
    return nResult;
  }

  Future<int> changeStatusUploadList(String beforeStatus, String afterStatus) async {
    final db = await database;
    int nResult = 0;
    await db.transaction((txn) async {
      nResult = await txn.rawUpdate(Queries.changeStatusUploadList, [
        afterStatus,
        beforeStatus,
      ]);
    });
    return nResult;
  }

  Future<List<Map<String, dynamic>>> selectUploadList() async {
    final db = await database;
    return await db.rawQuery(Queries.selectUploadList);
  }

  Future<int> updatePickInfo(
    String plantCd,
    String wrkDt,
    String waveNo,
    String woNo,
    String jobNo,
    String locNo,
    String prdCd,
    String prdLotNo,
    String pickQty,
    String dpcName,
  ) async {
    final db = await database;
    int nResult = 0;
    await db.transaction((txn) async {
      nResult = await txn.rawUpdate(Queries.updatePickInfo, [
        pickQty,
        plantCd,
        wrkDt,
        waveNo,
        woNo,
        jobNo,
        locNo,
        prdCd,
        prdLotNo,
        dpcName,
      ]);
    });
    return nResult;
  }

  Future<bool> hasNotUploadedData() async {
    final db = await database;
    int allCnt = 0;
    int notUpCnt = 0;
    bool bResult = false;

    final List<Map<String, dynamic>> rtn = await db.rawQuery(
      Queries.selectNotUploadedCount,
      [],
    );

    if (rtn.isNotEmpty) {
      allCnt = rtn[0]['ALL_COUNT'] as int;
      notUpCnt = rtn[0]['NOT_UP_COUNT'] as int;

      if (allCnt > 0 && notUpCnt == 0) {
        //모든 작업이 끝나고 업로드가 완료된 상태이므로
        bResult = true;
      }
    }

    return bResult;
  }

  Future<int> initTableJobInfo() async {
    final db = await database;
    return await db.rawUpdate(Queries.initTableJobInfo, []);
  }

  Future<int> deleteTableJobInfo() async {
    final db = await database;
    return await db.rawDelete(Queries.deleteTableJobInfo);
  }

  Future<List<Map<String, dynamic>>> selectAllJobInfo() async {
    final db = await database;
    return await db.rawQuery(Queries.selectAllJobInfo, []);
  }
}
