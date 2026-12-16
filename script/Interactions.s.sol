// SPDX-License-Identifier: MIT
pragma solidity ^0.8.32;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE =  0.1 ether ;
    function fundFundMe(address mostDeployedAddress) public  {

        vm.startBroadcast();
        
        FundMe(payable(mostDeployedAddress)).fund{value: SEND_VALUE}();

        vm.stopBroadcast();
        
        console.log("Funded FundMe with $: ", SEND_VALUE);
    }
    function run() external {
        address mostRecentDeployedAddress = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        
        fundFundMe(mostRecentDeployedAddress);
        
        
    }

}
contract WithdrawFundMe is Script{
    function withdrawFundMe(address mostRecentDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentDeployed)).withdraw();
        vm.stopBroadcast();
    }
    function run ()external {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        
        withdrawFundMe(mostRecentDeployed);
        
    }
}