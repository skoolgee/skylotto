// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// SkyLotto — USDC lottery: buy tickets, draw winner
contract SkyLotto {
    address public owner;
    address[] public tickets;
    uint256 public ticketPrice = 0.1 ether;
    uint256 public roundId;
    address public lastWinner;
    uint256 public lastPrize;
    event TicketBought(address indexed player, uint256 round);
    event Winner(address indexed winner, uint256 prize, uint256 round);
    constructor() { owner = msg.sender; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function buyTicket() external payable {
        require(msg.value == ticketPrice, "Wrong USDC amount");
        tickets.push(msg.sender);
        emit TicketBought(msg.sender, roundId);
    }
    function draw() external onlyOwner {
        require(tickets.length > 0, "No tickets");
        uint256 idx = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, tickets.length))) % tickets.length;
        lastWinner = tickets[idx];
        lastPrize  = address(this).balance;
        delete tickets;
        roundId++;
        payable(lastWinner).transfer(lastPrize);
        emit Winner(lastWinner, lastPrize, roundId - 1);
    }
    function ticketCount() external view returns (uint256) { return tickets.length; }
    function pot() external view returns (uint256) { return address(this).balance; }
    function setTicketPrice(uint256 p) external onlyOwner { ticketPrice = p; }
}