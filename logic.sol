// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Implementation {
    uint256 public counter;
    address public implementation;
 
    function upgrade(address newImplementation) external {
        implementation = newImplementation;
    }

    function increment() external {
        counter++;
    }
}
