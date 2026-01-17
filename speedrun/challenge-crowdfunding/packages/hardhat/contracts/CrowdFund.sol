// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./FundingRecipient.sol";

contract CrowdFund {
    /////////////////
    /// Errors //////
    /////////////////

    // Errors go here...

error NotOpenToWithDraw();
error WithdrawTransferFailed(address to, uint256 amount);

error TooEaryl(uint256 deadline, uint256 currentTimestamp);
error AlreadyCompleted();



    //////////////////////
    /// State Variables //
    //////////////////////

    FundingRecipient public fundingRecipient;
    mapping(address=> uint256) public balances;

    bool public opentToWithdraw ;

    uint256 public deadline = block.timestamp + 100 seconds;

    uint256 public constant threshold = 3 ether;





    ////////////////
    /// Events /////
    ////////////////
    event Contribution(address, uint256);
    // Events go here...

    ///////////////////
    /// Modifiers /////
    ///////////////////

    modifier notCompleted() {
        if ( fundingRecipient.completed()) revert AlreadyCompleted();
        _;
    }

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address fundingRecipientAddress) {
        fundingRecipient = FundingRecipient(fundingRecipientAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    function contribute() public payable {
        balances[msg.sender] += msg.value;
        emit Contribution(msg.sender, msg.value);
        console.log("contribute");
    }

    function withdraw() public {
        if (!opentToWithdraw) revert NotOpenToWithDraw();
        uint256 balance = balances[msg.sender];

        balances[msg.sender] = 0;
        (bool success, ) = msg.sender.call{value: balance}("");
        if (!success)
            revert WithdrawTransferFailed(msg.sender, balance);

    }

    function execute() public {
        if (  block.timestamp <= deadline) revert TooEaryl(deadline, block.timestamp);

        if (address(this).balance >= threshold) {
            fundingRecipient.complete{value: address(this).balance}();
        }
        else {
            opentToWithdraw = true;
        }
    }

    receive() external payable {
        contribute();
    }

    ////////////////////////
    /// View Functions /////
    ////////////////////////

    function timeLeft() public view returns (uint256) {
        return deadline > block.timestamp ? deadline - block.timestamp: 0;

    }
}
