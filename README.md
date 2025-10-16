# FlowSplit 💰

**Multi-Recipient Payment Splitter on Flow EVM**

A smart contract for automatically splitting payments among multiple recipients based on customizable share allocations. Built for the Flow Hackathon.

## 📋 Contract Details

**Contract Address:** `0xd9145CCE52D386f254917e481eB44e9943F39138`

**Network:** Flow EVM

**Hackathon:** Flow Hackathon

**Solidity Version:** ^0.8.0

## 🎯 What is FlowSplit?

FlowSplit is a payment distribution contract that automatically splits incoming payments among multiple recipients based on their allocated shares. Perfect for:

- 💼 **Revenue Sharing**: Split business income among partners
- 👥 **Team Payments**: Distribute project funds to team members
- 🎨 **Creator Royalties**: Share NFT or content revenue
- 🏆 **Prize Distribution**: Split winnings among multiple winners
- 💪 **DAO Treasury**: Distribute funds to contributors

## ✨ Key Features

- **Flexible Share Allocation**: Assign any number of shares to each recipient
- **Automatic Distribution**: Payments split proportionally based on shares
- **Multiple Recipients**: Support unlimited number of payees
- **Individual Payouts**: Release funds to specific recipients
- **Real-time Tracking**: Monitor total received by each recipient
- **Dynamic Management**: Add, remove, or update recipients anytime
- **Transparent**: All transactions recorded on-chain

## 🚀 Quick Start

### Initial Setup

1. **Initialize Contract** (Required - Call this first!)
```solidity
initialize()
```

2. **Add Recipients**
```solidity
addRecipient(0xRecipientAddress, shares)
```

Example:
```solidity
addRecipient(0xAlice, 50)  // Alice gets 50 shares
addRecipient(0xBob, 30)    // Bob gets 30 shares
addRecipient(0xCharlie, 20) // Charlie gets 20 shares
// Total: 100 shares
```

3. **Send Payments**
Simply send ETH/FLOW to the contract address: `0xd9145CCE52D386f254917e481eB44e9943F39138`

4. **Distribute Funds**
```solidity
release() // Distributes to all recipients
```

## 📚 Complete Function Reference

### 🔧 Setup Functions (Owner Only)

#### `initialize()`
Initialize the contract and set the owner. **Must be called once before using the contract.**

```solidity
initialize()
```

#### `addRecipient(address payable _recipient, uint256 _shares)`
Add a new recipient with a specified number of shares.

**Parameters:**
- `_recipient`: Address of the recipient
- `_shares`: Number of shares to allocate (must be > 0)

**Example:**
```solidity
addRecipient(0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb, 25)
```

#### `removeRecipient(address _recipient)`
Remove a recipient from the distribution list.

**Parameters:**
- `_recipient`: Address of the recipient to remove

**Note:** Their unclaimed balance will be redistributed among remaining recipients.

#### `updateShares(address _recipient, uint256 _newShares)`
Update the share allocation for an existing recipient.

**Parameters:**
- `_recipient`: Address of the recipient
- `_newShares`: New number of shares (must be > 0)

**Example:**
```solidity
updateShares(0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb, 50)
```

### 💸 Payment Functions

#### `release()`
Distribute the entire contract balance to all recipients proportionally.

```solidity
release()
```

**Anyone can call this function!** This allows recipients to trigger distributions.

#### `releaseToRecipient(address _recipient)`
Release payment to a specific recipient only.

**Parameters:**
- `_recipient`: Address of the recipient to pay

**Example:**
```solidity
releaseToRecipient(0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb)
```

### 📊 View Functions (Read-Only)

#### `getPendingPayment(address _recipient)`
Check how much a recipient can claim from current balance.

**Returns:** `uint256` - Amount in wei

**Example:**
```solidity
uint256 pending = getPendingPayment(0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb)
```

#### `getRecipientInfo(address _recipient)`
Get detailed information about a recipient.

**Returns:**
- `wallet`: Recipient's address
- `shares`: Number of shares allocated
- `totalReceived`: Total amount received historically
- `sharePercentage`: Percentage in basis points (100 = 1%)

**Example:**
```solidity
(address wallet, uint256 shares, uint256 received, uint256 percentage) = 
    getRecipientInfo(0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb)
```

#### `getAllRecipients()`
Get arrays of all recipients' data.

**Returns:**
- `address[] wallets`: Array of recipient addresses
- `uint256[] shares`: Array of share allocations
- `uint256[] received`: Array of total amounts received

#### `getRecipientCount()`
Get the total number of recipients.

**Returns:** `uint256` - Number of recipients

#### `getContractBalance()`
Get the current balance of the contract.

**Returns:** `uint256` - Balance in wei

#### `totalShares`
Public variable showing total shares allocated.

#### `totalReleased`
Public variable showing total amount distributed historically.

### 🔐 Owner Functions

#### `transferOwnership(address newOwner)`
Transfer contract ownership to a new address.

**Parameters:**
- `newOwner`: Address of the new owner

#### `emergencyWithdraw()`
Emergency function to withdraw all funds to owner. **Use with caution!**

## 💡 Usage Examples

### Example 1: Equal Split (3 People)

```solidity
// Initialize
initialize()

// Add 3 recipients with equal shares
addRecipient(0xAlice, 33)
addRecipient(0xBob, 33)
addRecipient(0xCharlie, 34)
// Total: 100 shares

// Send 1 ETH to contract
// Each receives approximately 0.33 ETH

// Distribute
release()
```

### Example 2: Unequal Split (Revenue Sharing)

