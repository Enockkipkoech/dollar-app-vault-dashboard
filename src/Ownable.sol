// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract Ownable {
    address public owner;
    address public manager;
    address public admin;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call");
        _;
    }
    modifier onlyManager() {
        require(msg.sender == manager, "Only manager can call");
        _;
    }
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can call");
        _;
    }
}
