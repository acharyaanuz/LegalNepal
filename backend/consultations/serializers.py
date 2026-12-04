from rest_framework import serializers
from .models import ChatMessage, Consultation
from lawyers.models import LawyerReview


class ConsultationSerializer(serializers.ModelSerializer):
    client_name = serializers.CharField(source="client.get_full_name", read_only=True)
    lawyer_name = serializers.CharField(source="lawyer.get_full_name", read_only=True)
    has_review = serializers.SerializerMethodField()

    def get_has_review(self, obj):
        return LawyerReview.objects.filter(consultation=obj).exists()

    class Meta:
        model = Consultation
        fields = ("id", "client", "client_name", "lawyer", "lawyer_name", "subject", "description", "scheduled_at", "method", "status", "lawyer_notes", "has_review", "created_at", "updated_at")
        read_only_fields = ("id", "client", "client_name", "lawyer_name", "status", "lawyer_notes", "created_at", "updated_at")

    def validate_lawyer(self, value):
        if value.role != "lawyer" or not hasattr(value, "lawyer_profile"):
            raise serializers.ValidationError("Select an account with a lawyer profile.")
        return value


class ChatMessageSerializer(serializers.ModelSerializer):
    sender_name = serializers.CharField(source="sender.get_full_name", read_only=True)

    class Meta:
        model = ChatMessage
        fields = ("id", "consultation", "sender", "sender_name", "body", "created_at")
        read_only_fields = ("id", "consultation", "sender", "sender_name", "created_at")

    def validate_body(self, value):
        value = value.strip()
        if not value:
            raise serializers.ValidationError("Message cannot be empty.")
        if len(value) > 4000:
            raise serializers.ValidationError("Message must be 4,000 characters or less.")
        return value