```solidity
// Initialize
initialize()

// Founder gets 50%, Team gets 30%, Marketing gets 20%
addRecipient(0xFounder, 50)
addRecipient(0xTeam, 30)
addRecipient(0xMarketing, 20)

// Contract receives 10 ETH
// Founder: 5 ETH, Team: 3 ETH, Marketing: 2 ETH

release()
```

### Example 3: Dynamic Team

```solidity
// Start with 2 members
addRecipient(0xAlice, 50)
addRecipient(0xBob, 50)

// Later, add a new member
addRecipient(0xCharlie, 50)
// Now splits are: Alice 33.3%, Bob 33.3%, Charlie 33.3%

// Or adjust shares
updateShares(0xAlice, 100) // Alice now has higher share
// Alice: 50%, Bob: 25%, Charlie: 25%
```

## 📊 State Variables

| Variable | Type | Description |
|----------|------|-------------|
| `owner` | address | Contract owner address |
| `recipients` | Recipient[] | Array of all recipients |
| `totalShares` | uint256 | Sum of all allocated shares |
| `totalReleased` | uint256 | Total amount distributed historically |
| `recipientIndex` | mapping | Maps address to array index |
| `isRecipient` | mapping | Checks if address is a recipient |

## 📡 Events

### `PaymentReceived(address indexed from, uint256 amount)`
Emitted when the contract receives payment.

### `PaymentReleased(address indexed to, uint256 amount)`
Emitted when funds are released to a recipient.

### `RecipientAdded(address indexed recipient, uint256 shares)`
Emitted when a new recipient is added.

### `RecipientRemoved(address indexed recipient)`
Emitted when a recipient is removed.

### `SharesUpdated(address indexed recipient, uint256 newShares)`
Emitted when a recipient's shares are updated.

## 🌊 Flow EVM Integration

FlowSplit is deployed on Flow EVM, bringing payment splitting to the Flow ecosystem:

- **EVM Compatibility**: Standard Solidity contract on Flow
- **Low Fees**: Benefit from Flow's efficient blockchain
- **Fast Transactions**: Quick distribution execution
- **Flow Ecosystem**: Integrate with Flow dApps and protocols

### Interacting with FlowSplit

**Supported Wallets:**
- MetaMask (configured for Flow EVM)
- Flow Wallet with EVM support
- Any Web3-compatible wallet

**Development Tools:**
- Web3.js / Ethers.js
- Remix IDE
- Hardhat / Foundry

## 🔒 Security Considerations

- ✅ Only owner can add/remove recipients and update shares
- ✅ Anyone can trigger distributions (permissionless payouts)
- ✅ Recipients cannot be zero address
- ✅ Shares must be greater than zero
- ✅ Uses `call` for safe transfers
- ✅ Emergency withdraw for owner in critical situations
- ⚠️ Owner has significant control - ensure owner address is secure
- ⚠️ Test thoroughly before sending large amounts

## ⚠️ Important Notes

### Best Practices

1. **Initialize First**: Always call `initialize()` immediately after deployment
2. **Test Distributions**: Try with small amounts first
3. **Monitor Gas**: Large recipient lists may require more gas for `release()`
4. **Secure Owner Key**: The owner address has critical permissions
5. **Regular Distributions**: Release funds periodically to avoid large balances

### Limitations

- Shares are relative, not absolute percentages
- Removing a recipient doesn't distribute their pending balance
- Emergency withdraw bypasses normal distribution
- Large recipient lists may hit gas limits

## 📝 Example Workflow

```solidity
// 1. Deploy contract
// Contract deployed at: 0xd9145CCE52D386f254917e481eB44e9943F39138

// 2. Initialize (IMPORTANT - Do this first!)
initialize()

// 3. Set up revenue split for a project
addRecipient(0xDeveloper, 40)  // 40% to developer
addRecipient(0xDesigner, 30)   // 30% to designer
addRecipient(0xMarketing, 20)  // 20% to marketing
addRecipient(0xDAO, 10)        // 10% to DAO treasury

// 4. Project generates 5 ETH in revenue
// Send 5 ETH to 0xd9145CCE52D386f254917e481eB44e9943F39138

// 5. Check pending payments
getPendingPayment(0xDeveloper)  // Returns 2 ETH
getPendingPayment(0xDesigner)   // Returns 1.5 ETH

// 6. Distribute to everyone
release()
// Developer receives 2 ETH
// Designer receives 1.5 ETH
// Marketing receives 1 ETH
// DAO receives 0.5 ETH

// 7. Check totals
getRecipientInfo(0xDeveloper)
// Returns: (0xDeveloper, 40, 2000000000000000000, 4000)
```

## 🛠️ Deployment Information

- **Platform**: Flow EVM
- **IDE**: Remix IDE
- **Dependencies**: None (fully self-contained)
- **Initialization**: Manual via `initialize()` function
- **Owner**: Set to address that calls `initialize()`

## 🏆 Flow Hackathon

This project was created for the Flow Hackathon, demonstrating:
- ✅ EVM compatibility on Flow blockchain
- ✅ Practical payment distribution solution
- ✅ Transparent and auditable fund management
- ✅ DeFi infrastructure for the Flow ecosystem

## 🔗 Useful Links

- **Contract Address**: `0xd9145CCE52D386f254917e481eB44e9943F39138`
- [Flow EVM Documentation](https://developers.flow.com/evm/about)
- [Flow EVM Block Explorer](https://evm.flowscan.io/)
- [View Contract on Explorer](https://evm.flowscan.io/address/0xd9145CCE52D386f254917e481eB44e9943F39138)

## ⚖️ License

MIT License

---

**Built with ❤️ for the Flow Hackathon**

*FlowSplit - Split payments, not friendships* 💚
