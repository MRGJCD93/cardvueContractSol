// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockERC20 is ERC20 {
    constructor() ERC20("MockToken", "MOCK") {
        _mint(msg.sender, 10000000000000 * 10 ** decimals());
    }

    function burn(address account, uint256 value) public {
        _burn(account, value) ;
    }
}
