// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;
import {Test, console} from "forge-std/Test.sol";
import {Strategy} from "../src/Strategy.sol";
import {Vault} from "../src/Vault.sol";

contract BaseTest is Test {
    Strategy public _strategy;
    address public deployer = address(0x50000);
    Vault public _vault;
    address public manager = address(0x10000);
    address public contributor1Address = address(0x20001);
    address public contributorA2ddress = address(0x20002);
    address public vendorAddress = address(0x30000);
    uint256 public minimumContribution = 0.2 ether;
    uint256 public contributedAmount = 0.3 ether;

    string public strategyName = "Strategy";
    string public strategyDescription;
    address public strategyInvestmentPlatform;
    uint8 public strategyInterestRate;
    uint64 public strategyPeriod;

    function setUp() public virtual {
        // deploy the prox contract
        vm.deal(deployer, 10 ether);
        vm.startPrank(deployer);
        _vault = new Vault();
        _strategy = new Strategy(
            strategyName,
            strategyDescription,
            address(_vault),
            strategyInvestmentPlatform,
            strategyInterestRate,
            strategyPeriod
        );
        vm.stopPrank();
        // deploy the vault contract
        vm.deal(manager, 10 ether);
        vm.startPrank(manager);
        vm.stopPrank();
    }
}
