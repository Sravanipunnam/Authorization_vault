const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const network = await deployer.provider.getNetwork();

  console.log("🚀 Deploying with:", deployer.address);
  console.log("🌐 Network:", network.name);
  console.log("🔗 Chain ID:", network.chainId);

  // 1️⃣ Deploy AuthorizationManager
  const AuthorizationManager = await hre.ethers.getContractFactory(
    "AuthorizationManager"
  );
  const auth = await AuthorizationManager.deploy();
  await auth.waitForDeployment();

  const authAddress = await auth.getAddress();
  console.log("✅ AuthorizationManager:", authAddress);

  // 2️⃣ Deploy SecureVault
  const SecureVault = await hre.ethers.getContractFactory("SecureVault");
  const vault = await SecureVault.deploy(authAddress);
  await vault.waitForDeployment();

  const vaultAddress = await vault.getAddress();
  console.log("✅ SecureVault:", vaultAddress);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
