## Problem 

I say: “Main Lavesh hoon”

Blockchain asks:
    Proof kya hai?

Well for proof i cannot reveal my private key

This is where ECDSA Comes in play ! 
It is proof without revealing secret 
ECDSA  = Digital signature 

## 3 Things in ECDSA 

1) Private key (secret)

2) Message (what needs to be signed)

3) Signature (Proof)
    This is what we generate via ecdsa , and this is how other will verify

## What does ecdsa sign ?
Ans : 
Private Key   Message
     \          /
      \        /
        SIGN
         ↓
      Signature

## Signature has 3 parts !
Ans : (r, s, v)
size  : r and s  = 32 bytes and v = 1 byte 
Signature is basically the proof that messsage has not be tempered with 

## How does verification takes place !?
Ans  :  Blockchain ke paas:

1) private key nahi hoti
2) signature hoti hai
3) message hota hai

Then what blockchain does : 
    it recovers public key from signature 
    from public key we get address 
    address == sender 
    if (yes) then txn valid 
    else -> no 