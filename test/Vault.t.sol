// SPDX-License-Identifier: MIT
pragma solidity >=0.8.26;

import {console} from "forge-std/Test.sol";
import {BaseTest} from "./BaseTest.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Vault} from "../src/Vault.sol";

contract VaultTest is BaseTest {
    function setUp() public override {
        super.setUp();
    }

    function test_if_vault_was_created() public {
        vm.startPrank(deployer);
        assertTrue(address(_vault) != address(0), "Vault contract was created");
        vm.stopPrank();
    }

    function test_set_allowed_tokens() public {
        vm.startPrank(deployer);
        _vault.setAllowedToken(address(asset));
        assertTrue(_vault.allowedTokens(address(asset)));
        vm.stopPrank();
    }

    function test_token_swap() public {
        uint256 initialTokenABalance = tokenA.balanceOf(deployer);
        uint256 initialTokenBBalance = tokenB.balanceOf(deployer);
        uint256 amountIn = 3e4;
        // Approve TokenSwap contract to spend deployer's tokens
        vm.startPrank(deployer);
        tokenA.approve(address(_vault), amountIn);

        // Perform the token swap
        _vault.swapTokens(address(tokenA), address(tokenB), amountIn);
        vm.stopPrank();

        // Check the final balances
        uint256 finalTokenABalance = tokenA.balanceOf(deployer);
        uint256 finalTokenBBalance = tokenB.balanceOf(deployer);
        // Verify the swap was successful
        assertEq(
            finalTokenABalance,
            initialTokenABalance - amountIn,
            "Token A balance should decrease by amountIn"
        );
        assertTrue(
            finalTokenBBalance > initialTokenBBalance,
            "Token B balance should increase"
        );
    }

    function test_deposit_and_check_token_balance() public {
        uint256 amountIn = 1e4;

        vm.startPrank(deployer);

        tokenA.approve(address(_vault), amountIn);

        _vault.setAllowedToken(address(tokenA));
        assertTrue(_vault.allowedTokens(address(tokenA)));

        string memory leverage = "1x";
        string memory userId = "user1-121212122";
        string memory userName = "Omambia";
        uint256 lockPeriod = 10;
        address userWallet = deployer;
        _vault.makeCopyTrade(
            address(tokenA),
            amountIn,
            userName,
            leverage,
            userId,
            lockPeriod,
            userWallet
        );

        uint256 finalTokenABalance = _vault.balances(deployer, address(tokenA));

        assertEq(finalTokenABalance, amountIn, "Token amount deposited");

        address[] memory traders = _vault.getCopyTradeAddresses();

        assertEq(traders.length, 1, "One trader should be in the list");
        vm.stopPrank();
    }

    function test_deposit_and_check_token_balances() public {
        uint256 amountIn = 1e4;

        vm.startPrank(deployer);

        tokenA.approve(address(_vault), amountIn);

        _vault.setAllowedToken(address(tokenA));
        assertTrue(_vault.allowedTokens(address(tokenA)));

        string memory leverage = "1x";
        string memory userId = "user1-121212122";
        string memory userName = "Omambia";
        uint256 lockPeriod = 10;
        address userWallet = deployer;
        _vault.makeCopyTrade(
            address(tokenA),
            amountIn,
            userName,
            leverage,
            userId,
            lockPeriod,
            userWallet
        );

        uint256 finalTokenABalance = _vault.balances(deployer, address(tokenA));

        assertEq(finalTokenABalance, amountIn, "Token amount deposited");
    }

    function test_users_copy_trading() public {
        uint256 amountIn = 1e4;

        vm.startPrank(deployer);

        tokenA.approve(address(_vault), type(uint256).max);

        _vault.setAllowedToken(address(tokenA));
        assertTrue(_vault.allowedTokens(address(tokenA)));

        string memory leverage = "1x";
        string memory userId = "user1-121212122";
        string memory userName = "Omambia";
        uint256 lockPeriod = 10;
        address userWallet = deployer;
        _vault.makeCopyTrade(
            address(tokenA),
            amountIn,
            userName,
            leverage,
            userId,
            lockPeriod,
            userWallet
        );

        uint256 finalTokenABalance = _vault.balances(deployer, address(tokenA));

        assertEq(finalTokenABalance, amountIn, "Token amount deposited");

        _vault.makeCopyTrade(
            address(tokenA),
            amountIn,
            userName,
            leverage,
            userId,
            lockPeriod,
            userWallet
        );

        // add another copy trade
        _vault.makeCopyTrade(
            address(tokenA),
            amountIn,
            userName,
            leverage,
            userId,
            lockPeriod,
            userWallet
        );
        address[] memory traders = _vault.getCopyTradeAddresses();

        uint256 finalTokenABalance1 = _vault.balances(
            deployer,
            address(tokenA)
        );

        // the user has made 3 copy trades

        assertEq(
            finalTokenABalance1,
            amountIn + amountIn + amountIn,
            "Token amount 2nd deposit"
        );
        assertEq(traders.length, 1, "One trader should be in the list");

        Vault.CopyTrade[] memory copyTraders = _vault.getCopyTrades();

        assertEq(
            copyTraders.length,
            3,
            "There must be 3 copy trades in the list"
        );

        vm.stopPrank();
    }
}
