// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DEX {
    IERC20 public immutable token;

    constructor(address tokenAddr) {
        token = IERC20(tokenAddr);
    }

    uint256 public totalLiquidity;
    mapping(address => uint256) public liquidity;
    error DexAlreadyInitialized();
    error TokenTransferFailed();
    error InvalidEthAmount();
    error InvalidTokenAmount();
    error InsufficientTokenBalance(uint256 available, uint256 required);
    error InsufficientTokenAllowance(uint256 available, uint256 required);
    error InsufficientLiquidity(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);
    event EthToTokenSwap(address swapper, uint256 tokenOutput, uint256 ethInput);
    event TokenToEthSwap(address swapper, uint256 tokensInput, uint256 ethOutput);
    event LiquidityProvided(address liquidityProvider, uint256 liquidityMinted, uint256 ethInput, uint256 tokensInput);
    event LiquidityRemoved(
        address liquidityRemover,
        uint256 liquidityWithdrawn,
        uint256 tokensOutput,
        uint256 ethOutput
    );

    function init(uint256 tokens) public payable returns (uint256 initialLiquidity) {
        if (totalLiquidity > 0) revert DexAlreadyInitialized();
        if (msg.value == 0) revert InvalidEthAmount();
        if (tokens == 0) revert InvalidTokenAmount();
        initialLiquidity = address(this).balance;
        liquidity[msg.sender] = initialLiquidity;
        totalLiquidity = initialLiquidity;
        if (!token.transferFrom(msg.sender, address(this), tokens)) revert TokenTransferFailed();
    }

    function getLiquidity(address lp) public view returns (uint256 lpLiquidity) {
        return liquidity[lp];
    }

    function price(uint256 xInput, uint256 xReserves, uint256 yReserves) public pure returns (uint256 yOutput) {
        uint256 net = 997 * xInput;
        return (yReserves * net) / (net + 1000 * xReserves);
    }

    function _collect(uint256 units) private {
        uint256 available = token.balanceOf(msg.sender);
        if (units > available) revert InsufficientTokenBalance(available, units);
        uint256 limit = token.allowance(msg.sender, address(this));
        if (units > limit) revert InsufficientTokenAllowance(limit, units);
        if (!token.transferFrom(msg.sender, address(this), units)) revert TokenTransferFailed();
    }

    function _pay(uint256 value) private {
        (bool ok, ) = payable(msg.sender).call{ value: value }("");
        if (!ok) revert EthTransferFailed(msg.sender, value);
    }

    function ethToToken() public payable returns (uint256 tokenOutput) {
        if (msg.value == 0) revert InvalidEthAmount();
        tokenOutput = price(msg.value, address(this).balance - msg.value, token.balanceOf(address(this)));
        if (!token.transfer(msg.sender, tokenOutput)) revert TokenTransferFailed();
        emit EthToTokenSwap(msg.sender, tokenOutput, msg.value);
    }

    function tokenToEth(uint256 tokenInput) public returns (uint256 ethOutput) {
        if (tokenInput == 0) revert InvalidTokenAmount();
        ethOutput = price(tokenInput, token.balanceOf(address(this)), address(this).balance);
        _collect(tokenInput);
        _pay(ethOutput);
        emit TokenToEthSwap(msg.sender, tokenInput, ethOutput);
    }

    function deposit() public payable returns (uint256 tokensDeposited) {
        if (msg.value == 0) revert InvalidEthAmount();
        uint256 oldEth = address(this).balance - msg.value;
        uint256 shares = (totalLiquidity * msg.value) / oldEth;
        tokensDeposited = 1 + (token.balanceOf(address(this)) * msg.value) / oldEth;
        liquidity[msg.sender] += shares;
        totalLiquidity += shares;
        _collect(tokensDeposited);
        emit LiquidityProvided(msg.sender, shares, msg.value, tokensDeposited);
    }

    function withdraw(uint256 amount) public returns (uint256 ethAmount, uint256 tokenAmount) {
        uint256 shares = liquidity[msg.sender];
        if (amount > shares) revert InsufficientLiquidity(shares, amount);
        ethAmount = (address(this).balance * amount) / totalLiquidity;
        tokenAmount = (token.balanceOf(address(this)) * amount) / totalLiquidity;
        totalLiquidity -= amount;
        liquidity[msg.sender] = shares - amount;
        if (!token.transfer(msg.sender, tokenAmount)) revert TokenTransferFailed();
        _pay(ethAmount);
        emit LiquidityRemoved(msg.sender, amount, tokenAmount, ethAmount);
    }
}
