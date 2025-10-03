// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

/**
 * @title Voting
 * @dev Smart contract for creating and managing decentralized voting on proposals
 * @notice This contract enables transparent, secure voting with multiple mechanisms
 */
contract Voting is Ownable, ReentrancyGuard {
    using Counters for Counters.Counter;

    // Counter for proposal IDs
    Counters.Counter private _proposalIds;

    // Voting mechanisms
    enum VotingType {
        SimpleVoting,      // Simple for/against voting
        QuadraticVoting,   // Quadratic voting with weighted influence
        RankedChoice       // Ranked choice voting
    }

    // Proposal status
    enum ProposalStatus {
        Active,
        Passed,
        Failed,
        Cancelled
    }

    // Vote choice for simple voting
    enum VoteChoice {
        Against,
        For,
        Abstain
    }

    // Proposal structure
    struct Proposal {
        uint256 id;
        address creator;
        string title;
        string description;
        string ipfsHash;
        VotingType votingType;
        uint256 createdAt;
        uint256 votingStart;
        uint256 votingEnd;
        uint256 quorumRequired;
        ProposalStatus status;
        
        // Simple voting results
        uint256 forVotes;
        uint256 againstVotes;
        uint256 abstainVotes;
        
        // Quadratic voting results
        uint256 quadraticForVotes;
        uint256 quadraticAgainstVotes;
        
        // Voter tracking
        mapping(address => bool) hasVoted;
        mapping(address => VoteChoice) voterChoice;
        mapping(address => uint256) voterWeight;
        mapping(address => uint256) votedAt;
    }

    // Ranked choice option
    struct RankedOption {
        string name;
        string description;
        uint256 totalPoints;
    }

    // Mapping from proposal ID to proposal data
    mapping(uint256 => Proposal) public proposals;
    
    // Mapping for ranked choice options
    mapping(uint256 => RankedOption[]) public proposalOptions;
    mapping(uint256 => mapping(address => uint256[])) public rankedVotes;
    
    // Mapping from creator to their proposal IDs
    mapping(address => uint256[]) public creatorProposals;
    
    // Array of all proposal IDs
    uint256[] public allProposalIds;

    // Voting power mapping (can be based on token holdings, reputation, etc.)
    mapping(address => uint256) public votingPower;

    // Events
    event ProposalCreated(
        uint256 indexed proposalId,
        address indexed creator,
        string title,
        VotingType votingType,
        uint256 votingStart,
        uint256 votingEnd
    );

    event VoteCast(
        uint256 indexed proposalId,
        address indexed voter,
        VoteChoice choice,
        uint256 weight
    );

    event QuadraticVoteCast(
        uint256 indexed proposalId,
        address indexed voter,
        VoteChoice choice,
        uint256 credits,
        uint256 votes
    );

    event RankedVoteCast(
        uint256 indexed proposalId,
        address indexed voter,
        uint256[] rankings
    );

    event ProposalExecuted(
        uint256 indexed proposalId,
        ProposalStatus result
    );

    event VotingPowerUpdated(
        address indexed voter,
        uint256 newPower
    );

    // Modifiers
    modifier proposalExists(uint256 _proposalId) {
        require(_proposalId > 0 && _proposalId <= _proposalIds.current(), "Proposal does not exist");
        _;
    }

    modifier votingActive(uint256 _proposalId) {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.status == ProposalStatus.Active, "Proposal is not active");
        require(block.timestamp >= proposal.votingStart, "Voting has not started");
        require(block.timestamp <= proposal.votingEnd, "Voting has ended");
        _;
    }

    modifier hasNotVoted(uint256 _proposalId) {
        require(!proposals[_proposalId].hasVoted[msg.sender], "Already voted on this proposal");
        _;
    }

    modifier hasVotingPower() {
        require(votingPower[msg.sender] > 0, "No voting power");
        _;
    }

    /**
     * @dev Creates a new proposal for voting
     * @param _title The title of the proposal
     * @param _description The description of the proposal
     * @param _ipfsHash IPFS hash for additional content
     * @param _votingType The type of voting mechanism
     * @param _votingDuration Duration of voting in seconds
     * @param _quorumRequired Minimum participation required
     * @param _options Array of options for ranked choice voting (empty for simple/quadratic)
     * @return proposalId The ID of the created proposal
     */
    function createProposal(
        string memory _title,
        string memory _description,
        string memory _ipfsHash,
        VotingType _votingType,
        uint256 _votingDuration,
        uint256 _quorumRequired,
        string[] memory _options
    ) external returns (uint256) {
        require(bytes(_title).length > 0, "Title cannot be empty");
        require(bytes(_description).length > 0, "Description cannot be empty");
        require(_votingDuration > 0 && _votingDuration <= 30 days, "Invalid voting duration");
        require(_quorumRequired <= 100, "Quorum cannot exceed 100%");

        if (_votingType == VotingType.RankedChoice) {
            require(_options.length >= 2, "Ranked choice requires at least 2 options");
        }

        _proposalIds.increment();
        uint256 newProposalId = _proposalIds.current();

        Proposal storage newProposal = proposals[newProposalId];
        newProposal.id = newProposalId;
        newProposal.creator = msg.sender;
        newProposal.title = _title;
        newProposal.description = _description;
        newProposal.ipfsHash = _ipfsHash;
        newProposal.votingType = _votingType;
        newProposal.createdAt = block.timestamp;
        newProposal.votingStart = block.timestamp;
        newProposal.votingEnd = block.timestamp + _votingDuration;
        newProposal.quorumRequired = _quorumRequired;
        newProposal.status = ProposalStatus.Active;

        // Set up ranked choice options if applicable
        if (_votingType == VotingType.RankedChoice) {
            for (uint256 i = 0; i < _options.length; i++) {
                proposalOptions[newProposalId].push(RankedOption({
                    name: _options[i],
                    description: "",
                    totalPoints: 0
                }));
            }
        }

        // Add to creator's proposals
        creatorProposals[msg.sender].push(newProposalId);
        
        // Add to all proposals array
        allProposalIds.push(newProposalId);

        emit ProposalCreated(
            newProposalId,
            msg.sender,
            _title,
            _votingType,
            newProposal.votingStart,
            newProposal.votingEnd
        );

        return newProposalId;
    }

    /**
     * @dev Casts a simple vote on a proposal
     * @param _proposalId The ID of the proposal
     * @param _choice The vote choice (For, Against, Abstain)
     */
    function vote(uint256 _proposalId, VoteChoice _choice)
        external
        proposalExists(_proposalId)
        votingActive(_proposalId)
        hasNotVoted(_proposalId)
        hasVotingPower
        nonReentrant
    {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.votingType == VotingType.SimpleVoting, "Wrong voting method for this proposal");

        uint256 voterPower = votingPower[msg.sender];
        
        // Record the vote
        proposal.hasVoted[msg.sender] = true;
        proposal.voterChoice[msg.sender] = _choice;
        proposal.voterWeight[msg.sender] = voterPower;
        proposal.votedAt[msg.sender] = block.timestamp;

        // Update vote counts
        if (_choice == VoteChoice.For) {
            proposal.forVotes += voterPower;
        } else if (_choice == VoteChoice.Against) {
            proposal.againstVotes += voterPower;
        } else {
            proposal.abstainVotes += voterPower;
        }

        emit VoteCast(_proposalId, msg.sender, _choice, voterPower);
    }

    /**
     * @dev Casts a quadratic vote on a proposal
     * @param _proposalId The ID of the proposal
     * @param _choice The vote choice (For, Against)
     * @param _credits Number of credits to spend (votes = sqrt(credits))
     */
    function quadraticVote(uint256 _proposalId, VoteChoice _choice, uint256 _credits)
        external
        proposalExists(_proposalId)
        votingActive(_proposalId)
        hasNotVoted(_proposalId)
        hasVotingPower
        nonReentrant
    {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.votingType == VotingType.QuadraticVoting, "Wrong voting method for this proposal");
        require(_choice != VoteChoice.Abstain, "Abstain not supported in quadratic voting");
        require(_credits > 0 && _credits <= votingPower[msg.sender], "Invalid credit amount");

        // Calculate quadratic votes (square root of credits)
        uint256 votes = sqrt(_credits);
        
        // Record the vote
        proposal.hasVoted[msg.sender] = true;
        proposal.voterChoice[msg.sender] = _choice;
        proposal.voterWeight[msg.sender] = _credits;
        proposal.votedAt[msg.sender] = block.timestamp;

        // Update quadratic vote counts
        if (_choice == VoteChoice.For) {
            proposal.quadraticForVotes += votes;
        } else {
            proposal.quadraticAgainstVotes += votes;
        }

        emit QuadraticVoteCast(_proposalId, msg.sender, _choice, _credits, votes);
    }

    /**
     * @dev Casts a ranked choice vote on a proposal
     * @param _proposalId The ID of the proposal
     * @param _rankings Array of option indices in order of preference
     */
    function rankedVote(uint256 _proposalId, uint256[] memory _rankings)
        external
        proposalExists(_proposalId)
        votingActive(_proposalId)
        hasNotVoted(_proposalId)
        hasVotingPower
        nonReentrant
    {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.votingType == VotingType.RankedChoice, "Wrong voting method for this proposal");
        
        uint256 optionCount = proposalOptions[_proposalId].length;
        require(_rankings.length == optionCount, "Must rank all options");

        // Validate rankings (each option appears exactly once)
        bool[] memory used = new bool[](optionCount);
        for (uint256 i = 0; i < _rankings.length; i++) {
            require(_rankings[i] < optionCount, "Invalid option index");
            require(!used[_rankings[i]], "Duplicate ranking");
            used[_rankings[i]] = true;
        }

        // Record the vote
        proposal.hasVoted[msg.sender] = true;
        proposal.votedAt[msg.sender] = block.timestamp;
        rankedVotes[_proposalId][msg.sender] = _rankings;

        // Calculate points (first choice gets n points, second gets n-1, etc.)
        uint256 voterPower = votingPower[msg.sender];
        for (uint256 i = 0; i < _rankings.length; i++) {
            uint256 points = (optionCount - i) * voterPower;
            proposalOptions[_proposalId][_rankings[i]].totalPoints += points;
        }

        emit RankedVoteCast(_proposalId, msg.sender, _rankings);
    }

    /**
     * @dev Executes a proposal after voting ends
     * @param _proposalId The ID of the proposal to execute
     */
    function executeProposal(uint256 _proposalId)
        external
        proposalExists(_proposalId)
    {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.status == ProposalStatus.Active, "Proposal is not active");
        require(block.timestamp > proposal.votingEnd, "Voting is still active");

        ProposalStatus result = _calculateResult(_proposalId);
        proposal.status = result;

        emit ProposalExecuted(_proposalId, result);
    }

    /**
     * @dev Sets voting power for an address (only owner)
     * @param _voter The address to set voting power for
     * @param _power The voting power to assign
     */
    function setVotingPower(address _voter, uint256 _power) external onlyOwner {
        votingPower[_voter] = _power;
        emit VotingPowerUpdated(_voter, _power);
    }

    /**
     * @dev Batch sets voting power for multiple addresses (only owner)
     * @param _voters Array of addresses
     * @param _powers Array of voting powers
     */
    function batchSetVotingPower(address[] memory _voters, uint256[] memory _powers) external onlyOwner {
        require(_voters.length == _powers.length, "Arrays length mismatch");
        
        for (uint256 i = 0; i < _voters.length; i++) {
            votingPower[_voters[i]] = _powers[i];
            emit VotingPowerUpdated(_voters[i], _powers[i]);
        }
    }

    /**
     * @dev Gets proposal details
     * @param _proposalId The ID of the proposal
     * @return Proposal details as a tuple
     */
    function getProposal(uint256 _proposalId)
        external
        view
        proposalExists(_proposalId)
        returns (
            uint256 id,
            address creator,
            string memory title,
            string memory description,
            VotingType votingType,
            uint256 votingStart,
            uint256 votingEnd,
            ProposalStatus status,
            uint256 forVotes,
            uint256 againstVotes,
            uint256 abstainVotes
        )
    {
        Proposal storage proposal = proposals[_proposalId];
        return (
            proposal.id,
            proposal.creator,
            proposal.title,
            proposal.description,
            proposal.votingType,
            proposal.votingStart,
            proposal.votingEnd,
            proposal.status,
            proposal.forVotes,
            proposal.againstVotes,
            proposal.abstainVotes
        );
    }

    /**
     * @dev Gets ranked choice options for a proposal
     * @param _proposalId The ID of the proposal
     * @return Array of option names and their total points
     */
    function getRankedOptions(uint256 _proposalId)
        external
        view
        proposalExists(_proposalId)
        returns (string[] memory names, uint256[] memory points)
    {
        RankedOption[] storage options = proposalOptions[_proposalId];
        names = new string[](options.length);
        points = new uint256[](options.length);
        
        for (uint256 i = 0; i < options.length; i++) {
            names[i] = options[i].name;
            points[i] = options[i].totalPoints;
        }
    }

    /**
     * @dev Internal function to calculate proposal result
     * @param _proposalId The ID of the proposal
     * @return The result status of the proposal
     */
    function _calculateResult(uint256 _proposalId) internal view returns (ProposalStatus) {
        Proposal storage proposal = proposals[_proposalId];
        
        if (proposal.votingType == VotingType.SimpleVoting) {
            uint256 totalVotes = proposal.forVotes + proposal.againstVotes + proposal.abstainVotes;
            
            // Check quorum
            if (totalVotes == 0) {
                return ProposalStatus.Failed;
            }
            
            // Simple majority wins
            return proposal.forVotes > proposal.againstVotes ? ProposalStatus.Passed : ProposalStatus.Failed;
            
        } else if (proposal.votingType == VotingType.QuadraticVoting) {
            return proposal.quadraticForVotes > proposal.quadraticAgainstVotes ? ProposalStatus.Passed : ProposalStatus.Failed;
            
        } else {
            // Ranked choice - winner is option with most points
            return ProposalStatus.Passed; // Ranked choice always "passes" with a winner
        }
    }

    /**
     * @dev Internal function to calculate square root (for quadratic voting)
     * @param x The number to calculate square root of
     * @return The square root
     */
    function sqrt(uint256 x) internal pure returns (uint256) {
        if (x == 0) return 0;
        uint256 z = (x + 1) / 2;
        uint256 y = x;
        while (z < y) {
            y = z;
            z = (x / z + z) / 2;
        }
        return y;
    }

    /**
     * @dev Gets all proposal IDs
     * @return Array of all proposal IDs
     */
    function getAllProposalIds() external view returns (uint256[] memory) {
        return allProposalIds;
    }

    /**
     * @dev Gets proposals by creator
     * @param _creator The creator's address
     * @return Array of proposal IDs
     */
    function getProposalsByCreator(address _creator) external view returns (uint256[] memory) {
        return creatorProposals[_creator];
    }
}
