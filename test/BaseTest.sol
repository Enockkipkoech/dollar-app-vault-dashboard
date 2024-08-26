// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Test, console} from "forge-std/Test.sol";
import {Strategy} from "../src/Strategy.sol";
import {Vault} from "../src/Vault.sol";
import {AccountManager} from "../src/AccountManager.sol";

contract BaseTest is Test {
    Strategy public _strategy;
    Vault public _vault;
    IERC20 public asset;
    AccountManager public _account;

    uint256 transactionFee;
    address public deployer =
        address(0xF977814e90dA44bFA03b6295A0616a897441aceC); // WHALE A
    address public manager =
        address(0x835678a611B28684005a5e2233695fB6cbbB0007);
    address public contributor1Address =
        address(0xeC06CB25d9add4bDd67B61432163aFF9028Aa921);
    address public contributor2Address =
        address(0xeC06CB25d9add4bDd67B61432163aFF9028Aa921); // Corrected spelling
    address public vendorAddress =
        address(0x30e0be360D1E7c6dD3f7c54e2F098b9cAB1A9227);
    uint256 public minimumContribution = 0.2 ether;
    uint256 public contributedAmount = 0.3 ether;

    string public strategyName = "Strategy";
    string public strategyDescription = "Somethings";
    address public strategyInvestmentPlatform =
        address(0x17592497267112e1d764eD49bb0c78f8073e9D7b);
    uint8 public strategyInterestRate = 10;
    uint64 public strategyPeriod = 21;
    IERC20 public tokenA;
    IERC20 public tokenB;

    address public PANCAKE_SWAP_ROUTER_V2 =
        0x10ED43C718714eb63d5aA57B78B54704E256024E;
    address public WBNB = 0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c;

    // USDT address on BSC
    address public usdtAddress = 0x55d398326f99059fF775485246999027B3197955;
    // USDC address on BSC
    address public usdcAddress = 0x8AC76a51cc950d9822D68b83fE1Ad97B32Cd580d;

    function setUp() public virtual {
        vm.deal(deployer, 100 ether);
        vm.deal(contributor1Address, 100 ether);
        vm.deal(contributor2Address, 100 ether);
        vm.deal(manager, 1000 ether);
        transactionFee = 3;

        // Assign USDC and USDT contracts
        tokenA = IERC20(usdcAddress);
        tokenB = IERC20(usdtAddress);

        _account = new AccountManager(transactionFee);

        // Ensure the deployer has sufficient USDC and USDT for testing
        dealWithForkedToken(deployer, usdcAddress, 5e30);
        dealWithForkedToken(deployer, usdtAddress, 5e30);
        // Deploy vault and strategy contracts
        vm.startPrank(deployer);
        _vault = new Vault(PANCAKE_SWAP_ROUTER_V2, WBNB);
        asset = IERC20(usdtAddress);

        _strategy = new Strategy(
            strategyName,
            strategyDescription,
            address(_vault),
            strategyInvestmentPlatform,
            strategyInterestRate,
            strategyPeriod
        );

        vm.stopPrank();

        vm.startPrank(contributor1Address);
        // Ensure the contributors have sufficient USDC and USDT for testing
        dealWithForkedToken(contributor1Address, usdcAddress, 1e30);
        dealWithForkedToken(contributor1Address, usdtAddress, 1e30);
        vm.stopPrank();
        vm.startPrank(contributor2Address);
        // Ensure the contributors have sufficient USDC and USDT for testing
        dealWithForkedToken(contributor2Address, usdcAddress, 1e30);
        dealWithForkedToken(contributor2Address, usdtAddress, 1e30);
        vm.stopPrank();
    }

    function dealWithForkedToken(
        address to,
        address token,
        uint256 amount
    ) public {
        vm.store(token, keccak256(abi.encode(to, uint256(2))), bytes32(amount));
    }
}
