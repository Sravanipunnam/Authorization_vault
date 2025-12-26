// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IAuthorizationManager {
    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        uint256 nonce,
        uint256 chainId
    ) external returns (bool);
}

/**
 * @title SecureVault
 * @notice Holds ETH and executes withdrawals only after authorization
 */
contract SecureVault {

    IAuthorizationManager public authorizationManager;
    uint256 public vaultBalance;

    event Deposit(address indexed from, uint256 amount);
    event Withdrawal(address indexed to, uint256 amount);

    constructor(address _authorizationManager) {
        require(_authorizationManager != address(0), "Invalid auth manager");
        authorizationManager = IAuthorizationManager(_authorizationManager);
    }

    /**
     * @notice Accept ETH deposits
     */
    receive() external payable {
        vaultBalance += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    /**
     * @notice Withdraw ETH after authorization
     * @param recipient Receiver of ETH
     * @param amount Amount to withdraw
     * @param nonce Unique authorization nonce
     */
    function withdraw(
        address recipient,
        uint256 amount,
        uint256 nonce
    ) external {
        require(recipient != address(0), "Invalid recipient");
        require(amount > 0, "Invalid amount");
        require(vaultBalance >= amount, "Insufficient balance");

        // Ask AuthorizationManager for permission
        bool authorized = authorizationManager.verifyAuthorization(
            address(this),
            recipient,
            amount,
            nonce,
            block.chainid
        );

        require(authorized, "Authorization failed");

        // 🔐 Update state BEFORE transferring value
        vaultBalance -= amount;

        // Transfer ETH
        (bool sent, ) = recipient.call{value: amount}("");
        require(sent, "ETH transfer failed");

        emit Withdrawal(recipient, amount);
    }
}
