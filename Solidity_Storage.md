# Solidity Storage 

Storage Slot 0  → [ 32 bytes ]
Storage Slot 1  → [ 32 bytes ]
Storage Slot 2  → [ 32 bytes ]
Storage Slot 3  → [ 32 bytes ]
...
These are called Storage Slots 

uint256 a;
uint256 b;
Solidity decides 
a → slot 0
b → slot 1
* Variables are stored in order of declaration

Each uint256 fits exactly in 32 bytes, so each gets one full slot.

contract Packed {
    uint128 a;
    uint128 b;
}
uint128 = 16 bytes -> as 128/8 = 16 bytes as 1byte = 8bits
Slot 0 →
[ a (16 bytes) | b (16 bytes) ]
Solidity packs small variables together to save gas : this is called Storage Packing

## Order matters
uint128 a;
uint256 b;
uint128 c;

Layout 
Slot 0 → a (16 bytes) + unused (16 bytes)
Slot 1 → b (32 bytes) :uint256 starts with fresh slot 
Slot 2 → c (16 bytes) + unused (16 bytes)

* Once Solidity “breaks” packing, it does NOT go back.

## Arrays, mappings, structs

| Type                      | How it’s stored                                  |
| ------------------------- | ------------------------------------------------ |
| `uint`, `bool`, `address` | Directly in slots                                |
| `struct`                  | Fields laid out like variables                   |
| `array`                   | Length in one slot, data elsewhere               |
| `mapping`                 | Nothing stored directly, values computed by hash |

* Mappings and dynamic arrays use hashing to decide storage location



## Storage Slots 
At EVM level : key → value storage
key = slot_index
value = 32 bytes (256 bits)
storage[uint256] → bytes32

Rules in Storage Allocation : 

1) Sequential allocation
2) Slot size = 32 bytes

| Type      | Size     |
| --------- | -------- |
| `uint256` | 32 bytes |
| `uint128` | 16 bytes |
| `uint64`  | 8 bytes  |
| `uint32`  | 4 bytes  |
| `bool`    | 1 byte   |
| `address` | 20 bytes |

3) Packing happens only inside a single slot
4) Packing breaks permanently once a full-slot type appears
    Solidity never backtracks to pack earlier unused bytes.

5) bool is NOT free : bool takes 1 byte 

## STRUCT STORAGE LAYOUT

* Structs are flattened : they are laid out exactly like variables in order 

struct S {
    uint128 a;
    uint128 b;
    uint256 c;
}

S s;
Layout : 
slot 0 → s.a + s.b
slot 1 → s.c


## STATIC ARRAYS

uint256[3] arr;
slot 0 → arr[0]
slot 1 → arr[1]
slot 2 → arr[2]

uint128[2] arr;
slot 0 → arr[0] + arr[1]


## DYNAMIC ARRAYS

uint256[] arr;
declared a dynamic array , now layout will follow 2 step rule
-> Slot p → array length
-> Data starts at: keccak256(p)

uint256[] arr; // declared first
slot 0 → length
slot keccak256(0) → arr[0]
slot keccak256(0) + 1 → arr[1]

Why we do hashing here ? 
Ans : Because arrays can grow infinitely and must not collide with other variables.

* Hashing guarantees:
    -> Unique storage region
    -> Deterministic addressing


## MAPPINGS

Mapping stores NOTHING at its declared slot
-> mapping(address => uint256) balances;
        ->Declared at slot p
        ->Slot p is unused

Every value is stored at: keccak256(abi.encode(key, p))


## WHAT ACTUALLY GETS STORED IN STORAGE SLOTS?
Only raw values are stored.
Variable names, types, and visibility do NOT exist at runtime.

At runtime evm storage is like this : slot (uint256) → bytes32 value

| Thing                     | Stored in storage? |
| ------------------------- | ------------------ |
| Variable name (`count`)   |   No               |
| Variable type (`uint256`) |   No               |
| Visibility (`public`)     |   No               |
| Value (`42`)              |   Yes              |


## What Solidity does at compile time
uint256 count;
1) Assigns count → slot 0
2) Generates bytecode that:
        Reads from SLOAD(0)
        Writes to SSTORE(0, value)

After deployment, only slot 0 exists.

## HOW YOU CAN SEE THIS YOURSELF , solidity layout table 
solc --storage-layout Contract.sol


## How solidity compiler does this things 

1) Parsing and AST
        -> Tokenization : The compiler first converts characters into tokens:
        -> Parsing → Abstract Syntax Tree (AST) : Tokens are transformed into an AST, a tree that represents structure.
        ContractDefinition
 ├── name: C
 ├── StateVariableDeclaration
 │    ├── name: a
 │    ├── type: uint128
 │    └── visibility: internal (default)
 └── StateVariableDeclaration
      ├── name: b
      ├── type: uint128
      └── visibility: internal

        -> Symbol table creation : for name resolution and type checking 
        a → StateVariableSymbol
        b → StateVariableSymbol

