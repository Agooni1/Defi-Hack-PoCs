// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {EulerExploiter} from "../src/EulerAttack.sol";
import {EulerExploiterComplete} from "../src/EulerAttackComplete.sol";
import {Target} from "../src/EulerAttackComplete.sol";



contract EulerHackTest is Test {

    address attacker = makeAddr("attacker");

    IERC20 DAI = IERC20(0x6B175474E89094C44Da98b954EedeAC495271d0F); 

    IERC20 eDAI = IERC20(0xe025E3ca2bE02316033184551D4d3Aa22024D9DC); // Euler Equity DAI
    IERC20 dDAI = IERC20(0x6085Bc95F506c326DCBCD7A6dd6c79FBc18d4686); // Euler Debt DAI

    modifier checkSolvedByPlayer() {
        vm.startPrank(attacker, attacker);
        _;
        vm.stopPrank();
        _isSolved();
    }

    function setUp() public {
        vm.createSelectFork((vm.envString("MAINNET_FORKING_URL")), 16817995); // 1 block before the attack
    }

    function test_initialState() public view {
        
    }
    
    function test_ReverseHack() public checkSolvedByPlayer{

        console.log("msg sender: ", msg.sender);

        // EulerExploiter exploiter = new EulerExploiter();
        EulerExploiterComplete exploiter = new EulerExploiterComplete();
        exploiter.attack(Target.DAI);

    }

    function _isSolved() internal view {
        
    }

}
