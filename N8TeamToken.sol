// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Simple fixed-supply ERC20 token
/// @notice Deploy on Base; full supply (8 N8TEAM) is minted to the deployer
contract N8TEAMToken {
    string public constant name = "N8TEAM";
    string public constant symbol = "N8TEAM";
    uint8  public constant decimals = 18;

    uint256 private _totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor() {
        uint256 amount = 8 * (10 ** uint256(decimals)); // total supply = 8 tokens (in wei)
        _mint(msg.sender, amount); // mint full supply to deployer
    }

    function totalSupply() external view returns (uint256) {
        return _totalSupply;
    }

    function transfer(address to, uint256 value) external returns (bool) {
        _transfer(msg.sender, to, value);
        return true;
    }

    function approve(address spender, uint256 value) external returns (bool) {
        allowance[msg.sender][spender] = value;
        emit Approval(msg.sender, spender, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value) external returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        require(allowed >= value, "Allowance too low");
        if (allowed != type(uint256).max) {
            allowance[from][msg.sender] = allowed - value;
        }
        _transfer(from, to, value);
        return true;
    }

    // Internal transfer logic
    function _transfer(address from, address to, uint256 value) internal {
        require(to != address(0), "Transfer to zero address");
        uint256 bal = balanceOf[from];
        require(bal >= value, "Insufficient balance");
        unchecked {
            balanceOf[from] = bal - value;
            balanceOf[to]   += value;
        }
        emit Transfer(from, to, value);
    }

    // Internal mint used in constructor
    function _mint(address to, uint256 value) internal {
        require(to != address(0), "Mint to zero address");
        _totalSupply += value;
        balanceOf[to] += value;
        emit Transfer(address(0), to, value);
    }
}
