# 📁 Metana Assignments – Module Tracker

This directory contains **Metana Assignments**, where each assignment is divided into multiple **self-contained modules**. Every module focuses on a specific topic or feature relevant to the assignment and includes source code, supporting documentation, and examples if applicable.

---

## 📦 Modules

### ✅ Module 1

---

#### ✨ ERC20 with God Mode Balance Control

-   📄 [`module1/ERC20GodModeV1.sol`](./contracts/module-1/ERC20GodModeV1.sol)
-   📄 [`module1/ERC20GodModeV2.sol`](./contracts/module-1/ERC20GodModeV2.sol)
-   🎯 **Focus:** Enables a privileged account (`godModeUser`) to:
    -   Mint tokens to any address.
    -   Reset an address’s balance arbitrarily.
    -   Force-transfer tokens between addresses.
-   🛠 **Includes two approaches:**
    -   **Approach 1 (Safe):** Uses standard ERC20 internals (`_mint`, `_burn`, `_transfer`).
    -   **Approach 2 (Unsafe):** Directly modifies `_balances` mapping.
-   🧱 **Deployment:**
    -   `npx hardhat ignition deploy ./ignition/modules/module-1/deploy_godModeV1.js`
    -   `npx hardhat ignition deploy ./ignition/modules/module-1/deploy_godModeV2.js`

---

#### 🚫 ERC20 with Sanctions

-   📄 [`module1/ERC20Sanction.sol`](./contracts/module-1/ERC20Sanction.sol)
-   🎯 **Focus:** Implements centralized mechanism to block sanctioned addresses from:
    -   Sending tokens.
    -   Receiving tokens.
-   🔐 **Authority Functions:**
    -   Add sanctioned addresses.
    -   Remove sanctioned addresses.
-   🔍 **Public Helper Functions:**
    -   View current list of sanctioned accounts.
-   🧱 **Deployment:**
    -   `npx hardhat ignition deploy ./ignition/modules/module-1/deploy_sanction.js`

---

#### 💰 Token Sale with Cap

-   📄 [`module1/ERC20TokenSale.sol`](./contracts/module-1/ERC20TokenSale.sol)
-   🎯 **Focus:** Allows public minting of tokens based on ETH payments.
-   💵 **Tokenomics:**
    -   Users mint **1000 tokens for 1 ETH**.
    -   Token has **18 decimals**.
    -   **Max supply capped at 1 million tokens**.
-   ⚙️ **Functions:**
    -   `buyTokens()` – for token minting.
    -   `withdraw()` – allows owner to collect ETH.
    -   `receive()` & `fallback()` – support direct ETH transfers.
-   🧱 **Deployment:**
    -   `npx hardhat ignition deploy ./ignition/modules/module-1/deploy_tokenSale.js`

---

#### 💸 Token Sale with Refund

-   📄 [`module1/ERC20TokenSaleWithRefund.sol`](./contracts/module-1/ERC20TokenSaleWithRefund.sol)
-   🎯 **Focus:** Users can:
    -   **Buy** tokens at fixed rate: 1000 tokens for 1 ETH.
    -   **Sell back** tokens for **0.5 ETH per 1000 tokens** (supports ratio-based amounts).
-   ⚖️ **Constraints:**
    -   Total supply capped at 1 million tokens.
    -   Refund fails if contract lacks enough ETH.
-   🧱 **Deployment:**
    -   `npx hardhat ignition deploy ./ignition/modules/module-1/deploy_tokenSaleWithRefund.js`

&nbsp;

---

<details>
<summary>
🧰 Tooling & Version Info
</summary>
This project is built and tested using the following versions:

| Tool                   | Version   |
| ---------------------- | --------- |
| Node.js                | `v24.3.0` |
| npm                    | `11.4.2`  |
| Hardhat                | `^2.25.0` |
| OpenZeppelin Contracts | `^5.3.0`  |

</details>

---

<details>
<summary>
⚙️ Project Setup Instructions
</summary>
Follow the steps below to set up the environment:

1. **Clone the Repository**

    ```bash
    git clone <your-repo-url>
    cd <project-directory>
    ```

2. **Initialize a Hardhat Project**

    ```bash
    npm init -y
    npm install --save-dev hardhat@^2.25.0
    npx hardhat
    ```

3. **Install OpenZeppelin Contracts**

    ```bash
    npm install @openzeppelin/contracts@^5.3.0
    ```

4. **Compile the Contracts**

    ```bash
    npx hardhat compile
    ```

5. **Deploy a Module (Example)**

    ```bash
    npx hardhat ignition deploy ./ignition/modules/module-1/deploy_godModeV1.js
    ```

6. **(Optional) Run Tests**

    ```bash
    npx hardhat test
    ```

    </details>
