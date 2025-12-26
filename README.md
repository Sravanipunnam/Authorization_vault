# Authorization-Governed Vault System for Controlled Asset Withdrawals

## Overview

This project implements a secure **authorization-governed vault system** for controlled withdrawals of native blockchain currency (ETH).

The system intentionally separates **fund custody** and **permission validation** into two independent on-chain contracts. This mirrors real-world decentralized architectures where trust boundaries are split to reduce risk, improve clarity, and preserve critical security invariants.

Withdrawals are only executed after an explicit authorization is validated on-chain, and **each authorization can be used exactly once**.

---

## System Architecture

The system consists of **two smart contracts**:

### 1. SecureVault
- Holds pooled ETH
- Accepts deposits from any address
- Executes withdrawals only after authorization approval
- Maintains internal balance accounting
- Never performs cryptographic verification itself

### 2. AuthorizationManager
- Validates withdrawal permissions
- Tracks authorization usage
- Enforces exactly-once execution
- Prevents replay attacks
- Does not handle funds

### Interaction Flow
- User → SecureVault.withdraw()
- ↓
- SecureVault → AuthorizationManager.
-  verifyAuthorization()
- ↓
- AuthorizationManager validates & consumes - authorization
- ↓
- SecureVault updates state → transfers ETH → emits event


---

## Authorization Design

Withdrawal permissions are generated **off-chain** and validated **on-chain**.

Each authorization is deterministically bound to:
- Vault contract address
- Recipient address
- Withdrawal amount
- Blockchain `chainId`
- Unique nonce


## 🔁 Replay Protection

- Each authorization hash is stored **on-chain**
- Once consumed, reuse is **permanently prevented**
- Reusing the same authorization will **revert deterministically**

---

## 🔐 Security Guarantees & Invariants

The system enforces the following guarantees:

- Authorizations are consumed **exactly once**
- Vault balance **never becomes negative**
- State is updated **before** transferring value
- Unauthorized callers **cannot influence privileged state**
- Cross-vault replay attacks are **prevented**
- Cross-chain replay attacks are **prevented**
- Reentrancy attempts **cannot succeed**
- Partial execution failures **revert atomically**

## 📦 Contract Behavior

### Deposits
- Any address may deposit ETH into the vault
- Deposits emit a `Deposit` event for observability

### Withdrawals

Withdrawals succeed **only if**:

- A valid authorization is provided
- `AuthorizationManager` confirms the authorization
- The authorization has **not been used before**
- The vault has **sufficient balance**

All invalid withdrawal attempts **revert deterministically**.
