// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./FundingRecipient.sol";

contract CrowdFund {
    FundingRecipient public fundingRecipient;

    constructor(address fundingRecipientAddress) {
        fundingRecipient = FundingRecipient(fundingRecipientAddress);
    }

    mapping(address => uint256) public balances;
    uint256 public constant threshold = 1 ether;
    uint256 public deadline = block.timestamp + (block.chainid == 11155111 ? 2 hours : 30 seconds);
    bool public openToWithdraw;
    bool private finalized;

    event Contribution(address contributor, uint256 value);
    error AlreadyCompleted();
    error TooEarly(uint256 deadline, uint256 currentTimestamp);
    error NotOpenToWithdraw();
    error WithdrawTransferFailed(address to, uint256 amount);

    function contribute() public payable {
        if (finalized || block.timestamp > deadline) revert AlreadyCompleted();
        balances[msg.sender] = balances[msg.sender] + msg.value;
        emit Contribution(msg.sender, msg.value);
    }

    receive() external payable {
        contribute();
    }

    function timeLeft() public view returns (uint256) {
        if (block.timestamp >= deadline) return 0;
        return deadline - block.timestamp;
    }

    function execute() public {
        if (finalized) revert AlreadyCompleted();
        if (block.timestamp <= deadline) revert TooEarly(deadline, block.timestamp);
        finalized = true;
        uint256 raised = address(this).balance;
        if (raised < threshold) {
            openToWithdraw = true;
            return;
        }
        fundingRecipient.complete{ value: raised }();
    }

    function withdraw() public {
        if (!openToWithdraw) revert NotOpenToWithdraw();
        uint256 refund = balances[msg.sender];
        if (refund == 0) return;
        delete balances[msg.sender];
        (bool ok, ) = payable(msg.sender).call{ value: refund }("");
        if (!ok) revert WithdrawTransferFailed(msg.sender, refund);
    }
}
