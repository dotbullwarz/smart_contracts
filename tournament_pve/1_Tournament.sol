// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title Storage
 * @dev Store & retrieve value in a variable
 * @custom:dev-run-script ./scripts/deploy_with_ethers.ts
 */
contract Tournament {

    struct Entry {
        string uid;
        address wallet;
        uint256 score;
        uint256 timestamp;
    }
    // Highest score per wallet
    mapping(address => uint256) public highscores;

    // Checks if the wallet has a registered score
    mapping(address => bool) public hasSubmitted;

    // All entries 
    Entry[] public entries;

    event EntrySubmitted(
        string indexed userId,
        address indexed wallet,
        uint256 score,
        bool isNewHighscore
    );

    // View Functions
    function getEntryCount() external view returns (uint256) {
        return entries.length;
    }

    function getEntry(uint256 index) external view returns (Entry memory) {
        require(index < entries.length, "Index out of bounds");
        return entries[index];
    }

    // Paginated fetch (critical for large datasets)
    function getEntriesPaginated(
        uint256 start,
        uint256 end
    ) external view returns (Entry[] memory) {
        require(start < end, "Invalid range");
        require(end <= entries.length, "End exceeds length");

        Entry[] memory batch = new Entry[](end - start);
        for (uint256 i = start; i < end; i++) {
            batch[i - start] = entries[i];
        }
        return batch;
    }

    function getAllEntries() external view returns (Entry[] memory) {
        return entries;
    }

    // Get highscore for a wallet
    function getHighscore(address wallet) external view returns (uint256) {
        return highscores[wallet];
    }

    // Get highscore for a wallet
    function getMyHighscore() external view returns (uint256) {
        return highscores[msg.sender];
    }

    // execute functions
    function submitScore(string memory _userId, uint256 _score) external {
        require(bytes(_userId).length > 0, "Invalid userId");
        require(_score > 0, "Score must be > 0");

        // Always store the entry
        entries.push(Entry({
            uid: _userId,
            wallet: msg.sender,
            score: _score,
            timestamp: block.timestamp
        }));

        // Update highscore if better
        bool isNewHigh = false;
        if (!hasSubmitted[msg.sender] || _score > highscores[msg.sender]) {
            highscores[msg.sender] = _score;
            hasSubmitted[msg.sender] = true;
            isNewHigh = true;
        }

        emit EntrySubmitted(_userId, msg.sender, _score, isNewHigh);
    }
}
