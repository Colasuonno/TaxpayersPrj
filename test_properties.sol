pragma solidity ^0.8.22;
// SPDX-License-Identifier: UNLICENSED

import "./Taxpayer.sol";

contract TestPayer is Taxpayer {


    Taxpayer public testingPayer;


    constructor() Taxpayer(address(0), address(0)) {
        testingPayer = new Taxpayer(address(0), address(0));
    }

    function marryTesting() public {
        marry(address(testingPayer));
    }

    function divorceTesting() public {
        divorce();
    }


    function becomeOld() public {
        for (uint i = 0; i < 65; i++) {
            haveBirthday();
        }
    }

    function echidna_test_part1() public view returns(bool) {
        if (isMarried) {
            Taxpayer actualSpouse = Taxpayer(spouse);
            return actualSpouse.isMarried() && actualSpouse.spouse() == address(this);
        } else {
            return spouse == address(0);
        }
    }


    function echidna_test_spouse_not_null() public view returns (bool) {
        return !isMarried || spouse != address(0);
    }

    function echidna_test_part3() public view returns (bool) {
        if (isMarried) {
            Taxpayer actualSpouse = Taxpayer(spouse);

            uint realMaxAllowance = actualSpouse.getDefaultTaxAllowance() + getDefaultTaxAllowance();

            return actualSpouse.getTaxAllowance() + getTaxAllowance() == realMaxAllowance;

        } else {
            return tax_allowance == getDefaultTaxAllowance();
        }

    }


}
