// first implementation contract
contract Add {
        // selector: 0x771602f7
    function add(uint256 x, uint256 y) external pure returns (uint256 z) {
        z = x + y;
    }
}

// second implementation contract
contract Multiply {
        // selector: 0x165c4a16
    function multiply(uint256 x, uint256 y) external pure returns (uint256 z) {
        z = x * y;
    }

    // selector: 0x2f8cd8b1
    function exponent(uint256 x, uint256 y) external pure returns (uint256 z) {
            z = x ** y;
    }
}

// proxy contract
contract Diamond  {
    address immutable ADD_ADDR;
    address immutable MULTIPLY_ADDR;
    constructor() {
        ADD_ADDR = address(new Add());
        MULTIPLY_ADDR = address(new Multiply());
    }

    function facetAddress(bytes4 selector) public view returns (address) {
        if (selector == 0x771602f7) return ADD_ADDR;
        else if (selector == 0x165c4a16) return MULTIPLY_ADDR;
        else if (selector == 0x2f8cd8b1) return MULTIPLY_ADDR;

        else return address(0);
    }

    fallback() external payable {
        address facet = facetAddress(msg.sig);
        require(facet != address(0), "Function does not exist");
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), facet, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }
}



## Data structures for facets and selectors

mapping(bytes4 fn selector => address facet) facetToSelectors;

This data structure enables us to:

-> Figure out which implementation contract to delegatecall based on the msg.sig received

-> Determine if a new function selector can be added without colliding with a pre-existing function selector. We must require facetToSelectors[selector] == address(0)

-> Determine if a selector can be replaced or removed. Using the same check, we can determine if we are replacing or removing a non-existent selector (this operation should revert).


## Different types of storage in diamond proxy pattern 

The DiamondStorage technique consists of declaring your state variables inside structs. Each of those structs gets a specific position in contract storage.

AppStorage is an alternative method of managing your state variables and storage layout. It is more efficient because it helps you share state variables between facets. With AppStorage, you create a smart contract that has a struct of all your state variables. Once deployed, you can import that AppStorage into multiple Facets.

Additionally, there are different types of Diamonds, such as:

Upgradeable Diamond: A mutable contract that can be upgraded

Finished Diamond: An immutable contract due to the upgradeability feature being removed

Single Cut Diamond: An immutable contract that can no longer be upgraded

