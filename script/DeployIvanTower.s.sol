// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import { Script } from "forge-std/Script.sol";
import { console } from "forge-std/console.sol";
import { IvanTower } from "../src/IvanTower.sol";

/**
 * @title IvanTower Deployment Script
 * @author Ali Nasirlou
 * @notice Automated Foundry script to deploy and initialize the IvanTower smart contract.
 */
contract DeployIvanTower is Script {
    /**
     * @notice Execution logic for contract deployment and setup.
     * @return The newly deployed IvanTower contract instance.
     */
    function run() external returns (IvanTower) {
        // Fetch the deployment wallet private key from local environment variables (.env)
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        console.log("==================================================");
        console.log("LAUNCHING IVAN TOWER CONTRACT DEPLOYMENT...");
        console.log("==================================================");

        // Instruct Foundry to record and broadcast subsequent transactions to the network
        vm.startBroadcast(deployerPrivateKey);

        // Instantiate and deploy the smart contract on-chain
        IvanTower tower = new IvanTower();

        console.log("-> Success! Contract deployed at:");
        console.logAddress(address(tower));
        console.log("--------------------------------------------------");

        // Define the verified global contract-level IPFS CID (Collection Schema)
        string memory towerContractCID =
            "bafkreibsahqkdwjemwyi7q5c426h43lt6bn7blaymx4iucuftmtwjdowoq";

        // Concatenate the protocol prefix with the immutable CID block
        string memory fullContractURI = string(abi.encodePacked("ipfs://", towerContractCID));

        // Initialize storefront/marketplace collection metadata settings inside the contract
        tower.setContractURI(fullContractURI);

        console.log("-> ContractURI initialized successfully!");
        console.log("-> Current ContractURI:", fullContractURI);

        // Stop broadcasting transaction sequences to the network ledger
        vm.stopBroadcast();

        console.log("==================================================");
        console.log("DEPLOYMENT COMPLETE! Ready for manual floor mints.");
        console.log("==================================================");

        return tower;
    }
}
