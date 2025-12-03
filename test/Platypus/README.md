*Just a brief informal readme*

# Platypus Exploit PoC
At the time of developing this one, there were no published PoCs of the retrieval of the stolen USDC, which involved upgrading the proxy and calling the attacker's external `executeOperation` function to gain approval of the stolen USDC. The upgraded proxy essentially just returns true, zero, or nothing in all the called functions to make it through the attacker's logic. At the end of the transaction, you have approval to pull the stolen USDC from the contract.