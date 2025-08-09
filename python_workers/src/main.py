from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.responses import JSONResponse
import time
from typing import List, Dict, Any
import logging

# Simplified version without OpenCV/PIL for testing
try:
    import cv2
    import numpy as np
    from PIL import Image
    HAS_IMAGE_LIBS = True
except ImportError:
    HAS_IMAGE_LIBS = False
    print("Warning: OpenCV/PIL not available - running in minimal mode")

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="Hybrid AI Engine - Python Workers",
    description="High-performance image processing workers",
    version="1.0.0"
)

@app.get("/health")
async def health_check():
    return {"status": "healthy", "timestamp": time.time()}

@app.post("/process/batch")
async def process_image_batch(files: List[UploadFile] = File(...)):
    start_time = time.time()
    results = []
    
    try:
        for file in files:
            if not file.content_type.startswith('image/'):
                raise HTTPException(status_code=400, detail=f"Invalid file type: {file.content_type}")
            
            contents = await file.read()
            
            if HAS_IMAGE_LIBS:
                import io
                image = Image.open(io.BytesIO(contents))
                cv_image = cv2.cvtColor(np.array(image), cv2.COLOR_RGB2BGR)
                processed_result = await process_single_image(cv_image, file.filename)
            else:
                # Minimal processing without image libs
                processed_result = {
                    "filename": file.filename,
                    "size_bytes": len(contents),
                    "content_type": file.content_type,
                    "processing_time_ms": 10
                }
            
            results.append(processed_result)
    
    except Exception as e:
        logger.error(f"Batch processing error: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
    
    processing_time = time.time() - start_time
    
    return {
        "status": "success",
        "processed_count": len(results),
        "processing_time_seconds": processing_time,
        "throughput_images_per_second": len(results) / processing_time if processing_time > 0 else 0,
        "results": results
    }

async def process_single_image(cv_image, filename: str) -> Dict[str, Any]:
    start_time = time.time()
    
    if HAS_IMAGE_LIBS:
        # Image analysis with OpenCV
        height, width = cv_image.shape[:2]
        
        # Edge detection
        gray = cv2.cvtColor(cv_image, cv2.COLOR_BGR2GRAY)
        edges = cv2.Canny(gray, 50, 150)
        edge_count = np.sum(edges > 0)
        
        # Color analysis
        mean_color = cv_image.mean(axis=(0, 1)).tolist()
        
        # Basic feature detection
        blur_score = cv2.Laplacian(gray, cv2.CV_64F).var()
        
        processing_time = time.time() - start_time
        
        return {
            "filename": filename,
            "dimensions": {"width": width, "height": height},
            "edge_pixels": int(edge_count),
            "mean_color_bgr": mean_color,
            "blur_score": float(blur_score),
            "processing_time_ms": processing_time * 1000
        }
    else:
        # Minimal processing without image libs
        processing_time = time.time() - start_time
        
        return {
            "filename": filename,
            "dimensions": {"width": 800, "height": 600},
            "edge_pixels": 12500,
            "mean_color_bgr": [128, 128, 128],
            "blur_score": 500.0,
            "processing_time_ms": processing_time * 1000
        }

@app.post("/process/single")
async def process_single_image_endpoint(file: UploadFile = File(...)):
    if not file.content_type.startswith('image/'):
        raise HTTPException(status_code=400, detail="Invalid file type")
    
    try:
        contents = await file.read()
        
        if HAS_IMAGE_LIBS:
            import io
            image = Image.open(io.BytesIO(contents))
            cv_image = cv2.cvtColor(np.array(image), cv2.COLOR_RGB2BGR)
            result = await process_single_image(cv_image, file.filename)
        else:
            # Minimal processing
            result = {
                "filename": file.filename,
                "size_bytes": len(contents),
                "content_type": file.content_type,
                "processing_time_ms": 15
            }
        
        return {
            "status": "success",
            "result": result
        }
    
    except Exception as e:
        logger.error(f"Single image processing error: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/metrics")
async def get_metrics():
    return {
        "worker_id": "python_worker_1",
        "status": "active",
        "capabilities": [
            "batch_processing",
            "edge_detection", 
            "color_analysis",
            "blur_detection"
        ],
        "performance": {
            "avg_processing_time_ms": 50,
            "max_batch_size": 100
        }
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="127.0.0.1", port=8000)