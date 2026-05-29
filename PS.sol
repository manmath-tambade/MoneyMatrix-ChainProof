// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ChainProof {

    address public admin;

    // Minimum trust score required for accessGranted()
    uint public constant TRUST_THRESHOLD = 50;

    constructor() {
        admin = msg.sender;
    }

    struct Credential {
        string title;
        uint level;      // 1 = Basic, 2 = Intermediate, 3 = Advanced
        uint timestamp;  // Time when credential was issued
    }

    // Stores all credentials belonging to a wallet
    mapping(address => Credential[]) private credentials;

    /*
        Duplicate handling decision:

        We REJECT duplicate credential titles for the same address.

        Reason:
        If an admin accidentally or intentionally issues
        "Completed BlockBase" multiple times to the same user,
        the user's trust score could be artificially inflated.

        Therefore each title can only exist once per address.
    */
    mapping(address => mapping(bytes32 => bool)) public credentialExists;

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }

    function issueCredential(
        address user,
        string memory title,
        uint level
    ) public onlyAdmin {

        require(user != address(0), "Invalid address");
        require(level >= 1 && level <= 3, "Level must be 1-3");

        bytes32 titleHash = keccak256(abi.encodePacked(title));

        require(
            !credentialExists[user][titleHash],
            "Credential already issued"
        );

        credentials[user].push(
            Credential({
                title: title,
                level: level,
                timestamp: block.timestamp
            })
        );

        credentialExists[user][titleHash] = true;
    }

    // Anyone can view all credentials of any address
    function getCredentials(address user)
        public
        view
        returns (Credential[] memory)
    {
        return credentials[user];
    }

    /*
        Trust Score Formula:

        Level 1 credential = 10 points
        Level 2 credential = 25 points
        Level 3 credential = 50 points

        This rewards both quantity and quality.
        Advanced credentials contribute significantly more
        than basic credentials, making the system harder to game
        through accumulation of only low-level credentials.
    */
    function trustScore(address user)
        public
        view
        returns (uint)
    {
        uint score = 0;

        for (uint i = 0; i < credentials[user].length; i++) {

            uint level = credentials[user][i].level;

            if (level == 1) {
                score += 10;
            }
            else if (level == 2) {
                score += 25;
            }
            else if (level == 3) {
                score += 50;
            }
        }

        return score;
    }

    function accessGranted()
        public
        view
        returns (bool)
    {
        require(
            trustScore(msg.sender) >= TRUST_THRESHOLD,
            "Access denied: Trust score below threshold"
        );

        return true;
    }

    /*
        Non-transferability:

        Credentials are permanently stored in the
        credentials mapping under the recipient's address.

        No transfer function exists in this contract.

        Once issued, a credential cannot be moved to another
        wallet address, ensuring that reputation remains tied
        to the individual who earned it.
    */
}