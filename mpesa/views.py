import sys
import pytesseract
from PIL import Image
from django.shortcuts import render
from core.models import ScanRecord
from .engine import verify_mpesa

# Tell Python where Tesseract is installed on Windows
if sys.platform == "win32":
    pytesseract.pytesseract.tesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'

def scan_mpesa(request):
    result = None
    if request.method == "POST":
        sms_text = request.POST.get("sms_text", "")
        sender = request.POST.get("sender", "")
        image = request.FILES.get("sms_image") # Get the uploaded image

        # If an image was uploaded, use OCR to read it
        if image:
            try:
                img = Image.open(image)
                ocr_text = pytesseract.image_to_string(img)
                sms_text = sms_text + "\n" + ocr_text # Combine with any typed text
            except Exception as e:
                pass # Ignore errors if image fails

        result = verify_mpesa(sms_text, sender)
        ScanRecord.objects.create(
            module="mpesa",
            verdict=result["verdict"],
            risk_level=result["risk"],
            score=result["score"],
            input_excerpt=sms_text[:200],
            details=result,
        )

    return render(request, "mpesa/scan.html", {"result": result})