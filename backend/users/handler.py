import json
import os
import boto3

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["USERS_TABLE"])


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
        user_id = event.get("queryStringParameters", {}).get("user_id")

        if not user_id:
            return response(400, {"message": "user_id is required"})

        result = table.get_item(Key={"user_id": user_id})
        user = result.get("Item")

        if not user:
            return response(404, {"message": "User not found"})

        return response(200, user)

    if method == "POST":
        body = json.loads(event.get("body") or "{}")

        user_id = body.get("user_id")
        if not user_id:
            return response(400, {"message": "user_id is required"})

        table.put_item(Item=body)
        return response(201, {"message": "User profile created", "user_id": user_id})

    return response(405, {"message": "Method not allowed"})
