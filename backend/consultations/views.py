from rest_framework import generics, permissions, serializers
from rest_framework.exceptions import PermissionDenied
from rest_framework.response import Response
from rest_framework.views import APIView
from django.db.models import Avg
from django.shortcuts import get_object_or_404
from django.utils.dateparse import parse_datetime
from .models import ChatMessage, Consultation
from .serializers import ChatMessageSerializer, ConsultationSerializer
from lawyers.models import LawyerProfile, LawyerReview
from rest_framework import status


class ConsultationMessagesView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def _consultation(self, request, pk):
        consultation = get_object_or_404(
            Consultation.objects.select_related("client", "lawyer"), pk=pk
        )
        if request.user.id not in (consultation.client_id, consultation.lawyer_id):
            raise PermissionDenied("You cannot access messages for this consultation.")
        return consultation

    def get(self, request, pk):
        consultation = self._consultation(request, pk)
        messages = ChatMessage.objects.filter(consultation=consultation)
        after = request.query_params.get("after")
        if after:
            timestamp = parse_datetime(after)
            if timestamp is None:
                raise serializers.ValidationError({"after": "Provide a valid ISO timestamp."})
            messages = messages.filter(created_at__gt=timestamp).order_by("created_at", "id")[:100]
            items = list(messages)
        else:
            items = list(messages.order_by("-created_at", "-id")[:100])
            items.reverse()
        return Response({"results": ChatMessageSerializer(items, many=True).data})

    def post(self, request, pk):
        consultation = self._consultation(request, pk)
        if consultation.status in (Consultation.Status.CANCELLED, Consultation.Status.REJECTED):
            raise PermissionDenied("Messaging is unavailable for cancelled or rejected consultations.")
        serializer = ChatMessageSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        message = serializer.save(consultation=consultation, sender=request.user)
        return Response(ChatMessageSerializer(message).data, status=status.HTTP_201_CREATED)


class ConsultationReviewView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        consultation = get_object_or_404(
            Consultation.objects.select_related("lawyer"),
            pk=pk,
            client=request.user,
            status=Consultation.Status.COMPLETED,
        )
        if LawyerReview.objects.filter(consultation=consultation).exists():
            raise serializers.ValidationError("You have already reviewed this consultation.")
        try:
            lawyer_profile = LawyerProfile.objects.get(user=consultation.lawyer)
        except LawyerProfile.DoesNotExist as error:
            raise serializers.ValidationError("Lawyer profile is unavailable.") from error
        serializer = LawyerReviewSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        review = serializer.save(client=request.user, lawyer=lawyer_profile, consultation=consultation)
        average = LawyerReview.objects.filter(lawyer=lawyer_profile).aggregate(value=Avg("rating"))["value"]
        lawyer_profile.rating = average or 0
        lawyer_profile.save(update_fields=["rating"])
        return Response(LawyerReviewSerializer(review).data, status=status.HTTP_201_CREATED)


class LawyerReviewSerializer(serializers.ModelSerializer):
    rating = serializers.IntegerField(min_value=1, max_value=5)

    class Meta:
        model = LawyerReview
        fields = ("id", "rating", "comment", "created_at")
        read_only_fields = ("id", "created_at")


class ConsultationListCreateView(generics.ListCreateAPIView):
    serializer_class = ConsultationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        return Consultation.objects.select_related("client", "lawyer").filter(client=user) | Consultation.objects.select_related("client", "lawyer").filter(lawyer=user)

    def perform_create(self, serializer):
        if self.request.user.role != "client":
            raise PermissionDenied("Only client accounts can request consultations.")
        serializer.save(client=self.request.user)


class ConsultationDetailView(generics.RetrieveUpdateAPIView):
    serializer_class = ConsultationSerializer
    permission_classes = [permissions.IsAuthenticated]
    http_method_names = ["get", "patch", "head", "options"]

    def get_queryset(self):
        return Consultation.objects.select_related("client", "lawyer").filter(client=self.request.user) | Consultation.objects.select_related("client", "lawyer").filter(lawyer=self.request.user)

    def get_serializer(self, *args, **kwargs):
        serializer = super().get_serializer(*args, **kwargs)
        if self.request.method in ("PUT", "PATCH"):
            if self.get_object().lawyer_id == self.request.user.id:
                serializer.fields["status"].read_only = False
                serializer.fields["lawyer_notes"].read_only = False
            else:
                serializer.fields["scheduled_at"].read_only = False
                serializer.fields["status"].read_only = False
        return serializer

    def perform_update(self, serializer):
        obj = self.get_object()
        if obj.lawyer_id == self.request.user.id:
            requested_status = serializer.validated_data.get("status")
            allowed_transitions = {
                "requested": {"accepted", "rejected"},
                "accepted": {"completed"},
            }
            if requested_status not in allowed_transitions.get(obj.status, set()):
                raise serializers.ValidationError({"status": "Lawyers may accept, reject, or complete a request."})
        else:
            requested_status = serializer.validated_data.get("status")
            if "lawyer_notes" in serializer.validated_data:
                raise PermissionDenied("Clients cannot change lawyer notes.")
            if requested_status is not None and (requested_status != "cancelled" or obj.status != "requested"):
                raise PermissionDenied("Clients may cancel only requests that are still requested.")
        serializer.save()
