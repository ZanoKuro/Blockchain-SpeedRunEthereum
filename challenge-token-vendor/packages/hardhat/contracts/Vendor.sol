pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    YourToken public immutable yourToken;

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    uint256 public constant tokensPerEth = 100;
    error InvalidEthAmount();
    error InvalidTokenAmount();
    error InsufficientVendorTokenBalance(uint256 available, uint256 required);
    error InsufficientVendorEthBalance(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);
    event BuyTokens(address indexed buyer, uint256 amountOfETH, uint256 amountOfTokens);
    event SellTokens(address indexed seller, uint256 amountOfTokens, uint256 amountOfETH);

    function _sendEth(address recipient, uint256 value) private {
        (bool ok, ) = payable(recipient).call{ value: value }("");
        if (!ok) revert EthTransferFailed(recipient, value);
    }

    function buyTokens() external payable {
        if (msg.value == 0) revert InvalidEthAmount();
        uint256 quantity = tokensPerEth * msg.value;
        uint256 stock = yourToken.balanceOf(address(this));
        if (quantity > stock) revert InsufficientVendorTokenBalance(stock, quantity);
        require(yourToken.transfer(msg.sender, quantity), "Token payment failed");
        emit BuyTokens(msg.sender, msg.value, quantity);
    }

    function sellTokens(uint256 amount) external {
        if (amount == 0) revert InvalidTokenAmount();
        uint256 payout = amount / tokensPerEth;
        uint256 cash = address(this).balance;
        if (payout > cash) revert InsufficientVendorEthBalance(cash, payout);
        require(yourToken.transferFrom(msg.sender, address(this), amount), "Token collection failed");
        _sendEth(msg.sender, payout);
        emit SellTokens(msg.sender, amount, payout);
    }

    function withdraw() external onlyOwner {
        _sendEth(owner(), address(this).balance);
    }
}
