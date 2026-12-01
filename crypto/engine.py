import re

BTC_HASH = re.compile(r"^[a-fA-F0-9]{64}$")
ETH_HASH = re.compile(r"^0x[a-fA-F0-9]{64}$")

def verify_crypto(tx_hash="", address=""):
    reasons, score = [], 50
    verdict, risk = "yellow", "medium"
    chain = "unknown"

    tx_hash = tx_hash.strip()
    if tx_hash:
        if BTC_HASH.match(tx_hash):
            score, chain = 80, "bitcoin"
            reasons.append("Valid Bitcoin (64 hex) transaction hash format.")
        elif ETH_HASH.match(tx_hash):
            score, chain = 80, "ethereum"
            reasons.append("Valid Ethereum (0x + 64 hex) hash format.")
        else:
            score, risk, verdict = 10, "high", "red"
            reasons.append("Hash is not valid Bitcoin or Ethereum format.")

    score = max(0, min(100, score))
    if score >= 75:
        verdict, risk = "green", "low"
    elif score <= 35:
        verdict, risk = "red", "high"

    return {"score": score, "verdict": verdict, "risk": risk, "chain": chain, "reasons": reasons}