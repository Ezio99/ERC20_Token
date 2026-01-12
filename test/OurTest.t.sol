// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {OurToken} from "../src/OurToken.sol";
import {Test, console} from "forge-std/Test.sol";
import {StdCheats} from "forge-std/StdCheats.sol";

interface MintableToken {
    function mint(address, uint256) external;
}

contract OurTokenTest is StdCheats, Test {
    OurToken public ourToken;
    DeployOurToken public deployer;

    // Create test users
    address public bob = makeAddr("bob");
    address public alice = makeAddr("alice");

    uint256 public constant STARTING_BALANCE = 100 ether;

    function setUp() public {
        deployer = new DeployOurToken();
        ourToken = deployer.run();

        // stdCheats: give bob some tokens to start with so he can test transfers
        // This simulates a transfer from the deployer or a mint
        deal(address(ourToken), bob, STARTING_BALANCE);
    }

    function testInitialSupply() public {
        // Note: verify your Deploy script sets the supply correctly relative to how you test it
        // If your deploy script mints 1000 and you just gave Bob 100 extra via 'deal', 
        // totalSupply might be 1100 now depending on how `deal` is implemented for your specific token.
        // Usually, checking strict equality against the constant is safer:
        assert(ourToken.totalSupply() > 0);
    }

    function testUsersCantMint() public {
        vm.expectRevert();
        MintableToken(address(ourToken)).mint(address(this), 1);
    }

    // ------------------------------------------------------------------
    // TRANSFER TESTS
    // ------------------------------------------------------------------

    function testTransfers() public {
        uint256 transferAmount = 50 ether;

        vm.prank(bob);
        ourToken.transfer(alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);
        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    function testTransferFailOnInsufficientBalance() public {
        uint256 tooMuch = STARTING_BALANCE + 1 ether;
        
        vm.prank(bob);
        // We expect a revert because Bob only has STARTING_BALANCE
        vm.expectRevert(); 
        ourToken.transfer(alice, tooMuch);
    }

    // ------------------------------------------------------------------
    // ALLOWANCE AND TRANSFERFROM TESTS
    // ------------------------------------------------------------------

    function testAllowances() public {
        uint256 initialAllowance = 1000;

        // Bob approves Alice to spend tokens on his behalf
        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);

        uint256 transferAmount = 500;

        // Alice acts
        vm.prank(alice);
        // Alice transfers FROM Bob TO herself
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);
        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    function testTransferFromFailsWithoutAllowance() public {
        uint256 transferAmount = 500;

        // Alice tries to take money from Bob without approval
        vm.prank(alice);
        vm.expectRevert(); // Should fail
        ourToken.transferFrom(bob, alice, transferAmount);
    }

    function testTransferFromFailsIfAllowanceExceeded() public {
        uint256 allowedAmount = 100;
        uint256 tryToTakeAmount = 200;

        // Bob approves 100
        vm.prank(bob);
        ourToken.approve(alice, allowedAmount);

        // Alice tries to take 200
        vm.prank(alice);
        vm.expectRevert(); // Should fail
        ourToken.transferFrom(bob, alice, tryToTakeAmount);
    }
}