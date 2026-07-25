import json
import os
import time
import boto3
from botocore.exceptions import ClientError

# Environment variables injected by Terraform
TABLE_NAME = os.environ.get("TABLE_NAME")
CURRENT_REGION = os.environ.get("AWS_REGION", "unknown-region")

dynamodb = boto3.resource("dynamodb", region_name=CURRENT_REGION)

def handler(event, context):
    http_method = event.get("requestContext", {}).get("http", {}).get("method", "GET")
    table = dynamodb.Table(TABLE_NAME)
    
    timestamp = str(int(time.time()))
    item_id = f"ping-{timestamp}"

    try:
        # Write operation to test replication
        if http_method == "POST":
            body = json.loads(event.get("body", "{}"))
            item_id = body.get("id", item_id)
            
            table.put_item(
                Item={
                    "pk": "USER_SESSION",
                    "sk": item_id,
                    "region_written": CURRENT_REGION,
                    "created_at": timestamp
                }
            )
            response_body = {
                "message": "Record created successfully",
                "id": item_id,
                "served_by": CURRENT_REGION
            }

        # GET request for Health Checks and Failover Verification
        else:
            response_body = {
                "status": "healthy",
                "service": "order-api",
                "served_by": CURRENT_REGION,
                "timestamp": timestamp
            }

        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "X-Served-By-Region": CURRENT_REGION
            },
            "body": json.dumps(response_body)
        }

    except ClientError as e:
        return {
            "statusCode": 500,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "error": str(e),
                "served_by": CURRENT_REGION
            })
        }