# Solidity Storage & EVM Internals

---

## Storage Slots (EVM Level)

```
Storage Slot 0  → [ 32 bytes ]
Storage Slot 1  → [ 32 bytes ]
Storage Slot 2  → [ 32 bytes ]
Storage Slot 3  → [ 32 bytes ]
...
```

These are called **Storage Slots**.

At EVM level:

```
storage[uint256] → bytes32
```

* Key   → `slot_index`
* Value → `32 bytes (256 bits)`

---

## Basic Variable Allocation

```solidity
uint256 a;
uint256 b;
```

Solidity decides:

```
a → slot 0
b → slot 1
```

* Variables are stored in **order of declaration**
* Each `uint256` fits exactly in **one full slot**

---

## Storage Packing

```solidity
contract Packed {
    uint128 a;
    uint128 b;
}
```

* `uint128 = 16 bytes`
* `128 / 8 = 16 bytes`

```
Slot 0 →
[ a (16 bytes) | b (16 bytes) ]
```

Solidity packs smaller variables together to save gas.
This is called **Storage Packing**.

---

## Order Matters (Packing Rules)

```solidity
uint128 a;
uint256 b;
uint128 c;
```

Layout:

```
Slot 0 → a (16 bytes) + unused (16 bytes)
Slot 1 → b (32 bytes)
Slot 2 → c (16 bytes) + unused (16 bytes)
```

* Once Solidity **breaks packing**, it **never goes back**
* Full-slot types force a fresh slot

---

## Data Type Storage Summary

| Type                      | How it’s stored               |
| ------------------------- | ----------------------------- |
| `uint`, `bool`, `address` | Directly in slots             |
| `struct`                  | Flattened like variables      |
| `array`                   | Length + hashed data location |
| `mapping`                 | Fully hash-based storage      |

---

## Storage Allocation Rules

1. Sequential allocation
2. Slot size = **32 bytes**

| Type    | Size     |
| ------- | -------- |
| uint256 | 32 bytes |
| uint128 | 16 bytes |
| uint64  | 8 bytes  |
| uint32  | 4 bytes  |
| bool    | 1 byte   |
| address | 20 bytes |

3. Packing only happens **inside one slot**
4. Packing breaks permanently once a full-slot type appears
5. `bool` is **not free** (1 byte)

---

## Struct Storage Layout

```solidity
struct S {
    uint128 a;
    uint128 b;
    uint256 c;
}

S s;
```

Layout:

```
slot 0 → s.a + s.b
slot 1 → s.c
```

Structs are flattened exactly like variables.

---

## Static Arrays

```solidity
uint256[3] arr;
```

```
slot 0 → arr[0]
slot 1 → arr[1]
slot 2 → arr[2]
```

```solidity
uint128[2] arr;
```

```
slot 0 → arr[0] + arr[1]
```

---

## Dynamic Arrays

```solidity
uint256[] arr;
```

Two-step rule:

```
slot p → array length
data starts at keccak256(p)
```

Example:

```
slot 0 → length
slot keccak256(0)     → arr[0]
slot keccak256(0) + 1 → arr[1]
```

Hashing guarantees:

* Unique storage region
* Deterministic addressing

---

## Mappings

```solidity
mapping(address => uint256) balances;
```

* Declared at slot `p`
* Slot `p` stores **nothing**

Storage formula:

```
keccak256(abi.encode(key, p))
```

---

## What Is Actually Stored

Only **raw values** are stored.

| Item          | Stored? |
| ------------- | ------- |
| Variable name | No      |
| Variable type | No      |
| Visibility    | No      |
| Value         | Yes     |

---

## Compile-Time Responsibilities

```solidity
uint256 count;
```

Compiler:

1. Assigns `count → slot 0`
2. Generates bytecode using:

   * `SLOAD(0)`
   * `SSTORE(0, value)`

After deployment, **only slots exist**.

---

## Solidity Compiler Phases (Storage Relevant)

### 1. Parsing & AST

* Tokenization
* AST generation
* Symbol table creation

```
a → StateVariableSymbol
b → StateVariableSymbol
```

### 2. Semantic Analysis (Storage Allocation)

```
current_slot   = 0
current_offset = 0
```

Allocation algorithm:

```
if current_offset + var_size <= 32:
    pack in current slot
else:
    move to next slot
```

---

## Slot Byte Representation

```
| byte31 | byte30 | ... | byte1 | byte0 |
   MSB                          LSB
```

* Offset `0` starts from **rightmost byte**
* Offsets increase **right → left**

Example:

```
| b (16 bytes) | a (16 bytes) |
```

---

## Why Solidity Uses Right → Left

* One slot = 256-bit unsigned integer
* EVM operates using:

  * `SHL` (left shift)
  * `SHR` (right shift)

Right side = smaller power
Left side = larger power

---

## Bit & Shift Example

```
5 = 00000101
5 << 1 = 00001010
5 << 2 = 00010100
```

* Left shift = multiply by powers of 2
* Bits move left, zeros appended on right

---

## Packing via Shifts

```solidity
uint128 a; // offset 0
uint128 b; // offset 16
```

```
a = 5 << (0 × 8)
b = 5 << (16 × 8)
```

---

## Dynamic Array Storage Internals

```solidity
uint256[] arr;
```

* `arr.length` → slot `p`
* `arr[i]` → `keccak256(p) + i`

```
SSTORE(keccak256(p) + i, value)
```

---

## How EVM Fetches Data

* EVM **does not search**
* Hashing is deterministic
* Slot is directly computed

---

## Mapping Storage Internals

```solidity
mapping(address => uint256) balance;
```

Steps:

1. Key padded to 32 bytes
2. Slot padded to 32 bytes
3. `abi.encode(key, p)`
4. `keccak256(key || p)`
5. `SSTORE(hash, value)`

---

## Bits, Bytes & Hex

* 1 byte = 8 bits
* 1 hex digit = 4 bits
* 2 hex digits = 1 byte

```
1 slot = 256 bits
        = 32 bytes
        = 64 hex characters
```

Example:

```
0x000...0005  → value = 5
```

---

## Solidity Types & Sizes

| Type    | Size     |
| ------- | -------- |
| bool    | 1 byte   |
| uint8   | 1 byte   |
| uint16  | 2 bytes  |
| uint32  | 4 bytes  |
| uint64  | 8 bytes  |
| uint128 | 16 bytes |
| uint256 | 32 bytes |
| address | 20 bytes |

---

## EVM Model

* Stack (temporary)
* Memory (temporary)
* Storage (persistent)

Stack:

* Max 1024 items
* Each item = 256 bits

---

## Core EVM Opcodes

### PUSH

```
PUSH1 0x05
PUSH1 0x03
```

### SLOAD

* Pops slot number
* Pushes stored value

### SSTORE

* Pops slot and value
* Writes to storage

---

## Solidity Bytecode Types

1. Creation Bytecode
2. Runtime Bytecode

Flow:

```
Source
 → Creation Bytecode
 → Constructor Execution
 → Runtime Bytecode
 → Stored on Chain
```

* Creation bytecode is **not stored**
* Runtime bytecode is stored
* Constructor modifies runtime bytecode for immutables

---

## Key Rule

Slot numbers are decided **at compile time**, not runtime.

EVM sees:

```
storage[slot] = 256-bit integer
```

Masking, shifting, and packing are **compiler responsibilities**.

---

## How to Inspect Storage Layout

```
solc --storage-layout Contract.sol
```

---