2) SEMANTIC ANALYSIS — STORAGE ALLOCATION BEGINS HERE
       a) The compiler creates a “storage cursor”
       current_slot = 0
       current_offset = 0   // in bytes (0–31)

       b) Variable allocation algorithm
            variable packing rules are applied 
        
       c) Fit test
       if current_offset + var_size <= 32:
            pack in current slot
       else:
             move to next slot
 
        
## How a storage slot is represented
->| byte 31 | byte 30 | ... | byte 1 | byte 0 |
    byte 0 = least significant byte (LSB) → RIGHT side
    byte 31 = most significant byte (MSB) → LEFT side

    When Solidity says:
    offset = 0 bytes
    it means  : Start at the rightmost byte of the slot.

    offset = 16 bytes
    Start 16 bytes to the left of the rightmost byte.

offsets increase right → left, not left → right.

-> packing example (uint128 + uint128)
        uint128 a;
        uint128 b;

-> Layout in slot 0:
|   b (16 bytes)   |   a (16 bytes)   |
MSB                                   LSB


## Why Solidity chose RIGHT → LEFT

-> one slot  = 256 bits unsigned integer 
| byte31 | byte30 | ... | byte2 | byte1 | byte0 |
   MSB                                     LSB
   LEFT                                   RIGHT

This is how numbers work in EVM.

Now evm shift instructions  : they are fundamental reason why right to left 
EVM HAS TWO MAJOR INSTRUCTIONS  : SHL AND SHR 
| Instruction | Meaning                           |
| ----------- | --------------------------------- |
| `SHL`       | Shift bits **LEFT** (toward MSB)  |
| `SHR`       | Shift bits **RIGHT** (toward LSB) |


LETS SAY Solidity slot = one dabbaa 
ye dabba right se bharna shuru hota hai 
But WHY !!??
Ans : 123
3 = sabse chota value
1 = sabse badi value

That means : left -> big value and right most  :small value 
Same thing happens with computer 
| ?????? ?????? ?????? ?????? |
Right side mai sabse choti value and left side mai sabse small value 

By eg : uint128 a;
        uint128 b;
| b (16 bytes) | a (16 bytes) |
LEFT                         RIGHT
Right -> Left filling 
Computer value ko jagah pe rakhne ke liye SHIFT karta hai.

5 = decimal
5 = binary = 00000101
(1 × 2⁰) + (0 × 2¹) + (1 × 2²)
Right side : small power 
Left side  : big power 

00000101  ← 1 byte
00000101 00000000
2 bytes  = 16 bits 

What does left shift do  : evm 

5 << 1  = 10 -> 5*2 
5 << 2  = 20 -> 10*2
5 << 3  = 40 -> 20*2
Number ko 2 ki power se multiply karna

in binary 
5        = 00000101
5 << 1   = 00001010
5 << 2   = 00010100

bits move left and in right side we append 0 

in slots in bits way we store thing , bytes are just for understanding 

One slot 
| byte31 | byte30 | ... | byte1 | byte0 |
LEFT                                RIGHT

How do we add 5 in a slot ? 
Ans : 
uint128 a;
a = 5;
a ka offset = 0 bytes

Compiler steps : 
value = 5
shift = offset * 8 = 0
final = 5 << 0
000...0000000101
Right side 

AB ek our 5 KO LEFT SIDE ME RAKHNA HO TOH? lets say b = 5 also 
uint128 b; // offset = 16 bytes
Offset = 16 bytes
1 byte = 8 bits
shift = 16 × 8 = 128 bits
5 << 128  : 5 left shift by 128 

## How are dynamic arrays stored ?? 
Ans : EVM ko ye bhi nahi pata ki “array” kya hota hai

EVM only knows  : SLOAD(slot) and SSTORE(slot, value) : the two opcodes (operations which evm performs)

EVM doesnt know any array mappping , struct etc. 

* So basically solidity has some rules defined 
    Agar koi variable dynamic array hai
    aur wo slot p pe declared hai
    toh:

    slot p → length

    data starts at → keccak256(p)

    this is predifned rule 

* Eg : what actually happens 
uint256[] arr;
Now at compile time : arr declared at slot 0
so arr.length -> slot 0 
arr[i] : lets say arr[0] or arr[1] -> keccak256(0) + i
so arr[0] at -> keccak256(0) + 0 , arr[1] at -> keccak256(0) + 1

basic formula  = keccak(p) + i; , here p is the slot where arr.length is stored


so when we write arr[2] = 30;
Internally : 
p = 0
base = keccak256(p)
slot = base + 2
SSTORE(slot, 30)

## How does evm fetches the array data !?
Ans : EVM does not search like this 
slot 0 dekha ❌
slot 1 dekha ❌
slot 2 dekha ❌
...
slot H mila ✅

since hashing is deterministic it just calculates , we dont search 

## How does mapping gets stored !?
Ans : Nothing is calculated directlty in mapping

contract Test {
    mapping(address => uint256) balance;
}
balance → slot 0 this whole mapping seed takes 32 bytes 
slot 0 is basically base , there will be not value there 
Mapping : Is key ke liye ek unique slot nikaal do

