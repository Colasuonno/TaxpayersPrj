pragma solidity ^0.8.22;
// SPDX-License-Identifier: UNLICENSED
import "Taxpayer.sol";

contract Lottery {
address owner;
address[] joined;
mapping (address => bytes32) public commits;
mapping (address => uint) reveals;
address[] revealed;

uint256 startTime;
uint256 revealTime;
uint256 endTime;
uint256 period;
bool iscontract;

// Initialize the registry with the lottery period.
 constructor(uint p) {
  period = p;
  startTime = 0;
  endTime = 0;
  iscontract=true;
 } 


//If the lottery has not started, anyone can invoke a lottery.
function startLottery() public {
  require (startTime == 0);
  //startTime current time. Users send their committed value
  startTime = block.timestamp;
  //revealTime  time for revealing. User reveal their value
  revealTime = startTime+period;
  //endTime a winner can be computed
  endTime = revealTime+period;
}

function hasJoined(address payer) private view returns(bool) {
  for (uint i = 0;i < joined.length; i++){
    if (joined[i] == payer) return true;
  }
  return false;
}

//A taxpayer send his own commitment. 
function commit(bytes32 y) public {
  require(block.timestamp >= startTime);

  // Check for no duplicate commits
  require(!hasJoined(msg.sender));
  joined.push(msg.sender);
  commits[msg.sender] = y;
}

//A valid taxpayer who sent his own commitment, sends the revealing value.
function reveal(uint256 rev) public {

  require(hasJoined(msg.sender));

  require(block.timestamp >= revealTime);
  require(keccak256(abi.encode(rev))==commits[msg.sender]);
  revealed.push(msg.sender);
  reveals[msg.sender] = uint(rev);
  
}

//Ends the lottery and compute the winner.
function endLottery() public {
  require(block.timestamp >= endTime);
  uint total = 0;
  for (uint i = 0; i < revealed.length; i++)
    total+= reveals[revealed[i]];
  Taxpayer(revealed[total%revealed.length]).setTaxAllowance(7000);
  startTime = 0;
  revealTime=0;
  endTime = 0;
  delete joined;
}
  function isContract() public view returns(bool) {
    return iscontract;
  }

  function getRevealed() public view returns(address[] memory) {
    return revealed;
  }

  function getJoined() public view returns(address[] memory) {
    return joined;
  }

}
