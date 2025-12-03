// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {PlatypusAttack} from "../../src/Platypus/PlatypusAttack.sol";

interface IPool {
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
    function token0() external view returns (address);
    function token1() external view returns (address);

}

interface IAaveLendingPool {
   function flashLoan(
       address receiverAddress,
       address[] calldata assets,
       uint256[] calldata amounts,
       uint256[] calldata modes,
       address onBehalfOf,
       bytes calldata params,
       uint16 referralCode
   ) external;
}

interface IFlashLoanReceiver {
  function executeOperation(
    address[] calldata assets,
    uint256[] calldata amounts,
    uint256[] calldata premiums,
    address initiator,
    bytes calldata params
  ) external returns (bool);
}

contract platypusHackTest is Test {
    address attacker = makeAddr("attacker");

    // ERC20 tokens
    IERC20 constant USDT = IERC20(0x9702230A8Ea53601f5cD2dc00fDBc13d4dF4A8c7);
    IERC20 constant USDTe = IERC20(0xc7198437980c041c805A1EDcbA50c1Ce5db95118);
    IERC20 constant BUSD = IERC20(0x9C9e5fD8bbc25984B178FdCE6117Defa39d2db39);
    IERC20 constant DAIe = IERC20(0xd586E7F844cEa2F87f50152665BCbc2C279D8d70);
    IERC20 constant USDC = IERC20(0xB97EF9Ef8734C71904D8002F8b6Bc66Dd9c48a6E);
    IERC20 constant USDCe = IERC20(0xA7D7079b0FEaD91F3e65f86E8915Cb59c1a4C664);
    IERC20 constant USP = IERC20(0xdaCDe03d7Ab4D81fEDdc3a20fAA89aBAc9072CE2);

    // Others
    address constant AAVE = 0x794a61358D6845594F94dc1DB02A252b5b4814aD;
    address constant PLATYPUS_POOL = 0x66357dCaCe80431aee0A7507e2E361B7e2402370;
    address constant MASTER_PLATYPUS = 0xfF6934aAC9C94E1C39358D4fDCF70aeca77D0AB0;
    address constant PLATYPUS_TREASURE = 0x061da45081ACE6ce1622b9787b68aa7033621438;

    modifier checkSolvedByPlayer() {
        vm.startPrank(attacker, attacker);
        _;
        vm.stopPrank();
        _isSolved();
    }

    function setUp() public {
        vm.createSelectFork((vm.envString("AVAX_FORKING_URL")), 26343613); // 1 block before the attack
    }

    function test_assertInitialState() public {

        deal(attacker, 100 ether); // Give attacker some AVAX

        assertEq(attacker.balance, 100 ether, "Attacker should have 100 AVAX");
        assertEq(USDC.balanceOf(attacker), 0, "Attacker should have 0 USDC");
    }

    function test_attack() public checkSolvedByPlayer{

        PlatypusAttack platypusAttack = new PlatypusAttack();

        // deal(address(USDC), address(platypusAttack), 22_000_000_000); //give enough USDC to repay loan for development

        platypusAttack.attack();
        platypusAttack.withdrawAll(); //added for test
        

    }

    function _isSolved() internal view {
        // Stablecoins with 6 decimals
        assertGt(USDC.balanceOf(attacker), 2_403_000 * 1e6, "Attacker should have USDC after attack");
        assertGt(USDCe.balanceOf(attacker), 1_946_000 * 1e6, "Attacker should have USDCe after attack");
        assertGt(USDT.balanceOf(attacker), 1_552_000 * 1e6, "Attacker should have USDT after attack");
        assertGt(USDTe.balanceOf(attacker), 1_217_000 * 1e6, "Attacker should have USDTe after attack");

        // Tokens with 18 decimals
        assertGt(BUSD.balanceOf(attacker), 687_000 * 1e18, "Attacker should have BUSD after attack");
        assertGt(DAIe.balanceOf(attacker), 691_000 * 1e18, "Attacker should have DAIe after attack");
        assertGt(USP.balanceOf(attacker), 33_044_000 * 1e18, "Attacker should have USP after attack");

        console.log("_isSolved");
    }
    
}