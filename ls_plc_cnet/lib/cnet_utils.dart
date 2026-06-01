import 'dart:convert';

class CnetUtils {
  static const int ENQ = 0x05;
  static const int ACK = 0x06;
  static const int NAK = 0x15;
  static const int EOT = 0x04;
  static const int ETX = 0x03;

  /// Calculates BCC (Block Check Character)
  /// Sum of bytes from Header (excluding ENQ if following strict spec, but logic below sums body).
  /// Standard XGT Cnet: Sum of bytes from Station No to Tail (ETX/EOT).
  /// Note: The provided reference DOC says "Sum of ASCII values from the character next to ENQ to ETX".
  /// But `ls_cnet_protocol.dart` included ENQ.
  /// Let's follow the DOC reference: `isValidFrame` logic sums from buffer[0] (which is ENQ) if passed full frame?
  /// Wait, DOC `isValidFrame` calls `calculateBCC(buffer.sublist(0, eotIndex + 1))`.
  /// And `isValidFrame` checks `buffer.first == ENQ`.
  /// So it sums INCLUDING ENQ.
  /// Result is converted to 2-byte ASCII Hex.
  static String calculateBCC(List<int> frameBody) {
    int sum = 0;
    for (var b in frameBody) {
      sum += b;
    }
    // Lower 8 bits
    int lower8 = sum & 0xFF;
    // Convert to Hex Uppercase, pad left 2
    return lower8.toRadixString(16).toUpperCase().padLeft(2, '0');
  }

  /// Helper to convert string to bytes
  static List<int> toBytes(String s) => ascii.encode(s);

  /// Helper to check if a frame is complete and valid
  /// Handles both Request (Ends in EOT) and Response (Ends in ETX).
  static bool isValidFrame(List<int> buffer) {
    if (buffer.isEmpty) return false;

    // Client Response usually starts with ACK(0x06) or NAK(0x15).
    // Client Request starts with ENQ(0x05).
    // We should be flexible.
    int first = buffer.first;
    if (first != ENQ && first != ACK && first != NAK) return false;

    // Find Tail
    // NAK response? might differ.
    // ACK response: ... ETX BCC
    // Request: ... EOT BCC

    int tailIndex = -1;
    // Try finding ETX first (Response)
    int etxIndex = buffer.indexOf(ETX);
    if (etxIndex != -1) {
      tailIndex = etxIndex;
    } else {
      // Try finding EOT (Request or partial)
      int eotIndex = buffer.indexOf(EOT);
      if (eotIndex != -1) {
        tailIndex = eotIndex;
      }
    }

    if (tailIndex == -1) return false;

    // Check total length: Tail index + 1 (tail itself) + 2 (BCC)
    if (buffer.length < tailIndex + 3) return false;

    // Validate BCC
    // Body is from buffer[0] to buffer[tailIndex] (inclusive of Tail)
    List<int> body = buffer.sublist(0, tailIndex + 1);
    String calcBcc = calculateBCC(body);

    String receivedBcc = String.fromCharCodes(
      buffer.sublist(tailIndex + 1, tailIndex + 3),
    );

    return calcBcc == receivedBcc;
  }

  /// Extracts the payload from a Response (ACK frame)
  /// Structure: ACK + Station + Cmd + Type + ... + ETX + BCC
  /// Returns content between Type and ETX?
  /// Or returns the whole body excluding Header/Tail?
  static List<int> extractBody(List<int> buffer) {
    int tailIndex = -1;
    if (buffer.contains(ETX))
      tailIndex = buffer.indexOf(ETX);
    else if (buffer.contains(EOT))
      tailIndex = buffer.indexOf(EOT);

    if (tailIndex == -1) return [];

    // buffer[0] is Header (ACK/ENQ)
    // Return buffer[1...tailIndex-1] (between Header and Tail)
    if (tailIndex < 2) return [];
    return buffer.sublist(1, tailIndex);
  }
}
