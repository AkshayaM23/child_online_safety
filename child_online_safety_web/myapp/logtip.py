# from flask import Flask, request, jsonify
# import random
#
# app = Flask(__name__)
#
# TIPS = [
#     "Avoid distractions and stay focused!",
#     "Verify information sources before trusting.",
#     "Try searching related keywords for better results."
# ]
#
# @app.post("/search-log")
# def log():
#     print("User searched:", request.json["query"])
#     return jsonify({"status": "saved"})
#
# @app.get("/ai-tip")
# def tip():
#     q = request.args.get("query")
#     print("AI trigger:", q)
#     return jsonify({"message": random.choice(TIPS)})
#
# app.run(port=5000)


import random
import json
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt

TIPS = [
    "Avoid distractions and stay focused!",
    "Verify information sources before trusting.",
    "Try searching related keywords for better results."
]

@csrf_exempt
def log_search(request):
    if request.method == "POST":
        data = json.loads(request.body)
        print("User searched:", data.get("query"))
        return JsonResponse({"status": "saved"})

def ai_tip(request):
    q = request.GET.get("query")
    print("AI trigger:", q)
    return JsonResponse({"message": random.choice(TIPS)})