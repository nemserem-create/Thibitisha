from django.shortcuts import render, get_object_or_404
from django.http import FileResponse
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from reportlab.lib.units import mm
from django.db.models import Count
import io
from .models import ScanRecord

def home(request):
    recent = ScanRecord.objects.all()[:10]
    return render(request, "core/home.html", {"recent": recent})

def history(request):
    records = ScanRecord.objects.all()
    
    # Get the search and filter requests from the URL
    query = request.GET.get('q')
    verdict_filter = request.GET.get('verdict')

    # Apply filters if the user typed something
    if query:
        records = records.filter(input_excerpt__icontains=query) | records.filter(details__icontains=query)
    if verdict_filter:
        records = records.filter(verdict=verdict_filter)

    records = records[:100] # Limit to 100 results
    return render(request, "core/history.html", {
        "records": records,
        "query": query,
        "verdict_filter": verdict_filter
    })

def dashboard(request):
    # Get total counts
    total_scans = ScanRecord.objects.count()
    
    # Count by module (Product, M-Pesa, Crypto)
    module_counts = ScanRecord.objects.values('module').annotate(count=Count('id'))
    
    # Count by verdict (Green, Yellow, Red)
    verdict_counts = ScanRecord.objects.values('verdict').annotate(count=Count('id'))
    
    # Get the 5 most recent scans
    recent_scans = ScanRecord.objects.all()[:5]

    # Format data for the template
    modules = {item['module']: item['count'] for item in module_counts}
    verdicts = {item['verdict']: item['count'] for item in verdict_counts}

    context = {
        'total_scans': total_scans,
        'product_count': modules.get('product', 0),
        'mpesa_count': modules.get('mpesa', 0),
        'crypto_count': modules.get('crypto', 0),
        'green_count': verdicts.get('green', 0),
        'yellow_count': verdicts.get('yellow', 0),
        'red_count': verdicts.get('red', 0),
        'recent_scans': recent_scans,
    }
    
    return render(request, "core/dashboard.html", context)

def report_pdf(request, pk):
    rec = get_object_or_404(ScanRecord, pk=pk)
    buffer = io.BytesIO()
    c = canvas.Canvas(buffer, pagesize=A4)
    w, h = A4
    c.setFont("Helvetica-Bold", 18)
    c.drawString(20 * mm, h - 25 * mm, "THIBITISHA - Verification Report")
    c.setFont("Helvetica", 11)
    y = h - 40 * mm
    lines = [
        f"Record ID: {rec.id}",
        f"Module: {rec.module}",
        f"Verdict: {rec.verdict.upper()}",
        f"Risk: {rec.risk_level}",
        f"Score: {rec.score}/100",
        f"Date: {rec.created_at:%Y-%m-%d %H:%M:%S}",
        "",
        "Input excerpt:",
        rec.input_excerpt,
    ]
    for line in lines:
        c.drawString(20 * mm, y, str(line)[:110])
        y -= 6 * mm
    c.showPage()
    c.save()
    buffer.seek(0)
    return FileResponse(
        buffer,
        as_attachment=True,
        filename=f"thibitisha_{rec.module}_{rec.id}.pdf",
    )