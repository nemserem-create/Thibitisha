import re
from datetime import date, timedelta

NEAR_EXPIRY_DAYS = 60

def _parse_date(text):
    patterns = [
        r"(\d{4})-(\d{2})-(\d{2})",
        r"(\d{2})/(\d{2})/(\d{4})",
        r"(\d{2})-(\d{2})-(\d{4})",
    ]
    for p in patterns:
        m = re.search(p, text)
        if not m:
            continue
        a, b, c = m.groups()
        try:
            if len(a) == 4:
                return date(int(a), int(b), int(c))
            return date(int(c), int(b), int(a))
        except ValueError:
            continue
    return None

def verify_product(scanned_text, product=None, barcode=""):
    score = 50
    reasons = []
    verdict = "yellow"
    risk = "medium"

       # 1. Barcode check (The most important part!)
    if product and barcode and product.barcode == barcode:
        score += 40  # <-- Big boost for a match!
        reasons.append("Barcode matches a registered product in the database.")
    elif barcode:
        score -= 20
        reasons.append("Barcode not found in local database. Product might be fake.")

    if product and product.serial_regex:
        serial_found = None
        for token in re.findall(r"\b[A-Z0-9\-]{6,}\b", scanned_text):
            if re.match(product.serial_regex, token):
                serial_found = token
                break
        if serial_found:
            score += 20
            reasons.append(f"Serial '{serial_found}' matches expected format.")
        else:
            score -= 20
            reasons.append("Serial number format does not match the product.")
    else:
        reasons.append("No serial rule for this product - manual check recommended.")

    expiry = _parse_date(scanned_text)
    today = date.today()
    if expiry:
        if expiry < today:
            score -= 40
            reasons.append(f"Expired on {expiry}.")
            verdict, risk = "red", "high"
        elif expiry <= today + timedelta(days=NEAR_EXPIRY_DAYS):
            score -= 10
            reasons.append(f"Near expiry ({expiry}).")
        else:
            score += 15
            reasons.append(f"Valid until {expiry}.")
    else:
        reasons.append("No expiry date detected.")
        score -= 5

    score = max(0, min(100, score))
    if score >= 70:
        verdict, risk = "green", "low"
    elif score <= 35:
        verdict, risk = "red", "high"

    return {
        "score": score,
        "verdict": verdict,
        "risk": risk,
        "reasons": reasons,
        "expiry": expiry.isoformat() if expiry else None,
        "barcode": barcode,
    }