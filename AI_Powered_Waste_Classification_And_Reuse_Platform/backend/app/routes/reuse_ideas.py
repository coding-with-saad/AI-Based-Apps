from flask import Blueprint, request
from app.database import db
from app.utils.response import success_response, error_response
from app.utils.validation import validate_json_payload

reuse_bp = Blueprint("reuse", __name__, url_prefix="/api/v1/reuse-ideas")

# Curated seed reuse ideas catalogue (with safety rules forbidding hazardous DIY)
SEED_IDEAS = [
    {
        "id": "idea_plastic_1",
        "category": "Plastic",
        "title": "Self-Watering Bottle Planter",
        "explanation": "Transform empty plastic beverage bottles into self-watering planters for herbs and indoor plants.",
        "difficulty": "Easy",
        "time_band": "20-30 mins",
        "cost_band": "Free / Low",
        "materials_needed": ["1 Plastic Bottle", "Cotton String", "Potting Soil", "Scissors"],
        "instructions": [
            "Cut the plastic bottle in half horizontally.",
            "Thread cotton string through the bottle cap hole.",
            "Invert the top half into the bottom base and add soil & seeds."
        ],
        "safety_warnings": ["Take care when cutting plastic with sharp scissors."],
        "is_hazardous": False
    },
    {
        "id": "idea_cardboard_1",
        "category": "Cardboard",
        "title": "Desktop Desk Organizer",
        "explanation": "Turn shipping boxes into compartmentalized desktop organizers for stationery and notes.",
        "difficulty": "Easy",
        "time_band": "30-45 mins",
        "cost_band": "Free",
        "materials_needed": ["Cardboard Box", "Craft Glue or Tape", "Ruler", "Cutter"],
        "instructions": [
            "Measure and cut cardboard dividers to fit inside the box.",
            "Glue dividers securely to create compartments.",
            "Decorate the exterior with waste paper or cloth."
        ],
        "safety_warnings": ["Supervise cutter usage carefully."],
        "is_hazardous": False
    },
    {
        "id": "idea_batteries_1",
        "category": "Batteries",
        "title": "Hazardous Safe Disposal Notice",
        "explanation": "Batteries contain toxic chemicals and heavy metals. DIY upcycling is unsafe and prohibited.",
        "difficulty": "N/A",
        "time_band": "N/A",
        "cost_band": "N/A",
        "materials_needed": ["Battery Collection Container"],
        "instructions": [
            "Do not attempt DIY reuse with batteries.",
            "Store safely in a non-conductive container.",
            "Take to a certified e-waste or battery recycling drop-off point."
        ],
        "safety_warnings": ["Risk of toxic leak, fire, or chemical burn. Never puncture or incinerate."],
        "is_hazardous": True
    }
]

@reuse_bp.route("", methods=["GET"])
def get_reuse_ideas():
    """GET /api/v1/reuse-ideas - Retrieve filtered reuse ideas catalogue."""
    category = request.args.get("category")
    difficulty = request.args.get("difficulty")
    search = request.args.get("search", "").lower()

    ideas = SEED_IDEAS
    if db.db is not None:
        try:
            db_ideas = list(db.db.reuse_ideas.find({}))
            if db_ideas:
                ideas = [{**idea, "id": str(idea["_id"])} for idea in db_ideas]
        except Exception:
            pass

    filtered = []
    for idea in ideas:
        if category and idea["category"].lower() != category.lower():
            continue
        if difficulty and idea["difficulty"].lower() != difficulty.lower():
            continue
        if search and search not in idea["title"].lower() and search not in idea["explanation"].lower():
            continue
        filtered.append(idea)

    return success_response(data=filtered, message="Reuse ideas retrieved successfully")


@reuse_bp.route("/<idea_id>", methods=["GET"])
def get_idea_detail(idea_id):
    """GET /api/v1/reuse-ideas/<idea_id> - Get single idea details."""
    for idea in SEED_IDEAS:
        if idea["id"] == idea_id:
            return success_response(data=idea, message="Idea detail retrieved")

    return error_response(code="NOT_FOUND", message="Reuse idea not found", status_code=404)


@reuse_bp.route("/match-score", methods=["POST"])
def calculate_match_score():
    """
    POST /api/v1/reuse-ideas/match-score
    Calculates transparent deterministic Reuse Match Score (separate from CNN confidence).
    """
    data, err = validate_json_payload(["category", "user_tools", "skill_level"])
    if err:
        return err

    category = data["category"]
    user_tools = [t.lower() for t in data["user_tools"]]
    skill_level = data["skill_level"].lower()

    # Find matching ideas
    matching = [i for i in SEED_IDEAS if i["category"].lower() == category.lower()]
    if not matching:
        matching = SEED_IDEAS[:1]  # Fallback

    scored_results = []
    for idea in matching:
        # Transparent scoring breakdown
        material_match_score = 40.0 if not idea["is_hazardous"] else 0.0

        required_tools = [m.lower() for m in idea["materials_needed"]]
        matching_tools = sum(1 for tool in user_tools if any(tool in req for req in required_tools))
        tool_score = min(30.0, (matching_tools / max(1, len(required_tools))) * 30.0)

        skill_score = 30.0
        if idea["difficulty"].lower() == "medium" and skill_level == "beginner":
            skill_score = 15.0
        elif idea["difficulty"].lower() == "hard" and skill_level != "advanced":
            skill_score = 10.0

        total_score = round(material_match_score + tool_score + skill_score, 1)

        scored_results.append({
            "idea_id": idea["id"],
            "title": idea["title"],
            "reuse_match_score": total_score,
            "explanation_factors": {
                "material_compatibility": material_match_score,
                "tools_availability": tool_score,
                "skill_level_fit": skill_score
            },
            "is_hazardous": idea["is_hazardous"]
        })

    return success_response(
        data={"scored_ideas": scored_results},
        message="Deterministic Reuse Match Score calculated successfully"
    )
