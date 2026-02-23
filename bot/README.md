#  BoltLoans

> Bitcoin-backed lending on Stacks. Deposit sBTC, borrow STX - instantly.

BoltLoans is a decentralized lending protocol built on the Stacks blockchain using Clarity smart contracts. Users lock sBTC as collateral and receive STX loans, keeping their Bitcoin exposure while unlocking liquidity. No intermediaries. No custodians. Just code.


## How It Works
```
  Borrower                  BoltLoans Contract              Borrower
     |                             |                            |
     |-- deposit sBTC ------------>|                            |
     |                             |-- transfer STX ----------->|
     |                             |                            |
     |                        [Loan Open]                       |
     |                             |                            |
     |-- repay STX + interest ---->|                            |
     |                             |-- return sBTC ------------>|
     |                        [Loan Closed]
```

1. **Deposit** - The borrower transfers sBTC collateral into the contract.
2. **Borrow** - The protocol transfers STX to the borrower, up to the maximum allowed by the collateral ratio.
3. **Hold** - Interest accrues per block at a 5% annual rate.
4. **Repay** - The borrower repays STX (principal + interest) to reclaim their sBTC.
5. **Liquidate** - If the collateral ratio drops below 130%, any external party can liquidate the position and receive the collateral + a 10% bonus.

---

## Protocol Parameters

| Parameter | Value | Description |
|---|---|---|
| Minimum Collateral Ratio | **150%** | Required to open a loan |
| Liquidation Threshold | **130%** | Ratio at which a loan can be liquidated |
| Liquidation Bonus | **10%** | Bonus paid to liquidators |
| Annual Interest Rate | **5%** | Accrued per block (~52,560 blocks/year) |
| Min Loan Amount | **1 STX** | Minimum borrow amount |
| Min Collateral | **0.001 sBTC** | Minimum collateral deposit |

---

## Smart Contract Functions

### Public Functions

#### `open-loan (collateral-sats uint) (borrow-amount uint)`
Opens a new loan. Transfers sBTC from the caller as collateral and sends STX to the caller.
```clarity
(contract-call? .bolt-loans open-loan u1000000 u300000000)
```

#### `add-collateral (additional-sats uint)`
Adds more sBTC collateral to an existing open loan, improving the collateral ratio.
```clarity
(contract-call? .bolt-loans add-collateral u500000)
```

#### `repay-loan (repay-amount uint)`
Repays part or all of the outstanding debt (principal + interest). Full repayment returns sBTC collateral to the borrower.
```clarity
(contract-call? .bolt-loans repay-loan u300000000)
```

#### `liquidate (borrower principal)`
Liquidates an undercollateralized loan. The caller repays the full debt and receives the collateral.
```clarity
(contract-call? .bolt-loans liquidate 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Read-Only Functions

| Function | Description |
|---|---|
| `get-loan (borrower)` | Returns full loan details for a borrower |
| `get-total-debt (borrower)` | Returns current total debt including pending interest |
| `get-collateral-ratio-for (borrower)` | Returns current collateral ratio in basis points |
| `get-max-borrow (collateral-sats)` | Returns max borrowable STX for a given collateral |
| `is-liquidatable (borrower)` | Returns true if loan is eligible for liquidation |
| `get-protocol-stats` | Returns global protocol metrics |

### Admin Functions

| Function | Access | Description |
|---|---|---|
| `update-btc-price (price)` | Oracle only | Updates BTC/STX price |
| `set-price-oracle (principal)` | Owner only | Transfers oracle role |
| `set-paused (bool)` | Owner only | Emergency pause/unpause |

---

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.7.0+
- [Deno](https://deno.land/) v1.28+

### Installation
```bash
# Clone the repository
git clone https://github.com/faithfulness672/BoltLoans.git
cd boltloans

# Verify setup
clarinet check
```

### Local Development
```bash
# Start a local Stacks devnet
clarinet integrate

# Open the Clarinet console for interactive testing
clarinet console
```

**Example - Open a loan in the console:**
```clarity
;; Set sender to borrower account
::set_tx_sender ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5

;; Open a loan: 1,000,000 sats collateral, borrow 300 STX
(contract-call? .bolt-loans open-loan u1000000 u300000000)

;; Check loan details
(contract-call? .bolt-loans get-loan 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)

;; Check max borrow for given collateral
(contract-call? .bolt-loans get-max-borrow u1000000)
```

## Architecture
```
boltloans/
├── Clarinet.toml                 # Project config and devnet accounts
├── contracts/
│   ├── bolt-loans.clar           # Core lending protocol
│   └── sbtc-token.clar           # sBTC mock (for local testing)
├── tests/
│   └── bolt-loans_test.ts        # Full test suite
└── README.md
```

### Interest Accrual Model

Interest is calculated using simple interest accrued per block:
```
interest = loan_amount x (ANNUAL_RATE / 10000) x (blocks_elapsed / BLOCKS_PER_YEAR)
```

Interest is lazily accrued - it is calculated and stored on the loan record whenever any state-changing function is called (repay, add-collateral, liquidate).

### Collateral Ratio Formula
```
collateral_ratio = (collateral_value_in_stx / total_debt) x 10000
```

Where collateral value is computed using the oracle-provided BTC/STX price.

---

## Roadmap

- [ ] Multi-collateral support (STX, xBTC)
- [ ] Decentralized price oracle integration (Pyth, RedStone)
- [ ] Partial liquidations
- [ ] Flash loans
- [ ] Governance token and DAO
- [ ] Frontend dApp
- [ ] Mainnet deployment