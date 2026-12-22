// SPDX-License-Identifier: MIT
pragma solidity >=0.8.0 <0.9.0;

import { ORA } from "./OracleToken.sol";
import { StatisticsUtils } from "../utils/StatisticsUtils.sol";

contract StakingOracle {
    using StatisticsUtils for uint256[];

    error NodeNotRegistered();
    error InsufficientStake();
    error NodeAlreadyRegistered();
    error NoRewardsAvailable();
    error OnlyPastBucketsAllowed();
    error NodeAlreadySlashed();
    error AlreadyReportedInCurrentBucket();
    error NotDeviated();
    error WaitingPeriodNotOver();
    error InvalidPrice();
    error IndexOutOfBounds();
    error NodeNotAtGivenIndex();
    error TransferFailed();
    error MedianNotRecorded();
    error BucketMedianAlreadyRecorded();
    error NodeDidNotReport();

    ORA public oracleToken;

    struct OracleNode {
        uint256 stakedAmount;
        uint256 lastReportedBucket;
        uint256 reportCount;
        uint256 claimedReportCount;
        uint256 firstBucket; // block when node registered
        bool active;
    }

    struct BlockBucket {
        mapping(address => bool) slashedOffenses;
        address[] reporters;
        uint256[] prices;
        uint256 medianPrice;
    }

    mapping(address => OracleNode) public nodes;
    mapping(uint256 => BlockBucket) public blockBuckets; // one bucket per 24 blocks
    address[] public nodeAddresses;

    uint256 public constant MINIMUM_STAKE = 100 ether;
    uint256 public constant BUCKET_WINDOW = 24; // 24 blocks
    uint256 public constant SLASHER_REWARD_PERCENTAGE = 10;
    uint256 public constant REWARD_PER_REPORT = 1 ether; // ORA Token reward per report
    uint256 public constant INACTIVITY_PENALTY = 1 ether;
    uint256 public constant MISREPORT_PENALTY = 100 ether;
    uint256 public constant MAX_DEVIATION_BPS = 1000; // 10% default threshold
    uint256 public constant WAITING_PERIOD = 2; // 2 buckets after last report before exit allowed

    event NodeRegistered(address indexed node, uint256 stakedAmount);
    event PriceReported(address indexed node, uint256 price, uint256 bucketNumber);
    event BucketMedianRecorded(uint256 indexed bucketNumber, uint256 medianPrice);
    event NodeSlashed(address indexed node, uint256 amount);
    event NodeRewarded(address indexed node, uint256 amount);
    event StakeAdded(address indexed node, uint256 amount);
    event NodeExited(address indexed node, uint256 amount);

    /*
     * @notice Modifier to restrict function access to registered oracle nodes
     * @dev Checks if the sender has a registered node in the mapping
     */
    modifier onlyNode() {
        if (nodes[msg.sender].active == false) revert NodeNotRegistered();
        _;
    }

    constructor(address oraTokenAddress) {
        oracleToken = ORA(payable(oraTokenAddress));
    }

    /*
     * @notice Registers a new oracle node with initial ORA token stake
     * @dev Creates a new OracleNode struct and adds the sender to the nodeAddresses array.
     *      Requires minimum stake amount and prevents duplicate registrations.
     */

    /*
     * @notice Updates the price reported by an oracle node (only registered nodes)
     * @dev Updates the node's lastReportedBucket and price in that bucket. Requires sufficient stake.
     * @param price The new price value to report
     */

    /*
     * @notice Allows active and inactive nodes to claim accumulated ORA token rewards
     * @dev Calculates rewards based on time elapsed since last claim.
     */

    /*
     * @notice Allows a registered node to increase its ORA token stake
     */

    /*
     * @notice Records the median price for a bucket once sufficient reports are available
     * @dev Anyone who uses the oracle's price feed can call this function to record the median price for a bucket.
     * @param bucketNumber The bucket number to finalize
     */

    /*
     * @notice Slashes a node for giving a price that is deviated too far from the average
     * @param nodeToSlash The address of the node to slash
     * @param bucketNumber The bucket number to slash the node from
     * @param reportIndex The index of node in the prices and reporters arrays
     * @param nodeAddressesIndex The index of the node to slash in the nodeAddresses array
     */

    /*
     * @notice Allows a registered node to exit the system and withdraw their stake
     * @dev Removes the node from the system and sends the stake to the node.
     *      Requires that the the initial waiting period has passed to ensure the
     *      node has been slashed if it reported a bad price before allowing it to exit.
     * @param index The index of the node to remove in nodeAddresses
     */

    /*
     * @notice Returns the current bucket number
     * @dev Returns the current bucket number based on the block number
     * @return The current bucket number
     */

    /*
     * @notice Returns the list of registered oracle node addresses
     * @return Array of registered oracle node addresses
     */

    /*
     * @notice Returns the stored median price from the most recently completed bucket
     * @dev Requires that the median for the bucket be recorded via recordBucketMedian
     * @return The median price for the last finalized bucket
     */

    /*
     * @notice Returns the stored median price from a specified bucket
     * @param bucketNumber The bucket number to read the median price from
     * @return The median price stored for the bucket
     */

    /*
     * @notice Returns the price and slashed status of a node at a given bucket
     * @param nodeAddress The address of the node to get the data for
     * @param bucketNumber The bucket number to get the data from
     * @return price The price of the node at the specified bucket
     * @return slashed The slashed status of the node at the specified bucket
     */

    /*
     * @notice Returns the effective stake accounting for inactivity penalties via missed buckets
     * @dev Effective stake = stakedAmount - (missedBuckets * INACTIVITY_PENALTY), floored at 0
     */

    /*
     * @notice Returns the addresses of nodes in a bucket whose reported price deviates beyond the threshold
     * @param bucketNumber The bucket number to get the outliers from
     * @return Array of node addresses considered outliers
     */

    /*
     * @notice Removes a node from the nodeAddresses array
     * @param nodeAddress The address of the node to remove
     * @param index The index of the node to remove
     */

    /*
     * @notice Checks if the price deviation is greater than the threshold
     * @param reportedPrice The price reported by the node
     * @param medianPrice The average price of the bucket
     * @return True if the price deviation is greater than the threshold, false otherwise
     */

    function getCurrentBucketNumber() public view returns (uint256) {
        return 1 + block.number / BUCKET_WINDOW;
    }

    function getNodeAddresses() public view returns (address[] memory) {
        return nodeAddresses;
    }

    function _takeStake(uint256 quantity) private {
        if (!oracleToken.transferFrom(msg.sender, address(this), quantity)) revert TransferFailed();
    }

    function registerNode(uint256 amount) public {
        if (amount < MINIMUM_STAKE) revert InsufficientStake();
        if (nodes[msg.sender].active) revert NodeAlreadyRegistered();
        _takeStake(amount);
        delete nodes[msg.sender];
        OracleNode storage entry = nodes[msg.sender];
        entry.active = true;
        entry.firstBucket = getCurrentBucketNumber();
        entry.stakedAmount = amount;
        nodeAddresses.push(msg.sender);
        emit NodeRegistered(msg.sender, amount);
    }

    function addStake(uint256 amount) public onlyNode {
        if (amount == 0) revert InsufficientStake();
        _takeStake(amount);
        nodes[msg.sender].stakedAmount += amount;
        emit StakeAdded(msg.sender, amount);
    }

    function getEffectiveStake(address nodeAddress) public view returns (uint256) {
        OracleNode storage entry = nodes[nodeAddress];
        if (!entry.active) return 0;
        uint256 nowId = getCurrentBucketNumber();
        uint256 closed = nowId - entry.firstBucket;
        uint256 sent = entry.reportCount;
        if (entry.lastReportedBucket == nowId && sent != 0) --sent;
        if (sent >= closed) return entry.stakedAmount;
        uint256 cost = INACTIVITY_PENALTY * (closed - sent);
        return cost < entry.stakedAmount ? entry.stakedAmount - cost : 0;
    }

    function reportPrice(uint256 price) public onlyNode {
        if (price == 0) revert InvalidPrice();
        if (getEffectiveStake(msg.sender) < MINIMUM_STAKE) revert InsufficientStake();
        OracleNode storage sender = nodes[msg.sender];
        uint256 id = getCurrentBucketNumber();
        if (id == sender.lastReportedBucket) revert AlreadyReportedInCurrentBucket();
        sender.lastReportedBucket = id;
        ++sender.reportCount;
        blockBuckets[id].prices.push(price);
        blockBuckets[id].reporters.push(msg.sender);
        emit PriceReported(msg.sender, price, id);
    }

    function claimReward() public {
        OracleNode storage entry = nodes[msg.sender];
        uint256 pending = entry.reportCount - entry.claimedReportCount;
        if (pending == 0) revert NoRewardsAvailable();
        entry.claimedReportCount += pending;
        uint256 bonus = REWARD_PER_REPORT * pending;
        oracleToken.mint(msg.sender, bonus);
        emit NodeRewarded(msg.sender, bonus);
    }

    function recordBucketMedian(uint256 bucketNumber) public {
        BlockBucket storage b = blockBuckets[bucketNumber];
        if (b.medianPrice != 0) revert BucketMedianAlreadyRecorded();
        if (getCurrentBucketNumber() <= bucketNumber) revert OnlyPastBucketsAllowed();
        uint256[] memory sorted = b.prices;
        sorted.sort();
        uint256 quote = sorted.getMedian();
        b.medianPrice = quote;
        emit BucketMedianRecorded(bucketNumber, quote);
    }

    function getPastPrice(uint256 bucketNumber) public view returns (uint256) {
        uint256 quote = blockBuckets[bucketNumber].medianPrice;
        if (quote == 0) revert MedianNotRecorded();
        return quote;
    }

    function getLatestPrice() public view returns (uint256) {
        return getPastPrice(getCurrentBucketNumber() - 1);
    }

    function getSlashedStatus(
        address nodeAddress,
        uint256 bucketNumber
    ) public view returns (uint256 price, bool slashed) {
        BlockBucket storage b = blockBuckets[bucketNumber];
        for (uint256 i; i < b.reporters.length; ++i) {
            if (nodeAddress == b.reporters[i]) return (b.prices[i], b.slashedOffenses[nodeAddress]);
        }
        return (0, false);
    }

    function _checkPriceDeviated(uint256 reportedPrice, uint256 medianPrice) internal pure returns (bool) {
        uint256 distance = medianPrice > reportedPrice ? medianPrice - reportedPrice : reportedPrice - medianPrice;
        return (10000 * distance) / medianPrice > MAX_DEVIATION_BPS;
    }

    function getOutlierNodes(uint256 bucketNumber) public view returns (address[] memory) {
        uint256 median = getPastPrice(bucketNumber);
        BlockBucket storage b = blockBuckets[bucketNumber];
        address[] memory suspects = new address[](b.prices.length);
        uint256 count;
        for (uint256 i; i < b.prices.length; ++i) {
            address who = b.reporters[i];
            if (b.slashedOffenses[who] || b.prices[i] == 0) continue;
            if (_checkPriceDeviated(b.prices[i], median)) suspects[count++] = who;
        }
        address[] memory result = new address[](count);
        for (uint256 j; j < count; ++j) result[j] = suspects[j];
        return result;
    }

    function _removeNode(address nodeAddress, uint256 index) internal {
        uint256 n = nodeAddresses.length;
        if (index >= n) revert IndexOutOfBounds();
        if (nodeAddress != nodeAddresses[index]) revert NodeNotAtGivenIndex();
        nodeAddresses[index] = nodeAddresses[n - 1];
        nodeAddresses.pop();
        nodes[nodeAddress].active = false;
    }

    function slashNode(
        address nodeToSlash,
        uint256 bucketNumber,
        uint256 reportIndex,
        uint256 nodeAddressesIndex
    ) public {
        OracleNode storage entry = nodes[nodeToSlash];
        if (!entry.active) revert NodeNotRegistered();
        if (bucketNumber >= getCurrentBucketNumber()) revert OnlyPastBucketsAllowed();
        uint256 median = getPastPrice(bucketNumber);
        BlockBucket storage b = blockBuckets[bucketNumber];
        if (b.slashedOffenses[nodeToSlash]) revert NodeAlreadySlashed();
        if (reportIndex >= b.reporters.length) revert IndexOutOfBounds();
        if (b.reporters[reportIndex] != nodeToSlash) revert NodeNotAtGivenIndex();
        uint256 quoted = b.prices[reportIndex];
        if (quoted == 0) revert NodeDidNotReport();
        if (!_checkPriceDeviated(quoted, median)) revert NotDeviated();
        b.slashedOffenses[nodeToSlash] = true;
        uint256 fine = entry.stakedAmount;
        if (fine > MISREPORT_PENALTY) fine = MISREPORT_PENALTY;
        entry.stakedAmount -= fine;
        if (entry.stakedAmount == 0) {
            _removeNode(nodeToSlash, nodeAddressesIndex);
            emit NodeExited(nodeToSlash, 0);
        }
        uint256 bounty = (SLASHER_REWARD_PERCENTAGE * fine) / 100;
        if (!oracleToken.transfer(msg.sender, bounty)) revert TransferFailed();
        emit NodeSlashed(nodeToSlash, fine);
    }

    function exitNode(uint256 index) public onlyNode {
        if (getCurrentBucketNumber() < WAITING_PERIOD + nodes[msg.sender].lastReportedBucket)
            revert WaitingPeriodNotOver();
        uint256 returned = getEffectiveStake(msg.sender);
        _removeNode(msg.sender, index);
        delete nodes[msg.sender].stakedAmount;
        if (!oracleToken.transfer(msg.sender, returned)) revert TransferFailed();
        emit NodeExited(msg.sender, returned);
    }
}
