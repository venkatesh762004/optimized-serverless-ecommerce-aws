# AWS Serverless E-Commerce Architecture

## 1. Overview

This project implements a serverless e-commerce application using AWS managed services.

The architecture separates frontend delivery, authentication, backend processing, data storage, and asynchronous order processing.

## 2. Frontend Request Flow

1. Customer opens the application.
2. Amazon CloudFront delivers frontend content.
3. CloudFront retrieves static files from a private Amazon S3 bucket.
4. The customer interacts with the ShopVibe application.

**Services:** Amazon S3, Amazon CloudFront, Origin Access Control.

## 3. Authentication Flow

1. Customer registers using an email address and password.
2. Amazon Cognito creates the customer account.
3. Customer verifies their email using a confirmation code.
4. Customer logs in.
5. Cognito returns authentication tokens.
6. Frontend sends the ID token with protected API requests.

**Service:** Amazon Cognito User Pool.

## 4. API Gateway and Lambda Flow

The application uses REST API endpoints:

| Endpoint | Method | Purpose |
|---|---|---|
| `/products` | GET, POST | Product operations |
| `/users` | GET, POST | Customer profile operations |
| `/cart` | GET, POST | Shopping cart operations |
| `/orders` | GET, POST | Order operations |

API Gateway uses a Cognito authorizer to protect application methods.

Each API integration invokes its corresponding Python Lambda function.

## 5. DynamoDB Data Flow

The application uses four DynamoDB tables:

| Table | Partition Key | Purpose |
|---|---|---|
| Products | `product_id` | Product records |
| Users | `user_id` | Customer profiles |
| Cart | `user_id` | Customer cart items |
| Orders | `order_id` | Order information |

DynamoDB uses on-demand billing to avoid provisioning fixed read and write capacity.

## 6. Asynchronous Order Processing

When a customer submits an order:

1. Orders Lambda reads the authenticated customer identity.
2. The order is stored in DynamoDB with `PENDING` status.
3. Orders Lambda sends the order message to Amazon SQS.
4. SQS triggers the order processor Lambda.
5. The processor updates the order status to `PROCESSING`.
6. Failed messages can be routed to a Dead Letter Queue after repeated delivery attempts.

This separates order submission from order processing.

## 7. Security

- Cognito-based API authentication.
- Customer identity derived from authenticated claims.
- Customer ownership verification when retrieving orders.
- Private S3 bucket with public access blocked.
- CloudFront Origin Access Control.
- Separate IAM roles for general API functions, order submission, and order processing.
- Git ignore rules for credentials, private keys, environment files, and Terraform state.

## 8. Monitoring

Amazon CloudWatch is used for Lambda execution logs and can be extended with alarms and dashboards for operational monitoring.

## 9. Infrastructure as Code

Terraform modules organize the AWS resources:

- S3
- CloudFront
- DynamoDB
- Lambda
- API Gateway
- Cognito
- IAM
- SQS

The configuration has passed `terraform validate`.

## 10. Current Implementation Status

The application source code and Terraform configuration are prepared. Infrastructure deployment and end-to-end AWS testing are pending.

The architecture documentation describes the intended application design, not a claim that AWS resources are already running.
