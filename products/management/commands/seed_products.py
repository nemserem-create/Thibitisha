from django.core.management.base import BaseCommand
from products.models import Product

SAMPLES = [
    # Dawa (Medicine)
    ("Panadol Extra", "GSK", "dawa", "6001234567890", r"^GSK\d{6}$"),
    ("Coartem", "Novartis", "dawa", "6009876543210", r"^NV\d{8}$"),
    ("Amoxil 500", "GSK", "dawa", "6001111111111", r"^AMX\d{6}$"),
    ("Hedex", "GSK", "dawa", "6002222222222", r"^HDX\d{5}$"),
    # Seeds / Fertilizer
    ("DAP Fertilizer 50kg", "DAP", "seed", "6003333333333", r"^DAP\d{7}$"),
    ("Roundup", "Bayer", "seed", "6004444444444", r"^BY\d{8}$"),
    ("CAN Fertilizer", "Mea", "seed", "6005555555555", r"^MEA\d{6}$"),
    # Cosmetics
    ("Nice & Lovely", "Loreal", "cosmetic", "6006666666666", r"^NL\d{6}$"),
    ("Movit Lotion", "Movit", "cosmetic", "6007777777777", r"^MV\d{7}$"),
    # Food
    ("Movit Cooking Oil 5L", "Movit", "food", "6008888888888", r"^MV\d{8}$"),
    ("Ketepa Tea", "Ketepa", "food", "6009999999999", r"^KT\d{6}$"),
    ("Blue Band 500g", "Upfield", "food", "6000000000000", r"^BB\d{7}$"),
    # Electronics
    ("Samsung Charger 25W", "Samsung", "electronics", "6001212121212", r"^SM\d{9}$"),
    ("Tecno Spark 10", "Tecno", "electronics", "6001313131313", r"^TC\d{8}$"),
]

class Command(BaseCommand):
    help = "Seeds the database with sample Kenyan products"

    def handle(self, *args, **kwargs):
        for name, brand, cat, bc, regex in SAMPLES:
            Product.objects.get_or_create(
                barcode=bc,
                defaults=dict(name=name, brand=brand, category=cat, serial_regex=regex),
            )
        self.stdout.write(self.style.SUCCESS(f"Successfully seeded {Product.objects.count()} products!"))
        