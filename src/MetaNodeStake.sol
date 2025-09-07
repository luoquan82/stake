// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "@openzeppelin/contracts/interfaces/IERC20.sol";

contract MetaNodeStake {
    address public owner;
    bool public paused;

    struct Pool {
        address stTokenAddress; // 质押代币地址
        uint256 poolWeight; // 池权重
        uint256 lastRewardBlock; // 最后奖励计算的区块
        uint256 accMetaNodePerST; // 每个质押代币的MetaNode数量
        uint256 stTokenAmount; // 池中的总质押代币数量
        uint256 minDepositAmount; // 最小质押金额
        uint256 unstakeLockedBlocks; // 解除质押锁定区块数
    }

    struct User {
        uint256 stAmount; // 用户质押的代币数量
        uint256 finishedMetaNode; // 已领取的MetaNode数量
        uint256 pendingMetaNode; // 待领取的MetaNode数量
        uint256[] requests; // 解除质押请求列表
    }

    mapping(uint256 => Pool) public pools;
    mapping(address => mapping(uint256 => User)) public users;

    event PoolAdded(
        uint256 indexed pid,
        address stTokenAddress,
        uint256 minDepositAmount,
        uint256 unstakeLockedBlocks
    );
    event PoolUpdated(
        uint256 indexed pid,
        uint256 poolWeight,
        uint256 minDepositAmount,
        uint256 unstakeLockedBlocks
    );
    event Staked(address indexed user, uint256 indexed pid, uint256 amount);
    event Unstaked(address indexed user, uint256 indexed pid, uint256 amount);
    event RewardClaimed(
        address indexed user,
        uint256 indexed pid,
        uint256 amount
    );
    event ContractPaused();
    event ContractUnpaused();

    modifier onlyOwner() {
        require(msg.sender == owner, "Not the owner");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "Contract is paused");
        _;
    }

    modifier whenPaused() {
        require(paused, "Contract is not paused");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function getUserInfo(
        address user,
        uint256 pid
    ) external view returns (User memory) {
        return users[user][pid];
    }

    function pauseContract() external onlyOwner whenNotPaused {
        paused = true;
        emit ContractPaused();
    }

    function unpauseContract() external onlyOwner whenPaused {
        paused = false;
        emit ContractUnpaused();
    }

    function addPool(
        uint256 pid,
        address stTokenAddress,
        uint256 minDepositAmount,
        uint256 unstakeLockedBlocks
    ) external {
        pools[pid] = Pool({
            stTokenAddress: stTokenAddress,
            poolWeight: 1,
            lastRewardBlock: block.number,
            accMetaNodePerST: 0,
            stTokenAmount: 0,
            minDepositAmount: minDepositAmount,
            unstakeLockedBlocks: unstakeLockedBlocks
        });
        emit PoolAdded(
            pid,
            stTokenAddress,
            minDepositAmount,
            unstakeLockedBlocks
        );
    }

    function updatePool(
        uint256 pid,
        uint256 poolWeight,
        uint256 minDepositAmount,
        uint256 unstakeLockedBlocks
    ) external onlyOwner {
        Pool storage pool = pools[pid];
        pool.poolWeight = poolWeight;
        pool.minDepositAmount = minDepositAmount;
        pool.unstakeLockedBlocks = unstakeLockedBlocks;
        emit PoolUpdated(
            pid,
            poolWeight,
            minDepositAmount,
            unstakeLockedBlocks
        );
    }

    function stake(uint256 pid, uint256 amount) external whenNotPaused {
        require(
            amount >= pools[pid].minDepositAmount,
            "Amount below minimum deposit"
        );
        IERC20 stToken = IERC20(pools[pid].stTokenAddress);
        require(
            stToken.transferFrom(msg.sender, address(this), amount),
            "Transfer failed"
        );

        User storage user = users[msg.sender][pid];
        user.stAmount += amount;
        pools[pid].stTokenAmount += amount;

        emit Staked(msg.sender, pid, amount);
    }

    function unstake(uint256 pid, uint256 amount) external whenNotPaused {
        User storage user = users[msg.sender][pid];
        require(user.stAmount >= amount, "Insufficient staked amount");
        require(amount > 0, "Invalid amount");

        user.stAmount -= amount;
        pools[pid].stTokenAmount -= amount;

        emit Unstaked(msg.sender, pid, amount);
    }

    function claimReward(uint256 pid) external whenNotPaused {
        User storage user = users[msg.sender][pid];
        uint256 reward = user.pendingMetaNode;
        require(reward > 0, "No rewards to claim");

        user.pendingMetaNode = 0;

        // Assuming reward is MetaNode tokens, transfer reward
        IERC20 stToken = IERC20(pools[pid].stTokenAddress);
        require(stToken.transfer(msg.sender, reward), "Reward transfer failed");

        emit RewardClaimed(msg.sender, pid, reward);
    }

    // You can add logic for rewarding users based on pool weight, staking duration, etc.
    function updateRewards(uint256 pid) external {
        // Add logic for updating reward calculations
    }
}
