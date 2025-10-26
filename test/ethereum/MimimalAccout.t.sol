// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {MinimalAccount, SIG_VALIDATION_FAILED, SIG_VALIDATION_SUCCESS} from "src/ethereum/MinimalAccount.sol";
import {DeployMinimal} from "script/DeployMinimal.s.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {SendPackedUserOp, PackedUserOperation, IEntryPoint} from "script/SendPackedUserOp.s.sol";
import {ERC20Mock} from "@openzeppelin/contracts/mocks/token/ERC20Mock.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract MimimalAccountTest is Test {
    using MessageHashUtils for bytes32;
    uint256 private constant AMOUNT = 1e18;
    address private RANDOM_USER = makeAddr("randomUser");

    HelperConfig.NetworkConfig private config;
    SendPackedUserOp private sendPackedUserOp;
    MinimalAccount private minimalAccount;
    ERC20Mock private usdc;

    function setUp() public {
        DeployMinimal deployMinimal = new DeployMinimal();
        sendPackedUserOp = new SendPackedUserOp();
        (config, minimalAccount) = deployMinimal.deployMinimalAccount();
        deal(address(minimalAccount), 100 ether);
        usdc = new ERC20Mock();
    }

    //USDC Approval
    //msg.sender  -> MimimalAccount
    function testOwnerCanExecuteCommands() public {
        //arrange
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        address dest = address(usdc);
        bytes memory functionData = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(minimalAccount),
            AMOUNT
        );

        //act
        vm.prank(minimalAccount.owner());
        minimalAccount.execute(dest, 0, functionData);

        //assert
        assertEq(usdc.balanceOf(address(minimalAccount)), AMOUNT);
    }

    function testNonOwnerCannotExecuteCommands() public {
        //arrange
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        address dest = address(usdc);
        bytes memory functionData = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(minimalAccount),
            AMOUNT
        );

        //act & assert
        // vm.prank(minimalAccount.owner());
        vm.expectRevert(
            MinimalAccount.MinimalAccount_NotFromEntryPointOrOwner.selector
        );
        vm.prank(RANDOM_USER);
        minimalAccount.execute(dest, 0, functionData);
    }

    function testRecoverSignedOp() public view {
        //Arrange
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        address dest = address(usdc);
        bytes memory functionData = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(minimalAccount),
            AMOUNT
        );

        bytes memory executeCallData = abi.encodeWithSelector(
            MinimalAccount.execute.selector,
            address(usdc),
            AMOUNT,
            functionData
        );
        PackedUserOperation memory packedUserOperation = sendPackedUserOp
            .generateSingedUserOperation(
                executeCallData,
                config,
                address(minimalAccount)
            );

        //Act
        bytes32 userOpHash = IEntryPoint(config.entryPoint).getUserOpHash(
            packedUserOperation
        );
        address actualSigner = ECDSA.recover(
            userOpHash.toEthSignedMessageHash(),
            packedUserOperation.signature
        );

        //Assert
        assertEq(config.account, actualSigner);
    }

    //1. Sign user ops
    //2. Call validate userops
    //3. Assert return is correct
    function testValidationOfUserOps() public {
        //Arrange
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        bytes memory functionData = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(minimalAccount),
            AMOUNT
        );

        bytes memory executeCallData = abi.encodeWithSelector(
            MinimalAccount.execute.selector,
            address(usdc),
            AMOUNT,
            functionData
        );
        PackedUserOperation memory packedUserOperation = sendPackedUserOp
            .generateSingedUserOperation(
                executeCallData,
                config,
                address(minimalAccount)
            );

        bytes32 userOpHash = IEntryPoint(config.entryPoint).getUserOpHash(
            packedUserOperation
        );

        vm.prank(config.entryPoint);
        uint256 validationData = minimalAccount.validateUserOp(
            packedUserOperation,
            userOpHash,
            0
        );

        assertEq(SIG_VALIDATION_SUCCESS, validationData);
    }

    function testEntryPointCanExecuteCommands() public {
        //Arrange
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        bytes memory functionData = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(minimalAccount),
            AMOUNT
        );

        bytes memory executeCallData = abi.encodeWithSelector(
            MinimalAccount.execute.selector,
            address(usdc),
            0,
            functionData
        );
        PackedUserOperation memory packedUserOperation = sendPackedUserOp
            .generateSingedUserOperation(
                executeCallData,
                config,
                address(minimalAccount)
            );

        PackedUserOperation[]
            memory packedUserOperations = new PackedUserOperation[](1);
        packedUserOperations[0] = packedUserOperation;

        vm.deal(address(minimalAccount), 10 ether);

        vm.prank(RANDOM_USER);
        IEntryPoint(config.entryPoint).handleOps(
            packedUserOperations,
            payable(RANDOM_USER)
        );

        assertEq(usdc.balanceOf(address(minimalAccount)), AMOUNT);
    }
}
