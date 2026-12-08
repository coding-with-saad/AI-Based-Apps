from flask import Blueprint
from app.utils.response import success_response

safety_bp = Blueprint("safety", __name__, url_prefix="/api/v1/safety")

SAFETY_GUIDELINES = [
    {
        "category": "Batteries",
        "hazard_level": "High",
        "primary_risk": "Chemical leak, toxic heavy metal exposure, or thermal fire hazard.",
        "prohibited_actions": "Never cut, crush, burn, or attempt DIY upcycling with batteries.",
        "handling_instructions": "Store in a dry, non-conductive container. Cover terminals with electrical tape.",
        "disposal_guidance": "Deliver to municipal hazardous waste collection or battery recycling drop-off bins."
    },
    {
        "category": "Broken Glass",
        "hazard_level": "Medium-High",
        "primary_risk": "Puncture wounds and severe cut lacerations.",
        "prohibited_actions": "Never place loose broken glass directly into plastic trash bags.",
        "handling_instructions": "Wear thick cut-resistant gloves and safety goggles. Sweep small pieces into cardboard.",
        "disposal_guidance": "Wrap securely in rigid cardboard box, seal with tape, label 'BROKEN GLASS', and dispose per municipal guidelines."
    },
    {
        "category": "Sharp Metals",
        "hazard_level": "Medium-High",
        "primary_risk": "Lacerations and tetanus risk from rusted edges or jagged tin cans.",
        "prohibited_actions": "Never compress trash bags containing exposed sharp metal cans with bare hands.",
        "handling_instructions": "Wear heavy work gloves. Bend jagged lid edges inward inside the metal can.",
        "disposal_guidance": "Rinse clean and drop off at local scrap metal recycling bins."
    },
    {
        "category": "Household Chemicals",
        "hazard_level": "High",
        "primary_risk": "Toxic fumes, chemical burns, or dangerous exothermic reactions when mixed.",
        "prohibited_actions": "Never mix different chemical products or pour down household drains.",
        "handling_instructions": "Keep in original labeled containers. Handle in well-ventilated spaces with gloves.",
        "disposal_guidance": "Contact local municipal authority for designated household hazardous waste collection days."
    },
    {
        "category": "E-Waste",
        "hazard_level": "Medium",
        "primary_risk": "E-waste contains lead, mercury, and circuit board flame retardants.",
        "prohibited_actions": "Never incinerate circuit boards or discard in standard household trash.",
        "handling_instructions": "Unplug devices, back up and wipe personal data if applicable.",
        "disposal_guidance": "Take to official certified electronics recycler or retailer take-back program."
    },
    {
        "category": "Unknown Waste",
        "hazard_level": "Uncertain",
        "primary_risk": "Unidentified chemical, biological, or pressurized material risks.",
        "prohibited_actions": "Do not smell, taste, ignite, or open unknown sealed containers.",
        "handling_instructions": "Isolate the container away from children, heat sources, and water.",
        "disposal_guidance": "Consult local environmental protection agency or municipal waste department."
    }
]


@safety_bp.route("/guidelines", methods=["GET"])
def get_safety_guidelines():
    """GET /api/v1/safety/guidelines - Retrieve conservative hazardous waste safety guidance."""
    return success_response(data=SAFETY_GUIDELINES, message="Hazardous waste safety guidelines retrieved successfully")
