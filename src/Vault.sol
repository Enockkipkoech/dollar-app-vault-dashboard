// SPDX-License-Identifier: MIT
pragma solidity >=0.8.26;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Vault is Ownable {
    mapping(address => bool) public allowedTokens;

    // Account => Token => Amount
    mapping(address => mapping(address => uint256)) private balances;

    mapping(address => bool) public strategies;

    // Errors
    error Vault_TokenNotAllowed(address token);
    error Vault_InsufficientBalance();
    error Vault_StrategyNotAllowed();

    constructor() Ownable(msg.sender) {}

    // modifiers
    modifier onlyAllowedTokens(address token) {
        if (!allowedTokens[token]) revert Vault_TokenNotAllowed(token);
        _;
    }

    modifier onlyStrategy(address _strategy) {
        if (!strategies[_strategy]) revert Vault_StrategyNotAllowed();
        _;
    }

    function deposit(
        address token,
        uint256 amount
    ) external onlyAllowedTokens(token) {
        IERC20(token).transferFrom(msg.sender, address(this), amount);

        balances[msg.sender][token] += amount;
    }

    function withdraw(address token, uint256 amount) external {
        if (balances[msg.sender][token] < amount)
            revert Vault_InsufficientBalance();

        IERC20(token).transfer(msg.sender, amount);
    }

    function setAllowedToken(address token) external onlyOwner {
        allowedTokens[token] = true;
    }

    function removeAllowedToken(
        address token
    ) external onlyOwner onlyAllowedTokens(token) {
        allowedTokens[token] = false;
    }

    function addStrategy(address strategy) external onlyOwner {
        strategies[strategy] = true;
    }

    function depositToStrategy(
        address investor,
        address token,
        uint256 amount
    ) external onlyAllowedTokens(token) onlyStrategy(msg.sender) {
        if (balances[investor][token] < amount)
            revert Vault_InsufficientBalance();

        balances[investor][token] -= amount;

        IERC20(token).transfer(msg.sender, amount);
    }
}
