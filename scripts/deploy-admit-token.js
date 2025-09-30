const { ethers, upgrades } = require("hardhat");

async function main() {
  console.log("🚀 Starting ADMIT Token deployment...\n");

  // Get the deployer account
  const [deployer] = await ethers.getSigners();
  console.log("📝 Deploying contracts with account:", deployer.address);

  // Check account balance
  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("💰 Account balance:", ethers.formatEther(balance), "ETH\n");

  // Get the contract factory
  console.log("🏭 Preparing contract factory...");
  const AdmitToken = await ethers.getContractFactory("AdmitTokenUpgradeable");

  // Deploy the proxy contract
  console.log("📤 Deploying ADMIT Token as upgradeable proxy...");
  console.log("⏳ This may take 1-2 minutes...\n");

  const admitToken = await upgrades.deployProxy(
    AdmitToken,
    [], // No parameters for initialize function
    {
      initializer: "initialize",
      kind: "uups",
      timeout: 0, // No timeout
      pollingInterval: 5000, // Check every 5 seconds
    }
  );

  // Wait for deployment
  await admitToken.waitForDeployment();

  const tokenAddress = await admitToken.getAddress();

  console.log("✅ ADMIT Token deployed successfully!");
  console.log("📍 Proxy Address:", tokenAddress);
  console.log("👤 Owner Address:", deployer.address);

  // Get implementation address
  const implementationAddress = await upgrades.erc1967.getImplementationAddress(tokenAddress);
  console.log("🔧 Implementation Address:", implementationAddress);

  // Verify initial setup
  console.log("\n📊 Verifying deployment...");
  const name = await admitToken.name();
  const symbol = await admitToken.symbol();
  const decimals = await admitToken.decimals();
  const totalSupply = await admitToken.totalSupply();
  const owner = await admitToken.owner();

  console.log("✓ Token Name:", name);
  console.log("✓ Token Symbol:", symbol);
  console.log("✓ Decimals:", decimals);
  console.log("✓ Total Supply:", ethers.formatEther(totalSupply), "ADMIT");
  console.log("✓ Contract Owner:", owner);

  // Save deployment info
  const deploymentInfo = {
    network: "sepolia",
    proxyAddress: tokenAddress,
    implementationAddress: implementationAddress,
    owner: deployer.address,
    deploymentTime: new Date().toISOString(),
    initialSupply: ethers.formatEther(totalSupply),
  };

  console.log("\n📄 Deployment Summary:");
  console.log(JSON.stringify(deploymentInfo, null, 2));

  console.log("\n🎉 Deployment complete! Save the addresses above for your records.");
  console.log("\n📝 Next steps:");
  console.log("1. Verify the contract on Etherscan");
  console.log("2. Test token transfers");
  console.log("3. Check minting schedule (unlocks after 1 year)");
  console.log("\n🔗 View on Etherscan: https://sepolia.etherscan.io/address/" + tokenAddress);
}

// Execute deployment
main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("\n❌ Deployment failed!");
    console.error(error);
    process.exit(1);
  });