// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Proxy {
    address public implementation;

    constructor(address implementataion) {
        implementation = implementataion;
    }

    // Upgrade function 
    function upgrade(address newImplementation) external {
        implementation = newImplementation;
    }

    // Fallback that delegates every call
    fallback() external payable {
        delegate(implementation);
    }

    function delegate(address impl) internal {
        assembly {
            // forward calldata
            calldatacopy(0, 0, calldatasize())

            // delegatecall
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)

            // return returndata
            returndatacopy(0, 0, returndatasize())

            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }
}
