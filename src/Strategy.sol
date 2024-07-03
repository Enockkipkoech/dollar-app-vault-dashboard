// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;
import {Ownable} from "./Ownable.sol";

contract Strategy is Ownable {
    string public name;
    string public description;
    uint256 public period;
    uint256 public interestRate;

    struct CopyRequest {
        string name;
        string amount;
        string userId;
    }
    mapping(address => CopyRequest) copiers;

    constructor(address _manager) {
        manager = _manager;
        owner = msg.sender;
    }
}
