from django.db import models
from django.contrib.auth.models import User

class parent_table(models.Model):
    LOGIN=models.ForeignKey(User,on_delete=models.CASCADE)
    name=models.CharField(max_length=100)
    gender=models.CharField(max_length=100)
    email=models.CharField(max_length=100)
    contact=models.BigIntegerField()
    dob=models.DateField()
    district=models.CharField(max_length=100)
    place=models.CharField(max_length=100)
    pincode=models.IntegerField()
    photo=models.FileField()
    idproof=models.FileField()
    status=models.CharField(max_length=100)

class child_table(models.Model):
    PARENT=models.ForeignKey(parent_table,on_delete=models.CASCADE)
    name=models.CharField(max_length=100)
    gender=models.CharField(max_length=100)
    dob=models.DateField()
    photo=models.FileField()

class complaint_table(models.Model):
    PARENT = models.ForeignKey(parent_table, on_delete=models.CASCADE)
    complaint = models.CharField(max_length=200)
    date = models.DateField()
    reply = models.CharField(max_length=200)
    status = models.CharField(max_length=200,default='pending')

class feedback_table(models.Model):
    PARENT=models.ForeignKey(parent_table,on_delete=models.CASCADE)
    feedback = models.CharField(max_length=200)
    rating = models.FloatField()
    date = models.DateField()

class tip_table(models.Model):
    tip = models.CharField(max_length=200)
    details = models.CharField(max_length=100)
    date = models.DateField()

class chat_table(models.Model):
    FROM_USER = models.ForeignKey(User, on_delete=models.CASCADE, related_name="frm")
    TO_USER = models.ForeignKey(User, on_delete=models.CASCADE, related_name="to")
    date = models.DateField()
    message=models.CharField(max_length=199)
