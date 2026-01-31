pragma solidity ^0.8.22;
// SPDX-License-Identifier: UNLICENSED

import "./Taxpayer.sol";

contract TestLotteryPayer is Taxpayer {


    Taxpayer[] public committers;
    mapping(address => uint) totalWins;
    uint totalLotteries;
    address[] public joinedLotteryCommitters;
    mapping(address => uint256) public commitValues;
    mapping(address => uint) public totalParticipations;
    Lottery public lottery;
    uint constant public N_COMMITTERS = 100;


    constructor() Taxpayer(address(0), address(0)) {
        for (uint i = 0; i < N_COMMITTERS; i++){
            Taxpayer payer = new Taxpayer(address(0), address(0));
            committers.push(payer);
            totalWins[address(payer)] = 0;
        }

        lottery = new Lottery(100);
        totalLotteries = 1;
    }

    function startLottery() public {
        lottery.startLottery();
    }

    function endLottery() public {

        require(lottery.getJoined().length > 5);

        lottery.endLottery();

        uint total = 0;
        for (uint i = 0; i < lottery.getRevealed().length; i++){
            total+= commitValues[lottery.getRevealed()[i]];
            totalParticipations[lottery.getRevealed()[i]]++;
        }


        Taxpayer winner = Taxpayer(lottery.getRevealed()[total%lottery.getRevealed().length]);
        totalWins[address(winner)]++;
        totalLotteries++;

        // Reset state for next lottery
        _resetLotteryState();
    }

    function _resetLotteryState() internal {
        for (uint i = 0; i < joinedLotteryCommitters.length; i++) {
            commitValues[joinedLotteryCommitters[i]] = 0;
        }
        delete joinedLotteryCommitters;
        lottery = new Lottery(100);
    }

    function makeCommitterOld(uint index) public {
        Taxpayer payer = committers[index % committers.length];

        // Avoid committer old if inside lottery
        for (uint i = 0; i < joinedLotteryCommitters.length; i++){
            if (joinedLotteryCommitters[i] == address(payer)) return;
        }

        for (uint i = 0; i < 65; i++) {
            payer.haveBirthday();
        }
    }

    function joinLot(uint index, uint256 r) public{
        uint correctIndex = index % committers.length;
        Taxpayer payer = committers[correctIndex];
        payer.joinLottery(address(lottery), r);
        commitValues[address(payer)] = r;
        joinedLotteryCommitters.push(address(payer));
    }


    function revealLot(uint index) public {
        uint correctIndex = index % committers.length;
        Taxpayer payer = committers[correctIndex];
        uint256 revValue = commitValues[address(payer)];
        // commitValues is not encoded, since we have to reveal it
        // without encoding!!!
        // Taxpayer#commit will do the trick
        payer.revealLottery(address(lottery), revValue);
    }


    function echidna_test_validate_revealers() public view returns(bool) {
        address[] memory revealed = lottery.getRevealed();
        for (uint i = 0; i < revealed.length; i++) {
            if (!Taxpayer(revealed[i]).isContract()) {
                return false;
            }
        }
        return true;
    }


    function echidna_test_no_multiple_times() public view returns(bool) {
        // O(n^2) but it's a test so we don't care
        for (uint i = 0; i < joinedLotteryCommitters.length; i++) {
            for (uint j = i + 1; j < joinedLotteryCommitters.length; j++) {
                if (joinedLotteryCommitters[i] == joinedLotteryCommitters[j]) {
                    return false;
                }
            }
        }
        return true;
    }

    function echidna_test_validate_committers_age() public view returns(bool){
        for (uint i = 0; i < joinedLotteryCommitters.length; i++){
            if (Taxpayer(joinedLotteryCommitters[i]).age() >= 65){
                return false;
            }
        }
        return true;
    }


    function echidna_test_lotteris() public view returns(bool) {
        return totalLotteries < 10;
    }


    function echidna_test_fair_lottery() public view returns(bool) {

        if (totalLotteries == 1) return true;


        for (uint i = 0; i < N_COMMITTERS; i++) {
            address addr = address(committers[i]);
            uint participations = totalParticipations[addr];

            if (participations == 0) continue;

            uint wins = totalWins[addr];

            if (participations >= 5 && wins > (participations * 2 / 3)) {
                return false;
            }
        }

        return true;
    }



}

