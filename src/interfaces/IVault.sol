// SPDX-License-Identifier: MIT

pragma solidity >= 0.8.26;

interface IVault {
    function deposit(address token, uint256 amount) external;
    function withdraw(address token, uint256 amount) external;
    function setAllowedToken(address token) external;
    function removeAllowedToken(address token) external;
    function balances(address account) external view returns (uint256);
    function depositToStrategy(address investor, address token, uint256 amount) external;
}
