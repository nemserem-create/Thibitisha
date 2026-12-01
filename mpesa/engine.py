import re

SUSPICIOUS_SENDERS = re.compile(r"^(\+?254|0)7\d{8}$")
CODE_RE = re.compile(r"\b[A-Z]{2}\d{2}[A-Z0-9]{3,6}\b")
CONFIRM_RE = re.compile(r"\b(confirmed|received)\b", re.I)
AMOUNT_RE = re.compile(r"(?:Ksh|KES|Kshs)[\s.]*([\d,]+(?:\.\d{1,2})?)", re.I)
DATE_RE = re.compile(r"\d{1,2}/\d{1,2}/\d{2,4}")
TIME_RE = re.compile(r"\b\d{1,2}:\d{2}\s?(?:AM|PM)\b", re.I)
BALANCE_RE = re.compile(r"balance\s+is\s+(?:Ksh|KES)\s?[\d,]+", re.I)

def verify_mpesa(sms_text, sender=""):
    reasons, score = [], 50
    verdict, risk = "yellow", "medium"
    text = sms_text.strip()
    sender_clean = sender.strip().upper()

    if sender_clean == "MPESA":
        score += 20
        reasons.append("Sender is MPESA - correct.")
    elif sender_clean and SUSPICIOUS_SENDERS.match(sender_clean):
        score -= 30
        reasons.append(f"Sender '{sender}' is a phone number, NOT Safaricom MPESA.")
        verdict, risk = "red", "high"
    elif sender_clean:
        reasons.append(f"Unknown sender '{sender}'.")

    if CODE_RE.search(text):
        score += 10
        reasons.append("Contains a valid-looking transaction code.")
    else:
        score -= 10
        reasons.append("Missing valid transaction code.")

    has_confirm = bool(CONFIRM_RE.search(text))
    has_amount = bool(AMOUNT_RE.search(text))
    has_date = bool(DATE_RE.search(text))
    has_time = bool(TIME_RE.search(text))
    has_balance = bool(BALANCE_RE.search(text))

    if has_confirm: score += 5
    else: reasons.append("Does not contain 'Confirmed' / 'Received'.")

    if has_amount: score += 5
    else:
        score -= 10
        reasons.append("No amount in Ksh detected.")

    if has_date and has_time: score += 5
    else: reasons.append("Missing date/time stamp.")

    if has_balance: score += 5
    else: reasons.append("No M-Pesa balance line detected.")

    if re.search(r"you have received", text, re.I) and sender_clean != "MPESA":
        score -= 25
        reasons.append("'You have received' from non-MPESA sender = classic fake.")

    score = max(0, min(100, score))
    if score >= 75 and sender_clean == "MPESA":
        verdict, risk = "green", "low"
    elif score <= 40:
        verdict, risk = "red", "high"

    return {"score": score, "verdict": verdict, "risk": risk, "reasons": reasons}