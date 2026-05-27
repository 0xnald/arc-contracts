// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {MarketFactory} from "../src/MarketFactory.sol";

/**
 * Deploy script — deploys MarketFactory against Arc native USDC.
 *
 * USAGE:
 *   1. Make sure your .env has DEPLOYER_PRIVATE_KEY set
 *   2. Set USDC_ADDRESS=0x3600000000000000000000000000000000000000
 *   3. Run: forge script script/Deploy.s.sol:Deploy --rpc-url $ARC_TESTNET_RPC_URL --broadcast
 *
 * After deploy, copy the printed addresses into your frontend config.
 */
contract Deploy is Script {
    function run() external returns (MarketFactory factory) {
        uint256 deployerPrivateKey = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        address usdcAddress = vm.envAddress("USDC_ADDRESS");

        console2.log("==========================================");
        console2.log("Deploying as:", deployer);
        console2.log("Network chainid:", block.chainid);
        console2.log("Using USDC at:", usdcAddress);
        console2.log("==========================================");

        vm.startBroadcast(deployerPrivateKey);

        factory = new MarketFactory(usdcAddress);
        console2.log("MarketFactory deployed at:", address(factory));

        vm.stopBroadcast();

        console2.log("==========================================");
        console2.log("Deployment complete!");
        console2.log("Add these to your frontend .env.local:");
        console2.log("NEXT_PUBLIC_USDC_ADDRESS=", usdcAddress);
        console2.log("NEXT_PUBLIC_FACTORY_ADDRESS=", address(factory));
        console2.log("==========================================");
    }
}
