import json, os, logging, time
logging.basicConfig(level=os.getenv("LOG_LEVEL","INFO"))
log = logging.getLogger(__name__)

def lambda_handler(event, context):
    start = time.time()
    log.info(json.dumps({
        "message":"request_received",
        "path": event.get("rawPath"),
        "request_id": getattr(context, "aws_request_id", None)
    }))
    resp = {"ok": True, "service": os.getenv("SERVICE_NAME","hello"), "region": os.getenv("AWS_REGION")}
    log.info(json.dumps({
        "message":"request_complete",
        "duration_ms": int((time.time()-start)*1000)
    }))
    return {"statusCode": 200, "headers": {"Content-Type":"application/json"}, "body": json.dumps(resp)}