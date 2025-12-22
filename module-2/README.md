# 📁 Metana Assignments – Module Tracker

This directory contains **Metana Assignments**, where each assignment is divided into multiple **self-contained modules**. Every module focuses on a specific topic or feature relevant to the assignment and includes source code, supporting documentation, and examples if applicable.

---

## 📦 Modules

### ✅ Module 2

---

#### ✨ Build an NFT contract and integrate it on OpenSea

-   📄 [`module-2/1_NFTCollection/ERC721.sol`](./contracts/module-2/1_NFTCollection/ERC721.sol)
    -   🔗 [`ERC721 - Sepolia Contract Address`](https://sepolia.etherscan.io/address/0xd81E01667011cE8c31fDE5D740738161e0613231)
-   🎯 **Focus:** Creates a 10-item NFT collection with image-based traits and metadata.
-   🆓 **Minting:** Public users can mint for free (no ETH/Token required).
-   🛍 **OpenSea Ready:**
    -   Supports OpenSea metadata standards.
    -   Verifiable and tradeable on Sepolia
-   ⚙️ **Functions:**
    -   `safeMint()` – Free minting

---

#### ✨ Create an NFT that can be minted with an ERC20 token

-   📄 [`module-2/2_NFTBuyWithERC20/ERC20.sol`](./contracts/module-2/2_NFTBuyWithERC20/ERC20.sol)
    -   🔗 [`ERC20 - Sepolia Contract Address`](https://sepolia.etherscan.io/address/0xCA489a8a31A3792CDAC346ff4F77895899D31a0e)
-   📄 [`module-2/2_NFTBuyWithERC20/ERC721_WithMinter.sol`](./contracts/module-2/2_NFTBuyWithERC20/ERC721_WithMinter.sol)
    -   🔗 [`ERC721_WithMinter - Sepolia Contract Address`](hhttps://sepolia.etherscan.io/address/0xDbD34413D8838d7A04d0e28a289839288189fe10)
-   📄 [`module-2/2_NFTBuyWithERC20/ERC20NFTBuyMinter.sol`](./contracts/module-2/2_NFTBuyWithERC20/ERC20NFTBuyMinter.sol)
    -   🔗 [`ERC20NFTBuyMinter - Sepolia Contract Address`](https://sepolia.etherscan.io/address/0xCC21B737119104cCa321Cc12325b86fE59285a76)

-   🔗 [`Example Mint Tx`](https://sepolia.etherscan.io/tx/0x2ddea85f1f8ce167a4675ac100d96507755a80423a8e7319c8b465c6b14281aa)

-   🎯 **Focus:** Users can mint an NFT by paying with a custom ERC20 token.
-   🧩 **Three-Part System:**
    -   `ERC20` – Standard ERC20 (18 decimals).
    -   `ERC721_WithMinter` – ERC721 NFT collection with minter functionality so that other contract can mint on receiving payments.
    -   `ERC20NFTBuyMinter` – Handles ERC20 payments transfers and NFT minting.
-   💰 **Tokenomics**
    -   Mint cost: 10 ERC20 tokens per NFT.
    -   User must approve MintManager to spend tokens before minting.
-   🔐 **Security:**
    -   Payment ERC20 Tokens are transfered to seperate Vault or Wallet
-   ⚙️ **Functions:**
    -   `mint()` – Free minting ERC20 tokens (open minitng for testing)
    -   `approve()` – Required before minting.
    -   `mintWithERC20()` – Triggers ERC20 deduction & NFT mint.

---

#### ✨ Staking NFTs

-   📄 [`module-2/3_NFTStaking/ERC20.sol`](./contracts/module-2/3_NFTStaking/ERC20.sol)
    -   🔗 [`ERC20 - Sepolia Contract Address`](https://sepolia.etherscan.io/address/0xCA489a8a31A3792CDAC346ff4F77895899D31a0e)
-   📄 [`module-2/3_NFTStaking/ERC721.sol`](./contracts/module-2/3_NFTStaking/ERC721.sol)
    -   🔗 [`ERC721 - Sepolia Contract Address`](https://sepolia.etherscan.io/address/0x0c3710e06c7f937534b5ca6653601f162639580d)
-   📄 [`module-2/3_NFTStaking/NFTStakingVault.sol`](./contracts/module-2/3_NFTStaking/NFTStakingVault.sol)
    -   🔗 [`NFTStakingVault - Sepolia Contract Address`](https://sepolia.etherscan.io/address/0xe3acd439ce8adff7b1f971738a622b5e31438239)

-   🔗 [`Example Staking Tx`](https://sepolia.etherscan.io/tx/0x6b2ee545b9d207307ce79fb22ad454c0f1353e5e9194f3068859daebc545bbd7)

-   🎯 **Focus:** Stake NFTs to earn 10 ERC20 tokens every 24 hours.
-   🧩 **Three-Part System:**
    -   `StakeToken` – Standard ERC20 (18 decimals).
    -   `StakeableNFT` – ERC721 NFT collection.
    -   `NFTStakingVault` – Handles NFT custody, rewards, and withdrawals.
-   💵 **Rewards:**
    -   10 tokens per 24-hour cycle per NFT.
    -   User can stake multiple NFT's for additional individual rewards
-   🔐 **Security:**
    -   Only NFT owner can withdraw.
    -   Staked NFTs not locked asper requirment.
    -   Rewards cannot be gamed by re-staking (lastclaimed timestamp logic).
-   ⚙️ **Functions:**
    -   `stake()` – Send NFT to contract.
    -   `claim()` – Claim accumulated ERC20 rewards.
    -   `withdraw()` – Withdraw NFT anytime.
    -   `getStakeInfo()` – Returns staking details for a given NFT.

&nbsp;

---

<details>
<summary>
🧰 Tooling & Version Info
</summary>
This project is built and tested using the following versions:

| Tool    | Version   |
| ------- | --------- |
| Node.js | `v24.3.0` |
| npm     | `11.4.2`  |

</details>

---

<details>
<summary>
⚙️ Project Setup Instructions
</summary>
Follow the steps below to set up the environment:

1. **Copy the contracts or Clone the Repository in Remix IDE**
2. **Deploy necessary contracts directly using Remix Dashboard**

</details>
