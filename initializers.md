Initializers are how upgradeable contracts achieve the behavior of a constructor.

constructor(
    string memory name_,
    string memory symbol_,
    uint256 maxSupply_
) {
    name = name_;
    symbol = symbol_;
    maxSupply = maxSupply_;
}
Initializing this in proxy is error prone to align the storage variable locations between the proxy and the implementation. 


Creating a constructor in the implementation won’t work because it will set the storage variables in the implementation.

## The solution Initializers

contract NaiveInitialization {
    // initialized indicates if the contract has been initialized
    bool initialized = false;

    // restricts the function to be executed only once
    modifier initializer() {
        require(initialized == false, "Already initialized");
        initialized = true;
        _;
    }

    // can be executed only once
    function initialize() public initializer {
        // Initialize necessary storage variables
    }
}
