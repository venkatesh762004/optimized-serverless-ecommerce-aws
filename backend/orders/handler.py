
import json
import os
import uuid
from decimal import Decimal, InvalidOperation
from datetime import datetime, timezone

import boto3
from boto3.dynamodb.conditions import Key
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")
sqs = boto3.client("sqs")

orders_table = dynamodb.Table(os.environ["ORDERS_TABLE"])
products_table = dynamodb.Table(os.environ["PRODUCTS_TABLE"])
cart_table = dynamodb.Table(os.environ["CART_TABLE"])
queue_url = os.environ["ORDERS_QUEUE_URL"]


def decimal_to_float(value):
    if isinstance(value, Decimal):
        return float(value)
    raise TypeError("Unsupported JSON value")


def response(status_code, body):
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*"
        },
        "body": json.dumps(body, default=decimal_to_float)
    }


def clear_customer_cart(user_id):
    """
    Delete all cart items belonging to the authenticated customer.
    Handles DynamoDB query pagination.
    """
    deleted_count = 0

    try:
        query_params = {
            "KeyConditionExpression": Key("user_id").eq(user_id)
        }

        while True:
            result = cart_table.query(**query_params)
            items = result.get("Items", [])

            with cart_table.batch_writer() as batch:
                for item in items:
                    batch.delete_item(
                        Key={
                            "user_id": user_id,
                            "product_id": item["product_id"]
                        }
                    )
                    deleted_count += 1

            last_key = result.get("LastEvaluatedKey")

            if not last_key:
                break

            query_params["ExclusiveStartKey"] = last_key

        return True, deleted_count

    except Exception as error:
        print(f"Failed to clear cart for user {user_id}: {error}")
        return False, deleted_count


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

    # --------------------------------------------------
    # CREATE ORDER
    # --------------------------------------------------

    if method == "POST":

        try:
            body = json.loads(event.get("body") or "{}")
        except (json.JSONDecodeError, TypeError):
            return response(400, {
                "message": "Invalid JSON request body"
            })

        items = body.get("items")
        delivery_address = body.get("delivery_address")

        if not isinstance(items, list) or not items:
            return response(400, {
                "message": "A non-empty items list is required"
            })

        if (
            not isinstance(delivery_address, str)
            or not delivery_address.strip()
        ):
            return response(400, {
                "message": "Delivery address is required"
            })

        order_items = []
        order_total = Decimal("0.00")

        # Retrieve product details and calculate prices
        for item in items:

            if not isinstance(item, dict):
                return response(400, {
                    "message": "Invalid order item"
                })

            product_id = item.get("product_id")
            quantity = item.get("quantity")

            if (
                not isinstance(product_id, str)
                or not product_id.strip()
            ):
                return response(400, {
                    "message": "Valid product_id is required"
                })

            if (
                not isinstance(quantity, int)
                or isinstance(quantity, bool)
                or quantity < 1
            ):
                return response(400, {
                    "message": "Quantity must be a positive integer"
                })

            product_id = product_id.strip()

            try:
                product_result = products_table.get_item(
                    Key={"product_id": product_id}
                )
            except ClientError as error:
                print(f"Failed to retrieve product: {error}")
                return response(500, {
                    "message": "Unable to retrieve product details"
                })

            product = product_result.get("Item")

            if not product:
                return response(404, {
                    "message": f"Product not found: {product_id}"
                })

            try:
                price = Decimal(str(product["price"]))
            except (KeyError, InvalidOperation, TypeError, ValueError):
                return response(400, {
                    "message": f"Invalid price for product: {product_id}"
                })

            if not price.is_finite() or price < 0:
                return response(400, {
                    "message": f"Invalid price for product: {product_id}"
                })

            subtotal = (price * quantity).quantize(
                Decimal("0.01")
            )

            order_items.append({
                "product_id": product_id,
                "name": str(product.get("name", "Unknown Product")),
                "price": price,
                "quantity": quantity,
                "subtotal": subtotal
            })

            order_total += subtotal

        order_total = order_total.quantize(Decimal("0.01"))
        order_id = str(uuid.uuid4())

        order = {
            "order_id": order_id,
            "user_id": user_id,
            "items": order_items,
            "delivery_address": delivery_address.strip(),
            "total": order_total,
            "status": "PENDING",
            "created_at": datetime.now(timezone.utc).isoformat()
        }

        # Save order in DynamoDB
        try:
            orders_table.put_item(Item=order)

        except ClientError as error:
            print(f"Failed to save order: {error}")
            return response(500, {
                "message": "Unable to save your order"
            })

        # Send order to SQS
        try:
            sqs.send_message(
                QueueUrl=queue_url,
                MessageBody=json.dumps(
                    order,
                    default=decimal_to_float
                )
            )

        except ClientError as error:
            print(f"Failed to send order to SQS: {error}")

            try:
                orders_table.update_item(
                    Key={"order_id": order_id},
                    UpdateExpression="SET #status = :status",
                    ExpressionAttributeNames={
                        "#status": "status"
                    },
                    ExpressionAttributeValues={
                        ":status": "QUEUE_FAILED"
                    }
                )

                failure_status = "QUEUE_FAILED"

            except ClientError as update_error:
                print(
                    f"Failed to update order status: {update_error}"
                )
                failure_status = "PENDING"

            return response(503, {
                "message": "Order saved, but processing could not be started",
                "order_id": order_id,
                "status": failure_status
            })

        # Clear customer's cart after successful SQS submission
        cart_cleared, deleted_count = clear_customer_cart(user_id)

        return response(201, {
            "message": "Order submitted for processing",
            "order_id": order_id,
            "total": float(order_total),
            "status": "PENDING",
            "cart_cleared": cart_cleared,
            "cart_items_deleted": deleted_count
        })

    # --------------------------------------------------
    # GET ORDER
    # --------------------------------------------------

    if method == "GET":

        params = event.get("queryStringParameters") or {}
        order_id = params.get("order_id")

        if not order_id:
            return response(400, {
                "message": "order_id is required"
            })

        try:
            result = orders_table.get_item(
                Key={"order_id": order_id}
            )
        except ClientError as error:
            print(f"Failed to retrieve order: {error}")
            return response(500, {
                "message": "Unable to retrieve order"
            })

        order = result.get("Item")

        if not order or order.get("user_id") != user_id:
            return response(404, {
                "message": "Order not found"
            })

        return response(200, {
            "order": order
        })

    return response(405, {
        "message": "Method not allowed"
    })
