// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import { Test } from "forge-std/Test.sol";
import { IvanTower } from "../src/IvanTower.sol";

/**
 * @title IvanTower Test Suite
 * @author Ali Nasirlou
 * @notice Automated unit tests for the IvanTower smart contract using the Foundry framework.
 */
contract IvanTowerTest is Test {
    IvanTower public tower;

    // --- Test Mock Addresses ---
    address public owner = address(1);
    address public user = address(2);
    address public user2 = address(3);

    /**
     * @notice Deployment and setup environment executed before each test scenario.
     */
    function setUp() public {
        vm.startPrank(owner);
        tower = new IvanTower();
        vm.stopPrank();
    }

    /**
     * @notice Verifies correct initial contract deployment variables and owner assignment.
     */
    function test_DeploymentAndMetadata() public view {
        assertEq(tower.name(), "Ivan Tower");
        assertEq(tower.symbol(), "IVNT");
        assertEq(tower.owner(), owner);
    }

    /**
     * @notice Assures math calculations and ID gaps function correctly during multi-floor minting sequences.
     */
    function test_FloorMintingAndIdGap() public {
        // Arrange & Act
        vm.startPrank(owner);

        // Mint first unit on Floor 1 -> Expected ID: 1001
        tower.adminMintFloorUnit(user, 1);
        assertEq(tower.floorMintedCount(1), 1);
        assertEq(tower.ownerOf(1001), user);

        // Mint first unit on Floor 3 -> Expected ID: 3001 (Skipping intermediate IDs)
        tower.adminMintFloorUnit(user, 3);
        assertEq(tower.floorMintedCount(3), 1);
        assertEq(tower.ownerOf(3001), user);

        vm.stopPrank();
    }

    /**
     * @notice Confirms basic token transfers function normally for unrestricted users.
     */
    function test_NormalTransferWorks() public {
        // Arrange
        vm.startPrank(owner);
        tower.adminMintFloorUnit(user, 1);
        vm.stopPrank();

        // Act
        vm.startPrank(user);
        tower.transferFrom(user, user2, 1001);
        vm.stopPrank();

        // Assert
        assertEq(tower.ownerOf(1001), user2);
    }

    /**
     * @notice Verifies the compliance layer prevents blacklisted senders from transferring assets.
     */
    function test_FailsIfSenderIsBlacklisted() public {
        // Arrange
        vm.startPrank(owner);
        tower.adminMintFloorUnit(user, 1);
        tower.addBlacklisted(user, true); // Admin blacklists the sender
        vm.stopPrank();

        // Act & Assert
        vm.startPrank(user);
        vm.expectRevert("IvanTower: Sender is blacklisted");
        tower.transferFrom(user, user2, 1001);
        vm.stopPrank();
    }

    /**
     * @notice Verifies the compliance layer prevents assets from being transferred to blacklisted receivers.
     */
    function test_FailsIfReceiverIsBlacklisted() public {
        // Arrange
        vm.startPrank(owner);
        tower.adminMintFloorUnit(user, 1);
        tower.addBlacklisted(user2, true); // Admin blacklists the receiver
        vm.stopPrank();

        // Act & Assert
        vm.startPrank(user);
        vm.expectRevert("IvanTower: Receiver is blacklisted");
        tower.transferFrom(user, user2, 1001);
        vm.stopPrank();
    }

    /**
     * @notice Tests the setup of temporary rental consumer roles (ERC4907).
     */
    function test_RentNftAndCheckUser() public {
        // Arrange
        vm.startPrank(owner);
        tower.adminMintFloorUnit(user, 1);
        vm.stopPrank();

        address tenant = address(4);
        uint64 rentExpires = uint64(block.timestamp + 1 days);

        // Act
        vm.startPrank(user);
        tower.setUser(1001, tenant, rentExpires);
        vm.stopPrank();

        // Assert
        assertEq(tower.userOf(1001), tenant);
        assertEq(tower.userExpires(1001), rentExpires);
    }

    /**
     * @notice Ensures rental rights expire automatically on-chain once the deadline lapses.
     */
    function test_RentalExpiresAutomatically() public {
        // Arrange
        vm.startPrank(owner);
        tower.adminMintFloorUnit(user, 1);
        vm.stopPrank();

        address tenant = address(4);
        uint64 rentExpires = uint64(block.timestamp + 1 days);

        vm.startPrank(user);
        tower.setUser(1001, tenant, rentExpires);
        vm.stopPrank();

        assertEq(tower.userOf(1001), tenant);

        // Act: Warp block timestamp past the rental expiration duration (+1 second)
        vm.warp(block.timestamp + 1 days + 1 seconds);

        // Assert: Tenant address should safely resolve back to address(0)
        assertEq(tower.userOf(1001), address(0));
    }
}
