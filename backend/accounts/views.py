from rest_framework import generics, permissions, serializers, status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from .serializers import RegistrationSerializer, UserSerializer

User = get_user_model()


class RegisterView(generics.CreateAPIView):
    serializer_class = RegistrationSerializer
    permission_classes = [permissions.AllowAny]

    def perform_create(self, serializer):
        # Pin the requested role at the save boundary so a missing or defaulted
        # model value can never silently turn a lawyer signup into a client.
        role = self.request.data.get("role")
        if role not in User.Role.values:
            from rest_framework.exceptions import ValidationError
            raise ValidationError({"role": "Choose either client or lawyer."})
        serializer.save(role=role)


class MeView(generics.RetrieveUpdateAPIView):
    serializer_class = UserSerializer

    def get_object(self):
        return self.request.user


class LoginView(APIView):
    permission_classes = [permissions.AllowAny]

    def post(self, request):
        email_or_phone = str(request.data.get("email_or_phone", "")).strip()
        password = request.data.get("password", "")
        role = request.data.get("role")

        if not email_or_phone or not password:
            return Response(
                {"detail": "Email or phone and password are required."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        user = User.objects.filter(email=email_or_phone).first()
        if user is None:
            user = User.objects.filter(phone=email_or_phone).first()

        if user is None or not user.check_password(password):
            return Response(
                {"detail": "Invalid email or phone or password."},
                status=status.HTTP_401_UNAUTHORIZED,
            )
        if role and user.role != role:
            return Response(
                {"detail": "The selected role does not match this account."},
                status=status.HTTP_403_FORBIDDEN,
            )

        refresh = RefreshToken.for_user(user)
        user_data = UserSerializer(user).data
        return Response({
            **user_data,
            "access": str(refresh.access_token),
            "refresh": str(refresh),
        })


class ChangePasswordView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        current_password = request.data.get("current_password", "")
        new_password = request.data.get("new_password", "")
        if not request.user.check_password(current_password):
            raise serializers.ValidationError({"current_password": "Current password is incorrect."})
        validate_password(new_password, user=request.user)
        request.user.set_password(new_password)
        request.user.save(update_fields=["password"])
        return Response({"detail": "Password updated."}, status=status.HTTP_200_OK)


class DeleteAccountView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def delete(self, request):
        if not request.user.check_password(request.data.get("password", "")):
            raise serializers.ValidationError({"password": "Password is incorrect."})
        request.user.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
