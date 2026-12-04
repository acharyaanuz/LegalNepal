from django.urls import path
from .views import (
    ConsultationDetailView,
    ConsultationListCreateView,
    ConsultationMessagesView,
    ConsultationReviewView,
)

urlpatterns = [
    path("", ConsultationListCreateView.as_view(), name="consultation-list"),
    path("<int:pk>/messages/", ConsultationMessagesView.as_view(), name="consultation-messages"),
    path("<int:pk>/review/", ConsultationReviewView.as_view(), name="consultation-review"),
    path("<int:pk>/", ConsultationDetailView.as_view(), name="consultation-detail"),
]
