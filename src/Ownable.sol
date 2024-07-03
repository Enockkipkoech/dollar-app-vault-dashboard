// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract Ownable {
    address public owner;
    address public manager;

    modifier onlyOwner() {
        require(msg.sender == owner, "OO");
        _;
    }
    modifier onlyManager() {
        require(msg.sender == manager, "OM");
        _;
    }
}
