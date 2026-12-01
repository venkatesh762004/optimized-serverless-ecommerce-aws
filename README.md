# Optimized Serverless E-Commerce Application on AWS

A serverless e-commerce application built with AWS services, Python, JavaScript, and Terraform. The project is designed around a modular architecture with managed AWS services, authentication, asynchronous order processing, and infrastructure as code.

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
5. API Gateway validates the Cognito identity and invokes Lambda functions.
6. Lambda functions interact with DynamoDB to manage products, users, and cart data.
7. When a customer places an order, the Orders Lambda stores the order and sends a message to SQS.
8. The order processor Lambda consumes the SQS message and updates the order status in DynamoDB.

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
│   ├── css/
│   │   └── style.css
│   └── js/
│       ├── auth.js
│       ├── cart.js
│       ├── checkout.js
│       ├── config.js
│       └── products.js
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
- **Cart:** Retrieves and stores customer cart items.
- **Orders:** Creates orders, stores order details, and sends messages to SQS.
- **Order Processor:** Consumes queued messages and updates order status.

## 5. Frontend Components

The frontend uses HTML, CSS, and JavaScript.

- Customer landing page
- Signup and email confirmation
- Login and logout
- Product listing
- Shopping cart
- Checkout and order submission

Amazon Cognito authentication is integrated into the frontend JavaScript. AWS configuration values will be populated after infrastructure deployment.

## 6. Security Design

- Amazon Cognito protects API methods.
- Customer identity is obtained from authenticated Cognito claims.
- Customers can only retrieve their own cart and order records.
- The frontend S3 bucket blocks public access.
- CloudFront uses Origin Access Control to access S3.
- IAM roles separate general API, order API, and order processor permissions.
- Git ignore rules exclude environment files, credentials, private keys, Terraform state, and generated files.

## 7. Cost Optimization

The architecture avoids continuously running EC2 instances and NAT Gateways.

Cost-conscious design choices:

- AWS Lambda for on-demand compute.
- DynamoDB on-demand billing.
- SQS for asynchronous order processing.
- CloudFront Price Class 100.
- No Lambda provisioned concurrency.
- No EC2-based application servers.

**Note:** AWS services can still incur charges depending on usage, requests, storage, and data transfer.

## 8. Terraform Setup and Validation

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

## 9. Deployment Status

| Component | Status |
|---|---|
| Frontend source code | Prepared |
| Backend Lambda source code | Prepared |
| Terraform modules | Created |
| Terraform validation | Passed |
| JavaScript syntax checks | Passed |
| AWS infrastructure deployment | Not started |
| Frontend hosting | Pending deployment |
| End-to-end testing | Pending deployment |

## 10. Future Improvements

- Add product search and filtering.
- Improve cart quantity management and price calculations.
- Add payment gateway integration.
- Improve order validation and failure recovery.
- Add CloudWatch alarms and dashboards.
- Implement GitHub Actions CI/CD.
- Add automated application tests.

## Author

**Cloud & DevOps Engineering Portfolio Project**

Technologies: AWS | Terraform | Python | Boto3 | HTML | CSS | JavaScript | Git | GitHub



flowchart TD
    USER["Customer"]

    subgraph FRONTEND["Frontend Layer"]
        CF["Amazon CloudFront"]
        S3["Amazon S3<br/>Static Website"]
    end

    subgraph AUTH["Authentication"]
        COG["Amazon Cognito<br/>User Pool"]
    end

    subgraph API["Backend API Layer"]
        APIGW["Amazon API Gateway<br/>Cognito Authorizer"]
        P["Products Lambda"]
        U["Users Lambda"]
        C["Cart Lambda"]
        O["Orders Lambda"]
    end

    subgraph DATABASE["Database Layer"]
        DDB[("Amazon DynamoDB<br/>Products | Users | Cart | Orders")]
    end

    subgraph ASYNC["Asynchronous Processing"]
        SQS["Amazon SQS<br/>Orders Queue"]
        PROC["Order Processor Lambda"]
        DLQ["Dead Letter Queue"]
    end

    CW["Amazon CloudWatch<br/>Logs and Monitoring"]

    USER --> CF
    CF --> S3
    USER --> COG
    USER --> APIGW
    COG --> APIGW

    APIGW --> P
    APIGW --> U
    APIGW --> C
    APIGW --> O

    P --> DDB
    U --> DDB
    C --> DDB
    O --> DDB

    O --> SQS
    SQS --> PROC
    SQS -. Failed messages .-> DLQ
    PROC --> DDB

    P -. Logs .-> CW
    U -. Logs .-> CW
    C -. Logs .-> CW
    O -. Logs .-> CW
    PROC -. Logs .-> CW

