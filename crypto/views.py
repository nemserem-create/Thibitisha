from django.shortcuts import render
from core.models import ScanRecord
from .engine import verify_crypto

def scan_crypto(request):
    result = None
    if request.method == "POST":
        tx_hash = request.POST.get("tx_hash", "")
        address = request.POST.get("address", "")

        result = verify_crypto(tx_hash, address)
        ScanRecord.objects.create(
            module="crypto",
            verdict=result["verdict"],
            risk_level=result["risk"],
            score=result["score"],
            input_excerpt=tx_hash[:200],
            details=result,
        )

    return render(request, "crypto/scan.html", {"result": result})