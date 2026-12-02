from django.urls import path
from . import views

urlpatterns = [
    path("", views.scan_product, name="product_scan"),
    path("api/", views.api_verify_product, name="product_api"),
]