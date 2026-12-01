import sys
import pytesseract
from PIL import Image
from django.shortcuts import render
from core.models import ScanRecord
from .engine import verify_product
from .models import Product

if sys.platform == "win32":
    pytesseract.pytesseract.tesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'

def scan_product(request):
    result = None
    if request.method == "POST":
        manual_text = request.POST.get("manual_text", "")
        barcode = request.POST.get("barcode", "")
        image = request.FILES.get("label_image") # Get the uploaded image

        if image:
            try:
                img = Image.open(image)
                ocr_text = pytesseract.image_to_string(img)
                manual_text = manual_text + "\n" + ocr_text
            except Exception:
                pass

        product = None
        if barcode:
            product = Product.objects.filter(barcode=barcode).first()

        result = verify_product(manual_text, product, barcode)
        result["product"] = product.name if product else "Unknown"

        ScanRecord.objects.create(
            module="product",
            verdict=result["verdict"],
            risk_level=result["risk"],
            score=result["score"],
            input_excerpt=manual_text[:200],
            details=result,
        )

    return render(request, "products/scan.html", {"result": result})