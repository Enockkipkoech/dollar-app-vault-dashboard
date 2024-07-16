# Vault

- used to hold funds (sent by users who wants to copy trade)
- this funds will be managed by a specific user
- we also want to capture the user(info) who is trying to copy trade.

1. Create valut (Name, Start Date, End Of Date, status)
2. RequestToCopyTrade - Value(ERC20)[amount], userId, name,
   - the amount is sent to vault - the manager of the vault can move the funds around

How to Manage the Vaults: - Proxy - will manage Vaults

https://bsc-dataseed.bnbchain.org
https://bsc-dataseed.nariox.org
https://bsc-dataseed.defibit.io
https://bsc-dataseed.ninicoin.io
https://bsc.nodereal.io
https://bsc-dataseed-public.bnbchain.org

create .env file and add

BSC_RPC_URL=

anvil --fork-url $BSC_RPC_URL --auto-impersonate
