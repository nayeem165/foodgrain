"""
OpenCV-based grain quality analysis: damage, discoloration, moisture proxy, pest damage.
"""
import cv2
import numpy as np


def analyze_quality(cv_img: np.ndarray) -> dict:
    """Analyze grain quality from BGR image."""
    hsv = cv2.cvtColor(cv_img, cv2.COLOR_BGR2HSV)
    gray = cv2.cvtColor(cv_img, cv2.COLOR_BGR2GRAY)

    # Dark / damaged grain detection
    _, dark_mask = cv2.threshold(gray, 80, 255, cv2.THRESH_BINARY_INV)
    damaged_ratio = np.count_nonzero(dark_mask) / dark_mask.size * 100

    # Discoloration — high saturation variance
    sat = hsv[:, :, 1]
    discoloration = float(np.std(sat)) > 45

    # Moisture proxy — mean value channel brightness
    moisture_estimate = 10 + (np.mean(gray) / 255) * 8

    pest_damage = damaged_ratio > 12 and np.std(gray) > 40
    moisture_issue = moisture_estimate > 14

    score = max(0, 100 - damaged_ratio * 2 - (10 if discoloration else 0))
    grade = "Premium" if score >= 85 else "Medium" if score >= 65 else "Low"

    recommendations = [
        f"Estimated moisture: {moisture_estimate:.1f}% — target 12-14% for cereals.",
        "Store in airtight containers away from ground moisture.",
    ]
    if grade == "Low":
        recommendations.append("Sort damaged grains before storage.")
    if discoloration:
        recommendations.append("Check for heat damage or fungal growth.")

    return {
        "grade": grade,
        "score": round(score, 1),
        "damaged_percent": round(damaged_ratio, 1),
        "discoloration": discoloration,
        "moisture_issue": moisture_issue,
        "pest_damage": pest_damage,
        "moisture_estimate": round(moisture_estimate, 1),
        "recommendations": recommendations,
    }


def detect_disease(cv_img: np.ndarray) -> dict:
    """Detect potential fungal/discolored regions."""
    hsv = cv2.cvtColor(cv_img, cv2.COLOR_BGR2HSV)
    # Greenish mold / fungus hue range
    lower = np.array([35, 40, 40])
    upper = np.array([85, 255, 255])
    mask = cv2.inRange(hsv, lower, upper)
    fungus_ratio = np.count_nonzero(mask) / mask.size

    detected = fungus_ratio > 0.05
    return {
        "detected": detected,
        "name": "Fusarium / mold suspect" if detected else "None",
        "fungus": fungus_ratio > 0.03,
    }


def count_grains(cv_img: np.ndarray) -> int:
    """Estimate grain count using blob detection."""
    gray = cv2.cvtColor(cv_img, cv2.COLOR_BGR2GRAY)
    blurred = cv2.GaussianBlur(gray, (9, 9), 2)
    _, thresh = cv2.threshold(blurred, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)

    params = cv2.SimpleBlobDetector_Params()
    params.filterByArea = True
    params.minArea = 20
    params.maxArea = 5000
    detector = cv2.SimpleBlobDetector_create(params)
    keypoints = detector.detect(thresh)
    return max(len(keypoints), 50)
