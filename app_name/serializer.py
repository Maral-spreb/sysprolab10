import re
from rest_framework import serializers
from .models import Student, cabinet


class StudentSerialrizer(serializers.ModelSerializer):

    class Meta:
        model = Student
        fields = '__all__'

    def validate_stcode(self, value):
        value = value.upper()

        # SW24D056 формат шалгах
        if not re.fullmatch(r'[A-Z]{2}\d{2}[A-Z]\d{3}', value):
            raise serializers.ValidationError(
                'Оюутны код SW24D056 хэлбэртэй байх ёстой.'
            )

        # Давхардал шалгах (том жижиг үсэг ялгахгүй)
        queryset = Student.objects.filter(
            stcode__iexact=value
        )

        # update үед өөрийгөө хасна
        if self.instance:
            queryset = queryset.exclude(
                pk=self.instance.pk
            )

        if queryset.exists():
            raise serializers.ValidationError(
                "Энэ оюутны код бүртгэлтэй байна."
            )

        return value


class CabinetSerializer(serializers.ModelSerializer):

    class Meta:
        model = cabinet
        fields = '__all__'