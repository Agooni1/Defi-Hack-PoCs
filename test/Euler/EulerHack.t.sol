// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {EulerExploiter} from "../src/EulerAttack.sol";
// import {EulerExploiterComplete} from "../src/EulerAttackComplete.sol";
import {EulerExploitDeployer} from "../../src/Euler/EulerAttackComplete.sol";
import {Target} from "../../src/Euler/EulerAttackComplete.sol";



contract EulerHackTest is Test {

    address attacker = makeAddr("attacker");

    IERC20 DAI = IERC20(0x6B175474E89094C44Da98b954EedeAC495271d0F); 
    IERC20 USDC = IERC20(0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48);
    IERC20 WETH = IERC20(0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2);

    modifier checkSolvedByPlayer() {
        vm.startPrank(attacker, attacker);
        _;
        vm.stopPrank();
        _isSolved();
    }

    function setUp() public {
        vm.createSelectFork((vm.envString("MAINNET_FORKING_URL")), 16817995); // 1 block before the attack
        // vm.createSelectFork((vm.envString("MAINNET_FORKING_URL")), 16818063);
    }

    function test_initialState() public view {
        
    }
    
    function test_Hack() public checkSolvedByPlayer{

        // EulerExploiter exploiter = new EulerExploiter();
        // exploiter.attack();

        // EulerExploiterComplete exploiter = new EulerExploiterComplete();
        // exploiter.attack(Target.DAI);
        // exploiter2.attack(Target.USDC);
        // exploiter3.attack(Target.WETH);

        uint256 TARGET_COUNT = 3; // DAI, USDC, WETH (There were others but this is fine)

        for (uint i = 0; i < TARGET_COUNT; i++) {
            new EulerExploitDeployer(Target(i));
        }
    }

    function _isSolved() internal view {
        assertGt(DAI.balanceOf(attacker), 8_800_000e18, "Attacker should have DAI after exploit");
        assertGt(USDC.balanceOf(attacker), 34_224_863e6, "Attacker should have USDC after exploit");
        assertGt(WETH.balanceOf(attacker), 8_000e18, "Attacker should have WETH after exploit");
    }

}
