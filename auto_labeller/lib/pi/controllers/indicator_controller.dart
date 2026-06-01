import '../models/picking_indicator_model.dart';
import '../services/picking_indicator/picking_indicator_service.dart';
// import '../util/logger.dart';

class IndicatorController {
  final PickingIndicatorService _service;
  int classifyIndicatorNo = 1;

  IndicatorController(this._service);

  /// PI 점등
  Future<bool> indicatorOn(
    int indicatorId,
    int command,
    bool lampFlash,
    bool lampGreen,
    bool lampRed,
    String indicatorData,
  ) async {
    // Command int -> Enum 변환
    final piCommand = PiCommand.fromValue(command);
    if (piCommand == null) return false;

    // Attribute 계산 (기존 로직 유지)
    // 0x40 (기본?) | Flash(0x04) | Green(0x02) | Red(0x01)
    int attribute =
        0x40 |
        (lampFlash ? 0x04 : 0x00) |
        (lampGreen ? 0x02 : 0x00) |
        (lampRed ? 0x01 : 0x00);

    PickingIndicatorStatus? status = await _service.sendCommand(
      piId: indicatorId,
      command: piCommand,
      attribute: attribute,
      data: indicatorData,
    );

    return status != null &&
        (status.isEnd || true); // 성공 여부 판단. sendCommand는 성공 시 Status 반환.
  }

  Future<bool> indicatorOnSimple(
    int indicatorId,
    int command,
    bool lampFlash,
    bool lampGreen,
    bool lampRed,
  ) async {
    return await indicatorOn(
      indicatorId,
      command,
      lampFlash,
      lampGreen,
      lampRed,
      "",
    );
  }

  Future<bool> indicatorOff(int indicatorId) async {
    PickingIndicatorStatus? status = await _service.sendCommand(
      piId: indicatorId,
      command: PiCommand.e, // 'E'
    );
    return status != null;
  }

  Future<bool> indicatorIsEnd(int indicatorId) async {
    bool isEnd = false;
    PickingIndicatorStatus? status;

    try {
      // 'Q' Command
      status = await _service.sendCommand(
        piId: indicatorId,
        command: PiCommand.q,
      );

      if (status != null) {
        isEnd = status.isEnd || status.isSensorDetection;
      } else {
        // 통신 실패 (null 리턴)
        throw Exception('communication error in indicatorIsEnd');
      }
    } catch (e) {
      throw Exception(e);
    }

    return isEnd;
  }

  Future<String> indicatorData(int indicatorId) async {
    String data = "";
    PickingIndicatorStatus? status;

    // 'R' Command
    status = await _service.sendCommand(
      piId: indicatorId,
      command: PiCommand.r,
    );

    if (status != null) {
      data = status.isEnd && status.data.isEmpty ? "" : status.data;
    }

    return data;
  }

  Future<bool> classifyIndicatorOn(
    int command,
    bool lampFlash,
    bool lampGreen,
    bool lampRed,
    String indicatorData,
  ) async {
    if (classifyIndicatorNo > -1) {
      return await indicatorOn(
        classifyIndicatorNo,
        command,
        lampFlash,
        lampGreen,
        lampRed,
        indicatorData,
      );
    } else {
      return false;
    }
  }

  Future<bool> classifyIndicatorOff() async {
    if (classifyIndicatorNo > -1) {
      return await indicatorOff(classifyIndicatorNo);
    } else {
      return false;
    }
  }

  Future<bool> classifyIndicatorIsEnd() async {
    if (classifyIndicatorNo > -1) {
      return await indicatorIsEnd(classifyIndicatorNo);
    } else {
      return false;
    }
  }
}
