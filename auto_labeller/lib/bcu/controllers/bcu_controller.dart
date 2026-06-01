import '../models/bcu_model.dart';
import '../services/bcu/bcu_service.dart';

class BcuController {
  final BcuService _service;

  // Default Target BCU ID (Optional convenience)
  int defaultBcuId = 1;

  BcuController(this._service);

  /// BCU Indicator 점등
  Future<bool> indicatorOn({
    required int bcuId,
    required int piId,
    required BcuCommand command,
    bool lampFlash = false,
    bool lampGreen = true,
    bool lampRed = false,
    String data = "",
  }) async {
    // Attribute calculation (same as PI)
    // 0x40 (Base) | Flash(0x04) | Green(0x02) | Red(0x01)
    int attribute =
        0x40 |
        (lampFlash ? 0x04 : 0x00) |
        (lampGreen ? 0x02 : 0x00) |
        (lampRed ? 0x01 : 0x00);

    BcuStatus? status = await _service.sendCommand(
      bcuId: bcuId,
      piId: piId,
      command: command,
      attribute: attribute,
      data: data,
    );

    return status != null;
  }

  Future<bool> indicatorOff({required int bcuId, required int piId}) async {
    BcuStatus? status = await _service.sendCommand(
      bcuId: bcuId,
      piId: piId,
      command: BcuCommand.e,
    );
    return status != null;
  }

  // defaultBcuId를 사용하는 간편 점등 메서드
  Future<bool> simpleOn(int piId, String data) async {
    return indicatorOn(
      bcuId: defaultBcuId,
      piId: piId,
      command: BcuCommand.f,
      data: data,
    );
  }

  int classifyIndicatorNo = 1;

  Future<bool> indicatorIsEnd({required int bcuId, required int piId}) async {
    bool isEnd = false;
    BcuStatus? status;

    try {
      // 'Q' Command
      status = await _service.sendCommand(
        bcuId: bcuId,
        piId: piId,
        command: BcuCommand.q,
      );

      if (status != null) {
        isEnd = status.isEnd || status.isSensorDetection;

        if (isEnd) {
          String data = status.data;
        }
      } else {
        // 통신 실패 (null 리턴)
        throw Exception('communication error in indicatorIsEnd');
      }
    } catch (e) {
      throw Exception(e);
    }

    return isEnd;
  }

  Future<String> indicatorData({required int bcuId, required int piId}) async {
    String data = "";
    BcuStatus? status;

    // 'R' Command
    status = await _service.sendCommand(
      bcuId: bcuId,
      piId: piId,
      command: BcuCommand.r,
    );

    if (status != null) {
      data = status.isEnd && status.data.isEmpty ? "" : status.data;
    }

    return data;
  }

  Future<bool> classifyIndicatorOn({
    int? bcuId,
    required BcuCommand command,
    bool lampFlash = false,
    bool lampGreen = true,
    bool lampRed = false,
    String data = "",
  }) async {
    if (classifyIndicatorNo > -1) {
      return await indicatorOn(
        bcuId: bcuId ?? defaultBcuId,
        piId: classifyIndicatorNo,
        command: command,
        lampFlash: lampFlash,
        lampGreen: lampGreen,
        lampRed: lampRed,
        data: data,
      );
    } else {
      return false;
    }
  }

  Future<bool> classifyIndicatorOff({int? bcuId}) async {
    if (classifyIndicatorNo > -1) {
      return await indicatorOff(
        bcuId: bcuId ?? defaultBcuId,
        piId: classifyIndicatorNo,
      );
    } else {
      return false;
    }
  }

  Future<bool> classifyIndicatorIsEnd({int? bcuId}) async {
    if (classifyIndicatorNo > -1) {
      return await indicatorIsEnd(
        bcuId: bcuId ?? defaultBcuId,
        piId: classifyIndicatorNo,
      );
    } else {
      return false;
    }
  }
}
