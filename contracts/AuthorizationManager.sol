// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title AuthorizationManager
 * @notice Validates and consumes one-time withdrawal authorizations
 * @dev Does NOT handle funds. Only validates permissions.
 */
contract AuthorizationManager {

    /// @dev Tracks whether an authorization hash has already been used
    mapping(bytes32 => bool) private usedAuthorization;

    /// @notice Emitted when an authorization is successfully consumed
    event AuthorizationConsumed(bytes32 indexed authorizationHash);

    /**
     * @notice Verifies and consumes a withdrawal authorization
     * @param vault The vault address this authorization is bound to
     * @param recipient The address that will receive funds
     * @param amount The amount authorized for withdrawal
     * @param nonce Unique number to guarantee one-time usage
     * @param chainId Blockchain network identifier
     * @return success True if authorization is valid and consumed
     */
    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        uint256 nonce,
        uint256 chainId
    ) external returns (bool success) {

        // Build deterministic authorization hash
        bytes32 authorizationHash = keccak256(
            abi.encode(
                vault,
                recipient,
                amount,
                nonce,
                chainId
            )
        );

        // Ensure authorization is not reused
        require(!usedAuthorization[authorizationHash], "Authorization already used");

        // Mark authorization as used (state update BEFORE return)
        usedAuthorization[authorizationHash] = true;

        emit AuthorizationConsumed(authorizationHash);

        return true;
    }
}
