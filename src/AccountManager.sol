// SPDX-License-Identifier: MIT
pragma solidity >=0.8.26;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {GasManager} from "./GasManager.sol";

contract AccountManager is GasManager {
    // user address  -> token address -> balances
    mapping(address => mapping(address => uint256)) private balances;
    uint256 public totalFees;

    uint256 public gasFeeInEth;

    // Events
    event Deposit(address indexed user, address indexed token, uint256 amount);
    event WithdrawRequested(
        address indexed user,
        address indexed token,
        uint256 amount,
        uint256 fee
    );
    event WithdrawExecuted(
        address indexed user,
        address indexed token,
        uint256 amount,
        uint256 fee
    );

    constructor(uint256 _transactionFee) GasManager(_transactionFee) {
        gasFeeInEth = 3;
    }

    // Estimate the Gas Fees
    function estimateGasUsage()
        external
        view
        returns (uint256, uint256, uint256)
    {
        uint256 gasPrice = tx.gasprice;
        uint256 gasLimit = block.gaslimit;
        uint256 remainingGas = gasleft();

        return (gasPrice, gasLimit, remainingGas);
    }

    // deposit into the contract
    function deposit(
        address _token,
        uint256 _amount,
        uint256 _estimatedGasFees
    ) external {
        IERC20(_token).transferFrom(msg.sender, address(this), _amount);
        uint256 fee = (_amount * transactionFee) / 10000; // calculate the gas fees
        uint256 amountAfterFee = _amount - fee;

        balances[msg.sender][_token] += amountAfterFee;

        emit Deposit(msg.sender, _token, _amount);

        // Optionally pay gas fees from the contract balance
        // (bool success, ) = msg.sender.call{value: gasFeeInEth};
        // require(success, "Gas fee payment failed");
    }

    function balanceOf(
        address user,
        address token
    ) external view returns (uint256) {
        return balances[user][token];
    }

    /**
    Signatures -- for verification
    */
    function verifySignature(
        address user,
        uint256 amount,
        bytes memory signature
    ) public view returns (address) {
        bytes32 messageHash = keccak256(
            abi.encodePacked(user, amount, address(this))
        );
        return recoverSigner(messageHash, signature);
    }

    // Recover the signer's address from the signature
    function recoverSigner(
        bytes32 messageHash,
        bytes memory signature
    ) public pure returns (address) {
        bytes32 ethSignedMessageHash = keccak256(
            abi.encodePacked("\x19Ethereum Signed Message:\n32", messageHash)
        );

        (bytes32 r, bytes32 s, uint8 v) = splitSignature(signature);
        return ecrecover(ethSignedMessageHash, v, r, s);
    }

    // Split the signature into r, s, and v
    function splitSignature(
        bytes memory sig
    ) public pure returns (bytes32 r, bytes32 s, uint8 v) {
        require(sig.length == 65, "Invalid signature length");

        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
    }

    // only owner of the contract call this
    function withdraw(uint256 _amount, address _token) external {
        require(
            balances[msg.sender][_token] >= _amount,
            "Insufficient Balance"
        );
        uint256 fee = (_amount * transactionFee) / 10000;
        uint256 amountAfterFee = _amount - fee;
        balances[msg.sender][_token] -= _amount;
        require(
            IERC20(_token).transfer(msg.sender, amountAfterFee),
            "Withdraw Failed"
        );
        emit WithdrawExecuted(msg.sender, _token, _amount, fee);
    }

    // Owner can withdraw accumulated fees
    // function withdrawFees(address _token) external onlyOwner {
    //     IERC20 token = IERC20(_token);
    //     uint256 contractTokenBalance = token.balanceOf(address(this));
    //     uint256 totalUserBalance = totalUserBalances();
    //     uint256 fees = contractTokenBalance - totalUserBalance;

    //     require(token.transfer(owner, fees), "Transfer failed");
    // }

    // Owner can fund the contract with ETH to cover gas fees
    function fundContract() external payable onlyOwner {}

    // Fallback function to receive ETH
    receive() external payable {}
}
