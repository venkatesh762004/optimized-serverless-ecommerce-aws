
import json
import os

import boto3

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["ORDERS_TABLE"])


def lambda_handler(event, context):
    batch_item_failures = []

    for record in event.get("Records", []):
        message_id = record["messageId"]

        try:
            order = json.loads(record["body"])
            order_id = order["order_id"]

            # Mark order as processing
            table.update_item(
                Key={"order_id": order_id},
                UpdateExpression="SET #status = :status",
                ExpressionAttributeNames={
                    "#status": "status"
                },
                ExpressionAttributeValues={
                    ":status": "PROCESSING"
                }
            )

            print(f"Order {order_id} is PROCESSING")

            # Mark order as completed
            table.update_item(
                Key={"order_id": order_id},
                UpdateExpression="SET #status = :status",
                ExpressionAttributeNames={
                    "#status": "status"
                },
                ExpressionAttributeValues={
                    ":status": "COMPLETED"
                }
            )

            print(f"Order {order_id} is COMPLETED")

        except Exception as error:
            print(
                f"Failed to process message {message_id}: {error}"
            )

            batch_item_failures.append({
                "itemIdentifier": message_id
            })

    return {
        "batchItemFailures": batch_item_failures
    }
