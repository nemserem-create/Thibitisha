from django.db import models

class Product(models.Model):
    CATEGORY_CHOICES = [
        ("dawa", "Dawa (Medicine)"),
        ("seed", "Seeds / Fertilizer"),
        ("cosmetic", "Cosmetics"),
        ("food", "Food"),
        ("electronics", "Electronics"),
    ]
    name = models.CharField(max_length=120)
    brand = models.CharField(max_length=120)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES)
    barcode = models.CharField(max_length=64, blank=True, db_index=True)
    serial_regex = models.CharField(max_length=120, blank=True)
    packaging_keywords = models.JSONField(default=list, blank=True)

    def __str__(self):
        return f"{self.brand} {self.name} [{self.category}]"