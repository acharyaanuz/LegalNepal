from django.conf import settings
from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

from legal_information.models import Category
from lawyers.models import LawyerProfile


User = get_user_model()


class Command(BaseCommand):
    help = "Create five clearly labeled, fictional lawyer profiles per legal category for local demos."

    @transaction.atomic
    def handle(self, *args, **options):
        if not settings.DEBUG:
            raise CommandError("Demo lawyers can only be created when DJANGO_DEBUG=True.")

        categories = list(Category.objects.order_by("name"))
        if not categories:
            raise CommandError("No legal categories found. Run migrations first.")

        created_profiles = 0
        for category in categories:
            slug = category.slug or f"category-{category.pk}"
            for index in range(1, 6):
                identity = f"sample-lawyer-{slug}-{index}"
                email = f"{identity}@example.test"
                user, user_created = User.objects.get_or_create(
                    email=email,
                    defaults={
                        "username": identity,
                        "first_name": "Demo Lawyer",
                        "last_name": f"{category.name} {index}",
                        "role": User.Role.LAWYER,
                        "is_active": True,
                    },
                )
                if user_created:
                    user.set_unusable_password()
                    user.save(update_fields=["password"])
                elif user.role != User.Role.LAWYER:
                    raise CommandError(f"The reserved sample account {email} has a different role.")

                bar_number = f"SAMPLE-{slug[:35]}-{index}"
                profile = LawyerProfile.objects.filter(user=user).first()
                if profile and not profile.is_demo:
                    raise CommandError(f"Refusing to change non-demo profile for {email}.")

                _, profile_created = LawyerProfile.objects.update_or_create(
                    user=user,
                    defaults={
                        "bar_number": bar_number,
                        "bio": (
                            "FICTIONAL SAMPLE PROFILE for local app demos only. "
                            "This is not a real lawyer, has no bar registration, "
                            "and is not verified. Do not use for legal services."
                        ),
                        "specializations": [category.name],
                        "years_experience": 0,
                        "office_address": "",
                        "city": "Sample location",
                        "consultation_fee": 0,
                        "is_verified": False,
                        "is_demo": True,
                        "rating": 0,
                    },
                )
                created_profiles += int(profile_created)

        self.stdout.write(self.style.SUCCESS(
            f"Ready: {len(categories) * 5} sample profiles across {len(categories)} categories "
            f"({created_profiles} newly created)."
        ))
