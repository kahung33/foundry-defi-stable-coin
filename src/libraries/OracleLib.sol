//SPDX-License-Identifier: MIT

pragma solidity  ^0.8.18;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

/*
    @title OracleLib
    @author Luna Ayase
    @notice This library is used to check the Chainlink Orable for stale data.
    If price is stable, the function will revert, and render the DSCEngine functions unusable.
    We want the DSCEngine to be freeze if prices become stable.
*/
library OracleLib {
    error OrableLib_StalePrice();
    uint256 private constant TIMEOUT = 3 hours; // 3 * 60 * 60 = 10800 seconds
    function staleCheckLastestRoundData(AggregatorV3Interface priceFeed) 
    public 
    view 
    returns(uint80, int256, uint256, uint256, uint80) {
        (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = priceFeed.latestRoundData();

        uint256 secondsSince = block.timestamp - updatedAt;

        // Price is stale if it was updated more than 1 hour ago
        if (secondsSince > TIMEOUT) {
            revert OrableLib_StalePrice();
        }

        return (roundId, answer, startedAt, updatedAt, answeredInRound);
    }
}