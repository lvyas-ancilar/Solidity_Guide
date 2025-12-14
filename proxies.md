## What is upgradability ?? 
Upgradability in smart contracts refers to the ability to change, modify, or enhance the logic of a deployed contract without changing its address or stored data

## Why we need upgradability !?
Ans : Smart contracts, once deployed, cannot be edited.
But developers may need to:

1) fix critical bugs
2) add new features
3) patch security vulnerabilities
4) adjust logic to comply with regulations
5) optimize gas usage
6) update business logic
So upgrade patterns allow evolving contract behavior without breaking the ecosystem.

Since the blockchain is immutable , we shift to upgradable smart contract 

## How it works ?
Ans : We require 2 different smart contracts :  Implementation Contract and a Proxy Contract
->Implementation Contract : it contains all the regular functions of the smart contract. (like transfer(), approve())

->Proxy Contract : An address is storage which point to the implementation contract address and a function which delegate all call to the implementation contract and the whole storage of the DApp. 

When you call transfer in the proxy contract, the proxy will “delegatecall()” transfer in the implementation contract.
Proxy forwards via delegateCall() , this is the function we write 

This means that the transfer() function (initially written in the implementation contract) will be executed in the proxy contract context. (The difference with regulars smart contracts is that the storage is situated in the proxy contract but the function in implementation contract)

## Why it is useful ? 
Ans :  when you want to upgrade the smart contract , You just need to set the address of the implementation in the proxy contract

Storage remains in the proxy  : The storage is NOT LOST

What is storage is set in implementation contract ?
Ans : if we stored the data in the implementation contract then when we will update to a new implementation contract the storage will be reset.


## 3 different proxy patterns

1) Transparent Proxy pattern : The Basic one 
Every time the user calls a function in the proxy, the fallback function delegate all parameters to the implementation contract and return the result. (revert if the result is zero.)

If we want to upgrade the contract, we just need to deploy the new smart contract and change the implementation in the proxy to the smart contract by call the function upgradeTo which set the implementation. (don’t forget to add an owner to the contract otherwise everyone will be able to upgrade the contract with their own code)

2 Major things in Transparent Proxy pattern

1) Proxy contract (persistent address + storage)
Stores important state (e.g., user balances) and the pointer to the current implementation. Upgrades replace the implementation pointer, not the proxy address.

2) Implementation contract (The business logic)
They are stateless in the sense that their storage is not used — when called through delegatecall, the implementation’s code runs in the proxy’s storage context.

DelegateCall() : the function which forwards the calls
delegatecall executes the callee’s code but in the storage, address and context of the caller. That is: msg.sender, msg.value and the storage being read/written are those of the proxy, not of the implementation contract.

How the call works ? Flow!
Ans : Normal user call

1) External account A sends proxy.someFunction(args) to the proxy address.
2) Proxy checks msg.sender — not admin → proxy performs delegatecall to the implementation address with the call data.
3) Implementation code executes in the proxy’s storage context, reading/writing proxy state, returning result to A.


Code :

contract proxy{ This contract is proxy , it holds all the state (balances , variables , mappings)

    address _impl;   // address to implementation logic contract 
    function upgradeTo(address newImpl) external {       
        _impl = newImpl;   
    }   // This is basically the upgrade function which will upgrade the contract(implementataion from v1 to v2)

    fallback() {   
        assembly {    
            let ptr := mload(0x40) // Allocate memory buffer
            // this returns the free memory pointer , basically the next free space 
            
                                                                                   
            calldatacopy(ptr, 0, calldatasize) 
            // copying the incoming call data 
            The caller (user, contract, frontend) is sending calldata: function selector + arguments.
            The proxy must forward the exact calldata to the implementation. 
           
            //forward call to logic contract 
            Runs implementation’s code in the proxy’s storage
            Uses proxy’s msg.sender and msg.value
            Uses proxy’s address identity

            let result := delegatecall(gas, _impl, ptr, calldatasize, 0, 0) 
            result will be 1 if executed successfully otherwise 0

            let size := returndatasize // this line grabs the size of return data
            // (3)retrieve returned data  
            returndatacopy(ptr, 0, size) //we use size of return data to copy over the contents of return data
            // this is done with the help of returndatacopy opcode

            // (4) forward return data back to caller 
            switch result     
               case 0 { revert(ptr, size) }     
               default { return(ptr, size) } // this returns the EXACT Output to the user  
            }  
     }   
     // and others functions 
}
In this fallback fn we use twwo opcodes -> calldatasize to get the size of msg.data and calldatacopy to copy it over to our ptr variable.

