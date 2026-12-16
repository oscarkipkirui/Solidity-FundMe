// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.30;
import {FundMe} from "../src/FundMe.sol";
import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    
    function run() external returns (FundMe) {
        HelperConfig helperConfig = new HelperConfig();
        FundMe fundMe;
        (address priceFeed) = helperConfig.activeNetworkConfig();

        vm.startBroadcast();
        fundMe = new FundMe(priceFeed);
        vm.stopBroadcast();
        return fundMe;
    }
}
