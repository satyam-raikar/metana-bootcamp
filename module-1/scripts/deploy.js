const hre = require("hardhat");

async function main() {
  try {
    // Get the ContractFactory of your Contract
    const Contract = await hre.ethers.getContractFactory("ERC20GodModeV1");

    // Deploy the contract
    const contract = await Contract.deploy("0x0000000000000000000000000000000000000000"); // Replace with the actual owner address

    // Wait for the deployment transaction to be mined
    await contract.deployed();

    console.log(`Contract deployed to: ${contract.address}`);
  } catch (error) {
    console.error(error);
    process.exit(1);
  }
}

main();