Parameters of delegate call (DELEGATECALL IS A OPCODE)
1) gas  we pass in the gas needed to execute the function
2) _impl the address of the logic contract we’re calling
3) ptr the memory pointer for where data starts
4) calldatasize the size of the data we’re passing
5) 0 for data out representing the returned value from calling the logic contract. This is unused because we do not yet know the size of data out and therefore cannot assign it to a variable. We can still access this information using returndata opcode later
6) 0 for size out. This is unused because we didn’t get a chance to create a temp variable to store data out, since we didn’t know the size of it prior to calling the other contract. We can get this value using an alternative way by calling the returndatasize opcode later

This guarantees the proxy is transparent 




2) UUPS proxy or (ERC1967 proxy) : Most Popular universal upgradeable proxy standard

The UUPS pattern is a proxy pattern where the upgrade function resides in the implementation contract, but changes the implementation address stored in the proxy contract via a delegatecall from the proxy.

 If the new implementation contract has correctly implemented proxiableUUID(), it is considered UUPS-compliant, 
proxiable
Compatibility check to ensure the new Logic Contract implements the Universal Upgradeable Proxy Standard.
## Vulnerabilities in uups proxy 

1) Vulnerability with uninitialized contracts : TWO OWNER PROBLEM 
It is common to initialize implementation contracts. For instance, in the case of an ERC20 upgradeable contract, it is typical to set the token name and symbol during deployment. This procedure is usually done with constructors. However, using constructors in the implementation contract is not helpful, as it would alter the implementation’s storage, whereas the ‘true’ storage resides in the proxy contract.

To initialize implementation contracts, we must rely on regular functions that are configured to execute only once. This can be done using the modifiers provided by OpenZeppelin in the Initializable.sol library.

function initialize(address initialOwner) initializer public {
    __Ownable_init(initialOwner);
    __UUPSUpgradeable_init();
}

Implemntation contract mai MUST USE _disableInitializers()

Implementation contract permanently lock ho jata hai
initialize() kabhi implementation address par call nahi ho sakti
Only proxy ke through initialization allowed hogi


2) Vulnerability through delegatecall
We should never use delegateCall() inside the implementataion function 

Before Cancun Hardfork:

Selfdestruct opcode (inside delegatecall) could:

Delete proxy storage
Destroy upgrade mechanism
Destroy implementation



3) minimal proxy (basically a clone pattern) cheaply creating proxy clones

Unlike the regular proxy pattern, several clones can point to the same implementation contract. Clones cannot be upgraded.

Not all proxies are about upgrades. Sometimes, the goal isn’t to keep one address stable forever — it’s to stamp out many identical contracts cheaply, each with its own state but sharing the same logic. That’s exactly what EIP-1167 “Minimal Proxy” contracts (aka clones) are designed for.

The logic contract (the “master copy”) holds all the functions.
Each clone stores no logic, only data. Calls to the clone are executed in its storage, but using the master copy’s code.
The only difference between clones is their state, not their code.

The address of the implementation contract is stored in the bytecode. This makes them extremely small, gas-efficient, and prevents the clone from pointing to another implementation.

This design makes it considerably cheaper to deploy since the bytecode of a clone proxy is typically much smaller than the bytecode of an implementation contract. In fact, the EIP-1167 is only 55 bytes large (45 bytes for the runtime), including the init code. However, calls during execution will cost more, because there is always an added delegatecall.

The minimal proxy contract has a concise bytecode of only 55 bytes. 
init code , the first 10 bytes
the runtime code which includes instructions to receive transaction calldata - 10 bytes
the 20-byte implementation contract address
and commands to execute a delegate call and
return the result, or trigger a revert if an error occurs.


The cost to this pattern is that every execution has a delegate call overhead.



4) A Beacon Proxy 
mechanism to update multiple proxies at the same time.
we can point several proxies to the same implementation contract. Since the storage is kept in each proxy individually, the proxies will not interfere with each other.


It is a smart contract upgrade pattern where multiple proxies use the same implementation contract, and all the proxies can be upgraded in a single transaction. 

From a high level, this standard allows you to create an unlimited amount of proxies per implementation contract, and still be able to easily upgrade.

How beacon works !?
Ans : The beacon is a smart contract that provides the current implementation address to the proxies via a public function. The beacon is the source of truth for the proxies regarding the current implementation address, which is why it is called a "beacon".

