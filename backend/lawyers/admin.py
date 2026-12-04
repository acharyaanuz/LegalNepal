from django.contrib import admin
from .models import LawyerProfile, LawyerReview

@admin.register(LawyerProfile)
class LawyerProfileAdmin(admin.ModelAdmin):
    list_display = ("user", "city", "is_verified", "is_demo")
    list_filter = ("is_verified", "is_demo", "city")


admin.site.register(LawyerReview)
