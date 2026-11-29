from django.urls import path
from .views import (
    StudentGetCreate,
    StudentUpdateDelete,
    CabinetGetCreate,
    CabinetUpdateDelete
)

urlpatterns = [
    path('students/', StudentGetCreate.as_view()),
    path('students/<int:pk>/', StudentUpdateDelete.as_view()),

    path('cabinets/', CabinetGetCreate.as_view()),
    path('cabinets/<int:pk>/', CabinetUpdateDelete.as_view()),
]
    