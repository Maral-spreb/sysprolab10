from django.shortcuts import render

from rest_framework import generics
from .models import Student, cabinet, cabinet
from .serializer import CabinetSerializer, StudentSerialrizer


class StudentGetCreate(generics.ListCreateAPIView):
    queryset =Student.objects.all()
    serializer_class=StudentSerialrizer

class StudentUpdateDelete(generics.RetrieveUpdateDestroyAPIView):
    queryset =Student.objects.all()
    serializer_class=StudentSerialrizer
    
class CabinetGetCreate(generics.ListCreateAPIView):
    queryset =cabinet.objects.all()
    serializer_class=CabinetSerializer

class CabinetUpdateDelete(generics.RetrieveUpdateDestroyAPIView):
    queryset =cabinet.objects.all()
    serializer_class=CabinetSerializer    