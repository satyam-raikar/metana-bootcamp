// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

contract ERC20GodModeV1 is ERC20, ERC20Burnable {
    address public godModeUser;

    constructor(address _godModeUser) ERC20("GodMode", "GMOD") {
        godModeUser = _godModeUser; // setting the godMode user that can access special authorataive functions
        _mint(_msgSender(), 1000000 * 10 ** decimals()); //premint 1M tokens to the contract deployer
    }

    // Allows only the god mode user to use specific functions
    modifier onlyGodModeUser() {
        require(_msgSender() == godModeUser, "not a god mode user");
        _;
    }

    // Calls the _mint function to mint any amount of tokens to the intended address
    function mintTokensToAddress(address to, uint256 amount) public onlyGodModeUser {
        _mint(to, amount);
    }

    // Changes the balance at a specific address (reset/burn then mint)
    function changeBalanceAtAddress(address target, uint256 newAmount) external onlyGodModeUser {
        uint256 currentBalance = balanceOf(target);

        // the balance is first fetched and then burned so that the new amount is not added into old balance
        if (currentBalance > 0) {
            _burn(target, currentBalance);
        }
        // the check can be removed if the intension is to set user balance to 0
        if (newAmount > 0) {
            _mint(target, newAmount);
        }
    }

    // Transfers tokens from any address to another without allowance (authorized override)
    function authoritativeTransferFrom(address from, address to, uint256 amount) external onlyGodModeUser {
        _transfer(from, to, amount);
    }
}
