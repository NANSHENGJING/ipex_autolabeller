// queries.dart (SQL 쿼리 파일로 분리)
class Queries {
  static const String createTableJobInfo = '''
    CREATE TABLE "JOB_INFO" (
    "CMPY_ID"	TEXT NOT NULL,
    "CNTR_ID"	TEXT NOT NULL,
    "OPRN_DT"	TEXT NOT NULL,
    "TNNO"	TEXT NOT NULL,
    "WO_NO"	TEXT NOT NULL,
    "JOB_NO"	TEXT NOT NULL,
    "RSDC_NO"	TEXT NOT NULL,
    "CLL_NO"	TEXT,    
    "LOC"	TEXT NOT NULL,
    "PRD_CD"	TEXT NOT NULL,
    "PRD_LOT_NO" TEXT NOT NULL DEFAULT '#',
    "PRD_NM"	TEXT NOT NULL,
    "PRD_BRCD"	TEXT,    
    "DRC_QTY"	INTEGER NOT NULL,
    "PIKG_QTY"	INTEGER NOT NULL DEFAULT 0,
    "OOS_QTY"	INTEGER NOT NULL DEFAULT 0,
    "JOB_STAT"	TEXT NOT NULL DEFAULT '00',    
    "FCLTS_ID"	TEXT,    
    "UPLOAD_YN"	TEXT NOT NULL DEFAULT 'N',
    "USER_ID"	TEXT,    
    PRIMARY KEY("CMPY_ID","CNTR_ID","OPRN_DT","TNNO","WO_NO","JOB_NO","RSDC_NO","CLL_NO","LOC","PRD_CD","PRD_LOT_NO")
  )
  ''';

  static const String selectFirstRow = '''
  SELECT CMPY_ID
       , OPRN_DT
       , CNTR_ID
       , TNNO
       , WO_NO
    FROM JOB_INFO LIMIT 1
  ''';

  //add by bylee 20250515 : cell mapping 조회 추가
  static const String selectCellMapping = '''
  SELECT T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.JOB_NO
       , MAX(CLL_NO) AS CLL_NO
       , MAX(JOB_STAT) AS JOB_STAT
     FROM JOB_INFO T1
   WHERE T1.CMPY_ID = ?
     AND T1.OPRN_DT = ?
     AND T1.FCLTS_ID = ?
   GROUP BY T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.JOB_NO
   HAVING SUM(PIKG_QTY) < SUM(DRC_QTY)
   ORDER BY T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.JOB_NO
  ''';

  static const String deleteCellMapping = '''
  DELETE FROM JOB_INFO
  WHERE CMPY_ID = ?
    AND OPRN_DT = ?
    AND WO_NO = ?
    AND CLL_NO = ?
    AND RSDC_NO = ?
    AND FCLTS_ID = ?
    AND JOB_STAT IN ('00','10','20')
  ''';

  //add by bylee 20250515 : cell mapping 추가
  static const String updateCellMapping = '''
  UPDATE JOB_INFO
     SET JOB_STAT = '10'
       , FCLTS_ID = ?
       , CLL_NO = ?
   WHERE CMPY_ID = ?
     AND OPRN_DT = ?
     AND JOB_NO = ?
     AND JOB_STAT < '20'
  ''';

  static const String selectPickInfo = '''
  SELECT T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.LOC, T1.PRD_CD, T1.PRD_LOT_NO, T1.PRD_NM, T1.PRD_BRCD
       , SUM(DRC_QTY) AS IND_SUM
       , SUM(PIKG_QTY) AS PICK_SUM
       , SUM(DRC_QTY) - SUM(PIKG_QTY) AS REMAIN_SUM
    FROM JOB_INFO T1
   WHERE T1.CMPY_ID = ?
     AND T1.OPRN_DT = ?
     AND FCLTS_ID = ?
     AND (T1.DRC_QTY - T1.PIKG_QTY) > 0
   GROUP BY T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.LOC, T1.PRD_CD, T1.PRD_LOT_NO, T1.PRD_NM, T1.PRD_BRCD
  ''';

