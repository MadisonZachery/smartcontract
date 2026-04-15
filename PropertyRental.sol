// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PropertyRental {
    // 1. State Variables
    address public owner;
    uint256 public monthlyRent;
    address public tenant;
    bool public isOccupied;

    // 2. Events
    event RentalStarted(address _tenant, uint256 _rent);
    event RentPaid(address _tenant, uint256 _amount);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    // 3. Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can perform this action");
        _;
    }

    modifier onlyTenant() {
        require(msg.sender == tenant, "Only the tenant can perform this action");
        _;
    }

    // 4. Constructor
    constructor(uint256 _monthlyRent) {
        owner = msg.sender; // The person deploying the contract is the owner
        monthlyRent = _monthlyRent;
        isOccupied = false;
    }

    // 5. Public Functions
    
    // Function to book the property
    function rentProperty() public payable {
        require(!isOccupied, "Property is already occupied");
        require(msg.value == monthlyRent, "Please pay the exact rent amount");

        tenant = msg.sender;
        isOccupied = true;
        
        emit RentalStarted(tenant, monthlyRent);
    }

    // Function for tenant to pay monthly rent
    function payMonthlyRent() public payable onlyTenant {
        require(msg.value == monthlyRent, "Incorrect rent amount");
        
        emit RentPaid(msg.sender, msg.value);
    }

    // Function for owner to withdraw collected funds
    function withdrawFunds() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds available for withdrawal");
        
        payable(owner).transfer(balance);
    }

    // 6. Transfer Ownership
    function transferOwnership(address _newOwner) public onlyOwner {
        require(_newOwner != address(0), "New owner cannot be the zero address");
        address oldOwner = owner;
        owner = _newOwner;
        
        emit OwnershipTransferred(oldOwner, _newOwner);
    }
} 
