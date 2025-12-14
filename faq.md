## What is solidity and why ?
Ans : Solidity is an object-oriented, high-level language for implementing smart contracts.
Solidity is a curly-bracket language designed to target the Ethereum Virtual Machine (EVM).
A curly bracket or curly brace language has syntax that defines a block as the statements between curly brackets, a.k.a. braces, {}.

Ethereum Needs a Language That Compiles to EVM Bytecode and Solidity’s purpose is to compile into EVM bytecode,
which all Ethereum nodes understand and execute deterministically. This cannot be done by just picking an arbitrary general-purpose language like JavaScript or Python unless that language is specifically compiled to run on the EVM.

The Ethereum Virtual Machine is deterministic, sandboxed, and stack-based, and it executes bytecode compiled from languages like Solidity or Vyper. Determinism is critical because all nodes must reach the same result for every contract execution to maintain consensus.



## Gas: The Anti-Spam Economic Layer
when you optimized that database query to save 50ms? Now you’re optimizing to save actual dollars.
Every operation in the EVM consumes gas: a unit measuring computational work.
You pay for gas in ETH (Ethereum’s native currency), and this serves multiple purposes:
        Prevents infinite loops: Can’t pay for infinite gas? Code stops executing
        Prioritizes transactions: Higher gas price = faster inclusion in blocks
        Rewards validators: They process your transactions and earn fees

Gas fees fluctuate based on network demand. During high congestion (like when everyone’s minting the latest NFT collection), fees can spike dramatically. As a developer, you’ll spend real time thinking about gas optimization, using uint256 instead of uint8 can actually save gas in some contexts. 

## Transactions: Immutable and Expensive
In your typical web app, a failed transaction might be annoying. In Ethereum, a failed transaction still costs gas. You paid for the computation even though it didn’t succeed.
Thats why here intead of try and catch block we write require bascically checking everything before executing

## Key differences from traditional programming
1) Storage vs Memory: Storage persists on the blockchain (expensive). Memory exists only during function execution (cheap). Choose wisely.
2) No Floating Point: Solidity doesn’t have floats or decimals. Want to represent $1.50? Use integers and scaling: 150 with 2 decimals implied.
3) Immutability: Once deployed, contract code can’t be changed. Found a bug? You’ll need to deploy a new contract and migrate users. (There are upgrade patterns, but they’re complex.)
4) Visibility Matters: public, private, internal, external aren't just best practices, they have gas costs and security implications.
5) No Traditional I/O: Can’t make HTTP requests. Can’t read files. Can’t access the real world directly. This is where oracles come in (more on that later).



## What is EIP !?
Ans : An EIP is a formal design document that proposes any kind of change or standard for the Ethereum ecosystem

## What Is an ERC? 
Ans : An ERC is a subcategory of EIPs that defines standards for application-level use cases, especially smart contracts.
ERCs do NOT modify the core protocol.
They specify interfaces and behavior that smart contracts should follow so they can interoperate.

EIP = all improvement proposals
ERC = proposals for standards at the smart contract/application level

## What is time complexity? Why is it important in Smart Contract Development?
Ans : Time complexity is the computational time required to run an algorithm based on the input.
O(1) : Constant time


Why time complexityy ?
Ans : When it comes to smart contract development it is always required to write gas-efficient code. To understand how gas works for each function you need to have some basic knowledge of gas usage for each OPCODES
Gas Efficiency: Every operation that updates a storage layout consumes gas. Functions with high time consumption can consume more gas. Optimizing the time complexity will ensure that the functions are cost-effective and do not exceed the gas limit.
Scalability: Optimizing time complexity enables smart contracts to handle larger datasets efficiently, ensuring better performance and reliability.


## EVM Memory
The EVM’s memory is handled in slots. Every slots has an index and occupies 32 bytes.

## The Problematic Smart Contract
One of the main problems with Solidity is that the storage for normal Smart Contracts is bound to the Smart Contract Address. If you deploy a new version you also start with an empty storage.


## ERC 1967 PROXY STORAGE SLOTS
A consistent location where proxies store the address of the logic contract they delegate to, as well as other proxy-specific information

The proposed storage slots for proxy-specific information are the following. More slots for additional information can be added in subsequent ERCs as needed.

1) Logic contract address
Storage slot 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc (obtained as bytes32(uint256(keccak256('eip1967.proxy.implementation')) - 1)).

Holds the address of the logic contract that this proxy delegates to. SHOULD be empty if a beacon is used instead. Changes to this slot SHOULD be notified by the event:

event Upgraded(address indexed implementation);


2) Beacon contract address
Storage slot 0xa3f0ad74e5423aebfd80d3ef4346578335a9a72aeaee59ff6cb3582b35133d50 (obtained as bytes32(uint256(keccak256('eip1967.proxy.beacon')) - 1)).

3)  Admin address
Storage slot 0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103 (obtained as bytes32(uint256(keccak256('eip1967.proxy.admin')) - 1)).

