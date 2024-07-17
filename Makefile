-include .env

.PHONY: all test clean

all: clean install build

# Clean the repo
clean  :; forge clean

# Remove modules
# remove :; rm -rf .gitmodules && rm -rf .git/modules/* && rm -rf lib && touch .gitmodules && git add . && git commit -m "modules"

install :; forge install foundry-rs/forge-std openzeppelin/openzeppelin-contracts --no-commit

# Update Dependencies
# update:; forge update

build:; forge build

# test :; forge test -vvv  --gas-report

snapshot :; forge snapshot

anvil :; anvil --fork-url $(BSC_RPC_URL)

# use the "@" to hide the command from your shell 
mainnet :; @forge script script/Vault.s.sol:VaultScript --rpc-url $(BSC_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --etherscan-api-key $(ETHERSCAN_API_KEY) --verify -vvvv
testnet :; @forge script script/Vault.s.sol:VaultScript --rpc-url $(TEST_BSC_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --etherscan-api-key $(ETHERSCAN_API_KEY) --verify -vvvv
simulate :; @forge script script/Vault.s.sol:VaultScript --rpc-url $(BSC_RPC_URL)  -vvv

test :; @forge test -vvvv  --rpc-url $(BSC_RPC_URL) --gas-report
