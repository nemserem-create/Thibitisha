import json
import pytesseract
from PIL import Image
from django.shortcuts import render
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from core.models import ScanRecord
from .engine import verify_crypto

# --- EXISTING WEB VIEW ---
def scan_crypto(request):
    result = None
    if request.method == "POST":
        tx_hash = request.POST.get("tx_hash", "")
        address = request.POST.get("address", "")
        screenshot = request.FILES.get("screenshot")

        text = ""
        if screenshot:
            text = pytesseract.image_to_string(Image.open(screenshot))

        result = verify_crypto(tx_hash, address, text)
        ScanRecord.objects.create(
            module="crypto",
            verdict=result["verdict"],
            risk_level=result["risk"],
            score=result["score"],
            input_excerpt=tx_hash[:200],
            details=result,
        )

    return render(request, "crypto/scan.html", {"result": result})

# --- NEW API VIEW FOR FLUTTER MOBILE APP ---
@csrf_exempt
def api_verify_crypto(request):
    if request.method == "POST":
        try:
            data = json.loads(request.body)
            tx_hash = data.get("tx_hash", "")
            address = data.get("address", "")
            
            result = verify_crypto(tx_hash, address)
            
            ScanRecord.objects.create(
                module="crypto",
                verdict=result["verdict"],
                risk_level=result["risk"],
                score=result["score"],
                input_excerpt=tx_hash[:200],
                details=result,
            )
            return JsonResponse(result)
        except Exception as e:
            return JsonResponse({"error": str(e)}, status=400)
    return JsonResponse({"error": "Only POST allowed"}, status=405)