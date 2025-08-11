// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract VulnerableDAO {
    mapping(address => uint256) public balances;

    function donate() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() public {
        uint256 amount = balances[msg.sender];
        if (amount > 0) {
            (bool success, ) = msg.sender.call{value: amount}("");
            require(success, "Transfer failed");
            balances[msg.sender] = 0; // 👈 TOO LATE! Should be before external call
        }
    }

    receive() external payable {}
}