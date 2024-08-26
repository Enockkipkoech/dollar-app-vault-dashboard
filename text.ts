const gasPrice = await provider.getGasPrice(); // Get the current gas price
const gasEstimate = await contract.estimateGas.yourFunction(...args); // Estimate gas for a specific function

console.log(`Estimated Gas: ${gasEstimate.toString()}`);
console.log(`Gas Price: ${gasPrice.toString()}`);
console.log(`Estimated Cost: ${gasEstimate.mul(gasPrice).toString()} wei`);
