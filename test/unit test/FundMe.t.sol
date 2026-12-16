//SPDX-License-Identifier:MIT
pragma solidity ^0.8.30;
import {Test,console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    address priceFeed = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    FundMe fundMe;
    address USER = makeAddr("user");
    uint256 constant STARTING_BALANCE = 10e18;
    uint256 constant SEND_VALUE = 10e18;
    uint256 constant GAS_PRICE = 1;

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }
    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER,STARTING_BALANCE);
    }
    function testMinDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }
    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.getOwner(), msg.sender);
        console.log(msg.sender);
        console.log(address(this));
    }
    function testPriceFeedIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        console.log("version =",  version );
        assertEq(version, 4);
    }
    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        fundMe.fund();
    }
    function testFundUpdatesDataStructure () public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(address(USER));
        assertEq(amountFunded,10e18);

    }
    function testAddsFunderToArrayOfFunders() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        assertEq(fundMe.getFunder(0),USER);
    }
    function testonlyOwnerCanWthdraw() public funded {
        vm.prank(USER);
       vm.expectRevert();
       fundMe.withdraw();
        
       
    }
    function testWithdrawWithSingleFunder() public funded {
        uint256 startingOwnersBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        vm.txGasPrice(GAS_PRICE);
        uint256 gasStart = gasleft();
        

        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        uint256 gasLeft = gasleft();
        uint256 gasUsed =  (gasStart - gasLeft) * tx.gasprice;
        console.log(gasUsed);


        uint256 endingOwnersBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(endingOwnersBalance, (startingOwnersBalance + startingFundMeBalance));
    }
    function testwithdrawWithMultipleFunders() public funded {
        //we have to fund the contract with multiple funders 
        //first we have to create multiple addresses that will fun our contract
        //already we have one funded  
        uint160 numberOfFunders = 10;
        uint160 startingIndex = 1; 
        for (uint160 i = startingIndex; i > numberOfFunders; ++i ){
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }
          uint256 startingOwnersBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

         uint256 endingOwnersBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq((startingOwnersBalance + startingFundMeBalance ), (endingOwnersBalance + endingFundMeBalance) );


        
    }
    
}