When a proxy receives an incoming transaction, the proxy first calls the view function implementation() on the beacon to fetch the current implementation address, and then the proxy delegatecalls to that address. This is what allows the beacon to function as the source of truth to where the implementation is.


5) The diamond proxy pattern 
The Diamond Pattern (ERC-2535) is a proxy pattern where the proxy contract uses multiple implementation contracts simultaneously, unlike the Transparent Upgradeable Proxy and UUPS, which rely on just one implementation contract at a time.

The proxy contract determines which implementation contract to delegatecall based on the function selector of the calldata it receives 

One of the advantages of having multiple implementation contracts is that there is no practical upper limit on the amount of logic the proxy contract can use.

In diamond pattern nomenclature, the “proxy contract” = diamond and the “implementation contracts” = “facets.”


some issues that the pattern needs to deal with:

-> When the diamond receives a transaction, how does it know which implementation contract to call?

-> If a facet (implementation contract) is upgraded, how does the proxy contract (the diamond) know which function the new facet (implementation contract) supports, and potentially, which functions are no longer supported?

-> Where should the upgrade logic be — in the proxy bytecode or in a facet?

-> Since each implementation contract doesn’t directly know about the other implementations, how can storage collisions be avoided?

-> How can an external actor know which functions are supported by the diamond proxy? Inheriting an interface is not sufficient since the functions could change during an upgrade.

-> What if a function inside one implementation contract wants to call a function in another implementation contract — how would this transaction be facilitated?



Immutabe Diamond : static diamong or single cut diamond proxy 
a proxy contract with multiple implementation contracts — and none of the implementation contracts can be upgraded.

The diamond pattern as a proxy contract
code : 
// Find facet for function that is called and execute the
// function if a facet is found and return any value.
fallback() external payable {

  // get facet from function selector
  address facet = facetAddress(msg.sig);
  require(facet != address(0));

  // The code below is the same as OpenZeppelin Proxy.sol
  // Execute external function from facet using delegatecall and return any value.
  assembly {
    // copy function selector and any arguments
    calldatacopy(0, 0, calldatasize())
    // execute function call using the facet
    let result := delegatecall(gas(), facet, 0, calldatasize(), 0, 0)
    // get any return value
    returndatacopy(0, 0, returndatasize())
    // return any return value or error back to the caller
    switch result
      case 0 {revert(0, returndatasize())}
      default {return (0, returndatasize())}
  }
}
The code above gets the first four bytes of the transaction (the function selector) using msg.sig, then uses facetAddress() to determine the address of the facet that implements the function


Four Mandatory Public View Functions (These are mandatory 4 external public functions in diamond proxy)
1) facetAddress(bytes4 selector) given a function selector, return the facet
2) facetAddresses() return all the facet addresses
3) facetFunctionSelectors(address facet)  return all the function selectors
4) facets() -> Finally, EIP-2535 mandates a function facets() which takes no arguments and returns a list of structs where each struct holds a facet address and a list of that facet’s function selectors.

IDiamondLoupe
Collectively, these four functions are defined in an interface called IDiamondLoupe. All diamonds must implement IDiamondLoupe.

DiamondCut — logging the changes made to the diamond 

Diamonds in practice are upgradeable and can change their facets and the function selectors associated with them.
Any change in a facet must be logged — even for non-upgradeable (static) diamonds, changes (the addition of facets and functions selectors) occur at deployment and therefore need to be logged.

When we add a facet (or make any alteration such as replacing or removing), that action is called a diamond cut.

Unlike other proxy patterns such as Transparent Upgradeable Proxies or UUPS Proxies, diamonds do not have a mechanism to upgrade by changing the facet address. A facet (implementation contract) is removed when all the associated function selectors are removed. Facets are implicitly added when a function selector with a new implementation address is added.



## CREATE AND CREATE2 OPCODE
They are ways to deploy smart contract 

What is CREATE
Smart contracts can be created both by other contracts and regular EOA.They both compute the new address the same way:

new_address = keccak256(sender, nonce)
So each created address is associated with a nonce value.Nonce increased on every transaction.It is related to the number of transactions we make and is unpredictable. That’s why we need CREATE2.

What is CREATE2 ?
Ans : The whole idea behind this opcode is to make the resulting address independent of future events. Regardless of what may happen on the blockchain, it will always be possible to deploy the contract at the precomputed address.There are four parameters in CREATE2 function:

* 0xFF
* the address of sender
* A salt (random value from sender)
* bytecode (the code of the new contract)

new_address = keccak256(0xFF, sender, salt, bytecode)