from django.urls import path
from . import views

urlpatterns = [
    path("", views.home, name="home"),
    path("history/", views.history, name="history"),
    path("dashboard/", views.dashboard, name="dashboard"), # <-- Make sure this line is here!
    path("report/<uuid:pk>/pdf/", views.report_pdf, name="report_pdf"),
]