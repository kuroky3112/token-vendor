pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);
    event SellTokens(address seller, uint256 amountOfTokens, uint256 amountOfETH);

    uint256 public constant tokensPerEth = 100;

    YourToken public yourToken;

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // Pay ETH to receive YourToken at the fixed rate
    function buyTokens() public payable {
        require(msg.value > 0, "Send ETH to buy tokens");

        uint256 amountOfTokens = msg.value * tokensPerEth;
        uint256 vendorBalance = yourToken.balanceOf(address(this));
        require(vendorBalance >= amountOfTokens, "Vendor contract does not have enough tokens");

        bool sent = yourToken.transfer(msg.sender, amountOfTokens);
        require(sent, "Failed to transfer token to user");

        emit BuyTokens(msg.sender, msg.value, amountOfTokens);
    }

    // Withdraw all ETH from the contract to the owner
    function withdraw() external onlyOwner {
        uint256 contractBalance = address(this).balance;
        (bool sent, ) = payable(owner()).call{value: contractBalance}("");
        require(sent, "Failed to send Ether");
    }

    // Sell YourToken back to the vendor in exchange for ETH
    function sellTokens(uint256 _amount) external {
        require(_amount > 0, "Specify an amount of token greater than zero");

        uint256 userBalance = yourToken.balanceOf(msg.sender);
        require(userBalance >= _amount, "You have insufficient tokens");

        uint256 ethAmount = _amount / tokensPerEth;
        require(address(this).balance >= ethAmount, "Vendor has insufficient funds");

        bool sent = yourToken.transferFrom(msg.sender, address(this), _amount);
        require(sent, "Failed to transfer tokens from user to vendor");

        (bool success, ) = payable(msg.sender).call{value: ethAmount}("");
        require(success, "Failed to send Ether to the user");

        emit SellTokens(msg.sender, _amount, ethAmount);
    }
}
