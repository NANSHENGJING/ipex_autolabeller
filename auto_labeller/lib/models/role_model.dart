class RoleModel {
  /// 서버 응답 Map → 모델 변환
  factory RoleModel.fromMap(Map<String, dynamic> map) => RoleModel(
    rowSeq: int.tryParse(map['ROW_SEQ']?.toString() ?? '') ?? 0,
    roleId: map['ROLE_ID']?.toString() ?? '',
    roleNm: map['ROLE_NM']?.toString() ?? '',
    useYn: map['USE_YN']?.toString() ?? '',
    rmks: map['RMKS']?.toString() ?? '',
    regUserId: map['REG_USER_ID']?.toString() ?? '',
    regUserNm: map['REG_USER_NM']?.toString() ?? '',
    regDttm: map['REG_DTTM']?.toString() ?? '',
    regTm2: map['REG_TM2']?.toString() ?? '',
    uptUserId: map['UPT_USER_ID']?.toString() ?? '',
    uptUserNm: map['UPT_USER_NM']?.toString() ?? '',
    uptDttm: map['UPT_DTTM']?.toString() ?? '',
    uptTm2: map['UPT_TM2']?.toString() ?? '',
  );

  RoleModel({
    required this.rowSeq,
    required this.roleId,
    required this.roleNm,
    required this.useYn,
    required this.rmks,
    required this.regUserId,
    required this.regUserNm,
    required this.regDttm,
    required this.regTm2,
    required this.uptUserId,
    required this.uptUserNm,
    required this.uptDttm,
    required this.uptTm2,
  });

  int rowSeq;
  String roleId;
  String roleNm;
  String useYn;
  String rmks;
  String regUserId;
  String regUserNm;
  String regDttm;
  String regTm2;
  String uptUserId;
  String uptUserNm;
  String uptDttm;
  String uptTm2;
}
