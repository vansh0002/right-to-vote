
// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.20;

/**
 * @title RightToVote
 * @notice A minimal on-chain voting system with optional delegation.
 *         Designed for clarity and gas-efficiency with custom errors, events and modifiers.
 */
contract RightToVote {
    // ---------- Types ----------
    struct Elector {
        uint256 weight;     // voting power (accumulates via delegation)
        bool hasVoted;      // has this address already voted
        address proxyTo;    // delegated address
        uint256 choice;     // index of the selected option
    }

    struct Option {
        bytes32 label;      // up to 32 bytes
        uint256 votes;      // accumulated votes
    }

    // ---------- Errors ----------
    error NotChair();
    error AlreadyVoted();
    error SelfDelegation();
    error DelegationLoop();
    error NoSuchAddress();

    // ---------- Events ----------
    event RightsGranted(address indexed voter, uint256 weight);
    event Delegated(address indexed from, address indexed to);
    event Voted(address indexed voter, uint256 indexed option, uint256 weight);

    // ---------- State ----------
    address public chairperson;
    mapping(address => Elector) public electorate;
    Option[] private _options;

    // ---------- Modifiers ----------
    modifier onlyChair() {
        if (msg.sender != chairperson) revert NotChair();
        _;
    }

    constructor(bytes32[] memory optionLabels) {
        chairperson = msg.sender;
        electorate[chairperson].weight = 1;
        for (uint256 i = 0; i < optionLabels.length; i++) {
            _options.push(Option({label: optionLabels[i], votes: 0}));
        }
    }

    /// @notice grant a voter the right to vote
    function giveRightToVote(address voter) public onlyChair {
        if (voter == address(0)) revert NoSuchAddress();
        Elector storage e = electorate[voter];
        require(e.weight == 0 && !e.hasVoted, "Already has rights or voted");
        e.weight = 1;
        emit RightsGranted(voter, 1);
    }

    /// @notice delegate your vote to another address
    function delegate(address to) public {
        Elector storage sender = electorate[msg.sender];
        if (sender.hasVoted) revert AlreadyVoted();
        if (to == msg.sender) revert SelfDelegation();

        // Follow chain of delegations
        while (electorate[to].proxyTo != address(0)) {
            to = electorate[to].proxyTo;
            if (to == msg.sender) revert DelegationLoop();
        }

        sender.hasVoted = true;
        sender.proxyTo = to;
        Elector storage d = electorate[to];
        if (d.hasVoted) {
            _options[d.choice].votes += sender.weight;
        } else {
            d.weight += sender.weight;
        }
        emit Delegated(msg.sender, to);
    }

    /// @notice vote for option by index
    function vote(uint256 option) public {
        Elector storage sender = electorate[msg.sender];
        if (sender.hasVoted) revert AlreadyVoted();
        require(sender.weight > 0, "No right to vote");
        sender.hasVoted = true;
        sender.choice = option;

        _options[option].votes += sender.weight;
        emit Voted(msg.sender, option, sender.weight);
    }

    /// @return index of the leading option
    function winningProposal() public view returns (uint256 winner) {
        uint256 highest = 0;
        for (uint256 i = 0; i < _options.length; i++) {
            if (_options[i].votes > highest) {
                highest = _options[i].votes;
                winner = i;
            }
        }
    }

    /// @return label of the leading option
    function winnerName() public view returns (bytes32 winnerName_) {
        winnerName_ = _options[winningProposal()].label;
    }

    /// @notice fetch all options with current vote counts (for UI)
    function getAllProposals() public view returns (Option[] memory items) {
        items = new Option[](_options.length);
        for (uint256 i = 0; i < _options.length; i++) {
            items[i] = _options[i];
        }
    }
}
