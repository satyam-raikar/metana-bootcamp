// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract NFTStakingVault is Ownable {
    IERC721 public nft;
    IERC20 public rewardToken;

    uint256 public rewardRate = 10 * 1e18; // 10 tokens per day
    uint256 public rewardInterval = 86400; // 24 hours in seconds

    struct StakeInfo {
        address staker;
        uint256 stakedAt;
        uint256 lastClaimed;
    }
    // Mapping from token ID to stake information
    mapping(uint256 => StakeInfo) public stakes;

    event Staked(address indexed user, uint256 indexed tokenId);
    event Withdrawn(address indexed user, uint256 indexed tokenId);
    event Claimed(address indexed user, uint256 indexed tokenId, uint256 reward);

    constructor(address _nft, address _rewardToken) Ownable(msg.sender) {
        nft = IERC721(_nft);
        rewardToken = IERC20(_rewardToken);
    }

    // Stake an NFT
    // User must own the NFT and it must not be already staked
    function stake(uint256 _tokenId) external {
        require(nft.ownerOf(_tokenId) == msg.sender, "Not owner of NFT");
        require(stakes[_tokenId].staker == address(0), "Already staked");

        nft.transferFrom(msg.sender, address(this), _tokenId);

        stakes[_tokenId] = StakeInfo({staker: msg.sender, stakedAt: block.timestamp, lastClaimed: block.timestamp});

        emit Staked(msg.sender, _tokenId);
    }

    // Claim rewards for a staked NFT
    // User must be the staker of the NFT. Rewards are calculated based on the time since last claim
    function claim(uint256 _tokenId) external {
        StakeInfo storage info = stakes[_tokenId];
        require(info.staker == msg.sender, "Not staker");

        uint256 reward = calculateRewards(_tokenId);
        require(reward > 0, "No rewards");

        info.lastClaimed = block.timestamp;
        require(rewardToken.transfer(msg.sender, reward), "Transfer failed");

        emit Claimed(msg.sender, _tokenId, reward);
    }

    // Withdraw an NFT
    // User must be the staker of the NFT
    function withdraw(uint256 _tokenId) external {
        StakeInfo memory info = stakes[_tokenId];
        require(info.staker == msg.sender, "Not staker");

        delete stakes[_tokenId];

        nft.transferFrom(address(this), msg.sender, _tokenId);

        emit Withdrawn(msg.sender, _tokenId);
    }

    // Calculate rewards for a staked NFT
    // Rewards are based on the time since last claim and the reward rate. Returns the amount of reward tokens earned
    function calculateRewards(uint256 _tokenId) public view returns (uint256) {
        StakeInfo memory info = stakes[_tokenId];
        if (info.staker == address(0)) return 0;

        uint256 timeElapsed = block.timestamp - info.lastClaimed;
        return (timeElapsed / rewardInterval) * rewardRate;
    }

    function setRewardRate(uint256 _newRate) external onlyOwner {
        rewardRate = _newRate;
    }

    function setRewardInterval(uint256 _interval) external onlyOwner {
        rewardInterval = _interval;
    }

    function setNFTAddress(address _nft) external onlyOwner {
        nft = IERC721(_nft);
    }

    function setRewardTokenAddress(address _rewardToken) external onlyOwner {
        rewardToken = IERC20(_rewardToken);
    }

    function getStakeInfo(uint256 _tokenId) external view returns (address staker, uint256 stakedAt, uint256 lastClaimed) {
        StakeInfo memory info = stakes[_tokenId];
        return (info.staker, info.stakedAt, info.lastClaimed);
    }

    function getTimeUntilNextReward(uint256 _tokenId) external view returns (uint256) {
        StakeInfo memory info = stakes[_tokenId];
        if (info.staker == address(0)) return 0;

        uint256 nextTime = info.lastClaimed + rewardInterval;
        if (block.timestamp >= nextTime) return 0;
        return nextTime - block.timestamp;
    }

    function isStaked(uint256 _tokenId) external view returns (bool) {
        return stakes[_tokenId].staker != address(0);
    }

    function getStakerOf(uint256 _tokenId) external view returns (address) {
        return stakes[_tokenId].staker;
    }
}
