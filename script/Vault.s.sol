// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {Vault} from "../src/Vault.sol";
import {Strategy} from "./../src/Strategy.sol";

contract VaultScript is Script {
    address public router_v2;
    address public wrappedToken;
    address public investmentPlatform;
    string public strategyName;
    string public strategyDescription;

    uint8 public strategyInterestRate;
    uint64 public strategyPeriod;

    function setUp() public {
        console.log("Prepare Deployment");
        router_v2 = vm.envAddress("ROUTER_V2");
        wrappedToken = vm.envAddress("WRAPPED_TOKEN");
        investmentPlatform = vm.envAddress("INVESTMENT_PLATFORM");
        strategyName = "Strategy";
        strategyDescription = "Somethings";
        strategyInterestRate = 10;
        strategyPeriod = 21;

        console.log("Set requirements successfully");
    }

    function run() public {
        vm.startBroadcast();
        // Deploy the Vault contract
        Vault vault = new Vault(router_v2, wrappedToken);

        console.log(
            "Vault contract deployed successfully, at: ",
            address(vault)
        );
        // Deploy strategy
        Strategy strategy = new Strategy(
            strategyName,
            strategyDescription,
            address(vault),
            investmentPlatform,
            strategyInterestRate,
            strategyPeriod
        );

        console.log(
            "Strategy contract deployed successfully, at: ",
            address(strategy)
        );
        vm.stopBroadcast();
    }
}
