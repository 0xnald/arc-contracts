// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";

interface IArcUSDC {
    function decimals() external view returns (uint8);
    function balanceOf(address account) external view returns (uint256);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

library SafeArcUSDCLite {
    function safeTransfer(IArcUSDC token, address to, uint256 amount) internal {
        _callOptionalReturn(address(token), abi.encodeCall(token.transfer, (to, amount)));
    }

    function safeTransferFrom(IArcUSDC token, address from, address to, uint256 amount) internal {
        _callOptionalReturn(address(token), abi.encodeCall(token.transferFrom, (from, to, amount)));
    }

    function safeApprove(IArcUSDC token, address spender, uint256 amount) internal {
        _callOptionalReturn(address(token), abi.encodeCall(token.approve, (spender, amount)));
    }

    function _callOptionalReturn(address token, bytes memory data) private {
        (bool success, bytes memory returndata) = token.call(data);
        require(success, "USDC call failed");
        require(returndata.length == 0 || abi.decode(returndata, (bool)), "USDC operation failed");
    }
}

contract ArcUSDCProbe {
    using SafeArcUSDCLite for IArcUSDC;

    IArcUSDC public constant USDC = IArcUSDC(0x3600000000000000000000000000000000000000);

    event Pulled(address indexed from, uint256 amount);
    event Pushed(address indexed to, uint256 amount);

    function pull(uint256 amount) external {
        USDC.safeTransferFrom(msg.sender, address(this), amount);
        emit Pulled(msg.sender, amount);
    }

    function push(address to, uint256 amount) external {
        USDC.safeTransfer(to, amount);
        emit Pushed(to, amount);
    }
}

contract ValidateArcUSDC is Script {
    using SafeArcUSDCLite for IArcUSDC;

    IArcUSDC internal constant USDC = IArcUSDC(0x3600000000000000000000000000000000000000);

    function run() external {
        uint256 privateKey = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        uint256 amount = vm.envOr("USDC_AMOUNT", uint256(1_000_000)); // 1 USDC, 6 decimals

        vm.startBroadcast(privateKey);

        ArcUSDCProbe probe = new ArcUSDCProbe();

        require(USDC.decimals() == 6, "Unexpected USDC decimals");
        require(USDC.balanceOf(owner) >= amount, "Insufficient 6-decimal USDC balance");

        USDC.safeApprove(address(probe), 0);
        USDC.safeApprove(address(probe), amount);
        require(USDC.allowance(owner, address(probe)) >= amount, "Allowance not set");

        probe.pull(amount);
        require(USDC.balanceOf(address(probe)) >= amount, "transferFrom pull failed");

        probe.push(owner, amount);
        require(USDC.balanceOf(address(probe)) == 0, "transfer push failed");

        vm.stopBroadcast();

        console2.log("Probe deployed:", address(probe));
        console2.log("Test amount, 6-decimal USDC units:", amount);
    }
}