Holds the address that is allowed to upgrade the logic contract address for this proxy (optional). Changes to this slot SHOULD be notified by the event:

event AdminChanged(address previousAdmin, address newAdmin);


## Parity Wallet Multisig hack. 150,000 ETH were stolen (2017)
During the attack, a bug was being exploited in the Parity multisig wallet contract and high profile wallets were being drained of their funds. The only reconciliation that could be done was to try and be faster than the hacker and exploit the same vulnerability to hack the remaining wallets to redistribute the ETH to their rightful owners after the attack.

Why gas terminology , why not anything else 
Ans : To measure the metrics 


## Different opcodes for calling contracts

1) Call : EOA -> Contract A -> Contract B 
                Prtoxy           Implementation 
For the contract A : msg.sender = eoa add and msg.value = eoa send value
For the contract B  : msg.sender = contract a and msg.value = contract a send value

2) CallCode :  Deprecated and cannot be used directly after solidity 0.8.
Allows modify the state 

3) StaticCall : This is similar to call, but it does not allow the called contract to modify state or storage. It is mainly used to read data from other contracts without making any changes to the state.

4) DelegateCall : while calling and delegating the address and value which is passsed is of EOA
Imp : Same state variable should be defined in your contract B and the order should be same as well.

When a function is executed with a delegate call these values do not change.
* address(this)
* msg.sender
* msg.value

If ContractA utilises a delegate call to call a function from ContractB, the following two statements are true:
1. ContractA’s state variables can be read and written.
2. ContractB’s state variables are never read or written.

## What exactly context means in DelegateCall?
Ans : In the context of a delegatecall in Solidity, "context" refers to the state and storage of the calling contract that is passed on to the called contract during the execution. When a contract executes a delegatecall to another contract, the called contract can access the state variables and storage of the calling contract as if it were executing in the calling contract's own context.

This means that any changes made to the state variables and storage by the called contract during the delegatecall will directly affect the calling contract's state. The called contract can read, write, and modify the calling contract's storage.


## Storage allocation in proxy 

Where does state variables lives ? Ans : The proxy contract holds the actual state variables in its storage

This is proxy contract , slot occupied
slot0: admin
slot1: implementation
slot2: user balance

if logic contracts defines 
uint256 x;   // occupies slot0
uint256 y;   // occupies slot1
uint256 z;   // occupies slot2

then the whole thing is broke 

even switching curropts order 

->3.3 Logic contracts must follow strict storage layout rules

Developers must ensure:
same order of variables
new variables only appended at bottom
no variable removals
no renaming that affects layout
Because storage layout = contract memory map.


## Upgradeability using Inherited Storage
Both the Proxy and the Logic (Implementation) contract inherit from a common base contract that defines storage variables.
Code : 
contract Storage {
    uint256 value;
    address owner;
}

contract Proxy is Storage {
    // delegatecalls to implementation
}

contract LogicV1 is Storage {
    function setValue(uint256 _v) external {
        value = _v;
    }
}
Storage collision risk is minimal 

## Upgradeability using Eternal Storage
complete decoupling between logic and storage.

* Instead of storing real variables in proxy storage, we store all data in a key-value mapping, like a database.
mapping(bytes32 => uint256) uintStorage;
mapping(bytes32 => address) addressStorage;
mapping(bytes32 => bool) boolStorage;
mapping(bytes32 => bytes) bytesStorage;

* Logic contract accesses storage through getters/setters:
function _getUint(bytes32 key) internal view returns (uint256) {
    return uintStorage[key];
}

function _setUint(bytes32 key, uint256 value) internal {
    uintStorage[key] = value;
}

## Upgradeability using Unstructured Storage (This comes from EIP-1967)

Instead of storing state variables at regular storage slots (slot 0, 1, 2...), we store critical values (admin, implementation) at very large, fixed, unique storage slots that no logic contract will ever use.

The Solidity compiler will never generate a variable that uses slot:0x360894A13B...BBC



## Signature Collision 

Initial implementations of Proxy pattern, had some logic written inside the storage (proxy) contract. However, because EVM reads functions by hashing them and taking the first 4 bytes as the function signature. There is a potential for two completely different function to have the same signature.

So, while you might see a function as fakeFunction(), the EVM sees it as the first 4 bytes of keccak256(fakeFunction()) ==> 0x762eccf7.

This can lead to function/signature collisions

* Transparent Proxy Pattern:

-> Allows identical function signatures in the proxy and logic contract
-> Delegate calls to the logic contract only occur if the caller is not a contract admin.
-> If the caller is a contract admin, the function is invoked in the proxy contract itself or reverts if it doesn't exist.
-> Comparatively easier to implement and widely used. (debatable)
-> Requires more gas for deployment.

* Universal Upgradable proxy standard (uups)

Upgrades are triggered via the logic contract rather than the proxy contract.
Gas efficiency: UUPS is more gas-efficient compared to Transparent Proxy.
Flexibility: UUPS offers the ability to remove upgradeability.