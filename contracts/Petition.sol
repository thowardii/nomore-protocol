// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

/**
 * @title Petition
 * @dev Smart contract for creating and managing blockchain-based petitions
 * @notice This contract enables users to create immutable petitions and collect signatures
 */
contract Petition is Ownable, ReentrancyGuard {
    using Counters for Counters.Counter;

    // Counter for petition IDs
    Counters.Counter private _petitionIds;

    // Petition structure
    struct PetitionData {
        uint256 id;
        address creator;
        string title;
        string description;
        string ipfsHash; // IPFS hash for additional content
        uint256 targetSignatures;
        uint256 currentSignatures;
        uint256 createdAt;
        uint256 deadline;
        bool isActive;
        mapping(address => bool) hasSigned;
        mapping(address => uint256) signedAt;
    }

    // Mapping from petition ID to petition data
    mapping(uint256 => PetitionData) public petitions;
    
    // Mapping from creator to their petition IDs
    mapping(address => uint256[]) public creatorPetitions;
    
    // Array of all petition IDs for enumeration
    uint256[] public allPetitionIds;

    // Events
    event PetitionCreated(
        uint256 indexed petitionId,
        address indexed creator,
        string title,
        uint256 targetSignatures,
        uint256 deadline
    );

    event PetitionSigned(
        uint256 indexed petitionId,
        address indexed signer,
        uint256 currentSignatures
    );

    event PetitionCompleted(
        uint256 indexed petitionId,
        uint256 finalSignatures
    );

    event PetitionDeactivated(
        uint256 indexed petitionId,
        address indexed deactivatedBy
    );

    // Modifiers
    modifier petitionExists(uint256 _petitionId) {
        require(_petitionId > 0 && _petitionId <= _petitionIds.current(), "Petition does not exist");
        _;
    }

    modifier petitionActive(uint256 _petitionId) {
        require(petitions[_petitionId].isActive, "Petition is not active");
        require(block.timestamp <= petitions[_petitionId].deadline, "Petition deadline has passed");
        _;
    }

    modifier hasNotSigned(uint256 _petitionId) {
        require(!petitions[_petitionId].hasSigned[msg.sender], "Already signed this petition");
        _;
    }

    /**
     * @dev Creates a new petition
     * @param _title The title of the petition
     * @param _description The description of the petition
     * @param _ipfsHash IPFS hash for additional content (optional)
     * @param _targetSignatures The target number of signatures
     * @param _durationInDays The duration of the petition in days
     * @return petitionId The ID of the created petition
     */
    function createPetition(
        string memory _title,
        string memory _description,
        string memory _ipfsHash,
        uint256 _targetSignatures,
        uint256 _durationInDays
    ) external returns (uint256) {
        require(bytes(_title).length > 0, "Title cannot be empty");
        require(bytes(_description).length > 0, "Description cannot be empty");
        require(_targetSignatures > 0, "Target signatures must be greater than 0");
        require(_durationInDays > 0 && _durationInDays <= 365, "Duration must be between 1 and 365 days");

        _petitionIds.increment();
        uint256 newPetitionId = _petitionIds.current();

        PetitionData storage newPetition = petitions[newPetitionId];
        newPetition.id = newPetitionId;
        newPetition.creator = msg.sender;
        newPetition.title = _title;
        newPetition.description = _description;
        newPetition.ipfsHash = _ipfsHash;
        newPetition.targetSignatures = _targetSignatures;
        newPetition.currentSignatures = 0;
        newPetition.createdAt = block.timestamp;
        newPetition.deadline = block.timestamp + (_durationInDays * 1 days);
        newPetition.isActive = true;

        // Add to creator's petitions
        creatorPetitions[msg.sender].push(newPetitionId);
        
        // Add to all petitions array
        allPetitionIds.push(newPetitionId);

        emit PetitionCreated(
            newPetitionId,
            msg.sender,
            _title,
            _targetSignatures,
            newPetition.deadline
        );

        return newPetitionId;
    }

    /**
     * @dev Signs a petition
     * @param _petitionId The ID of the petition to sign
     */
    function signPetition(uint256 _petitionId)
        external
        petitionExists(_petitionId)
        petitionActive(_petitionId)
        hasNotSigned(_petitionId)
        nonReentrant
    {
        PetitionData storage petition = petitions[_petitionId];
        
        // Mark as signed
        petition.hasSigned[msg.sender] = true;
        petition.signedAt[msg.sender] = block.timestamp;
        petition.currentSignatures++;

        emit PetitionSigned(_petitionId, msg.sender, petition.currentSignatures);

        // Check if target reached
        if (petition.currentSignatures >= petition.targetSignatures) {
            emit PetitionCompleted(_petitionId, petition.currentSignatures);
        }
    }

    /**
     * @dev Deactivates a petition (only creator or owner can do this)
     * @param _petitionId The ID of the petition to deactivate
     */
    function deactivatePetition(uint256 _petitionId)
        external
        petitionExists(_petitionId)
    {
        PetitionData storage petition = petitions[_petitionId];
        require(
            msg.sender == petition.creator || msg.sender == owner(),
            "Only creator or owner can deactivate"
        );
        require(petition.isActive, "Petition is already inactive");

        petition.isActive = false;
        emit PetitionDeactivated(_petitionId, msg.sender);
    }

    /**
     * @dev Gets petition details
     * @param _petitionId The ID of the petition
     * @return Petition details as a tuple
     */
    function getPetition(uint256 _petitionId)
        external
        view
        petitionExists(_petitionId)
        returns (
            uint256 id,
            address creator,
            string memory title,
            string memory description,
            string memory ipfsHash,
            uint256 targetSignatures,
            uint256 currentSignatures,
            uint256 createdAt,
            uint256 deadline,
            bool isActive
        )
    {
        PetitionData storage petition = petitions[_petitionId];
        return (
            petition.id,
            petition.creator,
            petition.title,
            petition.description,
            petition.ipfsHash,
            petition.targetSignatures,
            petition.currentSignatures,
            petition.createdAt,
            petition.deadline,
            petition.isActive
        );
    }

    /**
     * @dev Checks if an address has signed a specific petition
     * @param _petitionId The ID of the petition
     * @param _signer The address to check
     * @return Whether the address has signed the petition
     */
    function hasSigned(uint256 _petitionId, address _signer)
        external
        view
        petitionExists(_petitionId)
        returns (bool)
    {
        return petitions[_petitionId].hasSigned[_signer];
    }

    /**
     * @dev Gets the timestamp when an address signed a petition
     * @param _petitionId The ID of the petition
     * @param _signer The address to check
     * @return The timestamp when the address signed (0 if not signed)
     */
    function getSignedAt(uint256 _petitionId, address _signer)
        external
        view
        petitionExists(_petitionId)
        returns (uint256)
    {
        return petitions[_petitionId].signedAt[_signer];
    }

    /**
     * @dev Gets all petition IDs created by a specific address
     * @param _creator The creator's address
     * @return Array of petition IDs
     */
    function getPetitionsByCreator(address _creator)
        external
        view
        returns (uint256[] memory)
    {
        return creatorPetitions[_creator];
    }

    /**
     * @dev Gets all petition IDs
     * @return Array of all petition IDs
     */
    function getAllPetitionIds() external view returns (uint256[] memory) {
        return allPetitionIds;
    }

    /**
     * @dev Gets the total number of petitions
     * @return The total number of petitions created
     */
    function getTotalPetitions() external view returns (uint256) {
        return _petitionIds.current();
    }

    /**
     * @dev Gets active petitions (not expired and still active)
     * @return Array of active petition IDs
     */
    function getActivePetitions() external view returns (uint256[] memory) {
        uint256[] memory activePetitions = new uint256[](allPetitionIds.length);
        uint256 activeCount = 0;

        for (uint256 i = 0; i < allPetitionIds.length; i++) {
            uint256 petitionId = allPetitionIds[i];
            PetitionData storage petition = petitions[petitionId];
            
            if (petition.isActive && block.timestamp <= petition.deadline) {
                activePetitions[activeCount] = petitionId;
                activeCount++;
            }
        }

        // Resize array to actual count
        uint256[] memory result = new uint256[](activeCount);
        for (uint256 i = 0; i < activeCount; i++) {
            result[i] = activePetitions[i];
        }

        return result;
    }

    /**
     * @dev Emergency function to pause contract (only owner)
     */
    function pause() external onlyOwner {
        // Implementation for pausing contract functionality
        // This would typically involve a paused state variable
    }
}
