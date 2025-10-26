// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {ZKMinimalAccount} from "src/zksync/ZKMinimalAccount.sol";
import {ERC20Mock} from "@openzeppelin/contracts/mocks/token/ERC20Mock.sol";
import {Transaction, MemoryTransactionHelper, ACCOUNT_VALIDATION_SUCCESS_MAGIC} from "lib/foundry-era-contracts/src/system-contracts/contracts/interfaces/IAccount.sol";
import {NONCE_HOLDER_SYSTEM_CONTRACT, BOOTLOADER_FORMAL_ADDRESS, DEPLOYER_SYSTEM_CONTRACT} from "lib/foundry-era-contracts/src/system-contracts/contracts/Constants.sol";

contract ZKMinimalAccountTest is Test {
    using MemoryTransactionHelper for Transaction;

    uint256 private constant AMOUNT = 1e18;
    bytes32 private constant EMPTY_BYTES_32 = bytes32(0);
    address constant ANVIL_DEFAULT_WALLET =
        0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
    uint256 ANVIL_DEFAULT_PRIVATE_KEY =
        0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

    ZKMinimalAccount private zkMinimalAccount;
    ERC20Mock private usdc;

    function setUp() public {
        zkMinimalAccount = new ZKMinimalAccount();
        zkMinimalAccount.transferOwnership(ANVIL_DEFAULT_WALLET);
        usdc = new ERC20Mock();
        vm.deal(address(zkMinimalAccount), AMOUNT);
    }

    function testZkOwnerCanExecuteCommands() public {
        //Arrange
        address dest = address(usdc);
        uint256 value = 0;
        bytes memory functionData = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(zkMinimalAccount),
            AMOUNT
        );

        Transaction memory transaction = _createUnsignedTransaction(
            zkMinimalAccount.owner(),
            113,
            dest,
            value,
            functionData
        );
        //Act
        vm.prank(zkMinimalAccount.owner());
        zkMinimalAccount.executeTransaction(
            EMPTY_BYTES_32,
            EMPTY_BYTES_32,
            transaction
        );

        //Assert
        assertEq(usdc.balanceOf(address(zkMinimalAccount)), AMOUNT);
    }

    function testZkValidateTransaction() public {
        //Arrange
        address dest = address(usdc);
        uint256 value = 0;
        bytes memory functionData = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(zkMinimalAccount),
            AMOUNT
        );

        Transaction memory transaction = _createUnsignedTransaction(
            zkMinimalAccount.owner(),
            113,
            dest,
            value,
            functionData
        );

        Transaction memory signedTransaction = _signTransaction(transaction);

        //Act
        vm.prank(BOOTLOADER_FORMAL_ADDRESS);
        bytes4 result = zkMinimalAccount.validateTransaction(
            EMPTY_BYTES_32,
            EMPTY_BYTES_32,
            signedTransaction
        );

        //Assert
        assertEq(ACCOUNT_VALIDATION_SUCCESS_MAGIC, result);
    }

    /*//////////////////////////////////////////////////////////////
                               HELPERS
    //////////////////////////////////////////////////////////////*/
    function _signTransaction(
        Transaction memory _transaction
    ) internal view returns (Transaction memory) {
        bytes32 transactionDigest = _transaction.encodeHash();
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(
            ANVIL_DEFAULT_PRIVATE_KEY,
            transactionDigest
        );

        _transaction.signature = abi.encodePacked(r, s, v);
        return _transaction;
    }

    function _createUnsignedTransaction(
        address from,
        uint8 transactionType,
        address dest,
        uint256 value,
        bytes memory data
    ) internal view returns (Transaction memory) {
        uint256 nonce = vm.getNonce(address(zkMinimalAccount));
        bytes32[] memory factoryDeps = new bytes32[](0);
        return
            Transaction({
                txType: transactionType, //type 113 (0x71) account abstraction transaction
                from: uint256(uint160(from)),
                to: uint256(uint160(dest)),
                gasLimit: 16777216,
                gasPerPubdataByteLimit: 16777216,
                maxFeePerGas: 16777216,
                maxPriorityFeePerGas: 16777216,
                paymaster: 0,
                nonce: nonce,
                value: value,
                reserved: [uint256(0), uint256(0), uint256(0), uint256(0)],
                data: data,
                signature: hex"",
                factoryDeps: factoryDeps,
                paymasterInput: hex"",
                reservedDynamic: hex""
            });
    }
}