  static const String selectClassfyInfo = '''
  SELECT T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.JOB_NO, T1.RSDC_NO
       , MAX(T1.JOB_STAT) AS JOB_STAT
       , SUM(T1.DRC_QTY) AS IND_SUM
       , SUM(T1.PIKG_QTY) AS PICK_SUM
       , SUM(T1.DRC_QTY) - SUM(PIKG_QTY) AS REMAIN_SUM
       , T1.CLL_NO AS CLL_NO
    FROM JOB_INFO T1
   WHERE 1 = 1
     AND T1.CMPY_ID = ?
     AND T1.OPRN_DT = ?
     AND T1.LOC = ?
     AND T1.PRD_CD = ?
     AND T1.PRD_LOT_NO = ?     
     AND T1.FCLTS_ID = ?
     AND (T1.DRC_QTY - T1.PIKG_QTY) > 0
  GROUP BY T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.JOB_NO, T1.RSDC_NO, T1.CLL_NO
  ORDER BY T1.CMPY_ID, T1.OPRN_DT, T1.CNTR_ID, T1.TNNO, T1.WO_NO, T1.JOB_NO, T1.RSDC_NO, T1.CLL_NO
  ''';

  static const String updatePickInfo = '''
  UPDATE JOB_INFO
     SET PIKG_QTY = ?
       , JOB_STAT = '20'
   WHERE CMPY_ID = ?
     AND OPRN_DT = ?
     AND TNNO = ?
     AND WO_NO = ?
     AND JOB_NO = ?
     AND LOC = ?
     AND PRD_CD = ?
     AND PRD_LOT_NO = ?
     AND FCLTS_ID = ?
     AND (DRC_QTY - PIKG_QTY) > 0
     AND JOB_STAT != '20'
  ''';

  static const String initTableJobInfo = '''
  UPDATE JOB_INFO
     SET JOB_STAT = '00'
       , PIKG_QTY = 0
       , OOS_QTY = 0
   WHERE 1 = 1 
  ''';

  static const String deleteTableJobInfo = '''
  DELETE FROM JOB_INFO
  ''';

  static const String insertJobInfo = '''
  INSERT OR IGNORE INTO JOB_INFO(
      CMPY_ID
    , CNTR_ID
    , OPRN_DT    
    , TNNO
    , WO_NO
    , JOB_NO
    , RSDC_NO
    , CLL_NO
    , LOC
    , PRD_CD	
    , PRD_LOT_NO
    , PRD_NM
    , PRD_BRCD
    , DRC_QTY
    , PIKG_QTY
    , OOS_QTY
    , FCLTS_ID
    , JOB_STAT
    , USER_ID
  ) VALUES (
      ?
    , ?
    , ?
    , ?
    , ?
    , ?
    , ?
    , ?
    , ?	
    , ?
    , ?
    , ?
    , ?
    , ?
    , ?
    , ?
    , ?
    , '10'
    , ?
  )
  ''';

  static const String selectUploadList = '''
  SELECT T1.USER_ID, T1.OPRN_DT, T1.TNNO, T1.WO_NO, T1.JOB_NO, T1.LOC, T1.PRD_CD, T1.PRD_LOT_NO, T1.PIKG_QTY
    FROM JOB_INFO T1
   WHERE T1.UPLOAD_YN = 'P'
  ''';

  static const String changeStatusUploadList = '''
  UPDATE JOB_INFO
     SET UPLOAD_YN = ?
   WHERE UPLOAD_YN = ?
     AND JOB_STAT = '20'
  ''';

  static const String selectNotUploadedCount = '''
  SELECT COUNT(1) AS ALL_COUNT
	     , COUNT(CASE WHEN UPLOAD_YN != 'Y' THEN 1 ELSE NULL END) AS NOT_UP_COUNT
    FROM JOB_INFO
  ''';

  static const String selectAllJobInfo = '''
  SELECT *
    FROM JOB_INFO
  ''';
}
