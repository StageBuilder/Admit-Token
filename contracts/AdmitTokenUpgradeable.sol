// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20BurnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

/**
 * @title AdmitTokenUpgradeable
 * @dev ERC-20 token for StageChain platform with controlled minting schedule and burn mechanism
 * Features:
 * - Initial supply: 200,000,000 ADMIT
 * - Maximum supply: 322,021,983 ADMIT (after 10 years of inflation)
 * - 10-year decreasing inflation schedule (10% to 1.8%)
 * - Permanent burn mechanism
 * - Upgradeable via UUPS proxy pattern
 * - Pausable for emergency situations
 */
contract AdmitTokenUpgradeable is 
    Initializable, 
    ERC20Upgradeable, 
    ERC20BurnableUpgradeable, 
    OwnableUpgradeable, 
    PausableUpgradeable, 
    UUPSUpgradeable 
{
    // ============ Constants ============

    /// @notice Duration of one year in seconds (365 days)
    uint256 public constant YEAR_DURATION = 365 days;

    // ============ State Variables ============

    /// @notice Timestamp when the contract was deployed (set in initializer)
    uint256 public deploymentTimestamp;

    /// @notice Amount of tokens that can be minted based on unlocked allowances
    uint256 private mintableAllowance;

    /// @notice Last year for which minting allowance was updated
    uint256 private lastUpdatedYear;

    /// @notice Annual mint allowances for years 1-10 (in wei)
    uint256[10] private _annualMintAllowances;

    /// @notice Cumulative maximum supplies at the end of each year (years 0-10)
    uint256[11] private _cumulativeMaxSupplies;

    // ============ Events ============

    /// @notice Emitted when mint allowance for a year is unlocked
    event MintAllowanceUnlocked(uint256 indexed year, uint256 amount);

    // ============ Initialization ============

    /**
     * @dev Initializes the contract with initial supply and sets up all components
     * Can only be called once during deployment
     */
    function initialize() public initializer {
        // Initialize parent contracts
        __ERC20_init("Admit", "ADMIT");
        __ERC20Burnable_init();
        __Ownable_init(msg.sender);
        __Pausable_init();
        __UUPSUpgradeable_init();

        // Set deployment timestamp
        deploymentTimestamp = block.timestamp;

        // Initialize minting state
        mintableAllowance = 0;
        lastUpdatedYear = 0;

        // Set annual mint allowances (tokens that can be minted each year)
        _annualMintAllowances[0] = 20000000e18;  // Year 1: 20,000,000 tokens
        _annualMintAllowances[1] = 18194000e18;  // Year 2: 18,194,000 tokens
        _annualMintAllowances[2] = 16300470e18;  // Year 3: 16,300,470 tokens
        _annualMintAllowances[3] = 14401210e18;  // Year 4: 14,401,210 tokens
        _annualMintAllowances[4] = 12585268e18;  // Year 5: 12,585,268 tokens
        _annualMintAllowances[5] = 10866383e18;  // Year 6: 10,866,383 tokens
        _annualMintAllowances[6] = 9325274e18;   // Year 7: 9,325,274 tokens
        _annualMintAllowances[7] = 7934990e18;   // Year 8: 7,934,990 tokens
        _annualMintAllowances[8] = 6720483e18;   // Year 9: 6,720,483 tokens
        _annualMintAllowances[9] = 5693905e18;   // Year 10: 5,693,905 tokens

        // Set cumulative maximum supplies (total supply cap at end of each year)
        _cumulativeMaxSupplies[0] = 200000000e18;   // Initial: 200,000,000
        _cumulativeMaxSupplies[1] = 220000000e18;   // End Year 1: 220,000,000
        _cumulativeMaxSupplies[2] = 238194000e18;   // End Year 2: 238,194,000
        _cumulativeMaxSupplies[3] = 254494470e18;   // End Year 3: 254,494,470
        _cumulativeMaxSupplies[4] = 268895680e18;   // End Year 4: 268,895,680
        _cumulativeMaxSupplies[5] = 281480948e18;   // End Year 5: 281,480,948
        _cumulativeMaxSupplies[6] = 292347331e18;   // End Year 6: 292,347,331
        _cumulativeMaxSupplies[7] = 301672605e18;   // End Year 7: 301,672,605
        _cumulativeMaxSupplies[8] = 309607595e18;   // End Year 8: 309,607,595
        _cumulativeMaxSupplies[9] = 316328078e18;   // End Year 9: 316,328,078
        _cumulativeMaxSupplies[10] = 322021983e18;  // End Year 10: 322,021,983

        // Mint initial supply to the owner
        _mint(owner(), 200000000e18);
    }

    // ============ Minting Functions ============

    /**
     * @dev Updates the mintable allowance based on the current year
     * Unlocks tokens for each completed year since last update
     * Can only be called by owner and stops after year 10
     */
    function updateMintableAllowance() public onlyOwner {
        uint256 currentYear = getCurrentYear();
        require(currentYear <= 10, "Minting period ended");

        // Unlock allowances for each completed year since last update
        for (uint256 year = lastUpdatedYear + 1; year <= currentYear; year++) {
            if (year > 0 && year <= 10) {
                uint256 allowance = _annualMintAllowances[year - 1];
                mintableAllowance += allowance;
                emit MintAllowanceUnlocked(year, allowance);
            }
        }

        lastUpdatedYear = currentYear;
    }

    /**
     * @dev Mints new tokens to specified address
     * @param to Address to receive the minted tokens
     * @param amount Amount of tokens to mint (in wei)
     * Requirements:
     * - Only owner can call
     * - Must not exceed mintable allowance
     * - Must not exceed maximum supply for current year
     * - Minting period must not have ended
     */
    function mint(address to, uint256 amount) external onlyOwner {
        require(to != address(0), "Cannot mint to zero address");

        // Update mintable allowance to current year
        updateMintableAllowance();

        uint256 currentYear = getCurrentYear();
        require(currentYear > 0, "Cannot mint in year 0");
        require(currentYear <= 10, "Minting period ended");

        // Check amount doesn't exceed available allowance
        require(amount <= mintableAllowance, "Exceeds mintable allowance");

        // Check total supply won't exceed maximum for current year
        uint256 newTotalSupply = totalSupply() + amount;
        require(newTotalSupply <= _cumulativeMaxSupplies[currentYear], "Exceeds max supply for year");

        // Update mintable allowance and mint tokens
        mintableAllowance -= amount;
        _mint(to, amount);
    }

    // ============ View Functions ============

    /**
     * @dev Returns the current year since deployment (0-based)
     * Year 0: From deployment to end of first year
     * Year 1: From end of first year to end of second year, etc.
     */
    function getCurrentYear() public view returns (uint256) {
        if (block.timestamp < deploymentTimestamp) {
            return 0;
        }
        uint256 year = (block.timestamp - deploymentTimestamp) / YEAR_DURATION;
        // Cap at year 10 even if more time has passed
        return year > 10 ? 10 : year;
    }

    /**
     * @dev Returns the current mintable allowance
     * This is a view function that simulates updateMintableAllowance
     */
    function getMintableAllowance() external view returns (uint256) {
        uint256 currentYear = getCurrentYear();
        uint256 simulatedAllowance = mintableAllowance;

        // Simulate unlocking allowances without modifying state
        for (uint256 year = lastUpdatedYear + 1; year <= currentYear; year++) {
            if (year > 0 && year <= 10) {
                simulatedAllowance += _annualMintAllowances[year - 1];
            }
        }

        return simulatedAllowance;
    }

    /**
     * @dev Returns the maximum supply for the current year
     */
    function getCurrentYearMaxSupply() external view returns (uint256) {
        uint256 currentYear = getCurrentYear();
        return _cumulativeMaxSupplies[currentYear];
    }

    /**
     * @dev Returns the annual mint allowance for a specific year (1-10)
     */
    function getAnnualMintAllowance(uint256 year) external view returns (uint256) {
        require(year >= 1 && year <= 10, "Invalid year");
        return _annualMintAllowances[year - 1];
    }

    /**
     * @dev Returns the cumulative max supply at the end of a specific year (0-10)
     */
    function getCumulativeMaxSupply(uint256 year) external view returns (uint256) {
        require(year <= 10, "Invalid year");
        return _cumulativeMaxSupplies[year];
    }

    // ============ Pause Functions ============

    /**
     * @dev Pauses all token transfers, mints, and burns
     * Can only be called by owner
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @dev Unpauses all token transfers, mints, and burns
     * Can only be called by owner
     */
    function unpause() external onlyOwner {
        _unpause();
    }

    // ============ Override Functions ============

    /**
     * @dev Hook that is called before any transfer of tokens
     * Enforces pause mechanism
     */
    function _update(
        address from,
        address to,
        uint256 value
    ) internal override(ERC20Upgradeable) whenNotPaused {
        super._update(from, to, value);
    }

    /**
     * @dev Authorizes contract upgrades
     * Can only be called by owner
     */
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {
        // Owner can authorize upgrades
    }

    // ============ Additional Utility Functions ============

    /**
     * @dev Returns the time until next mint allowance unlock (in seconds)
     * Returns 0 if minting period has ended or if in year 0
     */
    function timeUntilNextUnlock() external view returns (uint256) {
        uint256 currentYear = getCurrentYear();

        if (currentYear >= 10) {
            return 0; // Minting period ended
        }

        if (currentYear == 0 && lastUpdatedYear == 0) {
            // First unlock at end of year 1
            uint256 endOfYear1 = deploymentTimestamp + YEAR_DURATION;
            return endOfYear1 > block.timestamp ? endOfYear1 - block.timestamp : 0;
        }

        uint256 nextYear = currentYear + 1;
        uint256 nextUnlockTime = deploymentTimestamp + (nextYear * YEAR_DURATION);

        return nextUnlockTime > block.timestamp ? nextUnlockTime - block.timestamp : 0;
    }

    /**
     * @dev Returns contract version for tracking upgrades
     */
    function version() external pure returns (string memory) {
        return "1.0.0";
    }
}