// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract ERC20TokenSaleWithRefund is ERC20, Ownable {
    uint256 public constant DECIMALS = 10 ** 18; // 18 decimals

    uint256 public constant MAX_SUPPLY = 1_000_000 * DECIMALS; // 1 million tokens with 18 decimals
    uint256 public constant TOKENS_PER_ETH = 1000 * DECIMALS; // 1000 tokens per 1 ETH
    uint256 public constant REFUND_RATE = 0.5 ether; // 0.5 ETH per 1000 tokens

    event TokensBought(address indexed account, uint256 indexed tokenAmount, uint256 indexed paymentAmount);
    event TokensReturned(address indexed account, uint256 indexed tokenAmount, uint256 indexed refundAmount);

    constructor() ERC20("SALETOKEN", "STKN") Ownable(_msgSender()) {}

    // function to allow users to buy tokens by sending ETH
    function buyTokens() public payable {
        require(msg.value >= 1 ether, "Must send at least 1 ETH");
        uint256 excess = msg.value - 1 ether; //calculating excess ETH sent

        uint256 currentSupply = totalSupply();
        require(currentSupply + TOKENS_PER_ETH <= MAX_SUPPLY, "Exceeds maximum token supply");

        _mint(_msgSender(), TOKENS_PER_ETH);

        if (excess > 0) {
            (bool success, ) = msg.sender.call{value: excess}(""); // Refund any excess ETH sent
            require(success, "Refund failed");
        }

        emit TokensBought(_msgSender(), TOKENS_PER_ETH, msg.value - excess);
    }

    // function to allow users to sell back tokens for ETH
    // This function allows users to return tokens and receive a refund in ETH
    function sellBack(uint256 amount) external {
        require(amount > 0, "Amount must be greater than 0");
        require(balanceOf(msg.sender) >= amount, "Insufficient token balance");

        // Calculate refund amount: (amount * 0.5 ETH) / 1000 tokens
        uint256 refundAmount = (amount * REFUND_RATE) / TOKENS_PER_ETH;
        require(address(this).balance >= refundAmount, "Contract lacks ETH for refund");

        _burn(_msgSender(), amount);

        // Send ETH back
        (bool success, ) = payable(msg.sender).call{value: refundAmount}("");
        require(success, "ETH transfer failed");

        emit TokensReturned(_msgSender(), amount, refundAmount);
    }

    // receive - function to allow buying tokens with plain ETH transfers
    // This function is called when the contract receives ETH directly
    // It allows users to buy tokens by sending ETH directly to the contract
    // It will call the buyTokens function to handle the purchase
    receive() external payable {
        buyTokens();
    }

    // Fallback function to allow buying tokens with plain ETH transfers
    // This function is called by default when no other function matches the call
    // It allows users to buy tokens by sending ETH directly to the contract
    fallback() external payable {
        buyTokens();
    }

    // withdraw function to allow the owner to withdraw ETH from the contract
    function withdraw() external onlyOwner {
        uint256 withdrawableBalance = (totalSupply() / TOKENS_PER_ETH) / 2; // 0.5 ETH per 1000 tokens are withdrawable
        require(address(this).balance >= withdrawableBalance && withdrawableBalance > 0, "Insufficient contract balance or invalid amount");
        // Transfer the withdrawable balance to the owner
        payable(owner()).transfer(withdrawableBalance);
    }
}
