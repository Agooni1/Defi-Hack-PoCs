# Balancer V2 Exploit Proof-of-Concept

## Overview

This repository contains a reproducible proof-of-concept (PoC) for the [Balancer V2 Exploit](https://etherscan.io/tx/0x6ed07db1a9fe5c0794d44cd36081d6a6df103fab868cdd75d581e3bd23bc9742) that occurred on November 3rd, 2025. The PoC demonstrates the vulnerability, attack sequence, and resulting asset deltas, matching mainnet exploit behavior ***exactly*** (there is one specific step that I've changed intentionally, but again this PoC results in the ***exact*** same deltas as the mainnet exploit. Refer to First Round of Swaps for an explanation).

## Usage

Run `forge test --mp test/Balancer/BalancerHack.t.sol -vv`. 

Note: There are no formal pass/fail conditions, as switching between test cases requires commenting code in and out. Refer to the console logs for results.

I have also left a few versions in the respective src & test folders, namely 'testing_with_comments_1st_iteration' and 'testing_with_comments_2nd_iteration'. These contain informal comments and explanations, hopefully showcasing my thought process as I worked through this. Fair warning though, those are quite messy and may not be very easy to follow.

To switch between the test cases, just comment/uncomment the `return` in the relevenat test functions in `BalancerHack.t.sol`, and make sure to comment/uncomment the respective `targetBlock` in the contract variables.

## PoC Breakdown

I know the fundamental rounding vulnerability in _swapGivenOut has already been well-documented, but I haven't seen any complete PoCs that replicate the entire flow exactly as it happened on mainnet, so that's what I've focused on here.

### First Phase - Variable Initialization
This phase is fairly straightforward, as it initializes and reads pool variables which make up the majority of the logs. One notable and maybe less-obvious variable is `tS`. I racked my brain over this for a while, how it was found/generated and what it was used for. My understnading is that it is x1.003 of the actual Supply of the pool. 

![alt text](image-2.png)

I figured this out in the 2nd iteration and you can see my comments there, but essentialy we use 'tS' (trick Supply i assume) to slightly overestimate the actual Supply. Since in the first round we buy the other tokens with pretty much all the actual supply of BPT, we are essentially overestimating how much BPT we will owe, and need to buy back in the third round of swaps. More on that later.


### Second Phase - Swaps

#### First Round of Swaps
This round involves 'buying' all the pools tokens with BPT. The goal here is to reduce the balances of all the tokens in the pool to very low levels (target Balance computed off-chain and passed in the constructor). The amountOut for each token is calculated base on the current balance minus the target balance * 99%. 

![alt text](image.png)

Now after that, is where I deviate the most from the actual tx with:

![alt text](image-6.png)

In order to calculate the resulting amountIn of BPT and adjust balances accordingly, we need to follow BalancerPool's swapWithBPTForTokenOut, and in order to do that, we need the make an external call to read the ProtocolFeePercentageCache. Now looking at the trace, the real Tx doesn't make this call. Either they hardcode the value (5e17 and it seems most pools use this same value), or they specifically target pools with this same value. Another option is that they don't calculate this at all. I'm actually not sure if we need to accurately keep track of the BPT balance, but this was leftover as I was testing and developing this PoC when I needed to have everything match the real tx trace. As I mention in the comments in the code, we are also ignoring 'preJoinExit' fees. Incorporating this would complicate things drastically, as the logic requires reading several internal storage variables of the pool. It also resolves to 0 for this entire first round of swaps, so I'm fairly certain omitting it is fine here. Also again our balances and amount's match the Tx exactly, so I'm confident this is accurate. There are a few swaps in round3 that have non-zero preJoinExitfees but at that point we don't need to do a full amountIn calculation.

#### Second Round of Swaps
This round is the 'core' of the attack where we swap between the trick and nontrick tokens to manipulate the pool's internal accounting, and specifically, the invariant. We need to swap the nonTrickIndex to the trickIndex at the trickAmt as much as possible, and we need a certain number of 'backwards' swaps to reset the balances so that we have 'more' to swap with. These rounds of 'backwards' swaps is what defines how many swaps we need, and is also computed off-chain and passed in the constructor. The attacker deploys a 'helper' contract because in this round, with the logic of determining amountOut, the swap calculation may actually revert, and so we need to implement try/catch to lower the amountOut and repeat, which you can only do on external calls (and of course since we are in the constructor, we can't call our own contract externally).

