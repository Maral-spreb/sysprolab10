from django.db import models

class Student(models.Model):
    stName = models.CharField(max_length=50)
    stOvog = models.CharField(max_length=50)
    stcode = models.CharField(max_length=8, unique=True)
    ccode = models.ForeignKey('cabinet', on_delete=models.CASCADE)
    geriinHayg = models.CharField(max_length=200)
    tursunOgnoo = models.DateTimeField()

    def __str__(self):
        return self.stName


class cabinet(models.Model):
    className = models.CharField(max_length=50)
    ccode = models.CharField(max_length=50)

    def __str__(self):
        return self.className
    