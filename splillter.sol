// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PaymentSplitter {
    address public owner;
    
    struct Recipient {
        address payable wallet;
        uint256 shares;
        uint256 totalReceived;
    }
    
    Recipient[] public recipients;
    uint256 public totalShares;
    uint256 public totalReleased;
    
    mapping(address => uint256) public recipientIndex;
    mapping(address => bool) public isRecipient;
    
    event PaymentReceived(address indexed from, uint256 amount);
    event PaymentReleased(address indexed to, uint256 amount);
    event RecipientAdded(address indexed recipient, uint256 shares);
    event RecipientRemoved(address indexed recipient);
    event SharesUpdated(address indexed recipient, uint256 newShares);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }
    
    receive() external payable {
        emit PaymentReceived(msg.sender, msg.value);
    }
    
    fallback() external payable {
        emit PaymentReceived(msg.sender, msg.value);
    }
    
    function initialize() public {
        require(owner == address(0), "Already initialized");
        owner = msg.sender;
    }
    
    function addRecipient(address payable _recipient, uint256 _shares) public onlyOwner {
        require(_recipient != address(0), "Invalid address");
        require(_shares > 0, "Shares must be greater than 0");
        require(!isRecipient[_recipient], "Recipient already exists");
        
        recipients.push(Recipient({
            wallet: _recipient,
            shares: _shares,
            totalReceived: 0
        }));
        
        recipientIndex[_recipient] = recipients.length - 1;
        isRecipient[_recipient] = true;
        totalShares += _shares;
        
        emit RecipientAdded(_recipient, _shares);
    }
    
    function removeRecipient(address _recipient) public onlyOwner {
        require(isRecipient[_recipient], "Recipient does not exist");
        
        uint256 index = recipientIndex[_recipient];
        uint256 lastIndex = recipients.length - 1;
        
        totalShares -= recipients[index].shares;
        
        if (index != lastIndex) {
            Recipient memory lastRecipient = recipients[lastIndex];
            recipients[index] = lastRecipient;
            recipientIndex[lastRecipient.wallet] = index;
        }
        
        recipients.pop();
        delete recipientIndex[_recipient];
        delete isRecipient[_recipient];
        
        emit RecipientRemoved(_recipient);
    }
    
    function updateShares(address _recipient, uint256 _newShares) public onlyOwner {
        require(isRecipient[_recipient], "Recipient does not exist");
        require(_newShares > 0, "Shares must be greater than 0");
        
        uint256 index = recipientIndex[_recipient];
        uint256 oldShares = recipients[index].shares;
        
        totalShares = totalShares - oldShares + _newShares;
        recipients[index].shares = _newShares;
        
        emit SharesUpdated(_recipient, _newShares);
    }
    
    function release() public {
        require(recipients.length > 0, "No recipients");
        require(totalShares > 0, "No shares allocated");
        
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to release");
        
        for (uint256 i = 0; i < recipients.length; i++) {
            uint256 payment = (balance * recipients[i].shares) / totalShares;
            
            if (payment > 0) {
                recipients[i].totalReceived += payment;
                totalReleased += payment;
                
                (bool success, ) = recipients[i].wallet.call{value: payment}("");
                require(success, "Transfer failed");
                
                emit PaymentReleased(recipients[i].wallet, payment);
            }
        }
    }
    
    function releaseToRecipient(address _recipient) public {
        require(isRecipient[_recipient], "Not a recipient");
        require(totalShares > 0, "No shares allocated");
        
        uint256 index = recipientIndex[_recipient];
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to release");
        
        uint256 payment = (balance * recipients[index].shares) / totalShares;
        require(payment > 0, "No payment due");
        
        recipients[index].totalReceived += payment;
        totalReleased += payment;
        
        (bool success, ) = recipients[index].wallet.call{value: payment}("");
        require(success, "Transfer failed");
        
        emit PaymentReleased(_recipient, payment);
    }
    
    function getPendingPayment(address _recipient) public view returns (uint256) {
        require(isRecipient[_recipient], "Not a recipient");
        require(totalShares > 0, "No shares allocated");
        
        uint256 index = recipientIndex[_recipient];
        uint256 balance = address(this).balance;
        
        return (balance * recipients[index].shares) / totalShares;
    }
    
    function getRecipientCount() public view returns (uint256) {
        return recipients.length;
    }
    
    function getRecipientInfo(address _recipient) public view returns (
        address wallet,
        uint256 shares,
        uint256 totalReceived,
        uint256 sharePercentage
    ) {
        require(isRecipient[_recipient], "Not a recipient");
        
        uint256 index = recipientIndex[_recipient];
        Recipient memory recipient = recipients[index];
        
        uint256 percentage = totalShares > 0 ? (recipient.shares * 10000) / totalShares : 0;
        
        return (
            recipient.wallet,
            recipient.shares,
            recipient.totalReceived,
            percentage
        );
    }
    
    function getAllRecipients() public view returns (
        address[] memory wallets,
        uint256[] memory shares,
        uint256[] memory received
    ) {
        uint256 length = recipients.length;
        wallets = new address[](length);
        shares = new uint256[](length);
        received = new uint256[](length);
        
        for (uint256 i = 0; i < length; i++) {
            wallets[i] = recipients[i].wallet;
            shares[i] = recipients[i].shares;
            received[i] = recipients[i].totalReceived;
        }
        
        return (wallets, shares, received);
    }
    
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
    
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "Invalid address");
        owner = newOwner;
    }
    
    function emergencyWithdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        
        (bool success, ) = payable(owner).call{value: balance}("");
        require(success, "Transfer failed");
    }
}
