from flask import Blueprint, request
from app.utils.response import success_response

shopping_bp = Blueprint("shopping", __name__, url_prefix="/api/v1/eco-shopping")

CURATED_ECO_ITEMS = [
    {
        "id": "shop_1",
        "title": "Stainless Steel Water Bottle",
        "category": "Plastic Alternative",
        "benefits": "Replaces single-use plastic bottles, durable for years, BPA-free.",
        "limitations": "Requires energy-intensive initial manufacturing; heavier than plastic.",
        "durability_maintenance": "High durability (5+ years). Wash daily with warm soapy water.",
        "end_of_life": "100% recyclable at end of lifecycle via metal recycling scrap facilities."
    },
    {
        "id": "shop_2",
        "title": "Bamboo Toothbrush",
        "category": "Hygiene",
        "benefits": "Biodegradable handle harvested from fast-growing bamboo.",
        "limitations": "Bristles (usually nylon) must be removed before composting handle.",
        "durability_maintenance": "Replaced every 3 months. Store in dry area to prevent mold.",
        "end_of_life": "Handle is industrial/home compostable; remove nylon bristles for plastic waste."
    },
    {
        "id": "shop_3",
        "title": "Beeswax Food Wraps",
        "category": "Kitchen",
        "benefits": "Washable, reusable alternative to single-use plastic cling wrap.",
        "limitations": "Cannot be used with raw meat/fish or hot foods.",
        "durability_maintenance": "Lasts ~1 year with cold water washing and gentle mild soap.",
        "end_of_life": "100% home compostable or can be used as a natural fire starter."
    }
]


@shopping_bp.route("/items", methods=["GET"])
def get_eco_items():
    """GET /api/v1/eco-shopping/items - Retrieve educational eco product alternatives."""
    category = request.args.get("category")
    search = request.args.get("search", "").lower()

    filtered = CURATED_ECO_ITEMS
    if category:
        filtered = [i for i in filtered if i["category"].lower() == category.lower()]
    if search:
        filtered = [i for i in filtered if search in i["title"].lower() or search in i["benefits"].lower()]

    return success_response(data=filtered, message="Educational eco alternatives retrieved successfully")
