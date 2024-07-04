// SPDX-License-Identifier: MIT

pragma solidity >= 0.8.26;

interface IStrategy {
    struct Investment {
        uint256 startDate;
        uint256 amount;
    }
}
