from django.conf.urls.static import static
from django.contrib import admin
from django.urls import path, include

from child_online_safety_web import settings

urlpatterns = [
    path('admin/', admin.site.urls),
    path('myapp/', include('myapp.urls'))
]+static(settings.MEDIA_URL,document_root=settings.MEDIA_ROOT)
