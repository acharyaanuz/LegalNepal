from rest_framework import serializers
from .models import LawyerProfile


class LawyerProfileSerializer(serializers.ModelSerializer):
    name = serializers.CharField(source="user.get_full_name", read_only=True)
    review_count = serializers.SerializerMethodField()
    rating = serializers.SerializerMethodField()

    def get_review_count(self, obj):
        return obj.reviews.count()

    def get_rating(self, obj):
        return obj.rating

    class Meta:
        model = LawyerProfile
        fields = ("id", "user", "name", "bar_number", "bio", "specializations", "years_experience", "office_address", "city", "consultation_fee", "is_verified", "is_demo", "rating", "review_count", "created_at", "updated_at")
        read_only_fields = ("id", "user", "is_verified", "is_demo", "rating", "review_count", "created_at", "updated_at")
