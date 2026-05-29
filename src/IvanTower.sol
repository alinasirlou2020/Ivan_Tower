// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { ERC721A } from "ERC721A/ERC721A.sol";
import { Ownable } from "openzeppelin-contracts/contracts/access/Ownable.sol";
import { ERC2981 } from "openzeppelin-contracts/contracts/token/common/ERC2981.sol";

/**
 * @title IvanTower Smart Contract
 * @author Ali Nasirlou
 * @notice Manages dynamic eco-sector tower units as rentable NFTs with built-in compliance features.
 */
contract IvanTower is ERC721A, Ownable, ERC2981 {
    
    // Struct to store rental user details (ERC4907 standard implementation)
    struct UserInfo {
        address user;   // Address of the temporary tenant
        uint64 expires; // Unix timestamp when the rental period ends
    }

    // --- State Variables ---
    uint256 public constant MAX_UNITS_PER_FLOOR = 101;
    string private _contractURI;

    mapping(uint256 => UserInfo) private _tokenUsers;
    mapping(uint256 => uint256) public floorMintedCount;
    mapping(uint256 => string) private _floorURIs;
    mapping(address => bool) public blacklisted;

    // --- Events ---
    event UpdateUser(uint256 indexed tokenId, address indexed user, uint64 expires);

    /**
     * @notice Initializes the contract setting names, symbols, and a default 5% royalty fee.
     */
    constructor() ERC721A("Ivan Tower", "IVNT") Ownable(msg.sender) {
        _setDefaultRoyalty(msg.sender, 500); // 500 basis points = 5%
    }

    /**
     * @dev Overrides ERC721A internal token ID initialization.
     */
    function _startTokenId() internal view virtual override returns (uint256) {
        return 1001;
    }

    /**
     * @notice Mints a specific architectural unit on a targeted floor.
     * @dev Automatically burns/skips intermediate gap IDs to align token IDs with floor numbers.
     * @param to Recipient address of the minted unit.
     * @param floorNumber Target floor level (Currently supports levels 1 to 3).
     */
    function adminMintFloorUnit(address to, uint256 floorNumber) external onlyOwner {
        require(floorNumber >= 1 && floorNumber <= 3, "IvanTower: Invalid floor number");
        uint256 currentCount = floorMintedCount[floorNumber];
        require(currentCount < MAX_UNITS_PER_FLOOR, "IvanTower: Floor is fully minted");

        uint256 nextInternalId = _nextTokenId();
        uint256 targetStartId = (floorNumber * 1000) + currentCount + 1;

        // Mint dummy tokens to the dead address to sync the internal token pointer with the targeted floor ID
        if (nextInternalId < targetStartId) {
            uint256 gap = targetStartId - nextInternalId;
            _mint(address(0x000000000000000000000000000000000000dEaD), gap);
        }

        floorMintedCount[floorNumber] += 1;
        _mint(to, 1);
    }

    /**
     * @notice Sets the dedicated IPFS metadata folder directory CID for a targeted floor.
     */
    function setFloorURI(uint256 floorNumber, string calldata newCid) external onlyOwner {
        require(floorNumber >= 1 && floorNumber <= 3, "IvanTower: Invalid floor number");
        _floorURIs[floorNumber] = newCid;
    }

    /**
     * @notice Configures the store-front contract level metadata URI (OpenSea collection metadata).
     */
    function setContractURI(string calldata newContractUri) external onlyOwner {
        _contractURI = newContractUri;
    }

    function contractURI() public view returns (string memory) {
        return _contractURI;
    }

    /**
     * @notice Dynamically resolves and concatenates the exact token metadata path.
     * @return Formatted string pointing to the immutable resource on the IPFS network.
     */
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        if (!_exists(tokenId)) revert("ERC721Metadata: URI query for nonexistent token");
        
        uint256 floor = tokenId / 1000; // Deduce floor level mathematically
        string memory baseCid = _floorURIs[floor];
        require(bytes(baseCid).length > 0, "IvanTower: Floor URI not set");

        return string(abi.encodePacked("ipfs://", baseCid, "/", _toString(tokenId), ".json"));
    }

    /**
     * @notice Adjusts collection royalty distribution setups under a strict 10% maximum fee safety cap.
     */
    function setRoyaltyInfo(address receiver, uint96 feeNumerator) external onlyOwner {
        require(feeNumerator <= 1000, "IvanTower: Royalty fee cannot exceed 10%");
        _setDefaultRoyalty(receiver, feeNumerator);
    }

    /**
     * @dev Mandatory override to resolve conflicting interfaces across standard inheritances.
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721A, ERC2981)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @notice Flags malicious or sanctioned wallet addresses to restrict interaction.
     */
    function addBlacklisted(address user, bool status) external onlyOwner {
        blacklisted[user] = status;
    }

    /**
     * @dev Hook executed automatically prior to any token transfer action.
     * @dev Enforces blacklist verification and safely flushes obsolete rental roles upon asset transfer.
     */
    function _beforeTokenTransfers(address from, address to, uint256 startTokenId, uint256 quantity)
        internal
        virtual
        override
    {
        super._beforeTokenTransfers(from, to, startTokenId, quantity);

        // Compliance check: Revert transfers involving blacklisted participants
        if (from != address(0x000000000000000000000000000000000000dEaD)) {
            require(!blacklisted[from], "IvanTower: Sender is blacklisted");
        }
        if (to != address(0x000000000000000000000000000000000000dEaD)) {
            require(!blacklisted[to], "IvanTower: Receiver is blacklisted");
        }

        // Reset active rental configurations automatically when the landlord transfers asset ownership
        if (from != address(0)) {
            for (uint256 i = 0; i < quantity; i++) {
                uint256 currentId = startTokenId + i;
                if (_tokenUsers[currentId].expires > 0) {
                    _tokenUsers[currentId].user = address(0);
                    _tokenUsers[currentId].expires = 0;
                    emit UpdateUser(currentId, address(0), 0);
                }
            }
        }
    }

    // --- ERC4907 Rental Logic Implementation ---

    /**
     * @notice Assigns a temporary consumer/tenant to an explicit property token layout.
     * @param tokenId Target asset unit being rented.
     * @param user The address of the incoming tenant.
     * @param expires Unix timestamp indicating the expiration date of the rental period.
     */
    function setUser(uint256 tokenId, address user, uint64 expires) public virtual {
        address tokenOwner = ownerOf(tokenId);

        require(
            msg.sender == tokenOwner || getApproved(tokenId) == msg.sender
                || isApprovedForAll(tokenOwner, msg.sender),
            "ERC4907: transfer caller is not owner nor approved"
        );

        UserInfo storage info = _tokenUsers[tokenId];
        info.user = user;
        info.expires = expires;

        emit UpdateUser(tokenId, user, expires);
    }

    /**
     * @notice Queries the active user address of a given property token asset.
     * @return Tenant address if rental validity stands; returns address(0) if expired.
     */
    function userOf(uint256 tokenId) public view virtual returns (address) {
        if (uint64(block.timestamp) <= _tokenUsers[tokenId].expires) {
            return _tokenUsers[tokenId].user;
        }
        return address(0);
    }

    /**
     * @notice Queries the exact Unix expiration deadline set for an active rental assignment.
     */
    function userExpires(uint256 tokenId) public view virtual returns (uint256) {
        return _tokenUsers[tokenId].expires;
    }
}