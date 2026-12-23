from fastapi import FastAPI, File, UploadFile, Form, HTTPException
from fastapi.responses import JSONResponse
from pydantic import BaseModel
import uvicorn

from model_utils import registry

app = FastAPI(title="Image Classification API", version="1.0.0")


class PredictionResponse(BaseModel):
    predicted_class: str
    confidence: float
    all_probabilities: dict
    model_used: str


@app.get("/")
def root():
    return {"message": "Image Classification API is running",
            "models": list(registry.models.keys())}


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/classes")
def classes():
    return {m: registry.classes[m] for m in registry.classes}


@app.post("/predict", response_model=PredictionResponse)
async def predict(
    model_name: str = Form(..., description="cnn or vgg16"),
    file: UploadFile = File(...)
):
    model_name = model_name.lower().strip()
    if model_name not in registry.models:
        raise HTTPException(status_code=400,
                            detail=f"Invalid model '{model_name}'. Choose 'cnn' or 'vgg16'.")

    if not file.content_type or not file.content_type.startswith("image/"):
        raise HTTPException(status_code=400,
                            detail="Uploaded file must be an image.")

    try:
        content = await file.read()
        if len(content) == 0:
            raise HTTPException(status_code=400, detail="Empty file.")
        result = registry.predict(model_name, content)
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Prediction failed: {str(e)}")

    return PredictionResponse(model_used=model_name, **result)


@app.exception_handler(ValueError)
def value_error_handler(request, exc):
    return JSONResponse(status_code=400, content={"detail": str(exc)})


if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8010, reload=False)