# Picking Indicator (PI) Communication Protocol

This document describes the communication protocol used by the Picking Indicator module (`lib/pi`). The protocol is based on ASCII commands with a STX/ETX frame and CRC16-CCITT checksum.

## 1. Control Characters

| Name | Value | Description |
|Data | Hex | |
|---|---|---|
| STX | 0x02 | Start of Text |
| ETX | 0x03 | End of Text |
| ACK | 0x06 | Acknowledge (Success) |
| NAK | 0x15 | Negative Acknowledge (Failure) |

## 2. Packet Structure

### Request Packet (PC -> Indicator)

Format: `[STX][ID][CMD][DATA][ETX][CRC]`

| Field | Size | Description |
|---|---|---|
| STX | 1 Byte | `0x02` |
| ID | 2 Bytes | Indicator ID (00 ~ FF), Hex String (e.g., ID 1 -> "01", ID 255 -> "FF") |
| CMD | 1 Byte | Command Char (e.g., 'F', 'V', 'S'...) |
| DATA | Variable | Command parameters (See Command Types below) |
| ETX | 1 Byte | `0x03` |
| CRC | 2 Bytes | CRC16-CCITT of bytes from STX to ETX (inclusive). High Byte first. |

### ACK Response (Indicator -> PC)

Format: `[ACK][ID]`

- Used as a simple acknowledgement for most commands.
- `[ID]`: The ID of the responding indicator (2 Bytes Hex String).

## 3. Command Types

### Type 1: Standard Control (Fixed Data Length)
**Commands:** `F` (Fill?), `V`, `S`

- **Data Structure:** `[SHELF_NO][QTY_RANGE][ATTR][DSP_DATA]`
  - `SHELF_NO`: 1 Byte (Fixed '1')
  - `QTY_RANGE`: 1 Byte (Fixed '0')
  - `ATTR`: 1 Byte (Attribute/Color/Blink code)
  - `DSP_DATA`: 6 Bytes (Display Text, padded with spaces left-aligned)

### Type 2: Extended Control (Variable Data Length)
**Commands:** `W` (Write Upper), `w` (Write Lower), `X`

- **Data Structure:** `[SHELF_NO][LEN][ATTR][DSP_DATA]`
  - `SHELF_NO`: 1 Byte (Fixed '1')
  - `LEN`: 1 Byte (Hex Character indicating data length, e.g., 'C' for 12)
  - `ATTR`: 1 Byte
  - `DSP_DATA`: Variable Length (Max 12 bytes usually)

### Type 3: Query / Control (No Payload)
**Commands:** `Q` (Status Query), `R` (Read?), `E` (End?)

- **Data Structure:** None. The packet is `[STX][ID][CMD][ETX][CRC]`.

## 4. Responses

### Status Query Response ('q' command)
Format: `[STX][ID]['q'][STATE][ETX][CRC]`

- `STATE`:
  - `'A'` (0x41): Job Complete / End Button Pressed.
  - `` ` `` (0x60): Sensor Detection / Waiting.

### Read Response ('r' command)
Format: `[STX][ID]['r'][SUB_CMD]...`

- Can contain display data (`[1][1][DATA...]`) or status (`[0]`).

## 5. CRC Algorithm

- **Polynomial:** `0x1021` (CCITT-16)
- **Initial Value:** `0x0000`
- **Calculation:** Calculated over all bytes including STX and ETX.
- **Order:** Big Endian (High byte sent first).

## 6. Code Reference
- Protocol Logic: `lib/pi/services/picking_indicator/protocol/picking_indicator_protocol.dart`
- Command Enums: `lib/pi/models/picking_indicator_model.dart`
