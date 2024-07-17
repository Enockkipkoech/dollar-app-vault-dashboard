// SPDX-License-Identifier: MIT
pragma solidity >=0.8.26;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {IVault} from "./interfaces/IVault.sol";
import {IStrategy} from "./interfaces/IStrategy.sol";

contract Strategy is IStrategy, Ownable {
    string public name;
    string public description;
    uint8 public interestRate;
    uint64 public investmentPeriod;
    address vault;
    address investmentPlatform;

    mapping(address => bool) public managers;

    mapping(address => mapping(address => Investment)) public investments;

    constructor(
        string memory _name,
        string memory _description,
        address _vault,
        address _investmentPlatform,
        uint8 _interestRate,
        uint64 _period
    ) Ownable(msg.sender) {
        name = _name;
        description = _description;
        interestRate = _interestRate;
        investmentPeriod = _period;
        vault = _vault;
        investmentPlatform = _investmentPlatform;

        managers[msg.sender] = true;
    }

    // error
    error Strategy_NotManager();
    error Strategy_InsufficientBalance(address inevstor, address token);
    error Strategy_InvestmentPeriodNotReached();
    error Strategy_NotEnoughBalanceToWithdraw();

    // Modifiers

    modifier onlyManager() {
        if (!managers[msg.sender]) revert Strategy_NotManager();
        _;
    }

    modifier checkInvestmentPeriod(address investor, address token) {
        if (
            investments[investor][token].startDate + investmentPeriod >
            block.timestamp
        ) {
            revert Strategy_InvestmentPeriodNotReached();
        }
        _;
    }

    function invest(
        address investor,
        address asset,
        uint256 amount
    ) external onlyManager {
        IVault(vault).depositToStrategy(investor, asset, amount);

        investments[investor][asset].amount += amount;
    }

    function withdrawInvestment(
        address investor,
        address asset,
        uint256 amount
    ) external onlyManager checkInvestmentPeriod(investor, asset) {
        if (investments[investor][asset].amount < amount)
            revert Strategy_InsufficientBalance(investor, asset);

        if (IERC20(asset).balanceOf(address(this)) < amount)
            revert Strategy_NotEnoughBalanceToWithdraw();

        IERC20(asset).transfer(vault, amount);
    }

    function addManager(address _manager) external onlyManager {
        managers[_manager] = true;
    }

    function removeManager(address _manager) external onlyManager {
        managers[_manager] = false;
    }
}
