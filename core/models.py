import uuid
from django.db import models

class ScanRecord(models.Model):
    MODULE_CHOICES = [
        ("product", "Product"),
        ("mpesa", "M-Pesa"),
        ("crypto", "Crypto"),
    ]
    VERDICT_CHOICES = [
        ("green", "Genuine"),
        ("yellow", "Check Manually"),
        ("red", "Suspicious / Fake"),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    module = models.CharField(max_length=10, choices=MODULE_CHOICES)
    verdict = models.CharField(max_length=10, choices=VERDICT_CHOICES)
    risk_level = models.CharField(max_length=10, blank=True)
    score = models.IntegerField(default=0)
    input_excerpt = models.TextField(blank=True)
    details = models.JSONField(default=dict)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.module} - {self.verdict} - {self.created_at:%Y-%m-%d %H:%M}"