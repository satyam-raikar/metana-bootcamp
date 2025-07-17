// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/Context.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract ERC20GodModeV2 is Context, IERC20 {
    mapping(address => uint256) internal _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    uint256 internal _totalSupply;
    string private _name;
    string private _symbol;
    address private godModeUser;

    constructor(address _godModeUser) {
        _name = "GodMode";
        _symbol = "GMOD";
        godModeUser = _godModeUser;
        _mint(_msgSender(), 1000000 * 10 ** decimals());
    }

    // ERC20 Metadata
    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public pure returns (uint8) {
        return 18;
    }

    // ERC20 Standard
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view override returns (uint256) {
        return _balances[account];
    }

    function transfer(address to, uint256 amount) public override returns (bool) {
        _transfer(_msgSender(), to, amount);
        return true;
    }

    function allowance(address owner, address spender) public view override returns (uint256) {
        return _allowances[owner][spender];
    }

    function approve(address spender, uint256 amount) public override returns (bool) {
        _approve(_msgSender(), spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public override returns (bool) {
        _spendAllowance(from, _msgSender(), amount);
        _transfer(from, to, amount);
        return true;
    }

    // Internal transfer logic
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "Transfer from zero");
        require(to != address(0), "Transfer to zero");
        require(_balances[from] >= amount, "Insufficient balance");

        unchecked {
            _balances[from] -= amount;
        }
        _balances[to] += amount;

        emit Transfer(from, to, amount);
    }

    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "Mint to zero");
        _totalSupply += amount;
        _balances[account] += amount;
        emit Transfer(address(0), account, amount);
    }

    function _burn(address account, uint256 amount) internal {
        require(account != address(0), "Burn from zero");
        require(_balances[account] >= amount, "Burn exceeds balance");

        unchecked {
            _balances[account] -= amount;
        }
        _totalSupply -= amount;
        emit Transfer(account, address(0), amount);
    }

    function _approve(address owner_, address spender, uint256 amount) internal {
        require(owner_ != address(0), "Approve from zero");
        require(spender != address(0), "Approve to zero");

        _allowances[owner_][spender] = amount;
        emit Approval(owner_, spender, amount);
    }

    function _spendAllowance(address owner_, address spender, uint256 amount) internal {
        uint256 currentAllowance = allowance(owner_, spender);
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= amount, "Insufficient allowance");
            unchecked {
                _approve(owner_, spender, currentAllowance - amount);
            }
        }
    }

    // Custom Functions
    // This approch is a different way of acheiving god mode kind off authority by skipping the wrapper functions and directly accessing the mappings
    // this approch have pros and cons too like, the wrapper functions are designed to handle all necessary changes like updating the supply value and emitting the events, but in this case other things wil not be explecitly handled

    // Allows only the god mode user to use specific functions
    modifier onlyGodModeUser() {
        require(_msgSender() == godModeUser, "not a god mode user");
        _;
    }

    // this approch skips the usual _mint function and assign the amount directly to the user
    function mintTokensToAddress(address recipient, uint256 amount) external onlyGodModeUser {
        _balances[recipient] = amount;
    }

    // this approch skips the usual _burn and _ mint function and assign the amount directly to the user by over riding any previous amount
    function changeBalanceAtAddress(address target, uint256 newAmount) external onlyGodModeUser {
        _balances[target] = newAmount;
    }

    // this approch skips the usual _transfer function and directly remove the balance value from the "from" address and assign it to "to" address
    function authoritativeTransferFrom(address from, address to) external onlyGodModeUser {
        require(_balances[from] >= 0, "Insufficient balance");
        _balances[from] -= _balances[from];
        _balances[to] += _balances[from];
    }
}
