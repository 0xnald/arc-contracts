// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {MarketFactory} from "../src/MarketFactory.sol";

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
}

/**
 * SeedMarketsV2 — creates one curated market per run on the native-USDC factory.
 *
 * USAGE:
 *   MARKET_ID=1 forge script script/SeedMarketsV2.s.sol:SeedMarketsV2 \
 *     --rpc-url "$ARC_TESTNET_RPC_URL" \
 *     --chain-id 5042002 \
 *     --broadcast \
 *     --skip-simulation
 *
 * Required .env:
 *   DEPLOYER_PRIVATE_KEY=0x...
 *   FACTORY_ADDRESS=0x26f2DA9B3C9359CFd94bb74d0970A136e182d395
 *   USDC_ADDRESS=0x3600000000000000000000000000000000000000
 *
 * Categories:
 *   crypto, arc, politics, macro, tech, sports, culture
 */
contract SeedMarketsV2 is Script {
    uint256 internal constant LIQUIDITY = 100 * 10 ** 6; // 100 USDC, 6 decimals

    struct MarketSpec {
        string question;
        string criteria;
        string category;
        uint256 duration;
    }

    function run() external {
        uint256 pk = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address factoryAddr = vm.envAddress("FACTORY_ADDRESS");
        address usdcAddr = vm.envAddress("USDC_ADDRESS");
        uint256 marketId = vm.envUint("MARKET_ID");
        address deployer = vm.addr(pk);

        require(marketId >= 1 && marketId <= 12, "MARKET_ID must be 1..12");

        MarketFactory factory = MarketFactory(factoryAddr);
        IERC20 usdc = IERC20(usdcAddr);
        MarketSpec memory spec = _marketSpec(marketId);

        uint256 balance = usdc.balanceOf(deployer);
        console2.log("Deployer:", deployer);
        console2.log("Factory:", factoryAddr);
        console2.log("USDC:", usdcAddr);
        console2.log("Market ID:", marketId);
        console2.log("Category:", spec.category);
        console2.log("Liquidity:", LIQUIDITY);
        console2.log("USDC balance:", balance);

        require(balance >= LIQUIDITY, "Insufficient USDC for 100 USDC seed");

        vm.startBroadcast(pk);

        require(usdc.approve(factoryAddr, LIQUIDITY), "USDC approve failed");

        address market = factory.createMarket(
            spec.question,
            spec.criteria,
            spec.category,
            block.timestamp + spec.duration,
            LIQUIDITY
        );

        vm.stopBroadcast();

        console2.log("Created market:", market);
        console2.log("Question:", spec.question);
        console2.log("Total markets in factory:", factory.marketsCount());
    }

    function _marketSpec(uint256 marketId) internal pure returns (MarketSpec memory spec) {
        if (marketId == 1) {
            return MarketSpec({
                question: "Will Bitcoin close above $150,000 by end of 2026?",
                criteria: "Resolves YES if BTC/USD spot price closes above $150,000 on any single day in 2026 according to the Coinbase exchange spot price. Resolves NO if the price never crosses that threshold during 2026.",
                category: "crypto",
                duration: 220 days
            });
        }

        if (marketId == 2) {
            return MarketSpec({
                question: "Will Circle's Arc network launch mainnet before October 1, 2026?",
                criteria: "Resolves YES if Circle officially announces that Arc Layer 1 mainnet is live and accepting external user transactions before October 1, 2026 (00:00 UTC). Announcement must come from an official Circle channel (blog, X account @circle, or press release).",
                category: "arc",
                duration: 130 days
            });
        }

        if (marketId == 3) {
            return MarketSpec({
                question: 'Will Donald Trump say "Make America Great Again" in his next public speech?',
                criteria: 'Resolves YES if Donald Trump uses the phrase "Make America Great Again" (verbatim) in any public speech, rally, or recorded address before the end date. Source: official transcripts or major news network recordings.',
                category: "politics",
                duration: 14 days
            });
        }

        if (marketId == 4) {
            return MarketSpec({
                question: "Will Bitcoin close above $80,000 on May 31, 2026?",
                criteria: "Resolves YES if the BTC/USD spot price closes above $80,000 on May 31, 2026 (UTC) according to the Coinbase exchange spot price. Otherwise resolves NO.",
                category: "crypto",
                duration: 7 days
            });
        }

        if (marketId == 5) {
            return MarketSpec({
                question: "Will the Federal Reserve cut rates at the June 2026 FOMC meeting?",
                criteria: "Resolves YES if the Federal Open Market Committee announces a reduction in the federal funds rate target range at the meeting concluding in June 2026. Otherwise resolves NO. Source: federalreserve.gov.",
                category: "macro",
                duration: 30 days
            });
        }

        if (marketId == 6) {
            return MarketSpec({
                question: "Will the United States enter a technical recession during 2026?",
                criteria: "Resolves YES if the United States records two consecutive quarters of negative real GDP growth at any point during calendar year 2026, as reported by the Bureau of Economic Analysis (bea.gov). Otherwise resolves NO.",
                category: "macro",
                duration: 220 days
            });
        }

        if (marketId == 7) {
            return MarketSpec({
                question: "Will OpenAI publicly claim AGI achievement before 2027?",
                criteria: "Resolves YES if OpenAI publishes an official statement, blog post, or research paper claiming to have achieved Artificial General Intelligence before January 1, 2027. The claim must come from an official OpenAI channel and explicitly use the term AGI.",
                category: "tech",
                duration: 220 days
            });
        }

        if (marketId == 8) {
            return MarketSpec({
                question: "Will Ethereum's market cap surpass Bitcoin's before 2027?",
                criteria: "Resolves YES if Ethereum's total market capitalization exceeds Bitcoin's at any point before January 1, 2027, sustained for at least 24 hours per CoinGecko data. Otherwise resolves NO.",
                category: "crypto",
                duration: 220 days
            });
        }

        if (marketId == 9) {
            return MarketSpec({
                question: "Will USDC's circulating supply exceed $100 billion in 2026?",
                criteria: "Resolves YES if USDC's circulating supply, as reported by Circle's transparency page (circle.com/usdc), exceeds $100 billion at any point during 2026. Otherwise resolves NO.",
                category: "crypto",
                duration: 220 days
            });
        }

        if (marketId == 10) {
            return MarketSpec({
                question: "Will Apple announce dedicated AI glasses at any 2026 event?",
                criteria: "Resolves YES if Apple officially announces a standalone AI-powered glasses product (separate from Vision Pro) at any keynote, press event, or product launch during 2026. Source must be apple.com or an official Apple newsroom announcement.",
                category: "tech",
                duration: 220 days
            });
        }

        if (marketId == 11) {
            return MarketSpec({
                question: "Will Brazil win the 2026 FIFA World Cup?",
                criteria: "Resolves YES if Brazil wins the final match of the 2026 FIFA World Cup, hosted across the United States, Canada, and Mexico. Otherwise resolves NO. Source: fifa.com.",
                category: "sports",
                duration: 60 days
            });
        }

        return MarketSpec({
            question: "Will Taylor Swift announce a new world tour by end of 2026?",
            criteria: "Resolves YES if Taylor Swift officially announces a new multi-country concert tour (minimum 10 dates) before December 31, 2026 (UTC). Source: taylorswift.com or @taylorswift13 official channels.",
            category: "culture",
            duration: 220 days
        });
    }
}
