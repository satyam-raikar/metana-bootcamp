// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface INFT {
    function safeMint(address to) external;
}

contract ERC20NFTBuyMinter {
    IERC20 public paymentToken;
    INFT public nft;
    uint256 public constant decimals = 1e18;
    uint256 public constant PRICE = 10 * decimals;
    address public paymentAddress;

    constructor(address _paymentToken, address _nft, address _paymentAddress) {
        paymentToken = IERC20(_paymentToken);
        nft = INFT(_nft);
        paymentAddress = _paymentAddress;
    }

    function mint() external {
        require(paymentToken.transferFrom(msg.sender, paymentAddress, PRICE), "Payment failed");
        nft.safeMint(msg.sender);
    }
}
