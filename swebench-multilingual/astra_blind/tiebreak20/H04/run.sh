cat > /tmp/x.py <<'P'
import django; from django.conf import settings
settings.configure(INSTALLED_APPS=[],DATABASES={'default':{'ENGINE':'django.db.backends.sqlite3','NAME':':memory:'}}); django.setup()
from django.db import models,connection; from django import forms
class B(models.Model):
    class Meta: app_label='x'
class T(models.Model):
    f=models.ForeignKey(B,models.SET_NULL,null=True,blank=False); g=models.ForeignKey(B,models.SET_NULL,null=True,blank=True,related_name='+')
    class Meta: app_label='x'
with connection.schema_editor() as s: s.create_model(B); s.create_model(T)
B.objects.create()
class F(forms.ModelForm):
    class Meta: model=T; fields=['f','g']; widgets={'f':forms.RadioSelect(),'g':forms.RadioSelect()}
class S(forms.ModelForm):
    class Meta: model=T; fields=['f','g']
c=lambda f:[str(l) for v,l in f.choices]
print('a',c(F().fields['f'])); print('b',c(forms.ModelChoiceField(B.objects.all(),widget=forms.RadioSelect,empty_label='Pick one')))
print('c',c(F().fields['g']),c(S().fields['f']),c(S().fields['g']))
P
PYTHONPATH=/testbed python /tmp/x.py
