// This setup uses Hardhat Ignition to manage smart contract deployments.
// Learn more about it at https://hardhat.org/ignition

const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");

module.exports = buildModule("ERC20Sanction", (m) => {
    const contract = m.contract("ERC20Sanction");
    // The address above is a placeholder for the owner address.

    return { contract };
});
