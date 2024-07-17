// SPDX-License-Identifier: MIT
pragma solidity >=0.8.26;

import {console} from "forge-std/Test.sol";
import {BaseTest} from "./BaseTest.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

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

        _vault.deposit(address(tokenA), amountIn);

        uint256 finalTokenABalance = _vault.balances(deployer, address(tokenA));

        assertEq(finalTokenABalance, amountIn, "Token amount deposited");
        vm.stopPrank();
    }

    function test_deposit_and_check_token_balances() public {
        uint256 amountIn = 1e4;

        vm.startPrank(deployer);

        tokenA.approve(address(_vault), amountIn);

        _vault.setAllowedToken(address(tokenA));
        assertTrue(_vault.allowedTokens(address(tokenA)));

        _vault.deposit(address(tokenA), amountIn);

        uint256 finalTokenABalance = _vault.balances(deployer, address(tokenA));

        assertEq(finalTokenABalance, amountIn, "Token amount deposited");

        (address[] memory users, uint256[] memory balances) = _vault
            .tokenBalances(address(tokenA));
        assertEq(users.length, 1, "One user");
        assertEq(users[0], deployer);
        assertEq(balances[0], 1e4);
    }
}
