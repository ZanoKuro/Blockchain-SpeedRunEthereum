//SPDX-License-Identifier: MIT
pragma solidity >=0.8.0 <0.9.0;

import "./SimpleOracle.sol";
import { StatisticsUtils } from "../utils/StatisticsUtils.sol";

contract WhitelistOracle {
    using StatisticsUtils for uint256[];

    error OnlyOwner();
    error IndexOutOfBounds();
    error NoOraclesAvailable();

    address public owner;
    SimpleOracle[] public oracles;
    uint256 public constant STALE_DATA_WINDOW = 24 seconds;

    event OracleAdded(address oracleAddress, address oracleOwner);
    event OracleRemoved(address oracleAddress);

    /*
     * @notice Modifier to restrict function access to the contract owner
     * @dev Currently disabled to make it easy for you to impersonate the owner
     */
    modifier onlyOwner() {
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /*
     * @notice Adds a new oracle to the whitelist by deploying a SimpleOracle contract (only contract owner)
     * @dev Creates a new SimpleOracle instance and adds it to the oracles array.
     * @param _owner The address that will own the newly created oracle and can update its price
     */

    /*
     * @notice Removes an oracle from the whitelist by its array index (only contract owner)
     * @dev Uses swap-and-pop pattern for gas-efficient removal. Order is not preserved.
     *      Reverts with IndexOutOfBounds, if the provided index is >= oracles.length.
     * @param index The index of the oracle to remove from the oracles array
     */

    /*
     * @notice Returns the aggregated price from all active oracles using median calculation
     * @dev Filters oracles with timestamps older than STALE_DATA_WINDOW, then calculates median
     *      of remaining valid prices. Uses StatisticsUtils for sorting and median calculation.
     * @return The median price from all active oracles
     */

    /*
     * @notice Returns the addresses of all oracles that have updated their price within the last STALE_DATA_WINDOW
     * @dev Iterates through all oracles and filters those with recent timestamps (within STALE_DATA_WINDOW).
     *      Uses a temporary array to collect active nodes, then creates a right-sized return array
     *      for gas optimization.
     * @return An array of addresses representing the currently active oracle contracts
     */

    function addOracle(address _owner) public onlyOwner {
        SimpleOracle child = new SimpleOracle(_owner);
        oracles.push(child);
        emit OracleAdded(address(child), _owner);
    }

    function removeOracle(uint256 index) public onlyOwner {
        uint256 size = oracles.length;
        if (index >= size) revert IndexOutOfBounds();
        address old = address(oracles[index]);
        oracles[index] = oracles[size - 1];
        oracles.pop();
        emit OracleRemoved(old);
    }

    function _recentReports() private view returns (address[] memory members, uint256[] memory quotes) {
        uint256 n = oracles.length;
        uint256 count;
        address[] memory ids = new address[](n);
        uint256[] memory values = new uint256[](n);
        for (uint256 i; i < n; ++i) {
            (uint256 value, uint256 updated) = oracles[i].getPrice();
            if (block.timestamp - updated >= STALE_DATA_WINDOW) continue;
            ids[count] = address(oracles[i]);
            values[count++] = value;
        }
        members = new address[](count);
        quotes = new uint256[](count);
        for (uint256 j; j < count; ++j) {
            members[j] = ids[j];
            quotes[j] = values[j];
        }
    }

    function getPrice() public view returns (uint256) {
        if (oracles.length == 0) revert NoOraclesAvailable();
        (, uint256[] memory values) = _recentReports();
        values.sort();
        return values.getMedian();
    }

    function getActiveOracleNodes() public view returns (address[] memory) {
        (address[] memory current, ) = _recentReports();
        return current;
    }
}
