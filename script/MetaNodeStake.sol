// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {MetaNodeStake} from "../src/MetaNodeStake.sol";

contract MetaNodeStakeScript is Script {
    MetaNodeStake public metaNodeStake;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        metaNodeStake = new MetaNodeStake();

        vm.stopBroadcast();
    }
}
