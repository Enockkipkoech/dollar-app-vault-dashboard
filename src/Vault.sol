// SPDX-License-Identifier: MIT
pragma solidity >=0.8.26;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface IUniswapV2Router02 {
    function swapExactTokensForTokensSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;
}

contract Vault is Ownable {
    IUniswapV2Router02 public uniswapRouter;
    address public WBNB;
    mapping(address => bool) public allowedTokens;

    // Account => Token => Amount
    mapping(address => mapping(address => uint256)) public balances;

    mapping(address => bool) public strategies;

    mapping(address => address[]) private tokenUsers;
    // Mapping to track if a user is already in the tokenUsers list
    mapping(address => mapping(address => bool)) private isUserTracked;

    // Errors
    error Vault_TokenNotAllowed(address token);
    error Vault_InsufficientBalance();
    error Vault_StrategyNotAllowed();

    event Log(string message);
    event LogAddress(string message, address addr);
    event LogUint(string message, uint256 value);

    constructor(address _router, address _wbnb) Ownable(msg.sender) {
        uniswapRouter = IUniswapV2Router02(_router);
        WBNB = _wbnb;
    }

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
        require(amount > 0, "Amount must be greater than 0");

        IERC20(token).transferFrom(msg.sender, address(this), amount);

        balances[msg.sender][token] += amount;

        // Track the user if they haven't been tracked yet
        if (!isUserTracked[msg.sender][token]) {
            tokenUsers[token].push(msg.sender);
            isUserTracked[msg.sender][token] = true;
        }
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

    function getBalances(
        address user,
        address token
    ) external view returns (uint256) {
        return balances[user][token];
    }

    function tokenBalances(
        address token
    ) external view returns (address[] memory, uint256[] memory) {
        address[] memory users = tokenUsers[token];
        uint256[] memory balancesArray = new uint256[](users.length);

        for (uint256 i = 0; i < users.length; i++) {
            balancesArray[i] = balances[users[i]][token];
        }

        return (users, balancesArray);
    }

    function getStrategies() external view returns (address[] memory) {
        uint256 count = 0;
        for (uint256 i = 0; i < 2 ** 160; i++) {
            address addr = address(uint160(i));
            if (strategies[addr]) {
                count++;
            }
        }

        address[] memory strategyList = new address[](count);
        uint256 index = 0;
        for (uint256 i = 0; i < 2 ** 160; i++) {
            address addr = address(uint160(i));
            if (strategies[addr]) {
                strategyList[index] = addr;
                index++;
            }
        }

        return strategyList;
    }

    //  helper functions to swap tokens

    function swapTokens(
        address _tokenIn,
        address _tokenOut,
        uint256 _amountIn
    ) external {
        require(_amountIn > 0, "AmountIn must be greater than 0");

        emit Log("Starting transferFrom");
        bool successTransfer = IERC20(_tokenIn).transferFrom(
            msg.sender,
            address(this),
            _amountIn
        );
        require(successTransfer, "TransferFrom failed");
        emit Log("TransferFrom completed");

        emit Log("Starting approve");
        bool successApprove = IERC20(_tokenIn).approve(
            address(uniswapRouter),
            type(uint256).max
        );

        require(successApprove, "Approve failed");
        emit Log("Approve completed");

        uint256 _deadline = block.timestamp + 1 minutes;

        address[] memory path;
        if (_tokenIn == WBNB || _tokenOut == WBNB) {
            path = new address[](2);
            path[0] = _tokenIn;
            path[1] = _tokenOut;
        } else {
            path = new address[](3);
            path[0] = _tokenIn;
            path[1] = WBNB;
            path[2] = _tokenOut;
        }
        emit Log(
            "Starting swapExactTokensForTokensSupportingFeeOnTransferTokens"
        );
        try
            uniswapRouter.swapExactTokensForTokensSupportingFeeOnTransferTokens(
                _amountIn,
                0,
                path,
                msg.sender,
                _deadline
            )
        {
            emit Log("Swap completed successfully");
        } catch Error(string memory reason) {
            emit Log(reason);
            revert("Swap failed");
        } catch (bytes memory /* lowLevelData */) {
            emit Log("Swap failed with low-level error");
            revert("Swap failed");
        }
    }
}
