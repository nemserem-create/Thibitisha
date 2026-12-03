from django.urls import path
from . import views

urlpatterns = [
    path("", views.scan_crypto, name="crypto_scan"),
    path("api/", views.api_verify_crypto, name="crypto_api"), # <-- ADD THIS
]