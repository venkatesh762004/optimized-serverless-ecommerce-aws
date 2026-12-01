import json
import os
import boto3
from boto3.dynamodb.conditions import Key

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["CART_TABLE"])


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
    claims = (
        event.get("requestContext", {})
        .get("authorizer", {})
        .get("claims", {})
    )

    user_id = claims.get("sub")

    if not user_id:
        return response(401, {"message": "Unauthorized"})

    method = event.get("httpMethod", "GET")

    if method == "GET":
        result = table.query(
            KeyConditionExpression=Key("user_id").eq(user_id)
        )

        return response(200, {
            "cart_items": result.get("Items", [])
        })

    if method == "POST":
        try:
            body = json.loads(event.get("body") or "{}")
        except json.JSONDecodeError:
            return response(400, {
                "message": "Invalid JSON request body"
            })

        product_id = body.get("product_id")
        quantity = body.get("quantity", 1)

        if not isinstance(product_id, str) or not product_id.strip():
            return response(400, {
                "message": "Valid product_id is required"
            })

        if (
            not isinstance(quantity, int)
            or isinstance(quantity, bool)
            or quantity < 1
        ):
            return response(400, {
                "message": "quantity must be a positive integer"
            })

        table.update_item(
            Key={
                "user_id": user_id,
                "product_id": product_id.strip()
            },
            UpdateExpression="SET #quantity = if_not_exists(#quantity, :zero) + :quantity",
            ExpressionAttributeNames={
                "#quantity": "quantity"
            },
            ExpressionAttributeValues={
                ":zero": 0,
                ":quantity": quantity
            }
        )

        return response(200, {
            "message": "Cart quantity updated successfully"
        })

    return response(405, {
        "message": "Method not allowed"
    })
