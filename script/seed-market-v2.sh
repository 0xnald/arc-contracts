#!/usr/bin/env bash
set -euo pipefail

if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  source .env
  set +a
fi

: "${ARC_TESTNET_RPC_URL:?Set ARC_TESTNET_RPC_URL in .env}"
: "${DEPLOYER_PRIVATE_KEY:?Set DEPLOYER_PRIVATE_KEY in .env}"
: "${FACTORY_ADDRESS:?Set FACTORY_ADDRESS in .env}"
: "${USDC_ADDRESS:?Set USDC_ADDRESS in .env}"
: "${MARKET_ID:?Set MARKET_ID=1..12}"

LIQUIDITY=100000000
NOW=$(date +%s)

case "$MARKET_ID" in
  1)
    QUESTION='Will Bitcoin close above $150,000 by end of 2026?'
    CRITERIA='Resolves YES if BTC/USD spot price closes above $150,000 on any single day in 2026 according to the Coinbase exchange spot price. Resolves NO if the price never crosses that threshold during 2026.'
    CATEGORY='crypto'
    DURATION=$((220 * 24 * 60 * 60))
    ;;
  2)
    QUESTION="Will Circle's Arc network launch mainnet before October 1, 2026?"
    CRITERIA="Resolves YES if Circle officially announces that Arc Layer 1 mainnet is live and accepting external user transactions before October 1, 2026 (00:00 UTC). Announcement must come from an official Circle channel (blog, X account @circle, or press release)."
    CATEGORY='arc'
    DURATION=$((130 * 24 * 60 * 60))
    ;;
  3)
    QUESTION='Will Donald Trump say "Make America Great Again" in his next public speech?'
    CRITERIA='Resolves YES if Donald Trump uses the phrase "Make America Great Again" (verbatim) in any public speech, rally, or recorded address before the end date. Source: official transcripts or major news network recordings.'
    CATEGORY='politics'
    DURATION=$((14 * 24 * 60 * 60))
    ;;
  4)
    QUESTION='Will Bitcoin close above $80,000 on May 31, 2026?'
    CRITERIA='Resolves YES if the BTC/USD spot price closes above $80,000 on May 31, 2026 (UTC) according to the Coinbase exchange spot price. Otherwise resolves NO.'
    CATEGORY='crypto'
    DURATION=$((7 * 24 * 60 * 60))
    ;;
  5)
    QUESTION='Will the Federal Reserve cut rates at the June 2026 FOMC meeting?'
    CRITERIA='Resolves YES if the Federal Open Market Committee announces a reduction in the federal funds rate target range at the meeting concluding in June 2026. Otherwise resolves NO. Source: federalreserve.gov.'
    CATEGORY='macro'
    DURATION=$((30 * 24 * 60 * 60))
    ;;
  6)
    QUESTION='Will the United States enter a technical recession during 2026?'
    CRITERIA='Resolves YES if the United States records two consecutive quarters of negative real GDP growth at any point during calendar year 2026, as reported by the Bureau of Economic Analysis (bea.gov). Otherwise resolves NO.'
    CATEGORY='macro'
    DURATION=$((220 * 24 * 60 * 60))
    ;;
  7)
    QUESTION='Will OpenAI publicly claim AGI achievement before 2027?'
    CRITERIA='Resolves YES if OpenAI publishes an official statement, blog post, or research paper claiming to have achieved Artificial General Intelligence before January 1, 2027. The claim must come from an official OpenAI channel and explicitly use the term AGI.'
    CATEGORY='tech'
    DURATION=$((220 * 24 * 60 * 60))
    ;;
  8)
    QUESTION="Will Ethereum's market cap surpass Bitcoin's before 2027?"
    CRITERIA="Resolves YES if Ethereum's total market capitalization exceeds Bitcoin's at any point before January 1, 2027, sustained for at least 24 hours per CoinGecko data. Otherwise resolves NO."
    CATEGORY='crypto'
    DURATION=$((220 * 24 * 60 * 60))
    ;;
  9)
    QUESTION="Will USDC's circulating supply exceed \$100 billion in 2026?"
    CRITERIA="Resolves YES if USDC's circulating supply, as reported by Circle's transparency page (circle.com/usdc), exceeds \$100 billion at any point during 2026. Otherwise resolves NO."
    CATEGORY='crypto'
    DURATION=$((220 * 24 * 60 * 60))
    ;;
  10)
    QUESTION='Will Apple announce dedicated AI glasses at any 2026 event?'
    CRITERIA='Resolves YES if Apple officially announces a standalone AI-powered glasses product (separate from Vision Pro) at any keynote, press event, or product launch during 2026. Source must be apple.com or an official Apple newsroom announcement.'
    CATEGORY='tech'
    DURATION=$((220 * 24 * 60 * 60))
    ;;
  11)
    QUESTION='Will Brazil win the 2026 FIFA World Cup?'
    CRITERIA='Resolves YES if Brazil wins the final match of the 2026 FIFA World Cup, hosted across the United States, Canada, and Mexico. Otherwise resolves NO. Source: fifa.com.'
    CATEGORY='sports'
    DURATION=$((60 * 24 * 60 * 60))
    ;;
  12)
    QUESTION='Will Taylor Swift announce a new world tour by end of 2026?'
    CRITERIA='Resolves YES if Taylor Swift officially announces a new multi-country concert tour (minimum 10 dates) before December 31, 2026 (UTC). Source: taylorswift.com or @taylorswift13 official channels.'
    CATEGORY='culture'
    DURATION=$((220 * 24 * 60 * 60))
    ;;
  *)
    echo "MARKET_ID must be 1..12" >&2
    exit 1
    ;;
esac

ENDS_AT=$((NOW + DURATION))

echo "Creating market $MARKET_ID"
echo "Category: $CATEGORY"
echo "Liquidity: $LIQUIDITY"
echo "Question: $QUESTION"

cast send "$USDC_ADDRESS" \
  "approve(address,uint256)" \
  "$FACTORY_ADDRESS" \
  "$LIQUIDITY" \
  --rpc-url "$ARC_TESTNET_RPC_URL" \
  --private-key "$DEPLOYER_PRIVATE_KEY"

cast send "$FACTORY_ADDRESS" \
  "createMarket(string,string,string,uint256,uint256)" \
  "$QUESTION" \
  "$CRITERIA" \
  "$CATEGORY" \
  "$ENDS_AT" \
  "$LIQUIDITY" \
  --rpc-url "$ARC_TESTNET_RPC_URL" \
  --private-key "$DEPLOYER_PRIVATE_KEY" \
  --gas-limit 5000000