The Helper contract is actually fairly simple. Since we know the swap direction, fee, balances, etc, the function is the just the core math of the pool's swap logic. A little of '_swapWithPool', but mostly '_swapGivenOut'. In fact, our function signature matches the real function signature exactly: 0x524c9e20. The main purpose is to calculate the amountIn, adjust the balances accordingly, and continue looping through swaps until we reach the target balances.

#### Third/Final Round of Swaps
Now that the invariant is manipulated, we can buy back the BPT from round one at a much lower cost, keeping the difference in balances. We loop through the tokens, starting at the lowest index, and swap for amountOuts. Importantly here, we start at 1e4, and increment by 1e3. looping over each token up to the scale of tS but not exceeding it. So if tS ~= 5e21, we swap 1e4, 1e7, etc, up to 1e19. THEN, to calculate those last odd, super specific swap Amounts for each token, Ex:

![alt text](image-3.png)

we take the tS (the overstimated BPT in) subtract ONLY the largest of these incremental swaps (which in turn underestimates how much we'll have swapped out to this point), and split the difference over the number of tokens to get the amountOut's for the last few swaps. My understanding is that this is just a fairly simple and consistent way to ensure we always have a positive internal balance of BPT and don't owe anything at the end of the Tx.

For example, the first test-case, which was the first exploit transaction that most people know of, the example for the first pool is:  
- tS: 11882638644986383885507 - 10000000000000000000000 = 1882638644986383885507 / 2 = 941319322493191942753
        
And for the second Pool: 
- tS: 6846019253517852539419 - 10000000000000000000 = 6836019253517852539419 / 2 = 3418009626758926269710      
        
A few Side Notes:
- We round up the final division (again one last overestimate of how much BPT to swap out) so for pool 2, the calc actually results in 3418009626758926269709.5 -> 3418009626758926269710
- We divide by the number of tokens (not just a hardcoded 2). So in the second test-case in the `BalancerHack.t.sol`, we have a pool of 3 tokens (excluding bpt), so there we divide the difference by 3:
tS: 2810157054137230564613 - 10000000000000000000 / 3 = 933385684712410188205

    ![alt text](image-4.png)

### Final Phase - Logs
Here we just log the `batchSwap` result, showcasing the asset deltas, starting balances, end balances, starting poolRate, and ending poolRate. Not much to explain here, just straightforward logging.


## Second 'Attack' Transaction
Again not really much here to explain. Here we just withdraw our balances and send it to the second exploiter address. Our logs also match the real tx exactly. I've included this in the test_Hack_One function in the `BalancerHack.t.sol`, but excluded it from the other two test cases, as again its straightforward and not really the point of the PoC. I tried to match the function signature (0x8a4f75d6), but couldn't find the exact name, though the input types are correct.

![alt text](image-5.png)

## Takeaways

Completing this took almost a month (it is November 30th at the time of writing). Throughout, I learned a lot about reading and analyzing transaction traces, pool swap logic, and rounding error-based vulnerabilities.

A few key lessons and techniques I learned/developed  along the way:
1. **Simulating Mainnet Transactions in Foundry**: One of the most valuable steps was copying the exploiter’s bytecode and simulating it in Foundry. By running a test with the -vvvv flag and logging the trace output to a file, I was able to reference the detailed execution flow as I developed the PoC. This approach, rather than referencing something like Etherscan, provided a much more detailed picture and made it much easier to match the mainnet exploit’s behavior step by step.
2. **Deploying a Custom Balancer V2 Pool**:
For the second iteration, I deployed my own Balancer Vault and V2 pool and injected the relevant addresses and parameters (such as `targetBals` and `NumSwaps`) into the real exploiter bytecode. Although it took a lot of effort to learn how to properly initialize the vault and pool, this step was a huge leap forward for two reasons:
    - I could see the attacker's logs for my own pool, giving insights into the exploiter contract's logic and how it used the pool’s variables (specifically for `ts` and those round 3 final swap amounts).
    - I was able to add extensive logs inside the Vault and BalancerPool contracts, giving me a detailed, step-by-step picture of what was happening, what data was being passed, and how computations were performed at each stage.
