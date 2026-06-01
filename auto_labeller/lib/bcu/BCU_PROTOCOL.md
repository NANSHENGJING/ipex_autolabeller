# BCU Communication Protocol

This document describes the communication protocol used by the BCU (Branch Control Unit?) module (`lib/bcu`). The protocol extends the PI protocol by wrapping standard Picking Indicator commands with a BCU Header to address specific BCUs in a network.

## 1. Control Characters

| Name | Value | Description |
|---|---|---|
| STX | 0x02 | Start of Text |
| ETX | 0x03 | End of Text |
| ACK | 0x06 | Acknowledge |
| NAK | 0x15 | Negative Acknowledge |

## 2. Packet Structure

### Request Packet (PC -> BCU -> Indicator)

The structure differs slightly based on the Command Type.

#### Type 1 & 2 (Commands with Data: F, V, S, W, w, X...)

Format: `[STX][BCUID][BCUCMD][ID][CMD][DATA][ETX][CRC]`

| Field | Size | Description |
|---|---|---|
| STX | 1 Byte | `0x02` |
| BCUID | 2 Bytes | BCU ID (00 ~ FF), Hex String (e.g., ID 1 -> "01") |
| BCUCMD | 1 Byte | BCU Command Char: fixed to `'P'` (0x50) |
| ID | 2 Bytes | Indicator ID (00 ~ FF), Hex String |
| CMD | 1 Byte | Control Command Char (e.g., 'F', 'S') |
| DATA | Variable | Command parameters (See Command Types) |
| ETX | 1 Byte | `0x03` |
| CRC | 2 Bytes | CRC16-CCITT of bytes from STX to ETX (inclusive). High Byte first. |

#### Type 3 (Commands without Data: Q, R, E...)

Format: `[STX][BCUID][CMD][ID][ETX][CRC]`

| Field | Size | Description |
|---|---|---|
| STX | 1 Byte | `0x02` |
| BCUID | 2 Bytes | BCU ID (00 ~ FF), Hex String |
| CMD | 1 Byte | Control Command Char (e.g., 'Q', 'E') |
| ID | 2 Bytes | Indicator ID (00 ~ FF), Hex String |
| ETX | 1 Byte | `0x03` |
| CRC | 2 Bytes | CRC16-CCITT of bytes from STX to ETX (inclusive). High Byte first. |

### Response Packet

Format: `[ACK][BCUID][PIID]` (Simple ACK) or `[STX][BCUID][PIID][CMD]...` (Data Response)

*Note: BCU inserts its ID and the PI ID into the response packets.*

#### ACK / NAK Response
Format: `[ACK|NAK][BCUID][PIID]`
- **Size**: 5 Bytes (`1 + 2 + 2`)
- **BCUID**: 2 Bytes (Hex)
- **PIID**: 2 Bytes (Hex)

#### Data Response (Read / Query)
Format: `[STX][BCUID][PIID][CMD][DATA][ETX][CRC]`
- **Structure**: Similar to Request Type 1/2/3 but direction is reversed.
- **BCUID**: 2 Bytes (Hex) inserted after STX.
- **PIID**: 2 Bytes (Hex) inserted after BCUID.
- **Followed by**: Standard PI response content (CMD, Data, etc).

## 3. Command Types (Indicator)

### Type 1: Standard Control
**Commands:** `F` (Fill), `V` (Void), `S` (Stock)
- **Data:** `[SHELF_1][QTY_0][ATTR][DSP_DATA(6)]`

### Type 2: Extended Control
**Commands:** `W`, `w`, `X`
- **Data:** `[SHELF_1][LEN_HEX][ATTR][DSP_DATA(Variable)]`

### Type 3: Query / Control
**Commands:** `Q` (Query), `R` (Read), `E` (End/Off)
- **Data:** None.

## 4. CRC Algorithm

- **Polynomial:** `0x1021` (CCITT-16)
- **Calculation:** Across all bytes from STX to ETX.
- **Order:** Big Endian.

## 5. Code Reference
- Protocol Logic: `lib/bcu/services/bcu/protocol/bcu_protocol.dart`
- Command Enums: `lib/bcu/models/bcu_model.dart`
