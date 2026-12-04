from django.contrib.auth import get_user_model
from rest_framework import serializers
from django.contrib.auth.password_validation import validate_password

User = get_user_model()


class UserSerializer(serializers.ModelSerializer):
    verified = serializers.SerializerMethodField()

    def get_verified(self, obj):
        if obj.role != User.Role.LAWYER:
            return False
        try:
            return obj.lawyer_profile.is_verified
        except AttributeError:
            return False

    class Meta:
        model = User
        fields = ("id", "username", "email", "first_name", "last_name", "phone", "role", "verified")
        read_only_fields = ("id", "role")


class RegistrationSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=8)
    role = serializers.ChoiceField(choices=User.Role.choices, required=True)
    full_name = serializers.CharField(write_only=True)
    email_or_phone = serializers.CharField(write_only=True)
    username = serializers.CharField(required=False, allow_blank=True)
    email = serializers.EmailField(required=False, allow_blank=True)
    first_name = serializers.CharField(required=False, allow_blank=True)
    last_name = serializers.CharField(required=False, allow_blank=True)
    phone = serializers.CharField(required=False, allow_blank=True)

    class Meta:
        model = User
        fields = (
            "id", "username", "email", "password", "first_name", "last_name",
            "phone", "role", "full_name", "email_or_phone",
        )
        read_only_fields = ("id",)

    def validate_password(self, value):
        user = User(
            username=self.initial_data.get("username", ""),
            email=self.initial_data.get("email", ""),
            first_name=self.initial_data.get("first_name", ""),
            last_name=self.initial_data.get("last_name", ""),
        )
        validate_password(value, user=user)
        return value

    def validate(self, attrs):
        full_name = attrs.pop("full_name").strip()
        email_or_phone = attrs.pop("email_or_phone").strip()
        name_parts = full_name.split(maxsplit=1)
        attrs["first_name"] = name_parts[0]
        attrs["last_name"] = name_parts[1] if len(name_parts) > 1 else ""

        if "@" in email_or_phone:
            attrs["email"] = email_or_phone
            attrs["phone"] = ""
            if User.objects.filter(email=email_or_phone).exists():
                raise serializers.ValidationError(
                    {"email_or_phone": "An account already exists with this email."}
                )
        else:
            attrs["phone"] = email_or_phone
            normalized_phone = "".join(ch for ch in email_or_phone if ch.isalnum())
            attrs["email"] = f"{normalized_phone}@phone.legalnepal.local"
            if User.objects.filter(phone=email_or_phone).exists():
                raise serializers.ValidationError(
                    {"email_or_phone": "An account already exists with this phone number."}
                )

        attrs["username"] = attrs["email"]
        return attrs

    def create(self, validated_data):
        password = validated_data.pop("password")
        user = User(**validated_data)
        user.set_password(password)
        user.save()
        return user
