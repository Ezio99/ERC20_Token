//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

//ERC20 token
contract ManualToken{

    mapping(address => uint256) private s_ownerBalances;

    function name() public pure returns (string memory){
        return "Manual Token";
    }

    function totalSupply() public pure returns (uint256){
        return 100 ether;
    }

    function decimals() public view returns (uint8){
        return 18;
    }

    function balanceOf(address _owner) public view returns (uint256 balance){
        return s_ownerBalances[_owner];
    }

    function transfer(address _to, uint256 _value) public returns (bool success){
        uint256 pevBalances = balanceOf(msg.sender) + balanceOf(_to);
        if(balanceOf(msg.sender)< _value){
            return false;
        }
        s_ownerBalances[msg.sender]-=_value;
        s_ownerBalances[_to]+=_value;
        require(pevBalances == s_ownerBalances[msg.sender]+s_ownerBalances[_to]);
        return true;
    


    }





}