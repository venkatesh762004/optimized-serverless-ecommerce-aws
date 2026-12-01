
import json
import os
import boto3

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["PRODUCTS_TABLE"])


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
    method = event.get("httpMethod", "GET")

    if method == "GET":
        result = table.scan()
        return response(200, {"products": result.get("Items", [])})

    if method == "POST":
        body = json.loads(event.get("body") or "{}")

        product_id = body.get("product_id")
        if not product_id:
            return response(400, {"message": "product_id is required"})

        table.put_item(Item=body)
        return response(201, {"message": "Product created", "product_id": product_id})

    return response(405, {"message": "Method not allowed"})
