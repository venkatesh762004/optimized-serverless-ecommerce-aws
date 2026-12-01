
import json
import os
import uuid
from datetime import datetime, timezone

import boto3

dynamodb = boto3.resource("dynamodb")
sqs = boto3.client("sqs")

table = dynamodb.Table(os.environ["ORDERS_TABLE"])
queue_url = os.environ["ORDERS_QUEUE_URL"]


def response(status_code, body):
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*"
        },
        "body": json.dumps(body)
    }


def lambda_handler(event, context):
    # Get authenticated customer identity from Cognito
    claims = (
        event.get("requestContext", {})
        .get("authorizer", {})
        .get("claims", {})
    )

    user_id = claims.get("sub")

    if not user_id:
        return response(401, {"message": "Unauthorized"})

    method = event.get("httpMethod", "GET")

    if method == "POST":
        try:
            body = json.loads(event.get("body") or "{}")
        except json.JSONDecodeError:
            return response(400, {"message": "Invalid JSON request body"})

        items = body.get("items")
        delivery_address = body.get("delivery_address")

        if not isinstance(items, list) or not items:
            return response(400, {
                "message": "A non-empty items list is required"
            })

        if not isinstance(delivery_address, str) or not delivery_address.strip():
            return response(400, {
                "message": "Delivery address is required"
            })

        order_id = str(uuid.uuid4())

        order = {
            "order_id": order_id,
            "user_id": user_id,
            "items": items,
            "delivery_address": delivery_address.strip(),
            "status": "PENDING",
            "created_at": datetime.now(timezone.utc).isoformat()
        }

        table.put_item(Item=order)

        sqs.send_message(
            QueueUrl=queue_url,
            MessageBody=json.dumps(order)
        )

        return response(201, {
            "message": "Order submitted for processing",
            "order_id": order_id,
            "status": "PENDING"
        })

    if method == "GET":
        params = event.get("queryStringParameters") or {}
        order_id = params.get("order_id")

        if not order_id:
            return response(400, {"message": "order_id is required"})

        result = table.get_item(
            Key={"order_id": order_id}
        )

        order = result.get("Item")

        if not order or order.get("user_id") != user_id:
            return response(404, {"message": "Order not found"})

        return response(200, {"order": order})

    return response(405, {"message": "Method not allowed"})
