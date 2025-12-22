// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

interface IERC1155MintableBurnable {
    function mint(
        address to,
        uint256 id,
        uint256 amount,
        bytes calldata data
    ) external;

    function burn(address account, uint256 id, uint256 value) external;

    function burnBatch(
        address account,
        uint256[] calldata ids,
        uint256[] calldata values
    ) external;

    function isApprovedForAll(
        address account,
        address operator
    ) external view returns (bool);

    function balanceOf(
        address account,
        uint256 id
    ) external view returns (uint256);
}

contract TradeContract is Ownable, ReentrancyGuard {
    IERC1155MintableBurnable public immutable tokenContract;

    // cooldown: per-address last mint timestamp (applies to minting tokens 0-2)
    mapping(address => uint256) public lastBaseMintTimestamp;
    uint256 public constant BASE_MINT_COOLDOWN = 60; // 1 minute = 60 seconds

    // exchange rate: how many units of receiveId per 1 unit of giveId
    // exchangeRate[giveId][receiveId] = rate (uint256). 0 means not set/unavailable.
    mapping(uint256 => mapping(uint256 => uint256)) public exchangeRate;

    // allowed base ids
    uint256 public constant MIN_BASE_ID = 0;
    uint256 public constant MAX_BASE_ID = 2;

    // allowed token ids overall (0..6)
    uint256 public constant MAX_TOKEN_ID = 6;

    event BaseMint(address indexed user, uint256 indexed id, uint256 amount);
    event Forged(address indexed user, uint256 indexed targetId);
    event BurnedTop(address indexed user, uint256 indexed id, uint256 amount);
    event Trade(
        address indexed user,
        uint256 indexed giveId,
        uint256 giveAmount,
        uint256 indexed receiveId,
        uint256 receiveAmount
    );
    event ExchangeRateSet(
        uint256 indexed giveId,
        uint256 indexed receiveId,
        uint256 rate
    );

    constructor(address _erc1155Address) Ownable(_msgSender()) {
        require(_erc1155Address != address(0), "zero addr");
        tokenContract = IERC1155MintableBurnable(_erc1155Address);
    }

    // ----------------------
    // Helper / validation
    // ----------------------
    modifier validTokenId(uint256 id) {
        require(id <= MAX_TOKEN_ID, "invalid token id");
        _;
    }

    modifier onlyBaseId(uint256 id) {
        require(id >= MIN_BASE_ID && id <= MAX_BASE_ID, "not base id");
        _;
    }

    // ----------------------
    // Public functions
    // ----------------------

    /// @notice Anyone can mint tokens 0-2 subject to cooldown.
    /// @param id token id in [0,2]
    /// @param amount amount to mint (>=1)
    function mintBase(
        uint256 id,
        uint256 amount
    ) external nonReentrant onlyBaseId(id) {
        require(amount > 0, "amount=0");
        uint256 last = lastBaseMintTimestamp[msg.sender];
        require(
            block.timestamp >= last + BASE_MINT_COOLDOWN,
            "cooldown: wait 60s"
        );
        // mint via external ERC1155 (this contract must have minter rights)
        tokenContract.mint(msg.sender, id, amount, "");
        lastBaseMintTimestamp[msg.sender] = block.timestamp;
        emit BaseMint(msg.sender, id, amount);
    }

    /// @notice Forge tokens 3-6 by burning required base tokens from the caller.
    /// Requirements:
    ///   token 3 <- burn 0 + 1
    ///   token 4 <- burn 1 + 2
    ///   token 5 <- burn 0 + 2
    ///   token 6 <- burn 0 + 1 + 2

    function forge(
        uint256 targetId
    ) external nonReentrant validTokenId(targetId) {
        require(targetId >= 3 && targetId <= 6, "target not forgeable");
        require(
            tokenContract.isApprovedForAll(msg.sender, address(this)),
            "approve this contract first"
        );

        if (targetId == 3) {
            _burnFromUser(msg.sender, 0, 1);
            _burnFromUser(msg.sender, 1, 1);
            tokenContract.mint(msg.sender, 3, 1, "");
            emit Forged(msg.sender, 3);
            return;
        }
        if (targetId == 4) {
            // Using burnBatch for targetId 4: burn token 1 and token 2
            uint256[] memory ids = new uint256[](2);
            ids[0] = 1;
            ids[1] = 2;
            uint256[] memory amounts = new uint256[](2);
            amounts[0] = 1;
            amounts[1] = 1;
            _burnBatchFromUser(msg.sender, ids, amounts);
            tokenContract.mint(msg.sender, 4, 1, "");
            emit Forged(msg.sender, 4);
            return;
        }
        if (targetId == 5) {
            // Using burnBatch for targetId 5: burn token 0 and token 2
            uint256[] memory ids = new uint256[](2);
            ids[0] = 0;
            ids[1] = 2;
            uint256[] memory amounts = new uint256[](2);
            amounts[0] = 1;
            amounts[1] = 1;
            _burnBatchFromUser(msg.sender, ids, amounts);
            tokenContract.mint(msg.sender, 5, 1, "");
            emit Forged(msg.sender, 5);
            return;
        }
        // targetId == 6
        _burnFromUser(msg.sender, 0, 1);
        _burnFromUser(msg.sender, 1, 1);
        _burnFromUser(msg.sender, 2, 1);
        tokenContract.mint(msg.sender, 6, 1, "");
        emit Forged(msg.sender, 6);
    }

    function _burnBatchFromUser(
        address user,
        uint256[] memory ids,
        uint256[] memory amounts
    ) internal {
        tokenContract.burnBatch(user, ids, amounts);
    }

    // ----------------------
    // Burn tokens 3-6 (no return)
    // ----------------------
    /// @notice Burn your tokens 3-6 for no reward (explicit function to make intent clear)
    function burnTop(
        uint256 id,
        uint256 amount
    ) external nonReentrant validTokenId(id) {
        require(id >= 3 && id <= 6, "only 3-6 allowed here");
        require(amount > 0, "amount=0");
        require(
            tokenContract.isApprovedForAll(msg.sender, address(this)),
            "approve this contract first"
        );
        _burnFromUser(msg.sender, id, amount);
        emit BurnedTop(msg.sender, id, amount);
    }

    // ----------------------
    // Trading any token for base tokens (0-2) at admin-configured rates
    // ----------------------
    /// @notice Trade (burn) `giveId` from caller and receive `rate * giveAmount` of `receiveId` (receiveId in 0..2).
    /// Requires this contract to be approved for burning caller's tokens.
    function tradeForBase(
        uint256 giveId,
        uint256 giveAmount,
        uint256 receiveId
    ) external nonReentrant validTokenId(giveId) onlyBaseId(receiveId) {
        require(giveAmount > 0, "giveAmount=0");
        uint256 rate = exchangeRate[giveId][receiveId];
        require(rate > 0, "rate not set");
        require(
            tokenContract.isApprovedForAll(msg.sender, address(this)),
            "approve this contract first"
        );

        // Burn given tokens from user
        _burnFromUser(msg.sender, giveId, giveAmount);

        // Mint the correct amount of base tokens to user
        uint256 amountToMint = giveAmount * rate;
        tokenContract.mint(msg.sender, receiveId, amountToMint, "");

        emit Trade(msg.sender, giveId, giveAmount, receiveId, amountToMint);
    }

    // ----------------------
    // Admin functions
    // ----------------------

    /// @notice Set exchange rate: how many units of `receiveId` per 1 unit of `giveId`.
    /// @dev Only owner.
    function setExchangeRate(
        uint256 giveId,
        uint256 receiveId,
        uint256 rate
    ) external onlyOwner validTokenId(giveId) validTokenId(receiveId) {
        require(receiveId <= MAX_BASE_ID, "receive must be base (0-2)");
        exchangeRate[giveId][receiveId] = rate;
        emit ExchangeRateSet(giveId, receiveId, rate);
    }

    // ----------------------
    // Internal helpers
    // ----------------------
    function _burnFromUser(address user, uint256 id, uint256 amount) internal {
        // Using burn on external ERC1155; this call will succeed only if this contract is approved as operator
        tokenContract.burn(user, id, amount);
    }

    // ----------------------
    // View helpers for UI / frontends
    // ----------------------
    function canMintBase(address user) external view returns (bool) {
        return
            block.timestamp >= lastBaseMintTimestamp[user] + BASE_MINT_COOLDOWN;
    }

    function getExchangeRate(
        uint256 giveId,
        uint256 receiveId
    ) external view returns (uint256) {
        return exchangeRate[giveId][receiveId];
    }
}
