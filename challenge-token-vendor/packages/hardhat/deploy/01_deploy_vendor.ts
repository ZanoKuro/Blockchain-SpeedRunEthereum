import { artifacts, deployScript } from "../rocketh/deploy.js";
import { parseEther } from "viem";

/**
 * Deploys a contract named "Vendor" using the deployer account.
 *
 * On localhost, the deployer account is the one that comes with Hardhat, which is already funded.
 *
 * When deploying to live networks (e.g `yarn deploy --network sepolia`), the deployer account
 * should have sufficient balance to pay for the gas fees for contract creation.
 *
 * You can generate a random account with `yarn generate` which will fill DEPLOYER_PRIVATE_KEY_ENCRYPTED
 * in the .env file (used in hardhat.config.ts).
 * Run `yarn account` to check the deployer balance on every network.
 */
export default deployScript(
  async env => {
    const { deployer } = env.namedAccounts;
    const yourToken = env.get<typeof artifacts.YourToken.abi>("YourToken");

    const vendor = await env.deploy("Vendor", {
      account: deployer,
      artifact: artifacts.Vendor,
      args: [yourToken.address],
    });
    if (vendor.newlyDeployed) {
      await env.execute(yourToken, {
        functionName: "transfer",
        args: [vendor.address, parseEther("1000")],
        account: deployer,
      });
    }
  },
  // Tags are useful if you have multiple deploy files and only want to run one of them.
  // e.g. yarn deploy --tags Vendor
  { tags: ["Vendor"] },
);
