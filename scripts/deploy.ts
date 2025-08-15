import { ethers } from "hardhat";

async function main() {
  const [deployer] = await ethers.getSigners();

  console.log("Deploying contracts with the account:", deployer.address);
  console.log("Account balance:", (await deployer.provider.getBalance(deployer.address)).toString());

  const Voting = await ethers.getContractFactory("RightToVote");
  const proposalNames = [
    ethers.encodeBytes32String("Proposal 1"),
    ethers.encodeBytes32String("Proposal 2"),
    ethers.encodeBytes32String("Proposal 3"),
  ];
  
  const app = await Voting.deploy(proposalNames);

  await app.waitForDeployment();

  console.log("RightToVote deployed to:", await app.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
