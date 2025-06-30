// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title ERC20 Token with Sanction Control
/// @author Satyam Raikar
/// @notice This token allows the owner to sanction and unsanction addresses, blocking them from sending or receiving tokens.
/// @dev The contract uses OpenZeppelin's ERC20 and Ownable contracts for standard functionality and ownership control.

contract ERC20Sanction is ERC20, Ownable {
    /// @notice Mapping of sanctioned addresses
    mapping(address => bool) private _sanctionList;

    /// @notice Emitted when an address is sanctioned
    /// @param account The address that was sanctioned
    event AddressAddedToSanctionList(address indexed account);

    /// @notice Emitted when an address is unsanctioned
    /// @param account The address that was unsanctioned
    event AddressRemovedFromSanctionList(address indexed account);

    /// @notice Constructor to initialize token name,symbol, owner and minting tokens to the contract deployer
    constructor() ERC20("Sanctions", "SNS") Ownable(_msgSender()) {
        _mint(_msgSender(), 1000000 * 10**decimals());
    }

    /// @notice Transfer restriction logic to block sanctioned addresses
    /// @dev Overrides OpenZeppelin v5's `_update` hook to enforce sanctions (previous versions of openzeppline ERC20 contracts used `_beforeTokenTransfer` which can be overridden to get same outcome)
    /// @param from Sender address
    /// @param to Recipient address
    /// @param value Amount of tokens being transferred
    function _update(
        address from,
        address to,
        uint256 value
    ) internal override {
        if (from != address(0)) {
            require(!_sanctionList[from], "Sender is sanctioned");
        }
        if (to != address(0)) {
            require(!_sanctionList[to], "Recipient is sanctioned");
        }

        super._update(from, to, value);
    }

    /// @notice Sanction an address to block transfers to/from it
    /// @dev Only the owner can call this function
    /// @param addresses Address's to sanction
    function addAddressToSanctionList(address[] calldata addresses)
        external
        onlyOwner
    {
        for (uint256 i = 0; i < addresses.length; ++i) {
            _sanctionList[addresses[i]] = true;
            emit AddressAddedToSanctionList(addresses[i]);
        }
    }

    /// @notice Remove a previously sanctioned address
    /// @dev Only the owner can call this function
    /// @param addresses Address's to unsanction
    function removeAddressFromSanctionList(address[] calldata addresses)
        external
        onlyOwner
    {
        for (uint256 i = 0; i < addresses.length; ++i) {
            _sanctionList[addresses[i]] = false;
            emit AddressRemovedFromSanctionList(addresses[i]);
        }
    }

    /// @notice Check if an address is currently sanctioned
    /// @param addresses The address to check
    /// @return `true` if sanctioned, `false` otherwise
    function isSanctioned(address addresses) external view returns (bool) {
        return _sanctionList[addresses];
    }
}
