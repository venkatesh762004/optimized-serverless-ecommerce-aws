# Optimized Serverless E-Commerce Application on AWS

A serverless e-commerce application built with AWS services, Python, JavaScript, and Terraform. The project uses managed AWS services for authentication, product management, shopping cart operations, order processing, and infrastructure automation.

> **Project status:** Application source code and Terraform configuration are prepared and validated. AWS infrastructure has not yet been deployed.

## 1. Architecture Overview

The application uses AWS managed services instead of traditional EC2-based application servers.

### AWS Services

| Service | Purpose |
|---|---|
| Amazon S3 | Stores static frontend files |
| Amazon CloudFront | Delivers frontend content |
| Amazon API Gateway | Provides REST API endpoints |
| AWS Lambda | Runs backend application logic |
| Amazon DynamoDB | Stores application data |
| Amazon Cognito | Handles user authentication |
| Amazon SQS | Queues order-processing messages |
| Amazon CloudWatch | Application and Lambda monitoring |
| AWS IAM | Controls service permissions |
| Terraform | Defines AWS infrastructure |

## 2. Application Flow

1. A customer accesses the ShopVibe frontend through CloudFront.
2. Frontend files are served from a private S3 bucket.
3. Customers register and authenticate using Amazon Cognito.
4. The frontend sends authenticated requests to API Gateway.
5. API Gateway validates Cognito authentication and invokes Lambda functions.
6. Lambda functions interact with DynamoDB to manage products, users, and cart data.
7. When a customer places an order, the Orders Lambda retrieves product details and calculates the order total using server-side prices.
8. The order is stored in DynamoDB and a message is sent to SQS.
9. After successful queue submission, the Orders Lambda attempts to clear the customer's cart.
10. The Order Processor Lambda consumes SQS messages and updates order status in DynamoDB.
11. Customers can retrieve their order details and status through the Order Tracking page.

## 3. Project Structure

```text
optimized-serverless-ecommerce-aws/
│
├── backend/
│   ├── cart/
│   │   └── handler.py
│   ├── orders/
│   │   ├── handler.py
│   │   └── processor.py
│   ├── products/
│   │   └── handler.py
│   └── users/
│       └── handler.py
│
├── frontend/
│   ├── index.html
│   ├── login.html
│   ├── signup.html
│   ├── products.html
│   ├── cart.html
│   ├── checkout.html
│   ├── order.html
│   ├── css/
│   │   └── style.css
│   └── js/
│       ├── auth.js
│       ├── cart.js
│       ├── checkout.js
│       ├── config.js
│       ├── products.js
│       └── order.js
│
├── docs/
│   ├── architecture.md
│   └── images/
│       └── aws-serverless-architecture.png
│
├── terraform/
│   ├── modules/
│   │   ├── api-gateway/
│   │   ├── cloudfront/
│   │   ├── cognito/
│   │   ├── dynamodb/
│   │   ├── iam/
│   │   ├── lambda/
│   │   ├── s3/
│   │   └── sqs/
│   ├── main.tf
│   ├── outputs.tf
│   ├── provider.tf
│   └── variables.tf
│
├── .gitignore
└── README.md
```

## 4. Backend Components

The backend uses Python and Boto3.

- **Products:** Retrieves and manages product records.
- **Users:** Manages authenticated customer profiles.
- **Cart:** Adds products to the customer's cart and retrieves cart details with calculated totals.
- **Orders:** Validates order items, retrieves product prices, calculates totals, stores orders, and sends messages to SQS.
- **Order Processor:** Consumes queued messages and updates order status in DynamoDB.
- **Cart Clearing:** Attempts to remove the customer's cart items after successful order queue submission.

## 5. Frontend Components

The frontend uses HTML, CSS, and JavaScript.

- Customer landing page
- Signup and email confirmation
- Login and logout
- Product listing
- Shopping cart
- Checkout and order submission
- Order tracking using Order ID
- Order details and status display

Amazon Cognito authentication is integrated into the frontend JavaScript. AWS configuration values will be populated after infrastructure deployment.

## 6. Order Processing Workflow

The order processing workflow uses Amazon DynamoDB, AWS Lambda, and Amazon SQS.

1. Customer submits an order.
2. Orders Lambda validates the requested products and quantities.
3. Product prices are retrieved from DynamoDB.
4. The order total is calculated on the backend.
5. Order information is stored in DynamoDB with `PENDING` status.
6. The order message is sent to SQS.
7. The customer's cart is cleared after successful queue submission.
8. The Order Processor Lambda consumes the message.
9. Order status is updated to `PROCESSING` and then `COMPLETED` in the current demonstration implementation.
10. Customers can check order details using the Order Tracking page.

The current processor demonstrates asynchronous order status updates. Payment and shipping integrations are not implemented.

## 7. Security Design

- Amazon Cognito protects API methods.
- Customer identity is obtained from authenticated Cognito claims.
- Customers can only retrieve their own order records.
- The frontend S3 bucket blocks public access.
- CloudFront uses Origin Access Control to access S3.
- IAM roles separate general API, order API, and order processor permissions.
- Git ignore rules exclude environment files, credentials, private keys, Terraform state, and generated files.

## 8. Cost Optimization

The architecture avoids continuously running EC2 instances and NAT Gateways.

Cost-conscious design choices:

- AWS Lambda for on-demand compute.
- DynamoDB on-demand billing.
- SQS for asynchronous order processing.
- CloudFront Price Class 100.
- No Lambda provisioned concurrency.
- No EC2-based application servers.

**Note:** AWS services can still incur charges depending on usage, requests, storage, and data transfer.

## 9. Terraform Setup and Validation

The Terraform configuration is located inside the `terraform/` directory.

### Initialize Terraform

```bash
cd terraform
terraform init
```

### Format Terraform files

```bash
terraform fmt -recursive
```

### Validate configuration

```bash
terraform validate
```

### Review the proposed infrastructure

```bash
terraform plan
```

Review the plan carefully before considering deployment.

> Do not run `terraform apply` until you have reviewed the resources, permissions, region, and estimated costs and explicitly approved deployment.

## 10. Deployment Status

| Component | Status |
|---|---|
| Frontend source code | Prepared |
| Order Tracking frontend | Implemented |
| Backend Lambda source code | Prepared |
| Order processing workflow | Implemented |
| Cart clearing logic | Implemented |
| Terraform modules | Created |
| Terraform validation | Passed |
| Python syntax checks | Passed |
| JavaScript syntax checks | Passed |
| AWS infrastructure deployment | Not started |
| Frontend hosting | Pending deployment |
| End-to-end testing | Pending deployment |

## 11. Future Improvements

- Add product search and filtering.
- Improve cart quantity management.
- Implement transactional order processing with stronger failure recovery.
- Add payment gateway integration.
- Add CloudWatch alarms and dashboards.
- Implement GitHub Actions CI/CD.
- Add automated application tests.
- Improve order history and tracking experience.

## Author

**Cloud & DevOps Engineering Portfolio Project**

Technologies: AWS | Terraform | Python | Boto3 | HTML | CSS | JavaScript | Git | GitHub

### Architecture Diagram

![AWS Serverless E-Commerce Architecture](docs/images/aws-serverless-architecture.png)
