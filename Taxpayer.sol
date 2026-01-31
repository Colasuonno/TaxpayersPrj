pragma solidity ^0.8.22;

import "Lottery.sol";

contract Taxpayer {

  uint public age;

  bool public isMarried;

  bool iscontract;

  /* Reference to spouse if person is married, address(0) otherwise */
  address public spouse;


  address  parent1;
  address  parent2;

  /* Constant default income tax allowance */
  uint constant  DEFAULT_ALLOWANCE = 5000;

  /* Constant income tax allowance for Older Taxpayers over 65 */
  uint constant ALLOWANCE_OAP = 7000;

  /* Income tax allowance */
  uint tax_allowance;

  uint income;

  uint256 rev;


  //Parents are taxpayers
  constructor(address p1, address p2) {
    age = 0;
    isMarried = false;
    parent1 = p1;
    parent2 = p2;
    spouse = address(0);
    income = 0;
    tax_allowance = DEFAULT_ALLOWANCE;
    iscontract = true;
  }


  //We require new_spouse != address(0);
  function marry(address new_spouse) public {

    require(new_spouse != address(0));
    // Recursion exit condition
    if (new_spouse == spouse) return;
    require(!isMarried);



    spouse = new_spouse;
    isMarried = true;

    Taxpayer(new_spouse).marry(address(this));

  }

  function divorce() public {

    // Exit condition
    if (!isMarried) return;

    require(spouse != address(0));

    address oldSpouse = spouse;

    spouse = address(0);
    isMarried = false;
    // Reset tax allowance

    tax_allowance = getDefaultTaxAllowance();

    Taxpayer(oldSpouse).divorce();

  }

  /* Transfer part of tax allowance to own spouse */
  function transferAllowance(uint change) public {
    require(isMarried);

    // Prevent underflow (given by solidity)
    require(change <= tax_allowance);

    tax_allowance = tax_allowance - change;

    Taxpayer sp = Taxpayer(address(spouse));
    sp.setTaxAllowance(sp.getTaxAllowance()+change);
  }

  function haveBirthday() public {
    age++;

    if (age == 65){

      // Remove from existing lottery

      // Let's add tax allowance
      tax_allowance += ALLOWANCE_OAP - DEFAULT_ALLOWANCE;

    }

  }


  function getDefaultTaxAllowance() public view returns(uint) {
    return age < 65 ? DEFAULT_ALLOWANCE : ALLOWANCE_OAP;
  }

  function setTaxAllowance(uint ta) public {
    require(Taxpayer(msg.sender).isContract() || Lottery(msg.sender).isContract());
    tax_allowance = ta;
  }
  function getTaxAllowance() public view returns(uint) {
    return tax_allowance;
  }
  function isContract() public view returns(bool){
    return iscontract;
  }

  function joinLottery(address lot, uint256 r) public {

    // Require age
    require(age < 65);

    Lottery l = Lottery(lot);
    l.commit(keccak256(abi.encode(r)));
    rev = r;
  }
  function revealLottery(address lot, uint256 r) public {
    Lottery l = Lottery(lot);
    l.reveal(r);
    rev = 0;
  }

}
