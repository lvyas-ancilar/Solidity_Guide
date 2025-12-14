## transparent proxies = proxy has an admin → but controlled through ProxyAdmin.

3 contracts are there in transparent proxy 
    1) proxy itself
    2) implementataion 
    3) proxy admin 

## The Transparent Upgradeable Proxy Pattern Prevents Function Selector Clashing Entirely
The Transparent Upgradeable Proxy Pattern dictates that there should be no public functions on the proxy except the fallback. But with only a fallback function, how do we call the function to upgrade the proxy? The answer is to detect if msg.sender is the admin.

contract Proxy is ERC1967 {
    address immutable admin;

    constructor(address admin_) {
        admin = admin_
    }

    fallback() external payable {
        if (msg.sender == admin) {
            // upgrade logic
        } else {
            // delegatecall to implementation
        }
    }
}

admin address is immutable , this means ki address is immutable not owner
owner -> proxyadmin -> proxy
And this proxy admin only has one function which is upgradeAndCall()



Code : 
contract TransparentProxy {
    address private implementation;
    address private admin;
    
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }
    
    // Admin functions - only callable by admin
    function upgrade(address newImpl) external onlyAdmin {
        implementation = newImpl;
    }
    
    function getImplementation() external view returns (address) {
        require(msg.sender == admin, "Only admin can view");
        return implementation;
    }
    
    // Users can't call admin functions, admins can't call implementation
    fallback() external payable {
        require(msg.sender != admin, "Admin cannot fallback");
        _delegate(implementation);
    }
}

If you’re an admin → You can only call admin functions
If you’re a user → You can only call implementation functions
Never the two shall meet!