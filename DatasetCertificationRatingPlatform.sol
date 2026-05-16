// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DatasetCertificationRatingPlatform {
    uint256 private constant TOKEN_REWARD = 10;
    uint256 private constant RATING_PRECISION = 100;

    struct Dataset {
        uint256 id;
        string name;
        string description;
        address creator;
        uint256 totalRating;
        uint256 ratingCount;
        uint256 averageRating;
    }

    Dataset[] private datasets;

    mapping(address => uint256) public tokens;
    mapping(uint256 => mapping(address => bool)) public hasRated;

    event DatasetAdded(uint256 indexed id, string name, string description, address indexed creator);
    event DatasetRated(uint256 indexed datasetId, address indexed rater, uint256 rating, uint256 averageRating);

    /// @notice Adds a new dataset with metadata and assigns ownership to the caller.
    /// @param name The dataset name.
    /// @param description The dataset description.
    function addDataset(string calldata name, string calldata description) external {
        uint256 datasetId = datasets.length;

        datasets.push(
            Dataset({
                id: datasetId,
                name: name,
                description: description,
                creator: msg.sender,
                totalRating: 0,
                ratingCount: 0,
                averageRating: 0
            })
        );

        emit DatasetAdded(datasetId, name, description, msg.sender);
    }

    /// @notice Rates a dataset once per address and rewards the rater with tokens.
    /// @param datasetId The dataset identifier.
    /// @param rating The rating value from 1 to 5.
    function rateDataset(uint256 datasetId, uint256 rating) external {
        require(datasetId < datasets.length, "Dataset does not exist");
        require(rating >= 1 && rating <= 5, "Rating must be between 1 and 5");
        require(!hasRated[datasetId][msg.sender], "User has already rated this dataset");

        Dataset storage dataset = datasets[datasetId];

        hasRated[datasetId][msg.sender] = true;
        dataset.totalRating += rating;
        dataset.ratingCount += 1;
        dataset.averageRating = (dataset.totalRating * RATING_PRECISION) / dataset.ratingCount;

        tokens[msg.sender] += TOKEN_REWARD;

        emit DatasetRated(datasetId, msg.sender, rating, dataset.averageRating);
    }

    /// @notice Returns a dataset by its identifier.
    /// @param datasetId The dataset identifier.
    /// @return The dataset data. averageRating is scaled by 100 for two-decimal precision.
    function getDataset(uint256 datasetId) external view returns (Dataset memory) {
        require(datasetId < datasets.length, "Dataset does not exist");
        return datasets[datasetId];
    }

    /// @notice Returns all datasets stored in the contract.
    /// @return A list of every dataset. averageRating values are scaled by 100.
    function getAllDatasets() external view returns (Dataset[] memory) {
        return datasets;
    }

    /// @notice Returns the token balance for a user.
    /// @param user The wallet address to query.
    /// @return The token balance of the user.
    function getTokens(address user) external view returns (uint256) {
        return tokens[user];
    }
}