now here also slots are not fixed they are hashed by there key and the mapping declared slot 
* balance[key] ka slot = keccak256( abi.encode(key, p) )
here key is mapping key and 
p = mapping ka declared slot (yaha 0)

Eg :
address A = 0x1111111111111111111111111111111111111111;
balance[A] = 100;
* first key ko 32 bytes mai banao 
Address = 20 bytes
Solidity usko left-pad karke 32 bytes banata 
0x0000000000000000000000001111111111111111111111111111111111111111

* Slot number ko 32 bytes me banao
p = 0
→ 0x0000000000000000000000000000000000000000000000000000000000000000

* then merge both 
abi.encode(key, p)
| key (32 bytes) | p (32 bytes) |

total bytes  = 64 

* Then hash 
H = keccak256( key || p ) , concatenation 
H = 0x8a7f...42
THIS IS SLOT NUMBER

And at last store value  : SSTORE(H, 100)



## Conversion (bits | bytes | hex)
bit : 0/1 
byte : 1 byte = 8 bits 
8 bits  = 1 byte 

Why bytes required ?
Ans : Computer memory bytes me kaam karti hai:
        Addressing byte-wise hoti hai
        Storage slot = bytes ka group

* Decimal to binary 
Decimal: 5
binary  : 00000101

Binary representation is hard , thats why we write it in hex format !!!

| Hex digit | Binary |
| --------- | ------ |
| 0         | 0000   |
| 1         | 0001   |
| 5         | 0101   |
| A         | 1010   |
| F         | 1111   |

1 hex digit  = 4 bits 

* HEX → BYTES → BITS CONNECTION
1 hex digit = 4 bits
2 hex digits = 8 bits = 1 byte


## SOLIDITY / EVM RULE

Storage slot = 256 bits
256 bits ÷ 8 = 32 bytes
32 bytes × 2 hex digits = 64 hex digits
1 storage slot = 64 hex characters
0x0000000000000000000000000000000000000000000000000000000000000005
here count is 64 hex digit that is 32 bytes and 256 bits 
and the value is 5 

## SOLIDITY TYPES & SIZE

| Solidity type | Size     |
| ------------- | -------- |
| bool          | 1 byte   |
| uint8         | 1 byte   |
| uint16        | 2 bytes  |
| uint32        | 4 bytes  |
| uint64        | 8 bytes  |
| uint128       | 16 bytes |
| uint256       | 32 bytes |
| address       | 20 bytes |


## How evm reads bytecode !? 
Ans : slot numbers are not decided on run time , they are decided before only 

what is bytecode ? 
aNS : Bytecode = instructions ka sequence

* EVM MACHINE
EVM is stack based virtual machine 
it contains  : 
            1) stack (temp)
            2) Memory (temp)
            3) storage (permanent)

EVM storage is basically a key-value map 

## How does evm reads slots !??
Ans : EVM slot ko bytes / bits me nahi padhti
EVM slot ko ek single 256-bit NUMBER ke roop me padhti hai

For evm : storage[0] = 0x0000...0005
This is just a integer

Mask
Shift
Packing
This all 3 are work of compilers 

## STACK AND EVM 

EVM : Max size = 1024 items , Only top access 
Stack items are always 256 bits

1) PUSH INSTRUCTION (STACK WRITE)
    PUSH1 0x05 : ADD 5 ON STACK 
    PUSH1 0x03 : ADD 3 ON STACK 

    [ 5 ]
    [ 3 ]   ← top

read - pop 
write - push 

->SLOAD (STORAGE → STACK)
    Stack se slot number uthao
    Storage se value padho
    Stack me daal do

eg  : PUSH1 0x00 : this is basically we are pushing 0 on stack 
      SLOAD
now sload do the work : pop slot 0  , read storage[0] , push the value
so basically this means sload gets slot number from stack 
if there is nothing on stack then error : stack underflow 
isliye sload akele likhna is illeagal  

-> SSTORE (STACK → STORAGE)

Stack se 2 values uthao
pehla = slot
doosra = value
storage[slot] = value


## solidity byteCode 

solidity creates 2 bytecode 
    Creational bytecode. (constructor ke liye)
    Runtime bytecode (jo chain pe store hota hai)

The Flow  : 
Solidity source
   ↓ compile
Creation bytecode  (with constructor)
   ↓ execute on EVM
Constructor runs
   ↓
Runtime bytecode is RETURNED
   ↓
Runtime bytecode is STORED on chain
Creation bytecode is not stored on chain , runtime is stored
creation bytecode generated runtime bytecode 

for immutables , special place is there in bytecode 

key point : Constructor runtime bytecode ko modify karta hai
phir modified bytecode ko RETURN karta hai

### Constructor Runtime behaviour 
Constructor argument x stack pe aata hai
WRITE x INTO immutable placeholder
this is bytecode memory modification 
thats how runtime bytecode is modified 

[ Creation Bytecode ]
        |
        | runs constructor
        ↓
[ Runtime Bytecode (with immutables filled) ]
        |
        ↓
Stored on blockchain


## How to read slots !?