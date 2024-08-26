// SPDX-License-Identifier: MIT
pragma solidity >=0.8.26;

import {console} from "forge-std/Test.sol";
import {BaseTest} from "./BaseTest.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {AccountManager} from "../src/AccountManager.sol";
import {GasManager} from "../src/GasManager.sol";

contract AccountManagerTest is BaseTest {
    function setUp() public override {
        super.setUp();
    }
}
