// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {MetaNodeStake} from "../src/MetaNodeStake.sol";
import {RewardToken} from "../src/reward.sol";

// import {console} from "forge-std/console.sol";

contract MetaNodeStakeTest is Test {
    MetaNodeStake metaNodeStake;
    RewardToken rewardToken;
    address user = address(0x123);
    address admin = address(0x456);
    uint256 pid = 1;
    uint256 amount = 100;

    function setUp() public {
        rewardToken = new RewardToken();
        metaNodeStake = new MetaNodeStake();
        IERC20 erc20Reward = (IERC20(address(rewardToken)));
        erc20Reward.transfer(address(metaNodeStake), 500000 * 10 ** 18);
        vm.startPrank(admin);
        metaNodeStake.addPool(pid, address(0x789), 50, 5); // 添加一个池
        vm.stopPrank();
    }

    function testPauseUnpauseContract() public {
        vm.startPrank(admin);
        metaNodeStake.pauseContract();
        assertTrue(metaNodeStake.paused(), "Contract should be paused");

        metaNodeStake.unpauseContract();
        assertFalse(metaNodeStake.paused(), "Contract should be unpaused");
        vm.stopPrank();
    }

    function testStake() public {
        uint256 initialBalance = 1000;
        vm.deal(user, initialBalance);
        vm.startPrank(user);

        // 质押100代币
        metaNodeStake.stake(pid, amount);
        assertEq(
            metaNodeStake.getUserInfo(user, pid).stAmount,
            amount,
            "Amount should be staked"
        );
        vm.stopPrank();
    }

    function testUnstake() public {
        uint256 initialBalance = 1000;
        vm.deal(user, initialBalance);
        vm.startPrank(user);
        metaNodeStake.stake(pid, amount);

        metaNodeStake.unstake(pid, amount);
        assertEq(
            metaNodeStake.getUserInfo(user, pid).stAmount,
            0,
            "Amount should be unstaked"
        );
        vm.stopPrank();
    }

    function testClaimReward() public {
        uint256 initialBalance = 1000;
        vm.deal(user, initialBalance);
        vm.startPrank(user);
        metaNodeStake.stake(pid, amount);

        // 假设用户已获得奖励
        metaNodeStake.claimReward(pid);
        vm.stopPrank();
    }
}
