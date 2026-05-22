import requests as req
from fastapi import APIRouter
from fastapi.responses import JSONResponse

router = APIRouter(prefix="/api/v1/config", tags=["config"])

_UA_GEO   = "dbfood_geocode/1.0"
_UA_PLACE = "dbfood_places/1.0"


@router.get("/geocode-api")
def geocode_api(lat: float = None, lng: float = None):
    if lat is None or lng is None:
        return JSONResponse(status_code=400, content={"status": "error", "message": "lat and lng required"})
    try:
        url = f"https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat={lat}&lon={lng}&addressdetails=0"
        r = req.get(url, headers={"User-Agent": _UA_GEO}, timeout=10)
        data = r.json()
        formatted = data.get("display_name", "Unknown Location")
        return {"results": [{"formatted_address": formatted}], "status": "OK"}
    except Exception as e:
        return JSONResponse(status_code=500, content={"status": "error", "message": str(e)})


@router.get("/get-zone-id")
def get_zone_id(lat: float = None, lng: float = None):
    if lat is None or lng is None:
        return JSONResponse(status_code=400, content={"status": "error", "message": "lat and lng required"})
    return {"zone_id": 1}


@router.get("/place-api-autocomplete")
def place_autocomplete(search_text: str = None, limit: int = 5):
    if not search_text:
        return JSONResponse(status_code=400, content={"status": "error", "message": "search_text required"})
    try:
        url = (
            f"https://nominatim.openstreetmap.org/search"
            f"?format=jsonv2&q={req.utils.requote_uri(search_text)}&addressdetails=0&limit={limit}"
        )
        r = req.get(url, headers={"User-Agent": _UA_PLACE}, timeout=10)
        items = r.json()
        preds = [
            {
                "description": it.get("display_name", ""),
                "place_id"   : f"osm_{it.get('osm_type','')}_{it.get('osm_id','')}",
                "lat"        : it.get("lat"),
                "lon"        : it.get("lon"),
            }
            for it in items
        ]
        return {"status": "OK", "predictions": preds}
    except Exception as e:
        return JSONResponse(status_code=500, content={"status": "error", "message": str(e)})


@router.get("/place-api-details")
def place_details(place_id: str = None, lat: float = None, lon: float = None):
    if not place_id and (lat is None or lon is None):
        return JSONResponse(status_code=400, content={"status": "error", "message": "place_id or lat+lon required"})
    try:
        if place_id:
            parts = place_id.split("_")
            if len(parts) < 3 or parts[0] != "osm":
                return JSONResponse(status_code=400, content={"status": "error", "message": "invalid place_id"})
            prefix_map = {"node": "N", "way": "W", "relation": "R"}
            osm_prefix = prefix_map.get(parts[1].lower(), parts[1][:1].upper())
            url = (
                f"https://nominatim.openstreetmap.org/lookup"
                f"?osm_ids={osm_prefix}{parts[2]}&format=jsonv2&addressdetails=1"
            )
            r = req.get(url, headers={"User-Agent": _UA_PLACE}, timeout=10)
            items = r.json()
            if not items:
                return JSONResponse(status_code=404, content={"status": "error", "message": "not found"})
            it = items[0]
        else:
            url = f"https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat={lat}&lon={lon}&addressdetails=1"
            r = req.get(url, headers={"User-Agent": _UA_PLACE}, timeout=10)
            it = r.json()
            place_id = f"osm_{it.get('osm_type','')}_{it.get('osm_id','')}"

        return {
            "status": "OK",
            "result": {
                "place_id"          : place_id,
                "formatted_address" : it.get("display_name", ""),
                "geometry"          : {
                    "location": {
                        "lat": float(it["lat"]) if it.get("lat") else None,
                        "lng": float(it["lon"]) if it.get("lon") else None,
                    }
                },
                "address": it.get("address", {}),
            },
        }
    except Exception as e:
        return JSONResponse(status_code=500, content={"status": "error", "message": str(e)})
