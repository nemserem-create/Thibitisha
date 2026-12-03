import json
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt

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