import json
import os
import boto3
from boto3.dynamodb.conditions import Key

dynamodb = boto3.resource("dynamodb")

cart_table = dynamodb.Table(os.environ["CART_TABLE"])
products_table = dynamodb.Table(os.environ["PRODUCTS_TABLE"])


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
        result = cart_table.query(
            KeyConditionExpression=Key("user_id").eq(user_id)
        )

        cart_items = []

        for item in result.get("Items", []):
            product_result = products_table.get_item(
                Key={"product_id": item["product_id"]}
            )

            product = product_result.get("Item", {})

            quantity = int(item.get("quantity", 0))
            price = float(product.get("price", 0))

            cart_items.append({
                "product_id": item["product_id"],
                "name": product.get("name", "Unknown Product"),
                "price": price,
                "quantity": quantity,
                "subtotal": round(price * quantity, 2)
            })

        total = round(
            sum(item["subtotal"] for item in cart_items),
            2
        )

        return response(200, {
            "cart_items": cart_items,
            "total": total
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

        product_result = products_table.get_item(
            Key={"product_id": product_id.strip()}
        )

        if "Item" not in product_result:
            return response(404, {
                "message": "Product not found"
            })

        cart_table.update_item(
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
            "message": "Cart updated successfully"
        })

    return response(405, {
        "message": "Method not allowed"
    })
